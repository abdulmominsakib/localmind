import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../../core/constants/app_constants.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/models/enums.dart';
import '../../models/data/models/model_info.dart';
import 'models/connection_diagnosis.dart';
import 'models/server.dart';

class ServerApiService {
  final Dio _dio;

  ServerApiService(this._dio);

  Future<bool> testConnection(Server server) async =>
      (await diagnoseConnection(server)).ok;

  /// Probes the server's model-listing endpoints and reports which stage
  /// failed instead of collapsing every failure into `false`.
  Future<ConnectionDiagnosis> diagnoseConnection(Server server) async {
    if (server.isOnDevice) {
      return const ConnectionDiagnosis.success();
    }
    if (server.type == ServerType.standardCompute &&
        (server.apiKey?.trim().isEmpty ?? true)) {
      // The public model catalog can return 200 without a key.
      return const ConnectionDiagnosis.failure(
        ConnectionFailureKind.missingApiKey,
      );
    }

    final endpointsToTry = <String>[];
    if (server.modelsEndpoint.isNotEmpty) {
      endpointsToTry.add(server.modelsEndpoint);
    }

    final prefix = server.apiPathPrefix;
    if (server.type == ServerType.lmStudio) {
      endpointsToTry.add('${server.baseUrl}$prefix/v1/models');
      endpointsToTry.add('${server.baseUrl}$prefix/api/v0/models');
    } else if (server.type == ServerType.openAICompatible) {
      endpointsToTry.add('${server.baseUrl}$prefix/models');
    } else if (server.type == ServerType.ollama) {
      endpointsToTry.add('${server.baseUrl}$prefix/api/tags');
      endpointsToTry.add('${server.baseUrl}$prefix/api/version');
    } else if (server.type == ServerType.localDream) {
      final health = server.localDreamHealthEndpoint;
      if (health != null && health.isNotEmpty) {
        endpointsToTry.add(health);
      }
    }

    ConnectionDiagnosis? worst;
    void record(ConnectionDiagnosis diagnosis) {
      if (worst == null ||
          _failureRank(diagnosis.failure!) > _failureRank(worst!.failure!)) {
        worst = diagnosis;
      }
    }

    for (final endpoint in endpointsToTry.toSet()) {
      if (endpoint.isEmpty) continue;
      try {
        final response = await _dio.get(
          endpoint,
          options: Options(
            headers: buildServerAuthHeaders(server),
            validateStatus: (status) => status != null && status < 500,
          ),
        );
        final status = response.statusCode;
        if (status == 200) {
          return ConnectionDiagnosis.success(
            endpoint: endpoint,
            // Chat goes to /api/v1/chat; reaching only the compat routes
            // means a proxy (or an old LM Studio) won't serve chat.
            nativeApiUnavailable:
                server.type == ServerType.lmStudio &&
                endpoint == '${server.baseUrl}$prefix/v1/models',
          );
        }
        record(_failureForStatus(status, endpoint));
      } on DioException catch (e) {
        Log.warning(
          'Connection probe failed (${e.type.name}, '
          'status ${e.response?.statusCode})',
        );
        record(_failureForDioException(e, endpoint));
      } catch (e) {
        record(
          ConnectionDiagnosis.failure(
            ConnectionFailureKind.unreachable,
            endpoint: endpoint,
          ),
        );
      }
    }
    return worst ??
        const ConnectionDiagnosis.failure(ConnectionFailureKind.unreachable);
  }

  /// Higher ranks carry more information: an HTTP answer says more about
  /// the problem than a socket that never opened.
  static int _failureRank(ConnectionFailureKind kind) => switch (kind) {
    ConnectionFailureKind.unreachable => 0,
    ConnectionFailureKind.timeout => 1,
    ConnectionFailureKind.tls => 2,
    ConnectionFailureKind.notFound => 3,
    ConnectionFailureKind.unexpectedStatus => 4,
    ConnectionFailureKind.unauthorized => 5,
    ConnectionFailureKind.missingApiKey => 6,
  };

  static ConnectionDiagnosis _failureForStatus(int? status, String endpoint) {
    final kind = switch (status) {
      401 || 403 => ConnectionFailureKind.unauthorized,
      404 => ConnectionFailureKind.notFound,
      _ => ConnectionFailureKind.unexpectedStatus,
    };
    return ConnectionDiagnosis.failure(
      kind,
      endpoint: endpoint,
      statusCode: status,
    );
  }

