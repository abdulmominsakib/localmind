import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/constants/app_constants.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/image_generation_service.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/data/models/stable_diffusion_options.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC';

Server _server(ServerType type) => Server(
  id: 'image-server',
  name: 'Image server',
  type: type,
  host: 'https://example.com',
  port: 443,
  pathPrefix: '/proxy/v1',
  apiKey: 'test-key',
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (type, expectedUrl) in [
    (ServerType.openRouter, 'https://openrouter.ai/api/v1/images'),
    (
      ServerType.openAICompatible,
      'https://example.com/proxy/v1/images/generations',
    ),
  ]) {
    test('generates a base64 image with $type', () async {
      final adapter = _Adapter((request) {
        expect(request.method, 'POST');
        expect(request.uri.toString(), expectedUrl);
        expect(request.headers['Authorization'], 'Bearer test-key');
        expect(request.data, {
          'model': 'provider/image',
          'prompt': 'Draw a kite',
          'n': 1,
        });
        return _json({
          'data': [
            {'b64_json': _png, 'media_type': 'image/png'},
          ],
        });
      });
      final service = ImageGenerationService(
        Dio()..httpClientAdapter = adapter,
      );
      final result = await service.generate(
        endpoint: Uri.parse(_server(type).imageGenerationEndpoint!),
        authHeaders: _server(type).authHeaders,
        allowsUrlResults: type == ServerType.openAICompatible,
        modelId: 'provider/image',
        prompt: 'Draw a kite',
        cancelToken: CancelToken(),
      );
      expect(result.extension, 'png');
      expect(result.bytes, base64Decode(_png));
    });
  }

  test(
    'downloads compatible URL results without forwarding credentials',
    () async {
      final adapter = _Adapter((request) {
        if (request.method == 'POST') {
          return _json({
            'data': [
              {'url': 'https://cdn.example.com/image.png?token=fixture'},
            ],
          });
        }
        expect(request.uri.host, 'cdn.example.com');
        expect(
          request.headers.keys.map((key) => key.toLowerCase()),
          isNot(contains('authorization')),
        );
        expect(request.followRedirects, isFalse);
        return ResponseBody.fromBytes(base64Decode(_png), 200);
      });
      final service = ImageGenerationService(
        Dio()..httpClientAdapter = adapter,
      );
      final result = await service.generate(
        endpoint: Uri.parse(
          _server(ServerType.openAICompatible).imageGenerationEndpoint!,
        ),
        authHeaders: _server(ServerType.openAICompatible).authHeaders,
        allowsUrlResults: true,
        modelId: 'provider/image',
        prompt: 'Draw a kite',
        cancelToken: CancelToken(),
      );
      expect(result.bytes, base64Decode(_png));
      expect(adapter.requestCount, 2);
    },
  );

  for (final response in [
    {'data': []},
    {
      'data': [
        {'b64_json': '%%%'},
      ],
    },
    {
      'data': [
        {'b64_json': base64Encode(utf8.encode('<svg></svg>'))},
      ],
    },
    {
      'data': [
        {'url': 'ftp://example.com/image.png'},
      ],
    },
  ]) {
    test('rejects invalid image payload $response', () async {
      final adapter = _Adapter((_) => _json(response));
      final service = ImageGenerationService(
        Dio()..httpClientAdapter = adapter,
      );
      await expectLater(
        service.generate(
          endpoint: Uri.parse(
            _server(ServerType.openAICompatible).imageGenerationEndpoint!,
          ),
          authHeaders: _server(ServerType.openAICompatible).authHeaders,
          allowsUrlResults: true,
          modelId: 'provider/image',
          prompt: 'Draw a kite',
          cancelToken: CancelToken(),
        ),
        throwsA(ImageGenerationFailure.invalid),
      );
    });
  }

  test('Stable Diffusion sends txt2img options and reads images[0]', () async {
    final server = Server(
      id: 'sd',
      name: 'Forge',
      type: ServerType.stableDiffusion,
      host: '127.0.0.1',
      port: 7860,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );
    final adapter = _Adapter((request) {
      expect(request.method, 'POST');
      expect(request.uri.toString(), 'http://127.0.0.1:7860/sdapi/v1/txt2img');
      expect(request.data, {
        'prompt': 'Draw a kite',
        'steps': 30,
        'width': 768,
        'height': 512,
        'batch_size': 1,
        'n_iter': 1,
        'override_settings': {'sd_model_checkpoint': 'dreamshaper_8'},
        'override_settings_restore_afterwards': true,
      });
      return _json({
        'images': [_png],
        'parameters': {},
        'info': '{}',
      });
    });
    final service = ImageGenerationService(Dio()..httpClientAdapter = adapter);
    final result = await service.generate(
      endpoint: Uri.parse(server.imageGenerationEndpoint!),
      authHeaders: server.authHeaders,
      allowsUrlResults: false,
      modelId: 'dreamshaper_8',
      prompt: 'Draw a kite',
      cancelToken: CancelToken(),
      format: ImageApiFormat.automatic1111,
      stableDiffusion: const StableDiffusionOptions(
        steps: 30,
        width: 768,
        height: 512,
      ),
    );
    expect(result.extension, 'png');
    expect(result.bytes, base64Decode(_png));
  });

  for (final images in [
    ['data:image/png;base64,$_png'],
    [_png, 'ignored second image'],
  ]) {
    test('Stable Diffusion accepts images $images', () async {
      final service = ImageGenerationService(
        Dio()..httpClientAdapter = _Adapter((_) => _json({'images': images})),
      );
      final result = await service.generate(
        endpoint: Uri.parse('http://127.0.0.1:7860/sdapi/v1/txt2img'),
        authHeaders: const {},
        allowsUrlResults: false,
        modelId: 'model',
        prompt: 'Draw a kite',
        cancelToken: CancelToken(),
        format: ImageApiFormat.automatic1111,
      );
      expect(result.bytes, base64Decode(_png));
    });
  }

  for (final body in [
    <String, Object?>{'images': []},
    <String, Object?>{
      'images': [''],
      'info': '',
    },
    <String, Object?>{'detail': 'Not Found'},
  ]) {
    test('Stable Diffusion rejects $body', () async {
      final service = ImageGenerationService(
        Dio()..httpClientAdapter = _Adapter((_) => _json(body)),
      );
      await expectLater(
        service.generate(
          endpoint: Uri.parse('http://127.0.0.1:7860/sdapi/v1/txt2img'),
          authHeaders: const {},
          allowsUrlResults: false,
          modelId: 'model',
          prompt: 'Draw a kite',
          cancelToken: CancelToken(),
          format: ImageApiFormat.automatic1111,
        ),
        throwsA(ImageGenerationFailure.invalid),
      );
    });
  }

  for (final (status, failure) in [
    (401, ImageGenerationFailure.auth),
    (429, ImageGenerationFailure.quota),
    (404, ImageGenerationFailure.unavailable),
    (422, ImageGenerationFailure.rejected),
  ]) {
    test('maps provider status $status to $failure', () async {
      final service = ImageGenerationService(
        Dio()
          ..httpClientAdapter = _Adapter(
            (_) => ResponseBody.fromString('{}', status),
          ),
      );
      await expectLater(
        service.generate(
          endpoint: Uri.parse(
            _server(ServerType.openRouter).imageGenerationEndpoint!,
          ),
          authHeaders: _server(ServerType.openRouter).authHeaders,
          allowsUrlResults: false,
          modelId: 'provider/image',
          prompt: 'Draw a kite',
          cancelToken: CancelToken(),
        ),
        throwsA(failure),
      );
    });
  }

  test('the request deadline cancels a stalled provider', () async {
    final never = Completer<ResponseBody>();
    final service = ImageGenerationService(
      Dio()..httpClientAdapter = _Adapter((_) => never.future),
      timeout: const Duration(milliseconds: 30),
    );
    final token = CancelToken();
    await expectLater(
      service.generate(
        endpoint: Uri.parse(
          _server(ServerType.openRouter).imageGenerationEndpoint!,
        ),
        authHeaders: _server(ServerType.openRouter).authHeaders,
        allowsUrlResults: false,
        modelId: 'provider/image',
        prompt: 'Draw a kite',
        cancelToken: token,
      ),
      throwsA(ImageGenerationFailure.timeout),
    );
    expect(token.isCancelled, isTrue);
  });

  group('Local Dream SSE image generation', () {
    test(
      'Host Mode selects model, polls until running + healthy, and decodes SSE complete',
      () async {
        final calls = <String>[];
        var statusPolls = 0;
        final adapter = _Adapter((request) {
          calls.add('${request.method} ${request.uri}');
          switch ('${request.method} ${request.uri}') {
            case 'GET http://127.0.0.1:8808/status':
              statusPolls++;
              if (statusPolls == 1) {
                return _json({'state': 'idle', 'serving_model_id': null});
              }
              if (statusPolls == 2) {
                return _json({
                  'state': 'starting',
                  'serving_model_id': 'sd15-qnn',
                });
              }
              return _json({
                'state': 'running',
                'serving_model_id': 'sd15-qnn',
                'width': 512,
                'height': 512,
              });
            case 'POST http://127.0.0.1:8808/select':
              expect(request.data, {
                'model_id': 'sd15-qnn',
                'width': 512,
                'height': 512,
              });
              return _json({'ok': true});
            case 'GET http://127.0.0.1:8081/health':
              return ResponseBody.fromString('', 200);
            case 'POST http://127.0.0.1:8081/generate':
              expect(request.data, {
                'prompt': 'A sunset over mountains',
                'steps': 20,
                'width': 512,
                'height': 512,
                'output_format': 'png',
                'show_diffusion_process': false,
              });
              final sse =
                  'event: progress\n'
                  'data: {"type":"progress","step":1,"total_steps":20}\n\n'
                  'event: complete\n'
                  'data: {"type":"complete","image":"$_png","format":"png"}\n\n';
              return _sseChunked(sse, splitAt: 42);
            default:
              throw StateError(
                'Unexpected request: ${request.method} ${request.uri}',
              );
          }
        });

        final service = ImageGenerationService(
          Dio()..httpClientAdapter = adapter,
          localDreamPollInterval: Duration.zero,
        );
        final result = await service.generate(
          endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
          authHeaders: const {},
          allowsUrlResults: false,
          modelId: 'sd15-qnn',
          prompt: 'A sunset over mountains',
          cancelToken: CancelToken(),
          format: ImageApiFormat.localDream,
          stableDiffusion: const StableDiffusionOptions(
            steps: 20,
            width: 512,
            height: 512,
          ),
          localDreamControlEndpoint: Uri.parse('http://127.0.0.1:8808'),
        );

        expect(result.extension, 'png');
        expect(result.bytes, base64Decode(_png));
        expect(calls, [
          'GET http://127.0.0.1:8808/status',
          'POST http://127.0.0.1:8808/select',
          'GET http://127.0.0.1:8808/status',
          'GET http://127.0.0.1:8808/status',
          'GET http://127.0.0.1:8081/health',
          'POST http://127.0.0.1:8081/generate',
        ]);
      },
    );

    test(
      'Host Mode skips /select when model and resolution are already running and healthy',
      () async {
        final calls = <String>[];
        final adapter = _Adapter((request) {
          calls.add('${request.method} ${request.uri}');
          if (request.uri.path == '/status') {
            return _json({
              'state': 'running',
              'serving_model_id': 'sd15-qnn',
              'width': 512,
              'height': 512,
            });
          }
          if (request.uri.path == '/health') {
            return ResponseBody.fromString('', 200);
          }
          return _sseChunked(
            'event: complete\ndata: {"type":"complete","image":"$_png"}\n\n',
          );
        });

        final service = ImageGenerationService(
          Dio()..httpClientAdapter = adapter,
          localDreamPollInterval: Duration.zero,
        );
        final result = await service.generate(
          endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
          authHeaders: const {},
          allowsUrlResults: false,
          modelId: 'sd15-qnn',
          prompt: 'Draw a cat',
          cancelToken: CancelToken(),
          format: ImageApiFormat.localDream,
          localDreamControlEndpoint: Uri.parse('http://127.0.0.1:8808'),
        );

        expect(result.bytes, base64Decode(_png));
        expect(calls, [
          'GET http://127.0.0.1:8808/status',
          'GET http://127.0.0.1:8081/health',
          'POST http://127.0.0.1:8081/generate',
        ]);
      },
    );

    test(
      'Direct Mode skips control endpoints and posts straight to /generate',
      () async {
        final calls = <String>[];
        final adapter = _Adapter((request) {
          calls.add('${request.method} ${request.uri}');
          return _sseChunked(
            'event: complete\ndata: {"type":"complete","image":"$_png"}\n\n',
          );
        });

        final service = ImageGenerationService(
          Dio()..httpClientAdapter = adapter,
        );
        final result = await service.generate(
          endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
          authHeaders: const {},
          allowsUrlResults: false,
          modelId: AppConstants.localDreamActiveModelId,
          prompt: 'Draw a bird',
          cancelToken: CancelToken(),
          format: ImageApiFormat.localDream,
          localDreamControlEndpoint: Uri.parse('http://127.0.0.1:8808'),
        );

        expect(result.bytes, base64Decode(_png));
        expect(calls, ['POST http://127.0.0.1:8081/generate']);
      },
    );

    test('SSE error event maps to ImageGenerationFailure.failed', () async {
      final service = ImageGenerationService(
        Dio()
          ..httpClientAdapter = _Adapter(
            (_) => _sseChunked(
              'event: error\ndata: {"type":"error","message":"boom"}\n\n',
            ),
          ),
      );
      await expectLater(
        service.generate(
          endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
          authHeaders: const {},
          allowsUrlResults: false,
          modelId: AppConstants.localDreamActiveModelId,
          prompt: 'Draw a bird',
          cancelToken: CancelToken(),
          format: ImageApiFormat.localDream,
        ),
        throwsA(ImageGenerationFailure.failed),
      );
    });

    test(
      'Host Mode /status error maps to ImageGenerationFailure.failed',
      () async {
        var polls = 0;
        final service = ImageGenerationService(
          Dio()
            ..httpClientAdapter = _Adapter((request) {
              if (request.uri.path == '/select') return _json({'ok': true});
              polls++;
              if (polls == 1) return _json({'state': 'idle'});
              return _json({
                'state': 'error',
                'error_model_id': 'sd15-qnn',
                'message': 'out of memory',
              });
            }),
          localDreamPollInterval: Duration.zero,
        );
        await expectLater(
          service.generate(
            endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
            authHeaders: const {},
            allowsUrlResults: false,
            modelId: 'sd15-qnn',
            prompt: 'Draw a bird',
            cancelToken: CancelToken(),
            format: ImageApiFormat.localDream,
            localDreamControlEndpoint: Uri.parse('http://127.0.0.1:8808'),
          ),
          throwsA(ImageGenerationFailure.failed),
        );
      },
    );

    test(
      'SSE stream ending without complete maps to ImageGenerationFailure.invalid',
      () async {
        final service = ImageGenerationService(
          Dio()
            ..httpClientAdapter = _Adapter(
              (_) => _sseChunked(
                'event: progress\ndata: {"type":"progress","step":1,"total_steps":2}\n\n',
              ),
            ),
        );
        await expectLater(
          service.generate(
            endpoint: Uri.parse('http://127.0.0.1:8081/generate'),
            authHeaders: const {},
            allowsUrlResults: false,
            modelId: AppConstants.localDreamActiveModelId,
            prompt: 'Draw a bird',
            cancelToken: CancelToken(),
            format: ImageApiFormat.localDream,
          ),
          throwsA(ImageGenerationFailure.invalid),
        );
      },
    );
  });
}

ResponseBody _sseChunked(String body, {int? splitAt}) {
  final bytes = Uint8List.fromList(utf8.encode(body));
  final chunks = splitAt != null && splitAt > 0 && splitAt < bytes.length
      ? [bytes.sublist(0, splitAt), bytes.sublist(splitAt)]
      : [bytes];
  return ResponseBody(
    Stream<Uint8List>.fromIterable(chunks),
    200,
    headers: {
      Headers.contentTypeHeader: ['text/event-stream'],
    },
  );
}

ResponseBody _json(Map<String, Object?> body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final FutureOr<ResponseBody> Function(RequestOptions) respond;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
