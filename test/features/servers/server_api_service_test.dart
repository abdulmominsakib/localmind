import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/constants/app_constants.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/storage/entities.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/data/server_api_service.dart';
import 'dart:convert';

class TestInterceptor extends Interceptor {
  final dynamic responseData;
  TestInterceptor(this.responseData);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.resolve(
      Response(requestOptions: options, data: responseData, statusCode: 200),
    );
  }
}

class RequestRecordingInterceptor extends Interceptor {
  final List<RequestOptions> requests = [];
  final int statusCode;
  RequestRecordingInterceptor({this.statusCode = 200});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add(options);
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: statusCode,
        data: {'status': 'ok'},
      ),
    );
  }
}

class FailingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'connection refused',
      ),
    );
  }
}

class RoutingInterceptor extends Interceptor {
  RoutingInterceptor(this.responses);

  /// Maps a request key ("METHOD /path" or "METHOD /path:body-name") to a
  /// mock response body. Keys match against the request's path suffix so
  /// tests don't need a baseUrl.
  final Map<String, dynamic> responses;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = _matchKey(options);
    final body = key == null ? null : responses[key];
    if (body == null) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          message: 'No mock for ${options.method} ${options.path}',
        ),
      );
      return;
    }
    handler.resolve(
      Response(requestOptions: options, statusCode: 200, data: body),
    );
  }

  String? _matchKey(RequestOptions options) {
    final method = options.method.toUpperCase();
    final path = options.path;
    final base = '$method $path';
    final suffix = '$method ${_suffix(path)}';
    for (final candidate in responses.keys) {
      if (candidate == base || candidate == suffix) return candidate;
    }
    final name = _bodyName(options.data);
    if (name == null) return null;
    final baseKey = '$base:$name';
    if (responses.containsKey(baseKey)) return baseKey;
    return '$suffix:$name';
  }

  String _suffix(String path) {
    final idx = path.indexOf('/api/');
    if (idx < 0) return path;
    return path.substring(idx);
  }

  String? _bodyName(dynamic data) {
    if (data is Map) {
      return data['model']?.toString() ?? data['name']?.toString();
    }
    if (data is String && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          return decoded['model']?.toString() ?? decoded['name']?.toString();
        }
      } catch (_) {
        // Not JSON — leave name null.
      }
    }
    return null;
  }
}

