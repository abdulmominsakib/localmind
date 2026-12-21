import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show compute;

import '../../../core/constants/app_constants.dart';
import '../../servers/data/models/stable_diffusion_options.dart';

/// The wire format an image endpoint speaks.
enum ImageApiFormat {
  /// `POST /v1/images/generations` (OpenAI, OpenRouter and compatible
  /// servers): `{model, prompt, n}` in, `data[0].b64_json` or `url` out.
  openAI,

  /// `POST /sdapi/v1/txt2img` (Automatic1111, Forge, SD.Next):
  /// `{prompt, steps, width, height, override_settings}` in, `images[0]` out.
  automatic1111,

  /// `POST /generate` (Local Dream native backend):
  /// `{prompt, steps, width, height, output_format: "png", show_diffusion_process: false}`
  /// in, SSE stream (`event: progress`, `event: complete`, `event: error`) out,
  /// with optional Host Mode `/select` + `/status` + `/health` handshake.
  localDream,
}

enum ImageGenerationFailure implements Exception {
  unavailable,
  auth,
  quota,
  rejected,
  timeout,
  invalid,
  failed,
  saveFailed;

  String get code => 'image_generation_$name';

  static ImageGenerationFailure? fromCode(String? code) =>
      values.where((failure) => failure.code == code).firstOrNull;
}

class GeneratedImage {
  const GeneratedImage(this.bytes, this.extension);

  final Uint8List bytes;
  final String extension;
}

class ImageGenerationService {
  ImageGenerationService(
    this._dio, {
    this.timeout = const Duration(minutes: 3),
    this.localDreamPollInterval = const Duration(milliseconds: 300),
  });

  static const _maxImageBytes = 20 * 1024 * 1024;
  static const _maxJsonBytes = (_maxImageBytes * 4 ~/ 3) + 64 * 1024;
  static const _maxPixels = 24 * 1024 * 1024;
  final Dio _dio;
  final Duration timeout;
  final Duration localDreamPollInterval;

  Future<GeneratedImage> generate({
    required Uri endpoint,
    required Map<String, String> authHeaders,
    required bool allowsUrlResults,
    required String modelId,
    required String prompt,
    required CancelToken cancelToken,
    ImageApiFormat format = ImageApiFormat.openAI,
    StableDiffusionOptions stableDiffusion = const StableDiffusionOptions(),
    Uri? localDreamControlEndpoint,
  }) async {
    final timer = Timer(timeout, () {
      cancelToken.cancel(ImageGenerationFailure.timeout);
    });
    try {
      if (format == ImageApiFormat.localDream &&
          localDreamControlEndpoint != null &&
          modelId != AppConstants.localDreamActiveModelId) {
        await _ensureLocalDreamModelReady(
          controlBase: localDreamControlEndpoint,
          generateEndpoint: endpoint,
          authHeaders: authHeaders,
          modelId: modelId,
          options: stableDiffusion,
          cancelToken: cancelToken,
        );
      }

      final response = await _dio.postUri<ResponseBody>(
        endpoint,
        data: switch (format) {
          ImageApiFormat.openAI => {'model': modelId, 'prompt': prompt, 'n': 1},
          ImageApiFormat.automatic1111 => {
            'prompt': prompt,
            'steps': stableDiffusion.steps,
            'width': stableDiffusion.width,
            'height': stableDiffusion.height,
            'batch_size': 1,
            'n_iter': 1,
            // Switches the checkpoint for this request only, so the server
            // keeps whatever another client had loaded.
            'override_settings': {'sd_model_checkpoint': modelId},
            'override_settings_restore_afterwards': true,
          },
          ImageApiFormat.localDream => {
            'prompt': prompt,
            'steps': stableDiffusion.steps,
            'width': stableDiffusion.width,
            'height': stableDiffusion.height,
            'output_format': 'png',
            'show_diffusion_process': false,
          },
        },
        options: _options(headers: authHeaders),
        cancelToken: cancelToken,
      );
      final Uint8List bytes;
      if (format == ImageApiFormat.localDream) {
        bytes = await _readLocalDreamSse(response, _maxJsonBytes);
      } else {
        final responseBytes = await _read(response, _maxJsonBytes);
        final payload = await compute(
          switch (format) {
            ImageApiFormat.openAI => _decode,
            ImageApiFormat.automatic1111 => _decodeAutomatic1111,
            ImageApiFormat.localDream => _decode,
          },
          (responseBytes, allowsUrlResults),
        );
        bytes =
            payload.bytes ??
            await _download(endpoint, payload.url!, cancelToken);
      }
      final image = await _validate(bytes);
      if (cancelToken.isCancelled) throw cancelToken.cancelError!;
      return image;
    } on DioException catch (error) {
      if (error.error == ImageGenerationFailure.timeout ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw ImageGenerationFailure.timeout;
      }
      if (CancelToken.isCancel(error)) rethrow;
      throw switch (error.response?.statusCode) {
        401 || 403 => ImageGenerationFailure.auth,
        402 || 429 => ImageGenerationFailure.quota,
        404 || 405 || 501 => ImageGenerationFailure.unavailable,
        400 || 422 => ImageGenerationFailure.rejected,
        _ => ImageGenerationFailure.failed,
      };
    } on FormatException {
      throw ImageGenerationFailure.invalid;
    } finally {
      timer.cancel();
    }
  }

