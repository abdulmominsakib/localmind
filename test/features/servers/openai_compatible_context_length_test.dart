import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/service_providers.dart';
import 'package:localmind/features/chat/providers/chat_params_providers.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/data/server_api_service.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

// Context length detection for OpenAI-compatible servers (#179).

void main() {
  group('fetchLoadedContextLength', () {
    test('reads the loaded context from /props', () async {
      final http = _FakeHttp({'/props': _props(32768)});
      final service = ServerApiService(http.dio);

      final contextLength = await service.fetchLoadedContextLength(
        _server(apiKey: 'secret'),
        'org/model:Q4',
      );

      expect(contextLength, 32768);
      final request = http.requests.single;
      expect(request.uri.toString(), startsWith('http://localhost:8080/props'));
      expect(request.queryParameters, {
        'model': 'org/model:Q4',
        'autoload': 'false',
      });
      expect(request.headers['Authorization'], 'Bearer secret');
    });

    test(
      'asks for /props beside the /v1 routes, under a path prefix',
      () async {
        for (final (prefix, expected) in [
          ('/v1', 'http://localhost:8080/props'),
          ('/llm', 'http://localhost:8080/llm/props'),
          ('/llm/v1', 'http://localhost:8080/llm/props'),
        ]) {
          final http = _FakeHttp({'/props': _props(8192)});
          final service = ServerApiService(http.dio);

          await service.fetchLoadedContextLength(
            _server(pathPrefix: prefix),
            'model',
          );

          expect(http.requests.single.uri.path, Uri.parse(expected).path);
        }
      },
    );

    test('is null when the server has no usable /props', () async {
      for (final response in <(int, dynamic)>[
        (
          404,
          {
            'error': {'message': 'not found'},
          },
        ),
        (200, '<html>Not found</html>'),
        (200, {'total_slots': 1}),
        (200, _props(0).$2),
      ]) {
        final http = _FakeHttp({'/props': response});
        final service = ServerApiService(http.dio);

        expect(
          await service.fetchLoadedContextLength(_server(), 'model'),
          isNull,
        );
      }
    });

    test('requires HTTP 200 and decodes JSON string /props bodies', () async {
      // Non-200 status with valid payload is rejected.
      final non200 = _FakeHttp({
        '/props': (
          401,
          {
            'default_generation_settings': {'n_ctx': 32768},
          },
        ),
      });
      expect(
        await ServerApiService(
          non200.dio,
        ).fetchLoadedContextLength(_server(), 'model'),
        isNull,
      );

      // 200 with JSON-encoded string body is decoded.
      final jsonStringHttp = _FakeHttp({
        '/props': (200, '{"default_generation_settings":{"n_ctx":16384}}'),
      });
      expect(
        await ServerApiService(
          jsonStringHttp.dio,
        ).fetchLoadedContextLength(_server(), 'model'),
        16384,
      );
    });

    test('is null when the request fails', () async {
      final service = ServerApiService(_FakeHttp(const {}).dio);

      expect(
        await service.fetchLoadedContextLength(_server(), 'model'),
        isNull,
      );
    });

    test('LM Studio still reports its loaded context', () async {
      final http = _FakeHttp({
        '/api/v0/models/qwen': (
          200,
          {'loaded_context_length': 15000, 'max_context_length': 131072},
        ),
      });
      final service = ServerApiService(http.dio);

      expect(
        await service.fetchLoadedContextLength(
          _server(type: ServerType.lmStudio),
          'qwen',
        ),
        15000,
      );
    });

    test('other server types are not asked', () async {
      final http = _FakeHttp({'/props': _props(8192)});
      final service = ServerApiService(http.dio);

      expect(
        await service.fetchLoadedContextLength(
          _server(type: ServerType.ollama),
          'model',
        ),
        isNull,
      );
      expect(http.requests, isEmpty);
    });
  });

  group('OpenAI-compatible model list', () {
    Future<int?> listedContextLength(Map<String, dynamic> entry) async {
      final http = _FakeHttp({
        '/v1/models': (
          200,
          {
            'object': 'list',
            'data': [
              {'id': 'model', 'object': 'model', ...entry},
            ],
          },
        ),
      });
      final models = await ServerApiService(http.dio).fetchModels(_server());
      return models.single.contextLength;
    }

    test('reads the context length under the names servers use', () async {
      expect(
        await listedContextLength({
          'meta': {'n_ctx': 1048576},
        }),
        1048576,
      );
      expect(await listedContextLength({'max_model_len': 32768}), 32768);
      expect(await listedContextLength({'context_length': 200000}), 200000);
      expect(await listedContextLength({'context_window': 131072}), 131072);
      expect(await listedContextLength({'max_context_length': 8192}), 8192);
      expect(
        await listedContextLength({
          'meta': {'n_ctx_train': 40960},
        }),
        40960,
      );
      expect(await listedContextLength({}), isNull);
    });

    test('prefers the loaded context to the training maximum', () async {
      expect(
        await listedContextLength({
          'meta': {'n_ctx': 16384, 'n_ctx_train': 131072},
        }),
        16384,
      );
    });

    test('prefers the loaded context to a listed maximum', () async {
      for (final maximum in [
        'max_context_length',
        'max_model_len',
        'context_length',
        'context_window',
      ]) {
        expect(
          await listedContextLength({
            maximum: 131072,
            'meta': {'n_ctx': 16384},
          }),
          16384,
          reason: maximum,
        );
      }
    });

    test('skips a loaded context of zero', () async {
      expect(
        await listedContextLength({
          'max_context_length': 131072,
          'meta': {'n_ctx': 0},
        }),
        131072,
      );
    });

    test('handles decimal strings and non-finite numbers safely', () async {
      expect(await listedContextLength({'context_length': '16384.0'}), 16384);
      expect(
        await listedContextLength({
          'context_length': double.nan,
          'max_model_len': double.infinity,
          'context_window': 'NaN',
          'max_context_length': 'Infinity',
        }),
        isNull,
      );
    });

    test(
      'handles non-typed meta maps and does not let empty data.meta hide models.meta',
      () async {
        final http = _FakeHttp({
          '/v1/models': (
            200,
            {
              'data': [
                {'id': 'a', 'meta': <dynamic, dynamic>{}},
                {'id': 'b', 'meta': 'not-a-map'},
                {
                  'id': 'c',
                  'meta': <dynamic, dynamic>{'n_ctx': 32768},
                },
              ],
              'models': [
                {
                  'id': 'a',
                  'meta': <dynamic, dynamic>{'n_ctx': 8192},
                },
                {
                  'id': 'b',
                  'meta': <dynamic, dynamic>{'n_ctx': 16384},
                },
                {'id': 'c'},
              ],
            },
          ),
        });
        final models = await ServerApiService(http.dio).fetchModels(_server());
        expect(models.map((m) => (m.id, m.contextLength)).toList(), [
          ('a', 8192),
          ('b', 16384),
          ('c', 32768),
        ]);
      },
    );
  });

  group('chatParamsProvider', () {
    ProviderContainer container({
      required Map<String, (int, dynamic)> responses,
      ServerType type = ServerType.openAICompatible,
      int? listedContextLength,
      AppSettings? settings,
    }) {
      final server = _server(type: type);
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(
            () => _FakeSettingsNotifier(settings ?? AppSettings()),
          ),
          activeServerProvider.overrideWith(
            () => _FakeActiveServerNotifier(server),
          ),
          selectedModelProvider.overrideWith(
            () => _FakeSelectedModelNotifier(
              ModelInfo(
                id: 'model',
                name: 'Model',
                contextLength: listedContextLength,
                serverType: type,
                serverId: server.id,
              ),
            ),
          ),
          activeConversationProvider.overrideWith(
            () => _FakeActiveConversationNotifier(),
          ),
          serverApiServiceProvider.overrideWithValue(
            ServerApiService(_FakeHttp(responses).dio),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('uses the context the server loaded the model with', () async {
      final c = container(
        responses: {'/props': _props(32768)},
        listedContextLength: 131072,
      );
      await c.read(activeModelContextLengthProvider.future);

      final params = c.read(chatParamsProvider);
      expect(params.contextLength, 32768);
      // Detected, not chosen by the user: it is never sent to the server.
      expect(params.contextLengthExplicit, isFalse);
      expect(params.requestedContextLength, isNull);
    });

    test('falls back to the listed context length without /props', () async {
      final c = container(responses: const {}, listedContextLength: 1048576);
      await c.read(activeModelContextLengthProvider.future);

      expect(c.read(chatParamsProvider).contextLength, 1048576);
    });

    test('keeps the app default when the server reports nothing', () async {
      final c = container(responses: const {});
      await c.read(activeModelContextLengthProvider.future);

      expect(c.read(chatParamsProvider).contextLength, 4096);
    });

    test('a context length the user set still wins', () async {
      final c = container(
        responses: {'/props': _props(32768)},
        settings: AppSettings(
          contextLength: 8192,
          contextLengthOverridden: true,
        ),
      );
      await c.read(activeModelContextLengthProvider.future);

      final params = c.read(chatParamsProvider);
      expect(params.contextLength, 8192);
      expect(params.contextLengthExplicit, isTrue);
    });

    test('the listed fallback is for OpenAI-compatible servers only', () async {
      final c = container(
        responses: const {},
        type: ServerType.ollama,
        listedContextLength: 131072,
      );
      await c.read(activeModelContextLengthProvider.future);

      expect(c.read(chatParamsProvider).contextLength, 4096);
    });
  });
}

(int, Map<String, dynamic>) _props(int nCtx) => (
  200,
  {
    'default_generation_settings': {
      'n_ctx': nCtx,
      'params': {'temperature': 0.8},
    },
    'total_slots': 1,
  },
);

Server _server({
  ServerType type = ServerType.openAICompatible,
  String? apiKey,
  String? pathPrefix,
}) => Server(
  id: 'server',
  name: 'Server',
  type: type,
  host: 'localhost',
  port: 8080,
  apiKey: apiKey,
  pathPrefix: pathPrefix,
  createdAt: DateTime.utc(2026, 12, 11),
  lastConnectedAt: DateTime.utc(2026, 12, 11),
);

/// Answers each request whose path ends with a known suffix; any other
/// request fails like an unreachable server.
class _FakeHttp extends Interceptor {
  _FakeHttp(this.responses) {
    dio.interceptors.add(this);
  }

  final Map<String, (int, dynamic)> responses;
  final dio = Dio();
  final requests = <RequestOptions>[];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add(options);
    for (final entry in responses.entries) {
      if (options.uri.path.endsWith(entry.key)) {
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: entry.value.$1,
            data: entry.value.$2,
          ),
        );
        return;
      }
    }
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'connection refused',
      ),
    );
  }
}

class _FakeSettingsNotifier extends SettingsNotifier {
  _FakeSettingsNotifier(this._initial);

  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _FakeActiveServerNotifier extends ActiveServerNotifier {
  _FakeActiveServerNotifier(this._server);

  final Server _server;

  @override
  Server? build() => _server;
}

class _FakeSelectedModelNotifier extends SelectedModelNotifier {
  _FakeSelectedModelNotifier(this._initial);

  final ModelInfo? _initial;

  @override
  ModelInfo? build() => _initial;
}

class _FakeActiveConversationNotifier extends ActiveConversationNotifier {
  @override
  Conversation? build() => null;
}