void main() {
  group('image model discovery', () {
    Server server(ServerType type, String host) => Server(
      id: 'images',
      name: 'Images',
      type: type,
      host: host,
      port: 443,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );

    test(
      'preserves separate chat and image entries for a dual-output model',
      () async {
        final dio = Dio()
          ..interceptors.add(
            TestInterceptor({
              'data': [
                {
                  'id': 'dual',
                  'architecture': {
                    'output_modalities': ['text', 'image'],
                  },
                },
                {
                  'id': 'image-only',
                  'output_modalities': ['image'],
                },
                {
                  'id': 'vision',
                  'architecture': {
                    'input_modalities': ['text', 'image'],
                  },
                },
                {'id': 'gpt-image-custom'},
              ],
            }),
          );
        final models = await ServerApiService(dio).fetchModels(
          server(ServerType.openAICompatible, 'https://example.com'),
        );
        expect(models.map((m) => (m.id, m.isImageGeneration)), [
          ('dual', true),
          ('dual', false),
          ('image-only', true),
          ('vision', false),
          ('gpt-image-custom', false),
        ]);
      },
    );

    test('recognizes official image model IDs on the OpenAI host', () async {
      final dio = Dio()
        ..interceptors.add(
          TestInterceptor({
            'data': [
              {'id': 'gpt-image-2'},
              {'id': 'gpt-5'},
            ],
          }),
        );
      final models = await ServerApiService(dio).fetchModels(
        server(ServerType.openAICompatible, 'https://api.openai.com'),
      );
      expect(models.map((m) => (m.id, m.isImageGeneration)), [
        ('gpt-image-2', true),
        ('gpt-5', false),
      ]);
    });

    test('OpenRouter image catalog uses the dedicated endpoint', () async {
      final dio = Dio()
        ..interceptors.add(
          RoutingInterceptor({
            'GET /api/v1/images/models': {
              'data': [
                {'id': 'provider/image', 'name': 'Image model'},
              ],
            },
          }),
        );
      final models = await ServerApiService(
        dio,
      ).fetchOpenRouterImageModels(server(ServerType.openRouter, ''));
      expect(models.single.id, 'provider/image');
      expect(models.single.isImageGeneration, isTrue);
    });
  });

  group('ServerApiService - OpenAI/llama.cpp model list parsing', () {
    late Server testServer;

    setUp(() {
      testServer = Server(
        id: 'test-openai',
        name: 'Test OpenAI Compatible',
        type: ServerType.openAICompatible,
        host: 'localhost',
        port: 8080,
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test(
      'parses models successfully using fallback data array (llama.cpp / OpenAI standard)',
      () async {
        final mockData = {
          "object": "list",
          "data": [
            {
              "id": "meta-llama/Llama-3-8B-Instruct",
              "object": "model",
              "created": 1677610602,
              "owned_by": "openai",
              "meta": {
                "n_ctx_train": 8192,
                "n_params": 8000000000,
                "size": 4800000000,
              },
            },
          ],
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final models = await service.fetchModels(testServer);

        expect(models, hasLength(1));
        final model = models.first;
        expect(model.id, "meta-llama/Llama-3-8B-Instruct");
        expect(model.name, "Meta Llama/Llama 3 8B Instruct");
        expect(model.contextLength, 8192);
        expect(model.parameterCount, 8.0); // 8000000000 / 1000000000
        expect(model.fileSize, 4800000000);
        expect(model.serverType, ServerType.openAICompatible);
        expect(model.serverId, testServer.id);
      },
    );

    test(
      'parses models successfully using custom models array (LM Studio)',
      () async {
        final mockData = {
          "models": [
            {
              "key": "lmstudio-community/Meta-Llama-3-8B-Instruct-GGUF",
              "display_name": "Llama 3 8B Instruct",
              "description": "LM Studio test model",
              "params_string": "8B",
              "max_context_length": 4096,
              "size_bytes": 5000000000,
              "quantization": {"name": "Q4_K_M"},
              "architecture": "llama",
            },
          ],
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final models = await service.fetchModels(testServer);

        expect(models, hasLength(1));
        final model = models.first;
        expect(model.id, "lmstudio-community/Meta-Llama-3-8B-Instruct-GGUF");
        expect(model.name, "Llama 3 8B Instruct");
        expect(model.description, "LM Studio test model");
        expect(model.parameterCount, 8.0);
        expect(model.contextLength, 4096);
        expect(model.fileSize, 5000000000);
        expect(model.quantization, "Q4_K_M");
        expect(model.architecture, "llama");
      },
    );

    test('parses model capabilities from LM Studio models array', () async {
      final mockData = {
        "models": [
          {
            "key": "google/gemma-4-e2b",
            "display_name": "Gemma 4 E2B",
            "capabilities": {"vision": true, "trained_for_tool_use": true},
          },
          {
            "key": "mistralai/ministral-3-14b-reasoning",
            "display_name": "Ministral 3 14B Reasoning",
            "capabilities": {
              "vision": true,
              "trained_for_tool_use": true,
              "reasoning": {
                "allowed_options": ["off", "on"],
                "default": "on",
              },
            },
          },
          {
            "key": "mradermacher/kimi-vl-a3b-thinking-2506-i1",
            "display_name": "Kimi VL A3B Thinking 2506 I1",
            "capabilities": {"vision": false, "trained_for_tool_use": false},
          },
        ],
      };

      final dio = Dio()..interceptors.add(TestInterceptor(mockData));
      final service = ServerApiService(dio);

      final models = await service.fetchModels(testServer);

      expect(models, hasLength(3));

      expect(models[0].supportsVision, isTrue);
      expect(models[0].supportsToolUse, isTrue);
      expect(models[0].supportsReasoning, isFalse);

      expect(models[1].supportsVision, isTrue);
      expect(models[1].supportsToolUse, isTrue);
      expect(models[1].supportsReasoning, isTrue);

      expect(models[2].supportsVision, isFalse);
      expect(models[2].supportsToolUse, isFalse);
      expect(models[2].supportsReasoning, isFalse);
    });

    test(
      'only infers standard reasoning-effort models without capabilities',
      () async {
        final mockData = {
          "object": "list",
          "data": [
            {"id": "o1-mini", "object": "model"},
            {"id": "o3-mini", "object": "model"},
            {"id": "openai/gpt-5-mini", "object": "model"},
            {"id": "deepseek-reasoner", "object": "model"},
            {
              "id": "deepseek-ai/DeepSeek-R1-Distill-Qwen-32B",
              "object": "model",
            },
            {"id": "qwq-32b", "object": "model"},
            {"id": "meta-llama/Llama-3.1-8B-Instruct", "object": "model"},
          ],
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final models = await service.fetchModels(testServer);

        expect(models, hasLength(7));

        // o1-mini
        expect(models[0].supportsReasoning, isTrue);
        expect(models[0].supportedReasoningEfforts, ['low', 'medium', 'high']);
        expect(models[0].defaultReasoningEffort, 'medium');
        expect(models[0].reasoningMandatory, isFalse);

        // o3-mini
        expect(models[1].supportsReasoning, isTrue);
        expect(models[1].supportedReasoningEfforts, ['low', 'medium', 'high']);
        expect(models[1].defaultReasoningEffort, 'medium');

        // gpt-5-mini
        expect(models[2].supportsReasoning, isTrue);
        expect(models[2].supportedReasoningEfforts, ['low', 'medium', 'high']);

        // Provider-specific reasoning models need an explicit capability
        // payload so LocalMind does not send unsupported request fields.
        expect(models[3].supportsReasoning, isFalse);
        expect(models[4].supportsReasoning, isFalse);
        expect(models[5].supportsReasoning, isFalse);

        expect(models[6].supportsReasoning, isFalse);
        expect(models[6].supportedReasoningEfforts, isNull);
      },
    );

    test('parses LM Studio allowed_options/default/mandatory', () async {
      final mockData = {
        "models": [
          {
            "key": "meta/muse-glimmer",
            "display_name": "Muse Glimmer",
            "capabilities": {
              "reasoning": {
                "allowed_options": ["low", "medium", "high", "xhigh"],
                "default": "medium",
              },
            },
          },
          {
            "key": "google/gemma-4-e2b",
            "display_name": "Gemma 4 E2B",
            "capabilities": {
              "reasoning": {
                "allowed_options": ["off", "on"],
                "default": "on",
              },
            },
          },
          {
            "key": "deepseek-r1",
            "display_name": "DeepSeek R1",
            "capabilities": {
              "reasoning": {
                "allowed_options": ["on"],
                "default": "on",
              },
            },
          },
          {
            "key": "plain-model",
            "display_name": "Plain",
            "capabilities": {"vision": false},
          },
        ],
      };

      final dio = Dio()..interceptors.add(TestInterceptor(mockData));
      final service = ServerApiService(dio);

      final models = await service.fetchModels(testServer);
      expect(models, hasLength(4));
      final byId = {for (final m in models) m.id: m};

      final glimmer = byId['meta/muse-glimmer']!;
      expect(glimmer.supportsReasoning, isTrue);
      expect(glimmer.reasoningMandatory, isTrue);
      expect(glimmer.supportedReasoningEfforts, [
        'low',
        'medium',
        'high',
        'xhigh',
      ]);
      expect(glimmer.defaultReasoningEffort, 'medium');

      final gemma = byId['google/gemma-4-e2b']!;
      expect(gemma.supportsReasoning, isTrue);
      expect(gemma.reasoningMandatory, isFalse);
      expect(gemma.supportedReasoningEfforts, ['off', 'on']);

      final r1 = byId['deepseek-r1']!;
      expect(r1.supportsReasoning, isTrue);
      expect(r1.reasoningMandatory, isTrue);

      expect(byId['plain-model']!.supportsReasoning, isFalse);
      expect(byId['plain-model']!.supportedReasoningEfforts, isNull);
    });

    test(
      'handles running models with fallback data array (llama.cpp)',
      () async {
        final mockData = {
          "object": "list",
          "data": [
            {"id": "active-model", "object": "model"},
          ],
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final lmStudioServer = testServer.copyWith(type: ServerType.lmStudio);
        final running = await service.fetchRunningModels(lmStudioServer);

        expect(running, contains("active-model"));
      },
    );

    test(
      'handles running models with custom models array and loaded instances (LM Studio)',
      () async {
        final mockData = {
          "models": [
            {
              "key": "active-model-lm",
              "loaded_instances": [
                {"id": "inst_1"},
              ],
            },
            {"key": "inactive-model-lm", "loaded_instances": []},
          ],
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final lmStudioServer = testServer.copyWith(type: ServerType.lmStudio);
        final running = await service.fetchRunningModels(lmStudioServer);

        expect(running, contains("inst_1"));
        expect(running, isNot(contains("inactive-model-lm")));
      },
    );

    test('handles custom string quantization value gracefully', () async {
      final mockData = {
        "data": [
          {"id": "model-with-string-quant", "quantization": "Q5_K_M"},
        ],
      };

      final dio = Dio()..interceptors.add(TestInterceptor(mockData));
      final service = ServerApiService(dio);

      final models = await service.fetchModels(testServer);
      expect(models.first.quantization, "Q5_K_M");
    });

    test(
      'handles actual user llama.cpp endpoint output successfully with Map architecture',
      () async {
        final mockData = {
          "data": [
            {
              "id": "Gemma-4-31B:IQ4_XS",
              "aliases": [],
              "tags": [],
              "object": "model",
              "owned_by": "llamacpp",
              "created": 1779851034,
              "status": {
                "value": "unloaded",
                "args": [
                  "D:\\llamacpp\\llama-server.exe",
                  "--host",
                  "127.0.0.1",
                  "--jinja",
                  "--mlock",
                  "--no-mmap",
                  "--port",
                  "0",
                  "--alias",
                  "Gemma-4-31B:IQ4_XS",
                  "--ctx-size",
                  "65536",
                  "--cache-type-k",
                  "q4_0",
                  "--cache-type-v",
                  "q4_0",
                  "--flash-attn",
                  "true",
                  "--model",
                  "./models/gemma-4-31B-it-llmfan-i1-IQ4_XS.gguf",
                  "--parallel",
                  "1",
                  "--reasoning",
                  "off",
                ],
                "preset":
                    "[Gemma-4-31B:IQ4_XS]\njinja = true\nmlock = 1\nmmap = 0\nctx-size = 65536\ncache-type-k = q4_0\ncache-type-v = q4_0\nflash-attn = true\nmodel = ./models/gemma-4-31B-it-llmfan-i1-IQ4_XS.gguf\nparallel = 1\nreasoning = off\n\n",
              },
              "architecture": {
                "input_modalities": ["text"],
                "output_modalities": ["text"],
              },
            },
          ],
          "object": "list",
        };

        final dio = Dio()..interceptors.add(TestInterceptor(mockData));
        final service = ServerApiService(dio);

        final models = await service.fetchModels(testServer);
        expect(models, hasLength(1));
        expect(models.first.id, "Gemma-4-31B:IQ4_XS");
        expect(models.first.architecture, isNull);
      },
    );
  });

  group('ServerApiService - Ollama load behavior', () {
    test(
      'loadModel is a no-op for Ollama (does not POST /api/generate)',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final dio = Dio()..interceptors.add(RequestRecordingInterceptor());
        final service = ServerApiService(dio);

        await service.loadModel(ollamaServer, 'llama3.2:latest');
        await service.loadModelWithInstanceId(ollamaServer, 'llama3.2:latest');

        final recorder =
            dio.interceptors.firstWhere((i) => i is RequestRecordingInterceptor)
                as RequestRecordingInterceptor;
        expect(
          recorder.requests,
          isEmpty,
          reason:
              'Ollama should not issue an explicit load request; '
              'calling /api/generate without a prompt can trigger an '
              'auto-pull of the model from the Ollama registry.',
        );
      },
    );

    test(
      'unloadModel for Ollama posts keep_alive=0 and a valid payload',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final dio = Dio()..interceptors.add(RequestRecordingInterceptor());
        final service = ServerApiService(dio);

        await service.unloadModel(ollamaServer, 'llama3.2:latest');

        final recorder =
            dio.interceptors.firstWhere((i) => i is RequestRecordingInterceptor)
                as RequestRecordingInterceptor;
        expect(recorder.requests, hasLength(1));
        expect(recorder.requests.first.path, endsWith('/api/generate'));
        expect(recorder.requests.first.data, containsPair('keep_alive', 0));
        expect(
          recorder.requests.first.data,
          containsPair('model', 'llama3.2:latest'),
        );
        expect(recorder.requests.first.data, containsPair('prompt', ''));
      },
    );

    test(
      'fetchModels enriches Ollama models with vision capability from /api/show',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {
                'name': 'qwen3-vl:2b',
                'size': 1800000000,
                'details': {
                  'parameter_size': '2.1B',
                  'quantization_level': 'Q4_K_M',
                  'family': 'qwen3',
                },
              },
              {
                'name': 'llama3.2:3b',
                'size': 2000000000,
                'details': {
                  'parameter_size': '3B',
                  'quantization_level': 'Q4_K_M',
                  'family': 'llama',
                },
              },
            ],
          },
          'POST /api/show:qwen3-vl:2b': {
            'capabilities': ['completion', 'vision'],
          },
          'POST /api/show:llama3.2:3b': {
            'capabilities': ['completion'],
          },
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final models = await service.fetchModels(ollamaServer);

        expect(models, hasLength(2));
        final byId = {for (final m in models) m.id: m};
        expect(byId['qwen3-vl:2b']?.supportsVision, isTrue);
        expect(byId['llama3.2:3b']?.supportsVision, isFalse);
      },
    );

    test('fetchModels sends canonical model key to Ollama /api/show', () async {
      final ollamaServer = Server(
        id: 'test-ollama',
        name: 'Test Ollama',
        type: ServerType.ollama,
        host: 'localhost',
        port: 11434,
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );

      final showBodies = <dynamic>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.path.endsWith('/api/tags')) {
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'models': [
                        {
                          'name': 'qwen3.5:9b',
                          'size': 6600000000,
                          'details': {
                            'parameter_size': '9.7B',
                            'quantization_level': 'Q4_K_M',
                            'family': 'qwen35',
                          },
                        },
                      ],
                    },
                  ),
                );
                return;
              }
              if (options.path.endsWith('/api/show')) {
                showBodies.add(options.data);
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'capabilities': ['completion', 'thinking'],
                    },
                  ),
                );
                return;
              }
              handler.next(options);
            },
          ),
        );

      final service = ServerApiService(dio);
      final models = await service.fetchModels(ollamaServer);

      expect(models, hasLength(1));
      expect(showBodies, hasLength(1));
      final showBody = showBodies.single;
      expect(showBody, isA<Map>());
      expect((showBody as Map).containsKey('model'), isTrue);
      expect(showBody['model'], 'qwen3.5:9b');
      expect(showBody.containsKey('name'), isFalse);
    });

    test(
      'fetchModels marks Ollama thinking capability with binary off/on',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {
                'name': 'qwen3.5:9b',
                'size': 6600000000,
                'details': {
                  'parameter_size': '9.7B',
                  'quantization_level': 'Q4_K_M',
                  'family': 'qwen35',
                },
              },
              {
                'name': 'llama3.2:3b',
                'size': 2000000000,
                'details': {
                  'parameter_size': '3B',
                  'quantization_level': 'Q4_K_M',
                  'family': 'llama',
                },
              },
            ],
          },
          'POST /api/show:qwen3.5:9b': {
            'capabilities': ['completion', 'tools', 'thinking'],
            'details': {
              'family': 'qwen35',
              'families': ['qwen35'],
            },
          },
          'POST /api/show:llama3.2:3b': {
            'capabilities': ['completion'],
          },
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final models = await service.fetchModels(ollamaServer);

        expect(models, hasLength(2));
        final byId = {for (final m in models) m.id: m};
        final thinker = byId['qwen3.5:9b']!;
        expect(thinker.supportsReasoning, isTrue);
        expect(thinker.supportedReasoningEfforts, ['off', 'on']);
        expect(thinker.reasoningMandatory, isFalse);
        expect(thinker.supportsToolUse, isTrue);

        final plain = byId['llama3.2:3b']!;
        expect(plain.supportsReasoning, isFalse);
        expect(plain.supportedReasoningEfforts, isNull);
        expect(plain.reasoningMandatory, isFalse);
      },
    );

    test(
      'fetchModels treats Ollama gptoss family as mandatory granular',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {
                'name': 'gpt-oss:20b',
                'size': 13700000000,
                'details': {
                  'parameter_size': '20.9B',
                  'quantization_level': 'MXFP4',
                  'family': 'gptoss',
                },
              },
            ],
          },
          'POST /api/show:gpt-oss:20b': {
            'capabilities': ['completion'],
            'details': {
              'family': 'gptoss',
              'families': ['gptoss'],
            },
          },
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final models = await service.fetchModels(ollamaServer);

        expect(models, hasLength(1));
        final model = models.single;
        expect(model.supportsReasoning, isTrue);
        expect(model.supportedReasoningEfforts, ['low', 'medium', 'high']);
        expect(model.reasoningMandatory, isTrue);
      },
    );

    test(
      'fetchModels treats the Ollama LFM2 thinking renderer as mandatory',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {
                'name': 'lfm2.5-thinking:latest',
                'size': 731163903,
                'details': {
                  'parameter_size': '1.2B',
                  'quantization_level': 'Q4_K_M',
                  'family': 'lfm2',
                },
              },
            ],
          },
          'POST /api/show:lfm2.5-thinking:latest': {
            'capabilities': ['completion', 'tools', 'thinking'],
            'details': {
              'family': 'lfm2',
              'families': ['lfm2'],
            },
            'modelfile':
                'TEMPLATE {{ .Prompt }}\n'
                'RENDERER lfm2-thinking\n'
                'PARSER lfm2-thinking',
          },
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final model = (await service.fetchModels(ollamaServer)).single;

        expect(model.supportsReasoning, isTrue);
        expect(model.supportedReasoningEfforts, ['on']);
        expect(model.reasoningMandatory, isTrue);
        expect(model.supportsToolUse, isTrue);
      },
    );

    test(
      'fetchModels recognizes an older LFM2 thinking response by model id',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );
        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {
                'name': 'lfm2.5-thinking:latest',
                'details': {'family': 'lfm2'},
              },
            ],
          },
          'POST /api/show:lfm2.5-thinking:latest': {
            'capabilities': ['completion'],
            'details': {'family': 'lfm2'},
          },
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final model = (await service.fetchModels(ollamaServer)).single;

        expect(model.supportedReasoningEfforts, ['on']);
        expect(model.reasoningMandatory, isTrue);
      },
    );

    test(
      'fetchModels handles absent or malformed Ollama capabilities',
      () async {
        final ollamaServer = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final interceptor = RoutingInterceptor({
          'GET /api/tags': {
            'models': [
              {'name': 'missing-caps:latest', 'size': 1000, 'details': {}},
              {'name': 'malformed-caps:latest', 'size': 1000, 'details': {}},
              {'name': 'failing-caps:latest', 'size': 1000, 'details': {}},
            ],
          },
          'POST /api/show:missing-caps:latest': {'details': {}},
          'POST /api/show:malformed-caps:latest': {'capabilities': 'thinking'},
          // No mock for failing-caps:latest — enrichment must fall back to the
          // base model instead of failing the whole fetch.
        });

        final service = ServerApiService(Dio()..interceptors.add(interceptor));
        final models = await service.fetchModels(ollamaServer);

        expect(models, hasLength(3));
        for (final model in models) {
          expect(model.supportsReasoning, isFalse);
          expect(model.supportedReasoningEfforts, isNull);
          expect(model.reasoningMandatory, isFalse);
        }
      },
    );

    test('unloadModel for Ollama surfaces failures', () async {
      final ollamaServer = Server(
        id: 'test-ollama',
        name: 'Test Ollama',
        type: ServerType.ollama,
        host: 'localhost',
        port: 11434,
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );

      final dio = Dio()..interceptors.add(FailingInterceptor());
      final service = ServerApiService(dio);

      expect(
        () => service.unloadModel(ollamaServer, 'llama3.2:latest'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('ServerApiService - OpenRouter model parsing', () {
    late Server openRouterServer;

    setUp(() {
      openRouterServer = Server(
        id: 'test-openrouter',
        name: 'Test OpenRouter',
        type: ServerType.openRouter,
        host: 'openrouter.ai',
        port: 443,
        apiKey: 'test-key',
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test(
      'parses capabilities and per-1M pricing for OpenRouter models',
      () async {
        final data = {
          'data': [
            {
              'id': 'openai/gpt-4o',
              'name': 'OpenAI: GPT-4o',
              'created': 1715558400,
              'context_length': 128000,
              'architecture': {
                'modality': 'text+image+file->text',
                'input_modalities': ['text', 'image', 'file'],
                'output_modalities': ['text'],
                'tokenizer': 'GPT',
                'instruct_type': null,
              },
              'pricing': {'prompt': '0.0000025', 'completion': '0.00001'},
            },
            {
              'id': 'deepseek/deepseek-reasoner',
              'name': 'DeepSeek: R1',
              'context_length': 163840,
              'architecture': {
                'modality': 'text->text',
                'input_modalities': ['text'],
                'output_modalities': ['text'],
                'tokenizer': 'DeepSeek',
              },
              'reasoning': {
                'mandatory': false,
                'default_effort': 'high',
                'supported_efforts': ['max', 'high', 'low'],
              },
              'supported_parameters': ['tools', 'reasoning', 'temperature'],
            },
            {
              'id': 'meta-llama/llama-3.1-8b-instruct:free',
              'name': 'Meta: Llama 3.1 8B (Free)',
              'context_length': 131072,
              'architecture': {
                'modality': 'text->text',
                'input_modalities': ['text'],
                'output_modalities': ['text'],
                'tokenizer': 'Llama3',
              },
              'pricing': {'prompt': '0', 'completion': '0'},
            },
          ],
        };

        final service = ServerApiService(
          Dio()..interceptors.add(TestInterceptor(data)),
        );
        final models = await service.fetchModels(openRouterServer);

        expect(models, hasLength(3));
        final byId = {for (final m in models) m.id: m};

        final gpt4o = byId['openai/gpt-4o']!;
        expect(gpt4o.supportsVision, isTrue);
        expect(gpt4o.inputPricePerMillion, closeTo(2.5, 0.0001));
        expect(gpt4o.outputPricePerMillion, closeTo(10.0, 0.0001));
        expect(gpt4o.pricingLabel, '\$2.50/\$10.00');

        final reasoner = byId['deepseek/deepseek-reasoner']!;
        expect(reasoner.supportsReasoning, isTrue);
        expect(reasoner.supportsToolUse, isTrue);
        expect(reasoner.supportsVision, isFalse);
        expect(reasoner.reasoningMandatory, isFalse);
        expect(reasoner.defaultReasoningEffort, 'high');
        expect(reasoner.supportedReasoningEfforts, ['max', 'high', 'low']);

        final free = byId['meta-llama/llama-3.1-8b-instruct:free']!;
        expect(free.isPricingFree, isTrue);
        expect(free.pricingLabel, 'Free');
      },
    );

    test(
      'detects vision via modality when input_modalities is absent',
      () async {
        final data = {
          'data': [
            {
              'id': 'google/gemini-pro',
              'name': 'Google: Gemini Pro',
              'context_length': 32768,
              'architecture': {
                'modality': 'text+image->text',
                'tokenizer': 'Gemini',
              },
            },
          ],
        };

        final service = ServerApiService(
          Dio()..interceptors.add(TestInterceptor(data)),
        );
        final models = await service.fetchModels(openRouterServer);

        expect(models, hasLength(1));
        expect(models.single.supportsVision, isTrue);
        expect(models.single.supportsReasoning, isFalse);
        expect(models.single.inputPricePerMillion, isNull);
        expect(models.single.pricingLabel, isNull);
      },
    );

    test('parses mandatory reasoning with a single supported effort', () async {
      final data = {
        'data': [
          {
            'id': 'openai/gpt-5-pro',
            'name': 'OpenAI: GPT-5 Pro',
            'context_length': 200000,
            'architecture': {'modality': 'text->text', 'tokenizer': 'GPT'},
            'reasoning': {
              'mandatory': true,
              'default_effort': 'high',
              'supported_efforts': ['high'],
            },
          },
        ],
      };

      final service = ServerApiService(
        Dio()..interceptors.add(TestInterceptor(data)),
      );
      final models = await service.fetchModels(openRouterServer);

      expect(models, hasLength(1));
      final model = models.single;
      expect(model.supportsReasoning, isTrue);
      expect(model.reasoningMandatory, isTrue);
      expect(model.supportedReasoningEfforts, ['high']);
      expect(model.defaultReasoningEffort, 'high');
    });

    test('treats non-finite pricing values as unknown', () async {
      final data = {
        'data': [
          {
            'id': 'weird/model',
            'name': 'Weird Model',
            'context_length': 8192,
            'architecture': {'modality': 'text->text', 'tokenizer': 'X'},
            'pricing': {'prompt': '1e309', 'completion': 'Infinity'},
          },
        ],
      };

      final service = ServerApiService(
        Dio()..interceptors.add(TestInterceptor(data)),
      );
      final models = await service.fetchModels(openRouterServer);

      expect(models, hasLength(1));
      expect(models.single.inputPricePerMillion, isNull);
      expect(models.single.outputPricePerMillion, isNull);
      expect(models.single.pricingLabel, isNull);
    });
  });

  group('ServerApiService - Requesty model parsing', () {
    late Server requestyServer;

    setUp(() {
      requestyServer = Server(
        id: 'test-requesty',
        name: 'Test Requesty',
        type: ServerType.requesty,
        host: '',
        port: 443,
        apiKey: 'test-key',
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test('uses the Requesty router endpoints', () {
      expect(requestyServer.baseUrl, 'https://router.requesty.ai/v1');
      expect(
        requestyServer.chatEndpoint,
        'https://router.requesty.ai/v1/chat/completions',
      );
      expect(
        requestyServer.modelsEndpoint,
        'https://router.requesty.ai/v1/models',
      );
      expect(requestyServer.displayAddress, 'router.requesty.ai');
    });

    test(
      'lists managed policies first, then the catalog without duplicates',
      () async {
        final service = ServerApiService(
          Dio()
            ..interceptors.add(
              RoutingInterceptor({
                'GET https://router.requesty.ai/v1/models': {
                  'object': 'list',
                  'data': [
                    {
                      'id': 'openai/gpt-4o-mini',
                      'api': 'chat',
                      'context_window': 128000,
                      'input_price': 1.5e-07,
                      'output_price': 6e-07,
                      'supports_vision': true,
                      'supports_tool_calling': true,
                      'supports_reasoning': false,
                    },
                    {
                      'id': 'claude-sonnet-4-5',
                      'api': 'chat',
                      'context_window': 200000,
                    },
                    {'id': 'openai/text-embedding-3-small', 'api': 'embedding'},
                  ],
                },
                'GET https://router.requesty.ai/v1/models/managed': {
                  'object': 'list',
                  'data': [
                    {
                      'id': 'claude-sonnet-4-5',
                      'name': 'Claude Sonnet 4.5',
                      'api': 'chat',
                      'context_window': 1000000,
                      'input_price': 3e-06,
                      'output_price': 1.5e-05,
                      'supports_reasoning': true,
                      'supports_tool_calling': true,
                    },
                  ],
                },
              }),
            ),
        );
        final models = await service.fetchModels(requestyServer);

        expect(models.map((m) => m.id), [
          'claude-sonnet-4-5',
          'openai/gpt-4o-mini',
        ]);

        final managed = models.first;
        expect(managed.name, 'Claude Sonnet 4.5');
        expect(managed.contextLength, 1000000);
        expect(managed.supportsReasoning, isTrue);
        expect(managed.supportsToolUse, isTrue);
        expect(managed.inputPricePerMillion, closeTo(3.0, 0.0001));
        expect(managed.outputPricePerMillion, closeTo(15.0, 0.0001));

        final mini = models.last;
        expect(mini.name, 'openai/gpt-4o-mini');
        expect(mini.serverType, ServerType.requesty);
        expect(mini.contextLength, 128000);
        expect(mini.supportsVision, isTrue);
        expect(mini.supportsReasoning, isFalse);
        expect(mini.pricingLabel, '\$0.15/\$0.60');
      },
    );

    test('falls back to the catalog when managed models fail', () async {
      final service = ServerApiService(
        Dio()
          ..interceptors.add(
            RoutingInterceptor({
              'GET https://router.requesty.ai/v1/models': {
                'object': 'list',
                'data': [
                  {'id': 'openai/gpt-4o-mini', 'api': 'chat'},
                ],
              },
            }),
          ),
      );
      final models = await service.fetchModels(requestyServer);

      expect(models.map((m) => m.id), ['openai/gpt-4o-mini']);
    });
  });

  group('ServerApiService - Stable Diffusion (Automatic1111)', () {
    final sdServer = Server(
      id: 'sd',
      name: 'Forge',
      type: ServerType.stableDiffusion,
      host: '192.168.1.20',
      port: 7860,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );

    test('uses the sdapi endpoints and has no chat endpoint', () {
      expect(sdServer.isImageOnly, isTrue);
      expect(sdServer.chatEndpoint, isEmpty);
      expect(
        sdServer.modelsEndpoint,
        'http://192.168.1.20:7860/sdapi/v1/sd-models',
      );
      expect(
        sdServer.imageGenerationEndpoint,
        'http://192.168.1.20:7860/sdapi/v1/txt2img',
      );
    });

    test('lists every checkpoint as an image model', () async {
      final service = ServerApiService(
        Dio()
          ..interceptors.add(
            TestInterceptor([
              {
                'title': 'sd_xl_base_1.0.safetensors [31e35c80fc]',
                'model_name': 'sd_xl_base_1.0',
                'hash': '31e35c80fc',
              },
              {'title': 'dreamshaper_8.safetensors', 'model_name': ''},
              {'title': '', 'model_name': ''},
              'not a model',
            ]),
          ),
      );

      final models = await service.fetchModels(sdServer);
      expect(models.map((m) => m.id), [
        'sd_xl_base_1.0.safetensors [31e35c80fc]',
        'dreamshaper_8.safetensors',
      ]);
      expect(models.map((m) => m.name), [
        'sd_xl_base_1.0',
        'dreamshaper_8.safetensors',
      ]);
      expect(models.every((m) => m.isImageGeneration), isTrue);
      expect(models.every((m) => m.serverId == 'sd'), isTrue);
    });

    test('a non-list response is rejected', () {
      expect(
        () => ServerApiService.parseStableDiffusionModels({
          'detail': 'Not Found',
        }, sdServer),
        throwsFormatException,
      );
    });
  });

  group('ServerApiService - Local Dream', () {
    final hostModeServer = Server(
      id: 'ld-host',
      name: 'Local Dream',
      type: ServerType.localDream,
      host: '127.0.0.1',
      port: AppConstants.localDreamControlDefaultPort,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );
    final directServer = Server(
      id: 'ld-direct',
      name: 'Local Dream Direct',
      type: ServerType.localDream,
      host: '127.0.0.1',
      port: AppConstants.localDreamGenerationDefaultPort,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );

    test('computes Host Mode and Direct Mode endpoints', () {
      expect(hostModeServer.isImageOnly, isTrue);
      expect(hostModeServer.chatEndpoint, isEmpty);
      expect(hostModeServer.localDreamControlBaseUrl, 'http://127.0.0.1:8808');
      expect(
        hostModeServer.localDreamGenerationBaseUrl,
        'http://127.0.0.1:8081',
      );
      expect(
        hostModeServer.localDreamHealthEndpoint,
        'http://127.0.0.1:8081/health',
      );
      expect(hostModeServer.modelsEndpoint, 'http://127.0.0.1:8808/models');
      expect(
        hostModeServer.imageGenerationEndpoint,
        'http://127.0.0.1:8081/generate',
      );

      expect(directServer.isImageOnly, isTrue);
      expect(directServer.localDreamControlBaseUrl, isNull);
      expect(directServer.modelsEndpoint, 'http://127.0.0.1:8081/health');
      expect(
        directServer.imageGenerationEndpoint,
        'http://127.0.0.1:8081/generate',
      );
    });

    test('parses Host Mode model catalog and rejects invalid JSON', () {
      final models = ServerApiService.parseLocalDreamModels({
        'models': [
          {'id': 'sd15-qnn', 'name': 'SD 1.5 NPU'},
          {'id': 'sdxl-qnn', 'name': ''},
          {'id': '', 'name': 'Ignored'},
          {'id': 'sd15-qnn', 'name': 'Duplicate'},
          'not a map',
        ],
      }, hostModeServer);
      expect(models.map((m) => m.id), ['sd15-qnn', 'sdxl-qnn']);
      expect(models.map((m) => m.name), ['SD 1.5 NPU', 'sdxl-qnn']);
      expect(models.every((m) => m.isImageGeneration), isTrue);
      expect(models.every((m) => m.serverId == 'ld-host'), isTrue);

      expect(
        () => ServerApiService.parseLocalDreamModels({
          'error': 'bad',
        }, hostModeServer),
        throwsFormatException,
      );
    });

    test('falls back to direct :8081 /health when Host Mode is off', () async {
      final requested = <String>[];
      final service = ServerApiService(
        Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                requested.add(options.uri.toString());
                if (options.uri.toString() == 'http://127.0.0.1:8808/models') {
                  handler.reject(
                    DioException(
                      requestOptions: options,
                      type: DioExceptionType.connectionError,
                    ),
                  );
                  return;
                }
                handler.resolve(
                  Response(requestOptions: options, statusCode: 200, data: ''),
                );
              },
            ),
          ),
      );

      final models = await service.fetchModels(hostModeServer);
      expect(requested, [
        'http://127.0.0.1:8808/models',
        'http://127.0.0.1:8081/health',
      ]);
      expect(models.single.id, AppConstants.localDreamActiveModelId);
      expect(models.single.isImageGeneration, isTrue);
    });

    test('ServerEntity.resolveServerType preserves localDream index', () {
      expect(
        ServerEntity.resolveServerType(
          typeIndex: ServerType.localDream.index,
          id: 'ld',
          name: 'openrouter',
          host: '127.0.0.1',
          port: 8808,
        ),
        ServerType.localDream,
      );
    });
  });

  group('ServerApiService - Standard Compute model parsing', () {
    late Server standardComputeServer;

    setUp(() {
      standardComputeServer = Server(
        id: 'test-standard-compute',
        name: 'Test Standard Compute',
        type: ServerType.standardCompute,
        host: '',
        port: 443,
        apiKey: 'test-key',
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test('uses the Standard Compute endpoints', () {
      expect(standardComputeServer.baseUrl, 'https://api.stdcmpt.com/v1');
      expect(
        standardComputeServer.chatEndpoint,
        'https://api.stdcmpt.com/v1/chat/completions',
      );
      expect(
        standardComputeServer.modelsEndpoint,
        'https://api.stdcmpt.com/v1/models',
      );
      expect(standardComputeServer.displayAddress, 'api.stdcmpt.com');
    });

    test('connection check requires a key for the public catalog', () async {
      final interceptor = RequestRecordingInterceptor();
      final service = ServerApiService(Dio()..interceptors.add(interceptor));

      expect(
        await service.testConnection(
          standardComputeServer.copyWith(apiKey: ''),
        ),
        isFalse,
      );
      expect(interceptor.requests, isEmpty);

      expect(await service.testConnection(standardComputeServer), isTrue);
      expect(
        interceptor.requests.single.headers['Authorization'],
        'Bearer test-key',
      );
    });

    test('lists the routed model first and maps capabilities', () async {
      final service = ServerApiService(
        Dio()
          ..interceptors.add(
            RoutingInterceptor({
              'GET https://api.stdcmpt.com/v1/models': {
                'object': 'list',
                'data': [
                  {
                    'id': 'deepseek/deepseek-v4-flash',
                    'object': 'model',
                    'display_name': 'DeepSeek V4 Flash',
                    'context_length': 1000000,
                    'architecture': {
                      'input_modalities': ['text'],
                      'output_modalities': ['text'],
                    },
                    'supported_parameters': ['tools', 'tool_choice'],
                  },
                  {
                    'id': 'StandardCompute',
                    'object': 'model',
                    'context_length': 1000000,
                    'supported_parameters': [
                      'tools',
                      'tool_choice',
                      'reasoning',
                    ],
                  },
                  {
                    'id': 'example/image-only',
                    'object': 'model',
                    'architecture': {
                      'input_modalities': ['text'],
                      'output_modalities': ['image'],
                    },
                  },
                ],
              },
            }),
          ),
      );
      final models = await service.fetchModels(standardComputeServer);

      expect(models.map((m) => m.id), [
        'StandardCompute',
        'deepseek/deepseek-v4-flash',
      ]);

      final routed = models.first;
      expect(routed.name, 'StandardCompute');
      expect(routed.serverType, ServerType.standardCompute);
      expect(routed.contextLength, 1000000);
      expect(routed.supportsVision, isTrue);
      expect(routed.supportsToolUse, isTrue);
      expect(routed.supportsReasoning, isTrue);
      expect(routed.pricingLabel, isNull);

      final pinned = models.last;
      expect(pinned.name, 'DeepSeek V4 Flash');
      expect(pinned.supportsVision, isFalse);
      expect(pinned.supportsReasoning, isFalse);
      expect(pinned.supportsToolUse, isTrue);
    });
  });

  group('ServerApiService - QuickSilver Pro model parsing', () {
    late Server quickSilverProServer;

    setUp(() {
      quickSilverProServer = Server(
        id: 'test-quicksilver-pro',
        name: 'Test QuickSilver Pro',
        type: ServerType.quickSilverPro,
        host: '',
        port: 443,
        apiKey: 'test-key',
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test('uses the QuickSilver Pro endpoints', () {
      expect(quickSilverProServer.baseUrl, 'https://api.quicksilverpro.io/v1');
      expect(
        quickSilverProServer.chatEndpoint,
        'https://api.quicksilverpro.io/v1/chat/completions',
      );
      expect(
        quickSilverProServer.modelsEndpoint,
        'https://api.quicksilverpro.io/v1/models',
      );
      expect(quickSilverProServer.displayAddress, 'api.quicksilverpro.io');
    });

    test('keeps chat models and maps vision and prices', () async {
      final service = ServerApiService(
        Dio()
          ..interceptors.add(
            RoutingInterceptor({
              'GET https://api.quicksilverpro.io/v1/models': {
                'object': 'list',
                'data': [
                  {
                    'id': 'deepseek-v4.1-flash-1214',
                    'object': 'model',
                    'architecture': {
                      'input_modalities': ['text', 'image'],
                      'output_modalities': ['text'],
                    },
                    'supported_apis': ['chat.completions', 'responses'],
                    'context_length': 1048576,
                    'pricing': {
                      'prompt': '0.0000000750',
                      'completion': '0.0000003000',
                    },
                  },
                  {
                    'id': 'glm-5.3',
                    'object': 'model',
                    'architecture': {
                      'input_modalities': ['text'],
                      'output_modalities': ['text'],
                    },
                    'supported_apis': ['chat.completions', 'responses'],
                    'context_length': 1048576,
                  },
                  {
                    'id': 'gpt-image-2',
                    'object': 'model',
                    'supported_apis': ['images.generations'],
                  },
                ],
              },
            }),
          ),
      );
      final models = await service.fetchModels(quickSilverProServer);

      expect(models.map((m) => m.id), ['deepseek-v4.1-flash-1214', 'glm-5.3']);

      final flash = models.first;
      expect(flash.serverType, ServerType.quickSilverPro);
      expect(flash.contextLength, 1048576);
      expect(flash.supportsVision, isTrue);
      expect(flash.inputPricePerMillion, closeTo(0.075, 1e-9));
      expect(flash.outputPricePerMillion, closeTo(0.3, 1e-9));

      expect(models.last.supportsVision, isFalse);
      expect(models.last.pricingLabel, isNull);
    });
  });

  group('ServerApiService - LM Studio load model behavior', () {
    late Server lmStudioServer;

    setUp(() {
      lmStudioServer = Server(
        id: 'test-lmstudio',
        name: 'Test LM Studio',
        type: ServerType.lmStudio,
        host: 'localhost',
        port: 1234,
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
      );
    });

    test(
      'loadModelWithInstanceId succeeds with LM Studio response having "type": "llm"',
      () async {
        final successData = {
          'type': 'llm',
          'instance_id': 'liquid/lfm2-1.2b',
          'load_config': {'context_length': 4096},
        };

        final dio = Dio()..interceptors.add(TestInterceptor(successData));
        final service = ServerApiService(dio);

        final instanceId = await service.loadModelWithInstanceId(
          lmStudioServer,
          'liquid/lfm2-1.2b',
          contextLength: 4096,
        );

        expect(instanceId, 'liquid/lfm2-1.2b');
      },
    );

    test(
      'loadModelWithInstanceId throws when response contains error object',
      () async {
        final errorData = {
          'error': {
            'type': 'invalid_request_error',
            'message': 'Context length exceeds model limit',
          },
        };

        final dio = Dio()..interceptors.add(TestInterceptor(errorData));
        final service = ServerApiService(dio);

        expect(
          () => service.loadModelWithInstanceId(
            lmStudioServer,
            'liquid/lfm2-1.2b',
            contextLength: 999999,
          ),
          throwsA(
            predicate(
              (e) =>
                  e is Exception &&
                  e.toString().contains(
                    'invalid_request_error: Context length exceeds model limit',
                  ),
            ),
          ),
        );
      },
    );

    test(
      'loadModelWithInstanceId throws when response contains status error',
      () async {
        final errorData = {
          'status': 'error',
          'message': 'Failed to allocate memory',
        };

        final dio = Dio()..interceptors.add(TestInterceptor(errorData));
        final service = ServerApiService(dio);

        expect(
          () => service.loadModelWithInstanceId(
            lmStudioServer,
            'liquid/lfm2-1.2b',
          ),
          throwsA(
            predicate(
              (e) =>
                  e is Exception &&
                  e.toString().contains('Failed to allocate memory'),
            ),
          ),
        );
      },
    );
  });
}