  static ({Uint8List? bytes, String? url}) _decode((Uint8List, bool) input) {
    final (responseBytes, allowsUrlResults) = input;
    final json = jsonDecode(utf8.decode(responseBytes));
    final data = json is Map ? json['data'] : null;
    final first = data is List ? data.firstOrNull : null;
    if (first is! Map) throw ImageGenerationFailure.invalid;
    final base64 = first['b64_json'];
    if (base64 is String && base64.isNotEmpty) {
      if (base64.length > (_maxImageBytes * 4 ~/ 3) + 4) {
        throw ImageGenerationFailure.invalid;
      }
      return (bytes: base64Decode(base64), url: null as String?);
    }
    final url = first['url'];
    if (allowsUrlResults && url is String && url.isNotEmpty) {
      return (bytes: null as Uint8List?, url: url);
    }
    throw ImageGenerationFailure.invalid;
  }

  static ({Uint8List? bytes, String? url}) _decodeAutomatic1111(
    (Uint8List, bool) input,
  ) {
    final json = jsonDecode(utf8.decode(input.$1));
    final images = json is Map ? json['images'] : null;
    var base64 = images is List ? images.firstOrNull : null;
    if (base64 is! String || base64.isEmpty) {
      throw ImageGenerationFailure.invalid;
    }
    // Some forks return a data URI instead of bare base64.
    final comma = base64.indexOf(',');
    if (base64.startsWith('data:') && comma > 0) {
      base64 = base64.substring(comma + 1);
    }
    if (base64.length > (_maxImageBytes * 4 ~/ 3) + 4) {
      throw ImageGenerationFailure.invalid;
    }
    return (bytes: base64Decode(base64), url: null as String?);
  }

  // This client has no redirect interceptor. Never replay the request or send
  // the API key to a provider-supplied image URL.
  Options _options({Map<String, String>? headers}) => Options(
    headers: headers,
    responseType: ResponseType.stream,
    receiveDataWhenStatusError: false,
    followRedirects: false,
  );