  static ConnectionDiagnosis _failureForDioException(
    DioException e,
    String endpoint,
  ) {
    final response = e.response;
    if (response != null) {
      return _failureForStatus(response.statusCode, endpoint);
    }
    final kind = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => ConnectionFailureKind.timeout,
      DioExceptionType.badCertificate => ConnectionFailureKind.tls,
      _ when _looksLikeTlsError(e) => ConnectionFailureKind.tls,
      _ => ConnectionFailureKind.unreachable,
    };
    return ConnectionDiagnosis.failure(kind, endpoint: endpoint);
  }

  static bool _looksLikeTlsError(DioException e) {
    final text = '${e.error ?? ''} ${e.message ?? ''}'.toLowerCase();
    return text.contains('handshake') ||
        text.contains('certificate') ||
        text.contains('tls');
  }

  Future<int?> pingServer(Server server) async {
    final stopwatch = Stopwatch()..start();
    try {
      await _dio.head(
        server.baseUrl,
        options: Options(headers: buildServerAuthHeaders(server)),
      );
      stopwatch.stop();
      return stopwatch.elapsedMilliseconds;
    } catch (e) {
      return null;
    }
  }

  Future<List<ModelInfo>> fetchModels(Server server) async {
    if (server.isOnDevice) {
      return [];
    }
    try {
      if (server.type == ServerType.localDream &&
          server.localDreamControlBaseUrl == null) {
        await _dio.get(
          server.modelsEndpoint,
          options: Options(headers: buildServerAuthHeaders(server)),
        );
        return [_localDreamActiveModel(server)];
      }

      Response response;
      try {
        response = await _dio.get(
          server.modelsEndpoint,
          options: Options(headers: buildServerAuthHeaders(server)),
        );
      } on DioException catch (e) {
        if (e.response?.statusCode == 404 &&
            server.type == ServerType.lmStudio) {
          response = await _dio.get(
            '${server.baseUrl}${server.apiPathPrefix}/v1/models',
            options: Options(headers: buildServerAuthHeaders(server)),
          );
        } else if (server.type == ServerType.localDream &&
            server.localDreamHealthEndpoint != null) {
          try {
            final healthResponse = await _dio.get(
              server.localDreamHealthEndpoint!,
              options: Options(headers: buildServerAuthHeaders(server)),
            );
            if (healthResponse.statusCode == 200) {
              return [_localDreamActiveModel(server)];
            }
          } catch (_) {
            // Fall through to report the original Host Mode error.
          }
          rethrow;
        } else {
          rethrow;
        }
      }

      List<ModelInfo> models;
      switch (server.type) {
        case ServerType.lmStudio:
        case ServerType.openAICompatible:
          models = _parseOpenAICompatibleModels(response.data, server);
          break;
        case ServerType.ollama:
        case ServerType.ollamaCloud:
          models = await _parseAndEnrichOllamaModels(response.data, server);
          break;
        case ServerType.openRouter:
          models = _parseOpenRouterModels(response.data, server);
          break;
        case ServerType.requesty:
          models = await _fetchRequestyModels(response.data, server);
          break;
        case ServerType.standardCompute:
          models = _parseStandardComputeModels(response.data, server);
          break;
        case ServerType.quickSilverPro:
          models = _parseQuickSilverProModels(response.data, server);
          break;
        case ServerType.onDevice:
          models = [];
          break;
        case ServerType.stableDiffusion:
          models = parseStableDiffusionModels(response.data, server);
          break;
        case ServerType.localDream:
          models = parseLocalDreamModels(response.data, server);
          break;
      }
      return models;
    } catch (e) {
      if (e is DioException) {
        final apiMsg = _extractApiErrorMessage(e.response?.data);
        if (apiMsg != null) {
          throw Exception('Failed to fetch models: $apiMsg');
        }
      }
      throw Exception('Failed to fetch models: $e');
    }
  }

  Future<List<ModelInfo>> fetchOpenRouterImageModels(Server server) async {
    final response = await _dio.get(
      '${server.baseUrl}/images/models',
      options: Options(headers: server.authHeaders),
    );
    final data = response.data;
    final items = data is Map ? data['data'] : null;
    if (items is! List) {
      throw const FormatException('Invalid image model catalog');
    }
    final models = <String, ModelInfo>{};
    for (final item in items.whereType<Map>()) {
      final id = item['id'];
      if (id is! String || id.trim().isEmpty) continue;
      models[id] = ModelInfo(
        id: id,
        name: item['name']?.toString() ?? '',
        description: item['description']?.toString(),
        serverType: server.type,
        serverId: server.id,
        isImageGeneration: true,
      );
    }
    return models.values.toList();
  }

  Future<Set<String>> fetchRunningModels(Server server) async {
    if (server.type == ServerType.openRouter ||
        server.type == ServerType.requesty ||
        server.type == ServerType.standardCompute ||
        server.type == ServerType.quickSilverPro ||
        server.type == ServerType.openAICompatible ||
        server.type == ServerType.stableDiffusion ||
        server.type == ServerType.localDream ||
        server.isOnDevice) {
      return {};
    }

    try {
      final response = await _dio.get(
        server.runningModelsEndpoint,
        options: Options(headers: buildServerAuthHeaders(server)),
      );

      if (server.type == ServerType.lmStudio) {
        return _parseRunningOpenAICompatibleModels(response.data);
      }
      return _parseRunningOllamaModels(response.data);
    } catch (e) {
      return {};
    }
  }

  Future<void> loadModel(Server server, String modelId) async {
    if (server.type == ServerType.openRouter ||
        server.type == ServerType.requesty ||
        server.type == ServerType.standardCompute ||
        server.type == ServerType.quickSilverPro ||
        server.type == ServerType.stableDiffusion ||
        server.type == ServerType.localDream ||
        server.isOnDevice) {
      return;
    }

    switch (server.type) {
      case ServerType.lmStudio:
      case ServerType.openAICompatible:
        try {
          await _dio.post(
            server.loadModelEndpoint,
            data: {'model': modelId},
            options: Options(headers: buildServerAuthHeaders(server)),
          );
        } catch (_) {
          // Not all OpenAI-compatible servers support this endpoint
        }
        break;
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        // Ollama (and Ollama Cloud) auto-loads models on /api/chat. Calling
        // /api/generate here would trigger an auto-pull (download) when the
        // model is not already present on the server, which is not what the
        // user wants.
        return;
      case ServerType.openRouter:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.onDevice:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        break;
    }
  }

  Future<String?> loadModelWithInstanceId(
    Server server,
    String modelId, {
    int? contextLength,
  }) async {
    if (server.type == ServerType.openRouter ||
        server.type == ServerType.requesty ||
        server.type == ServerType.standardCompute ||
        server.type == ServerType.quickSilverPro ||
        server.type == ServerType.stableDiffusion ||
        server.type == ServerType.localDream ||
        server.isOnDevice) {
      return null;
    }

    switch (server.type) {
      case ServerType.lmStudio:
      case ServerType.openAICompatible:
        try {
          final payload = <String, dynamic>{
            'model': modelId,
            'echo_load_config': true,
          };
          if (contextLength != null) {
            payload['context_length'] = contextLength;
          }
          final response = await _dio.post(
            server.loadModelEndpoint,
            data: payload,
            options: Options(headers: buildServerAuthHeaders(server)),
          );
          _throwIfErrorResponse(response.data);
          final data = response.data;
          dynamic map = data;
          if (data is String && data.trim().startsWith('{')) {
            try {
              map = jsonDecode(data);
            } catch (_) {}
          }
          if (map is Map) {
            return map['instance_id']?.toString() ??
                map['id']?.toString() ??
                map['model']?.toString() ??
                modelId;
          }
          return modelId;
        } on DioException catch (e) {
          throw Exception(
            _extractApiErrorMessage(e.response?.data) ?? e.message,
          );
        }
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        // Ollama (and Ollama Cloud) auto-loads models on /api/chat. Calling
        // /api/generate here would trigger an auto-pull (download) when the
        // model is not already present on the server, which is not what the
        // user wants.
        return null;
      case ServerType.openRouter:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.onDevice:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return null;
    }
  }

  Future<void> unloadAllInstances(
    Server server,
    Set<String> instanceIds,
  ) async {
    for (final instanceId in instanceIds) {
      await unloadModel(server, instanceId, instanceId: instanceId);
    }
  }

  Future<void> unloadInstancesForModelKey(
    Server server,
    String modelKey,
    Set<String> instanceIds,
  ) async {
    final targets = instanceIds
        .where((id) => id == modelKey || id.startsWith('$modelKey:'))
        .toList();
    for (final instanceId in targets) {
      await unloadModel(server, modelKey, instanceId: instanceId);
    }
  }

  Future<void> unloadModel(
    Server server,
    String modelId, {
    String? instanceId,
  }) async {
    if (server.type == ServerType.openRouter ||
        server.type == ServerType.requesty ||
        server.type == ServerType.standardCompute ||
        server.type == ServerType.quickSilverPro ||
        server.type == ServerType.stableDiffusion ||
        server.type == ServerType.localDream ||
        server.isOnDevice) {
      return;
    }

    switch (server.type) {
      case ServerType.lmStudio:
      case ServerType.openAICompatible:
        try {
          await _dio.post(
            server.unloadModelEndpoint,
            data: {'instance_id': instanceId ?? modelId},
            options: Options(headers: buildServerAuthHeaders(server)),
          );
        } catch (_) {
          // Not all OpenAI-compatible servers support this endpoint
        }
        break;
      case ServerType.ollama:
        await _dio.post(
          server.unloadModelEndpoint,
          data: {'model': modelId, 'keep_alive': 0, 'prompt': ''},
          options: Options(headers: buildServerAuthHeaders(server)),
        );
        break;
      case ServerType.ollamaCloud:
        // Ollama Cloud manages model lifecycle server-side; no client-side
        // unload action is supported.
        return;
      case ServerType.openRouter:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.onDevice:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        break;
    }
  }

  /// Returns the context length the model is loaded with, or null when the
  /// server does not report one, so callers can fall back to their own
  /// configured context length. This is what "percent of context used" and
  /// history truncation should be measured against.
  ///
  /// LM Studio and OpenAI-compatible servers are supported; other server
  /// types return null.
  Future<int?> fetchLoadedContextLength(Server server, String modelId) {
    return switch (server.type) {
      ServerType.lmStudio => _fetchLmStudioLoadedContextLength(server, modelId),
      ServerType.openAICompatible => _fetchPropsContextLength(server, modelId),
      _ => Future.value(),
    };
  }

  /// Verified live against LM Studio's `/api/v0/models/{id}`, which reports
  /// `loaded_context_length` (e.g. 15000) separately from
  /// `max_context_length` (the model's architectural maximum, e.g. 131072).
  /// The loaded value can be much smaller than the max if the user picked a
  /// smaller context window at load time. Falls back to `max_context_length`
  /// if the model isn't reported as loaded.
  Future<int?> _fetchLmStudioLoadedContextLength(
    Server server,
    String modelId,
  ) async {
    try {
      final response = await _dio.get(
        '${server.baseUrl}${server.apiPathPrefix}/api/v0/models/'
        '${Uri.encodeComponent(modelId)}',
        options: Options(
          headers: buildServerAuthHeaders(server),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      if (response.statusCode != 200) return null;
      final data = response.data;
      if (data is! Map) return null;
      return _toPositiveInt(data['loaded_context_length']) ??
          _toPositiveInt(data['max_context_length']);
    } catch (e) {
      Log.warning('Failed to fetch loaded context length: $e');
      return null;
    }
  }

  /// llama.cpp's `llama-server`, and servers that follow its API, report the
  /// context a model is loaded with as `default_generation_settings.n_ctx`
  /// at `GET /props`, next to the OpenAI-style `/v1` routes. The model list
  /// only has the model's training maximum (`meta.n_ctx_train`).
  ///
  /// `model` selects the model when the server routes several, and
  /// `autoload=false` keeps the request from loading one that is not in
  /// memory. A server with a single model ignores both. Servers without
  /// `/props` (hosted OpenAI-style APIs) answer 404, which gives null.
  Future<int?> _fetchPropsContextLength(Server server, String modelId) async {
    var prefix = server.apiPathPrefix;
    if (prefix.endsWith('/v1')) {
      prefix = prefix.substring(0, prefix.length - '/v1'.length);
    }
    try {
      final response = await _dio.get(
        '${server.baseUrl}$prefix/props',
        queryParameters: {'model': modelId, 'autoload': 'false'},
        options: Options(
          headers: buildServerAuthHeaders(server),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      if (response.statusCode != 200) return null;
      dynamic data = response.data;
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {
          return null;
        }
      }
      if (data is! Map) return null;
      final settings = data['default_generation_settings'];
      if (settings is! Map) return null;
      return _toPositiveInt(settings['n_ctx']);
    } catch (e) {
      Log.warning('Failed to fetch context length from /props: $e');
      return null;
    }
  }

  Set<String> _parseRunningOpenAICompatibleModels(dynamic data) {
    final runningModels = <String>{};
    if (data == null) return runningModels;
    final modelItems = data['models'] ?? data['data'];
    if (modelItems is List) {
      for (final item in modelItems) {
        if (item is! Map) continue;
        final id =
            item['key']?.toString() ??
            item['name']?.toString() ??
            item['id']?.toString() ??
            '';
        if (id.isEmpty) continue;

        final loadedInstances = item['loaded_instances'];
        if (loadedInstances is List) {
          for (final instance in loadedInstances) {
            if (instance is! Map) continue;
            final instanceId = instance['id']?.toString();
            if (instanceId != null && instanceId.isNotEmpty) {
              runningModels.add(instanceId);
            }
          }
        } else {
          // Servers without loaded_instances (e.g. llama.cpp) always have
          // their model running if it appears in the model list
          runningModels.add(id);
        }
      }
    }
    return runningModels;
  }

  Set<String> _parseRunningOllamaModels(dynamic data) {
    final runningModels = <String>{};
    final models = data['models'];
    if (models is List) {
      for (final item in models) {
        if (item is! Map) continue;
        final name = item['name'];
        if (name != null) runningModels.add(name.toString());
      }
    }
    return runningModels;
  }

  bool _isOpenAICompatibleReasoningModel(String modelId) {
    final lower = modelId.trim().toLowerCase();
    if (RegExp(r'(^|[/:\-_])o[1-9]([-_/:.]|$)').hasMatch(lower)) {
      return true;
    }
    return RegExp(r'(^|[/_\-])gpt-[5-9]([._:/\-]|$)').hasMatch(lower);
  }

  List<ModelInfo> _parseOpenAICompatibleModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    if (data is! Map) return models;

    // Build a lookup from the OpenAI-style 'data' array for metadata
    // that may be missing from the 'models' array (e.g. llama.cpp)
    final Map<String, Map<String, dynamic>> metaById = {};
    if (data['data'] is List) {
      for (final item in data['data']) {
        if (item is Map) {
          final id = item['id']?.toString() ?? '';
          final rawMeta = item['meta'];
          if (id.isNotEmpty && rawMeta is Map && rawMeta.isNotEmpty) {
            metaById[id] = Map<String, dynamic>.from(rawMeta);
          }
        }
      }
    }

    final modelItems = data['models'] ?? data['data'];
    if (modelItems != null && modelItems is List) {
      for (final item in modelItems) {
        if (item is! Map) continue;
        final id =
            item['key']?.toString() ??
            item['name']?.toString() ??
            item['id']?.toString() ??
            '';
        if (id.isEmpty) continue;

        if (server.type == ServerType.openAICompatible) {
          final architecture = item['architecture'];
          final output =
              item['output_modalities'] ??
              (architecture is Map ? architecture['output_modalities'] : null);
          final modalities = output is List
              ? output
                    .map((value) => value.toString().trim().toLowerCase())
                    .toSet()
              : const <String>{};
          final officialImage =
              Uri.parse(server.baseUrl).host == 'api.openai.com' &&
              (id.startsWith('gpt-image-') || id == 'chatgpt-image-latest');
          if (officialImage || modalities.contains('image')) {
            models.add(
              ModelInfo(
                id: id,
                name: item['display_name']?.toString() ?? _formatModelName(id),
                description: item['description']?.toString(),
                serverType: server.type,
                serverId: server.id,
                isImageGeneration: true,
              ),
            );
            if (officialImage || !modalities.contains('text')) continue;
          }
        }

        final displayName = item['display_name']?.toString();
        final quantization = item['quantization'];
        final paramsString = item['params_string']?.toString();

        final rawItemMeta = item['meta'];
        final itemMeta = rawItemMeta is Map && rawItemMeta.isNotEmpty
            ? Map<String, dynamic>.from(rawItemMeta)
            : null;
        final joinedMeta = metaById[id];
        final Map<String, dynamic>? meta = switch ((joinedMeta, itemMeta)) {
          (final j?, final i?) => {...j, ...i},
          (final j?, null) => j,
          (null, final i?) => i,
          (null, null) => null,
        };
        if (meta == null && metaById.isNotEmpty && data['models'] != null) {
          Log.warning('Metadata join failed for model: $id');
        }
        final finalMeta = meta ?? const <String, dynamic>{};

        String? quantName;
        if (quantization is Map) {
          quantName = quantization['name']?.toString();
        } else if (quantization is String) {
          quantName = quantization;
        }

        final archValue = item['architecture'];
        String? archName;
        if (archValue is String) {
          archName = archValue;
        }

        final rawCapabilities = item['capabilities'];
        final capabilities = _parseModelCapabilities(rawCapabilities);
        final isReasoning =
            capabilities.supportsReasoning ||
            (rawCapabilities == null &&
                server.type == ServerType.openAICompatible &&
                _isOpenAICompatibleReasoningModel(id));
        final supportedReasoningEfforts = capabilities.supportsReasoning
            ? capabilities.supportedReasoningEfforts
            : (isReasoning ? const ['low', 'medium', 'high'] : null);
        final defaultReasoningEffort = capabilities.supportsReasoning
            ? capabilities.defaultReasoningEffort
            : (isReasoning ? 'medium' : null);
        final reasoningMandatory = capabilities.supportsReasoning
            ? capabilities.reasoningMandatory
            : false;

        models.add(
          ModelInfo(
            id: id,
            name: displayName ?? _formatModelName(id),
            description: item['description']?.toString(),
            parameterCount:
                _parseParameterString(paramsString) ??
                _paramCountFromMeta(finalMeta['n_params']),
            contextLength: _openAICompatibleContextLength(item, finalMeta),
            fileSize: _toInt(item['size_bytes']) ?? _toInt(finalMeta['size']),
            quantization: quantName,
            architecture: archName,
            serverType: server.type,
            serverId: server.id,
            supportsVision: capabilities.supportsVision,
            supportsReasoning: isReasoning,
            supportsToolUse: capabilities.supportsToolUse,
            supportedReasoningEfforts: supportedReasoningEfforts,
            defaultReasoningEffort: defaultReasoningEffort,
            reasoningMandatory: reasoningMandatory,
          ),
        );
      }
    }
    return models;
  }

  /// The context length an OpenAI-compatible model list entry reports.
  /// Servers name it differently. `meta.n_ctx` is the context the model is
  /// loaded with, where a llama.cpp-style server lists it, so it comes first:
  /// the rest are maximums the loaded model may not reach. Those are
  /// `max_context_length` (LM Studio), `max_model_len` (vLLM),
  /// `context_length` or `context_window` (hosted APIs), and
  /// `meta.n_ctx_train` (llama.cpp, the model's training maximum).
  int? _openAICompatibleContextLength(Map item, Map meta) {
    for (final value in [
      meta['n_ctx'],
      item['max_context_length'],
      item['max_model_len'],
      item['context_length'],
      item['context_window'],
      meta['n_ctx_train'],
    ]) {
      final contextLength = _toPositiveInt(value);
      if (contextLength != null) return contextLength;
    }
    return null;
  }

  int? _toPositiveInt(dynamic value) {
    final parsed = _toInt(value);
    return parsed != null && parsed > 0 ? parsed : null;
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.isFinite ? value.toInt() : null;
    if (value is String) {
      final parsed = num.tryParse(value.trim());
      if (parsed == null) return null;
      return parsed.isFinite ? parsed.toInt() : null;
    }
    return null;
  }

  ({
    bool supportsVision,
    bool supportsReasoning,
    bool supportsToolUse,
    List<String>? supportedReasoningEfforts,
    String? defaultReasoningEffort,
    bool reasoningMandatory,
  })
  _parseModelCapabilities(dynamic raw) {
    if (raw is! Map) {
      return (
        supportsVision: false,
        supportsReasoning: false,
        supportsToolUse: false,
        supportedReasoningEfforts: null,
        defaultReasoningEffort: null,
        reasoningMandatory: false,
      );
    }

    final reasoning = raw['reasoning'];
    final supportsVision = raw['vision'] == true;
    final supportsToolUse = raw['trained_for_tool_use'] == true;
    if (reasoning is! Map || reasoning.isEmpty) {
      return (
        supportsVision: supportsVision,
        supportsReasoning: false,
        supportsToolUse: supportsToolUse,
        supportedReasoningEfforts: null,
        defaultReasoningEffort: null,
        reasoningMandatory: false,
      );
    }

    // LM Studio native shape: `reasoning: {allowed_options: [...],
    // default: ...}`. Examples: ["off","on"], ["on"] (mandatory),
    // ["low","medium","high","xhigh"] (e.g. meta/muse-glimmer, mandatory
    // because "off" is absent). Preserve the raw list (lower-cased) so the
    // chat layer can send exactly what the server advertises instead of a
    // generic "on"/"off" it may reject with HTTP 400.
    final allowedRaw = reasoning['allowed_options'];
    List<String>? allowedOptions;
    if (allowedRaw is List) {
      final parsed = allowedRaw
          .map((e) => e.toString().trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
      if (parsed.isNotEmpty) allowedOptions = parsed;
    }
    final defaultOption = reasoning['default']?.toString().trim().toLowerCase();

    final supportsReasoning = allowedOptions == null
        // Legacy map without allowed_options (or unexpected shape):
        // keep the old "non-empty means supported" behaviour.
        ? true
        // ["off"] alone means no reasoning to enable.
        : allowedOptions.any((o) => o != 'off');

    final reasoningMandatory =
        supportsReasoning &&
        allowedOptions != null &&
        !allowedOptions.contains('off');

    if (!supportsReasoning) {
      return (
        supportsVision: supportsVision,
        supportsReasoning: false,
        supportsToolUse: supportsToolUse,
        supportedReasoningEfforts: null,
        defaultReasoningEffort: null,
        reasoningMandatory: false,
      );
    }

    return (
      supportsVision: supportsVision,
      supportsReasoning: supportsReasoning,
      supportsToolUse: supportsToolUse,
      supportedReasoningEfforts: allowedOptions,
      defaultReasoningEffort:
          (defaultOption != null && defaultOption.isNotEmpty)
          ? defaultOption
          : null,
      reasoningMandatory: reasoningMandatory,
    );
  }

  double? _paramCountFromMeta(dynamic nParams) {
    if (nParams == null) return null;
    if (nParams is int) return nParams / 1000000000;
    if (nParams is double) return nParams / 1000000000;
    if (nParams is String) {
      final parsedDouble = double.tryParse(nParams);
      if (parsedDouble != null) return parsedDouble / 1000000000;
    }
    return null;
  }

  Future<List<ModelInfo>> _parseAndEnrichOllamaModels(
    dynamic data,
    Server server,
  ) async {
    final models = _parseOllamaModels(data, server);
    if (models.isEmpty) return models;

    return Future.wait(
      models.map((model) async {
        try {
          final response = await _dio.post(
            server.modelDetailsEndpoint,
            data: {'model': model.id},
            options: Options(headers: buildServerAuthHeaders(server)),
          );
          final capabilities = _parseOllamaCapabilityList(
            response.data,
            modelId: model.id,
          );
          return model.copyWith(
            supportsVision: capabilities.supportsVision,
            supportsReasoning: capabilities.supportsReasoning,
            supportsToolUse: capabilities.supportsToolUse,
            supportedReasoningEfforts: capabilities.supportedReasoningEfforts,
            defaultReasoningEffort: capabilities.defaultReasoningEffort,
            reasoningMandatory: capabilities.reasoningMandatory,
          );
        } catch (error) {
          Log.warning(
            'Unable to read Ollama capabilities for ${model.id}: $error',
          );
          return model;
        }
      }),
    );
  }

  ({
    bool supportsVision,
    bool supportsReasoning,
    bool supportsToolUse,
    List<String>? supportedReasoningEfforts,
    String? defaultReasoningEffort,
    bool reasoningMandatory,
  })
  _parseOllamaCapabilityList(dynamic data, {required String modelId}) {
    if (data is! Map) {
      return (
        supportsVision: false,
        supportsReasoning: false,
        supportsToolUse: false,
        supportedReasoningEfforts: null,
        defaultReasoningEffort: null,
        reasoningMandatory: false,
      );
    }
    final rawCapabilities = data['capabilities'];
    final capabilities = rawCapabilities is List
        ? rawCapabilities
              .map((value) => value.toString().trim().toLowerCase())
              .toSet()
        : <String>{};

    final details = data['details'];
    final familyNames = <String>{};
    if (details is Map) {
      final family = details['family']?.toString().trim().toLowerCase();
      if (family != null && family.isNotEmpty) familyNames.add(family);
      final families = details['families'];
      if (families is List) {
        familyNames.addAll(
          families
              .map((value) => value.toString().trim().toLowerCase())
              .where((value) => value.isNotEmpty),
        );
      }
    }
    final isGptOss = familyNames.any(
      (family) => family == 'gptoss' || family == 'gpt-oss',
    );
    final modelfile = data['modelfile']?.toString().toLowerCase() ?? '';
    final normalizedModelId = modelId.trim().toLowerCase();
    // Ollama currently advertises only the broad `thinking` capability, not
    // whether a model can actually stop generating a reasoning trace. The
    // LFM2.5 Thinking renderer is reasoning-only: `think: false` disables its
    // parser and leaks the raw <think> block into message.content instead of
    // disabling generation (ollama/ollama#14622). Treat that exact renderer
    // as mandatory so LocalMind keeps the parser enabled and the channels
    // separate. The model-id check covers older /api/show responses that omit
    // renderer metadata.
    final isLfmThinkingOnly =
        familyNames.contains('lfm2') &&
        (modelfile.contains('renderer lfm2-thinking') ||
            modelfile.contains('parser lfm2-thinking') ||
            normalizedModelId.startsWith('lfm2.5-thinking:') ||
            normalizedModelId == 'lfm2.5-thinking');
    final supportsReasoning =
        capabilities.contains('thinking') || isGptOss || isLfmThinkingOnly;
    final reasoningMandatory = isGptOss || isLfmThinkingOnly;

    return (
      supportsVision: capabilities.contains('vision'),
      supportsReasoning: supportsReasoning,
      supportsToolUse: capabilities.contains('tools'),
      supportedReasoningEfforts: supportsReasoning
          ? (isGptOss
                ? const ['low', 'medium', 'high']
                : isLfmThinkingOnly
                ? const ['on']
                : const ['off', 'on'])
          : null,
      defaultReasoningEffort: null,
      reasoningMandatory: reasoningMandatory,
    );
  }

  List<ModelInfo> _parseOllamaModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    final modelsData = data['models'];
    if (modelsData is List) {
      for (final item in modelsData) {
        if (item is! Map) continue;
        final detailsVal = item['details'];
        final details = (detailsVal is Map) ? detailsVal : <String, dynamic>{};
        final paramSize = details['parameter_size'] as String? ?? '';
        models.add(
          ModelInfo(
            id: item['name']?.toString() ?? '',
            name: _formatModelName(item['name']?.toString() ?? ''),
            fileSize: item['size'] as int?,
            parameterCount: _parseParameterSize(paramSize),
            quantization: details['quantization_level'] as String?,
            architecture: details['family'] as String?,
            serverType: server.type,
            serverId: server.id,
            modifiedAt: item['modified_at'] != null
                ? DateTime.tryParse(item['modified_at']?.toString() ?? '')
                : null,
          ),
        );
      }
    }
    return models;
  }

  List<ModelInfo> _parseOpenRouterModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    if (data == null) return models;
    final items = data['data'];
    if (items is! List) return models;
    for (final item in items) {
      if (item is! Map) continue;
      final modality = item['architecture']?['modality'] as String?;
      final isTextModel =
          modality == null ||
          modality.isEmpty ||
          !modality.contains('->') ||
          modality.split('->').last.contains('text');
      if (isTextModel) {
        final capabilities = _parseOpenRouterCapabilities(item);
        final pricing = _parseOpenRouterPricing(item['pricing']);
        models.add(
          ModelInfo(
            id: item['id']?.toString() ?? '',
            name: item['name']?.toString() ?? '',
            description: item['description'] as String?,
            contextLength: item['context_length'] as int?,
            architecture: item['architecture']?['tokenizer'] as String?,
            serverType: server.type,
            serverId: server.id,
            supportsVision: capabilities.supportsVision,
            supportsReasoning: capabilities.supportsReasoning,
            supportsToolUse: capabilities.supportsToolUse,
            supportedReasoningEfforts: capabilities.supportedReasoningEfforts,
            defaultReasoningEffort: capabilities.defaultReasoningEffort,
            reasoningMandatory: capabilities.reasoningMandatory,
            inputPricePerMillion: pricing.inputPricePerMillion,
            outputPricePerMillion: pricing.outputPricePerMillion,
          ),
        );
      }
    }
    return models;
  }

  ({
    bool supportsVision,
    bool supportsReasoning,
    bool supportsToolUse,
    List<String>? supportedReasoningEfforts,
    String? defaultReasoningEffort,
    bool reasoningMandatory,
  })
  _parseOpenRouterCapabilities(Map<dynamic, dynamic> item) {
    final architecture = item['architecture'];
    final arch = architecture is Map ? architecture : const <String, dynamic>{};
    final inputModalities =
        (arch['input_modalities'] as List?)
            ?.map((e) => e.toString().trim().toLowerCase())
            .toSet() ??
        <String>{};
    final modality = arch['modality']?.toString().toLowerCase() ?? '';
    final supportsVision =
        inputModalities.contains('image') || modality.contains('image');

    final supportedParams =
        (item['supported_parameters'] as List?)
            ?.map((e) => e.toString().trim().toLowerCase())
            .toSet() ??
        <String>{};
    final supportsToolUse =
        supportedParams.contains('tools') ||
        supportedParams.contains('tool_choice');

    final reasoningField = item['reasoning'];
    final reasoning = reasoningField is Map ? reasoningField : null;
    final supportedEffortsRaw = reasoning?['supported_efforts'];
    final supportedReasoningEfforts = supportedEffortsRaw is List
        ? supportedEffortsRaw
              .map((e) => e.toString().trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
        : null;
    final defaultReasoningEffort = reasoning?['default_effort']
        ?.toString()
        .trim()
        .toLowerCase();
    final reasoningMandatory = reasoning?['mandatory'] == true;
    final supportsReasoning =
        reasoning != null && reasoning.isNotEmpty ||
        supportedReasoningEfforts != null &&
            supportedReasoningEfforts.isNotEmpty ||
        reasoningMandatory ||
        supportedParams.contains('reasoning') ||
        supportedParams.contains('include_reasoning');

    return (
      supportsVision: supportsVision,
      supportsReasoning: supportsReasoning,
      supportsToolUse: supportsToolUse,
      supportedReasoningEfforts: supportedReasoningEfforts,
      defaultReasoningEffort: defaultReasoningEffort,
      reasoningMandatory: reasoningMandatory,
    );
  }

  /// Parses OpenRouter `pricing` into USD-per-1M-token prices. OpenRouter
  /// quotes prices per token (e.g. `0.0000025`), so the value is scaled by
  /// 1,000,000 for display-friendly numbers.
  ({double? inputPricePerMillion, double? outputPricePerMillion})
  _parseOpenRouterPricing(dynamic raw) {
    if (raw is! Map) {
      return (inputPricePerMillion: null, outputPricePerMillion: null);
    }
    return (
      inputPricePerMillion: _openRouterPricePerMillion(raw['prompt']),
      outputPricePerMillion: _openRouterPricePerMillion(raw['completion']),
    );
  }

  double? _openRouterPricePerMillion(dynamic value) {
    if (value == null) return null;
    final parsed = double.tryParse(value.toString());
    if (parsed == null || !parsed.isFinite || parsed < 0) return null;
    return parsed * 1000000;
  }

  /// Requesty's `/models` endpoint returns the full catalog (only the
  /// org-approved models when a key is sent). Managed policies from
  /// `/models/managed` are listed first, since they are the curated,
  /// multi-provider ids most users should pick. If that call fails the
  /// catalog alone is returned.
  Future<List<ModelInfo>> _fetchRequestyModels(
    dynamic catalogData,
    Server server,
  ) async {
    final catalog = _parseRequestyModels(catalogData, server);
    List<ModelInfo> managed = const [];
    try {
      final response = await _dio.get(
        '${server.baseUrl}/models/managed',
        options: Options(headers: buildServerAuthHeaders(server)),
      );
      managed = _parseRequestyModels(response.data, server);
    } catch (e) {
      Log.warning('Failed to fetch Requesty managed models: $e');
    }
    final managedIds = managed.map((m) => m.id).toSet();
    return [...managed, ...catalog.where((m) => !managedIds.contains(m.id))];
  }

  List<ModelInfo> _parseRequestyModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    if (data is! Map) return models;
    final items = data['data'];
    if (items is! List) return models;
    for (final item in items) {
      if (item is! Map) continue;
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final api = item['api']?.toString();
      if (api != null && api != 'chat') continue;
      models.add(
        ModelInfo(
          id: id,
          name: item['name']?.toString() ?? id,
          description: item['description'] as String?,
          contextLength: _toPositiveInt(item['context_window']),
          serverType: server.type,
          serverId: server.id,
          supportsVision: item['supports_vision'] == true,
          supportsReasoning: item['supports_reasoning'] == true,
          supportsToolUse: item['supports_tool_calling'] == true,
          inputPricePerMillion: _openRouterPricePerMillion(item['input_price']),
          outputPricePerMillion: _openRouterPricePerMillion(
            item['output_price'],
          ),
        ),
      );
    }
    return models;
  }

  /// Standard Compute's `/models` endpoint is OpenRouter-shaped
  /// (`context_length`, `architecture.input_modalities`,
  /// `supported_parameters`) and uses `display_name` for labels. The routed
  /// `StandardCompute` id is listed first so it is the obvious pick.
  /// Automatic1111's `/sdapi/v1/sd-models` returns a bare list of
  /// checkpoints. `title` is what `override_settings.sd_model_checkpoint`
  /// accepts, so it is the model id.
  @visibleForTesting
  static List<ModelInfo> parseStableDiffusionModels(
    dynamic data,
    Server server,
  ) {
    if (data is String && data.trim().startsWith('[')) {
      data = jsonDecode(data);
    }
    if (data is! List) {
      throw const FormatException('Invalid Stable Diffusion model list');
    }
    final models = <String, ModelInfo>{};
    for (final item in data.whereType<Map>()) {
      final title = item['title']?.toString().trim() ?? '';
      final name = item['model_name']?.toString().trim() ?? '';
      final id = title.isNotEmpty ? title : name;
      if (id.isEmpty) continue;
      models[id] = ModelInfo(
        id: id,
        name: name.isNotEmpty ? name : id,
        serverType: server.type,
        serverId: server.id,
        isImageGeneration: true,
      );
    }
    return models.values.toList();
  }

  static ModelInfo _localDreamActiveModel(Server server) => ModelInfo(
    id: AppConstants.localDreamActiveModelId,
    name: 'Active Local Dream model',
    serverType: server.type,
    serverId: server.id,
    isImageGeneration: true,
  );

  /// Local Dream's Host Mode `/models` returns `{ "models": [ { "id", "name", ... } ] }`.
  @visibleForTesting
  static List<ModelInfo> parseLocalDreamModels(dynamic data, Server server) {
    if (data is String && data.trim().startsWith('{')) {
      data = jsonDecode(data);
    }
    if (data is! Map || data['models'] is! List) {
      throw const FormatException('Invalid Local Dream model list');
    }
    final models = <String, ModelInfo>{};
    for (final item in (data['models'] as List).whereType<Map>()) {
      final id = item['id']?.toString().trim() ?? '';
      if (id.isEmpty) continue;
      final name = item['name']?.toString().trim() ?? '';
      models.putIfAbsent(
        id,
        () => ModelInfo(
          id: id,
          name: name.isNotEmpty ? name : id,
          serverType: server.type,
          serverId: server.id,
          isImageGeneration: true,
        ),
      );
    }
    return models.values.toList();
  }

  List<ModelInfo> _parseStandardComputeModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    if (data is! Map) return models;
    final items = data['data'];
    if (items is! List) return models;
    for (final item in items) {
      if (item is! Map) continue;
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final architecture = item['architecture'];
      final output = architecture is Map
          ? architecture['output_modalities']
          : null;
      if (output is List &&
          !output.map((e) => e.toString().toLowerCase()).contains('text')) {
        continue;
      }
      final capabilities = _parseOpenRouterCapabilities(item);
      final isRoutedModel = id == AppConstants.standardComputeRoutedModelId;
      final model = ModelInfo(
        id: id,
        name: item['display_name']?.toString() ?? id,
        contextLength: _toPositiveInt(item['context_length']),
        serverType: server.type,
        serverId: server.id,
        // The router accepts images even though its catalog entry omits
        // input modalities.
        supportsVision: isRoutedModel || capabilities.supportsVision,
        supportsReasoning: capabilities.supportsReasoning,
        supportsToolUse: capabilities.supportsToolUse,
      );
      if (isRoutedModel) {
        models.insert(0, model);
      } else {
        models.add(model);
      }
    }
    return models;
  }

  /// QuickSilver Pro's `/models` endpoint also lists image and speech models.
  /// `supported_apis` tells which ones take chat.
  List<ModelInfo> _parseQuickSilverProModels(dynamic data, Server server) {
    final List<ModelInfo> models = [];
    if (data is! Map) return models;
    final items = data['data'];
    if (items is! List) return models;
    for (final item in items) {
      if (item is! Map) continue;
      final id = item['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final apis = item['supported_apis'];
      if (apis is List && !apis.contains('chat.completions')) continue;
      final pricing = _parseOpenRouterPricing(item['pricing']);
      models.add(
        ModelInfo(
          id: id,
          name: id,
          contextLength: _toPositiveInt(item['context_length']),
          serverType: server.type,
          serverId: server.id,
          supportsVision: _parseOpenRouterCapabilities(item).supportsVision,
          inputPricePerMillion: pricing.inputPricePerMillion,
          outputPricePerMillion: pricing.outputPricePerMillion,
        ),
      );
    }
    return models;
  }

  String _formatModelName(String id) {
    return id
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
  }

  double? _parseParameterSize(String size) {
    final cleaned = size.trim();
    if (cleaned.endsWith('B') || cleaned.endsWith('b')) {
      return double.tryParse(cleaned.substring(0, cleaned.length - 1).trim());
    }
    if (cleaned.endsWith('M') || cleaned.endsWith('m')) {
      final val = double.tryParse(
        cleaned.substring(0, cleaned.length - 1).trim(),
      );
      return val != null ? val / 1000 : null;
    }
    return double.tryParse(cleaned);
  }

  double? _parseParameterString(String? paramsString) {
    if (paramsString == null) return null;
    final regex = RegExp(r'(\d+(?:\.\d+)?)\s*[Bb]');
    final match = regex.firstMatch(paramsString);
    if (match != null) {
      return double.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  void _throwIfErrorResponse(dynamic data) {
    if (data == null) return;
    dynamic map = data;
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.startsWith('{')) {
        try {
          map = jsonDecode(trimmed);
        } catch (_) {
          return;
        }
      } else {
        return;
      }
    }
    if (map is! Map) return;

    final hasError = map.containsKey('error') && map['error'] != null;
    final isFailedStatus =
        map['status'] == 'error' ||
        map['status'] == 'failed' ||
        map['success'] == false;

    if (hasError || isFailedStatus) {
      final message = _extractApiErrorMessage(map);
      if (message != null && message.isNotEmpty) {
        throw Exception(message);
      }
    }
  }

  String? _extractApiErrorMessage(dynamic data) {
    if (data == null) return null;
    dynamic map = data;
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.startsWith('{')) {
        try {
          map = jsonDecode(trimmed);
        } catch (_) {
          return trimmed.isNotEmpty ? trimmed : null;
        }
      } else {
        return trimmed.isNotEmpty ? trimmed : null;
      }
    }
    if (map is! Map) return null;

    final error = map['error'];
    if (error is Map) {
      final type = error['type']?.toString();
      final message = error['message']?.toString();
      final code = error['code']?.toString();
      if (message != null && message.trim().isNotEmpty) {
        if (type != null && type.trim().isNotEmpty) return '$type: $message';
        if (code != null && code.trim().isNotEmpty) {
          return 'Error $code: $message';
        } else {
          return message;
        }
      }
      return type ?? code;
    } else if (error is String && error.trim().isNotEmpty) {
      return error;
    }

    final message = map['message']?.toString();
    final type = map['type']?.toString();
    final detail = map['detail'];
    if (message != null && message.trim().isNotEmpty) {
      if (type != null && type.trim().isNotEmpty) return '$type: $message';
      return message;
    }

    final errorDescription = map['error_description']?.toString();
    if (errorDescription != null && errorDescription.trim().isNotEmpty) {
      return errorDescription;
    }

    if (detail is String && detail.trim().isNotEmpty) {
      if (type != null && type.trim().isNotEmpty) return '$type: $detail';
      return detail;
    } else if (detail is List && detail.isNotEmpty) {
      final msgs = detail
          .map((d) => d is Map ? d['msg']?.toString() : d?.toString())
          .where((m) => m != null && m.trim().isNotEmpty)
          .join(', ');
      if (msgs.isNotEmpty) return msgs;
    }

    final title = map['title']?.toString();
    if (title != null && title.trim().isNotEmpty) {
      return title;
    }

    return null;
  }
}