  Future<Uint8List> _download(
    Uri endpoint,
    String url,
    CancelToken cancelToken,
  ) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' &&
            (uri.scheme != 'http' || uri.origin != endpoint.origin))) {
      throw ImageGenerationFailure.invalid;
    }
    final response = await _dio.getUri<ResponseBody>(
      uri,
      options: _options(),
      cancelToken: cancelToken,
    );
    return _read(response, _maxImageBytes);
  }

  static Uint8List _decodeBase64(String value) => base64Decode(value);

  static Uri _localDreamHealthUri(Uri generateEndpoint) {
    final path = generateEndpoint.path;
    final healthPath = path.endsWith('/generate')
        ? '${path.substring(0, path.length - '/generate'.length)}/health'
        : '/health';
    return generateEndpoint.replace(path: healthPath);
  }

  static Uri _localDreamControlUri(Uri controlBase, String route) {
    final basePath = controlBase.path.endsWith('/')
        ? controlBase.path.substring(0, controlBase.path.length - 1)
        : controlBase.path;
    return controlBase.replace(path: '$basePath$route');
  }

  static Map<String, dynamic>? _asJsonMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().startsWith('{')) {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return null;
  }

  Future<bool> _probeLocalDreamHealth(
    Uri healthUri,
    Map<String, String> authHeaders,
    CancelToken cancelToken,
  ) async {
    try {
      final response = await _dio.getUri<dynamic>(
        healthUri,
        options: Options(headers: authHeaders, followRedirects: false),
        cancelToken: cancelToken,
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      return false;
    }
  }

  Future<void> _ensureLocalDreamModelReady({
    required Uri controlBase,
    required Uri generateEndpoint,
    required Map<String, String> authHeaders,
    required String modelId,
    required StableDiffusionOptions options,
    required CancelToken cancelToken,
  }) async {
    final statusUri = _localDreamControlUri(controlBase, '/status');
    final selectUri = _localDreamControlUri(controlBase, '/select');
    final healthUri = _localDreamHealthUri(generateEndpoint);
    final requestOptions = Options(
      headers: authHeaders,
      followRedirects: false,
    );

    final initialResponse = await _dio.getUri<dynamic>(
      statusUri,
      options: requestOptions,
      cancelToken: cancelToken,
    );
    final initial = _asJsonMap(initialResponse.data);
    if (initial != null &&
        initial['state'] == 'running' &&
        initial['serving_model_id'] == modelId) {
      final statusWidth = initial['width'];
      final statusHeight = initial['height'];
      final resolutionMatches =
          statusWidth == null ||
          (statusWidth == options.width && statusHeight == options.height);
      if (resolutionMatches &&
          await _probeLocalDreamHealth(healthUri, authHeaders, cancelToken)) {
        return;
      }
    }

    await _dio.postUri<dynamic>(
      selectUri,
      data: {
        'model_id': modelId,
        'width': options.width,
        'height': options.height,
      },
      options: requestOptions,
      cancelToken: cancelToken,
    );

    while (true) {
      if (cancelToken.isCancelled) throw cancelToken.cancelError!;
      final statusResponse = await _dio.getUri<dynamic>(
        statusUri,
        options: requestOptions,
        cancelToken: cancelToken,
      );
      final status = _asJsonMap(statusResponse.data);
      final state = status?['state'];
      if (state == 'error') {
        final errorModelId = status?['error_model_id'];
        if (errorModelId == null || errorModelId == modelId) {
          throw ImageGenerationFailure.failed;
        }
      }
      if (state == 'running' && status?['serving_model_id'] == modelId) {
        if (await _probeLocalDreamHealth(healthUri, authHeaders, cancelToken)) {
          return;
        }
      }
      await Future<void>.delayed(localDreamPollInterval);
      if (cancelToken.isCancelled) throw cancelToken.cancelError!;
    }
  }

  Future<Uint8List> _readLocalDreamSse(
    Response<ResponseBody> response,
    int limit,
  ) async {
    final body = response.data;
    if (body == null) throw ImageGenerationFailure.invalid;

    Future<Uint8List?> handleLine(String rawLine) async {
      final line = rawLine.endsWith('\r')
          ? rawLine.substring(0, rawLine.length - 1)
          : rawLine;
      if (!line.startsWith('data:')) return null;
      final payload = line.substring(5).trimLeft();
      if (payload.isEmpty) return null;
      final decoded = jsonDecode(payload);
      if (decoded is! Map) throw ImageGenerationFailure.invalid;
      final type = decoded['type'];
      if (type == 'error') throw ImageGenerationFailure.failed;
      if (type != 'complete') return null;

      var base64 = decoded['image'];
      if (base64 is! String || base64.isEmpty) {
        throw ImageGenerationFailure.invalid;
      }
      final comma = base64.indexOf(',');
      if (base64.startsWith('data:') && comma > 0) {
        base64 = base64.substring(comma + 1);
      }
      if (base64.length > (_maxImageBytes * 4 ~/ 3) + 4) {
        throw ImageGenerationFailure.invalid;
      }
      return compute(_decodeBase64, base64);
    }

    var buffer = '';
    await for (final chunk in utf8.decoder.bind(body.stream)) {
      buffer += chunk;
      final lines = buffer.split('\n');
      buffer = lines.removeLast();
      if (buffer.length > limit) throw ImageGenerationFailure.invalid;
      for (final line in lines) {
        if (line.length > limit) throw ImageGenerationFailure.invalid;
        final result = await handleLine(line);
        if (result != null) return result;
      }
    }
    if (buffer.isNotEmpty) {
      if (buffer.length > limit) throw ImageGenerationFailure.invalid;
      final result = await handleLine(buffer);
      if (result != null) return result;
    }
    throw ImageGenerationFailure.invalid;
  }

  Future<Uint8List> _read(Response<ResponseBody> response, int limit) async {
    final body = response.data;
    if (body == null) throw ImageGenerationFailure.invalid;
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in body.stream) {
      if (bytes.length + chunk.length > limit) {
        throw ImageGenerationFailure.invalid;
      }
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }

  Future<GeneratedImage> _validate(Uint8List bytes) async {
    if (bytes.length < 12 || bytes.length > _maxImageBytes) {
      throw ImageGenerationFailure.invalid;
    }
    final header = ByteData.sublistView(bytes);
    final extension = switch (header.getUint32(0)) {
      0x89504e47 when header.getUint32(4) == 0x0d0a1a0a => 'png',
      0x52494646 when header.getUint32(8) == 0x57454250 => 'webp',
      _ when header.getUint16(0) == 0xffd8 && bytes[2] == 0xff => 'jpg',
      _ => throw ImageGenerationFailure.invalid,
    };
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (descriptor.width * descriptor.height > _maxPixels ||
            descriptor.width > 8192 ||
            descriptor.height > 8192) {
          throw ImageGenerationFailure.invalid;
        }
        final codec = await descriptor.instantiateCodec(
          targetWidth: descriptor.width > 256 ? 256 : descriptor.width,
        );
        try {
          final frame = await codec.getNextFrame();
          frame.image.dispose();
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } catch (_) {
      throw ImageGenerationFailure.invalid;
    } finally {
      buffer.dispose();
    }
    return GeneratedImage(bytes, extension);
  }
}
