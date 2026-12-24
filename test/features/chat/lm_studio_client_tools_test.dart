import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/mcp_integration.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/providers/chat_reasoning_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';

import 'lm_studio_mcp_integration_test.dart' show CapturingStreamInterceptor;

final _server = Server(
  id: 'lms',
  name: 'LM Studio',
  type: ServerType.lmStudio,
  host: 'localhost',
  port: 1234,
  apiKey: 'test-token',
  createdAt: DateTime(2026),
  lastConnectedAt: DateTime(2026),
);

final _messages = [
  Message(
    id: 'm1',
    conversationId: 'c1',
    role: MessageRole.user,
    content: 'What is on Saturday?',
    createdAt: DateTime(2026),
  ),
];

ToolDefinition _tool(
  String name, [
  ToolProviderType type = ToolProviderType.builtIn,
]) => ToolDefinition(
  name: name,
  description: name,
  inputSchema: const {'type': 'object', 'properties': {}},
  providerType: type,
);

const _integrations = [
  McpIntegration(type: McpIntegrationType.plugin, pluginId: 'mcp/playwright'),
];

final _params = ChatParameters.defaults().copyWith(
  topK: 20,
  minP: 0.1,
  repeatPenalty: 1.2,
);

const _toolCallStream = [
  'data: {"choices":[{"delta":{"tool_calls":[{"index":0,"id":"x",'
      '"function":{"name":"calendar.list_events","arguments":"{}"}}]}}]}',
  '',
  'data: {"choices":[{"delta":{},"finish_reason":"tool_calls"}]}',
  '',
  'data: {"choices":[],"usage":{"prompt_tokens":11,"completion_tokens":7,'
      '"completion_tokens_details":{"reasoning_tokens":3}}}',
  '',
  'data: [DONE]',
  '',
];

const _nativeStream = [
  'event: chat.end',
  'data: {"type":"chat.end","result":{}}',
  '',
];

Future<(RequestOptions, List<ChatResponse>)> _send(
  ChatService Function(Dio dio) service, {
  List<String> lines = _toolCallStream,
  Server? server,
  ChatParameters? params,
  List<ToolDefinition>? tools,
  List<McpIntegration>? integrations,
}) async {
  final interceptor = CapturingStreamInterceptor(lines);
  final responses = await service(Dio()..interceptors.add(interceptor))
      .sendMessage(
        server: server ?? _server,
        modelId: 'model',
        messages: _messages,
        params: params ?? _params,
        tools: tools,
        integrations: integrations,
      )
      .toList();
  return (interceptor.capturedRequest!, responses);
}

void main() {
  group('LM Studio with the app\'s own tools', () {
    test('uses /v1/chat/completions and returns the tool call', () async {
      final (request, responses) = await _send(
        LMStudioChatService.new,
        tools: [_tool('calendar.list_events')],
      );

      expect(request.path, 'http://localhost:1234/v1/chat/completions');
      expect(request.headers['Authorization'], 'Bearer test-token');
      final body = request.data as Map<String, dynamic>;
      expect(body['messages'], hasLength(1));
      expect(
        (body['tools'] as List).single['function']['name'],
        'calendar.list_events',
      );
      expect(body['top_k'], 20);
      expect(body['min_p'], 0.1);
      expect(body['repeat_penalty'], 1.2);
      expect(body['stream_options'], {'include_usage': true});

      final call = responses
          .singleWhere((r) => r.type == ChatResponseType.toolCall)
          .toolCall!;
      expect(call.tool, 'calendar.list_events');
      expect(call.output, isNull);
      final stats = responses
          .singleWhere((r) => r.type == ChatResponseType.done)
          .stats!;
      expect(stats.inputTokens, 11);
      expect(stats.totalOutputTokens, 7);
      expect(stats.reasoningOutputTokens, 3);
    });

    test('leaves out sampling values that are not set', () async {
      final (request, _) = await _send(
        LMStudioChatService.new,
        params: ChatParameters.defaults(),
        tools: [_tool('calc.add')],
      );

      final body = request.data as Map<String, dynamic>;
      for (final key in ['top_k', 'min_p', 'repeat_penalty']) {
        expect(body.containsKey(key), isFalse, reason: key);
      }
    });

    test('sends max reasoning effort as xhigh', () async {
      final (request, _) = await _send(
        LMStudioChatService.new,
        params: _params.copyWith(
          reasoningEnabled: true,
          reasoningEffort: ReasoningEffort.max,
        ),
        tools: [_tool('calc.add')],
      );

      expect((request.data as Map)['reasoning_effort'], 'xhigh');
    });

    test('forwards continueGeneration', () async {
      Future<List<dynamic>> sentMessages(bool continueGeneration) async {
        final interceptor = CapturingStreamInterceptor(_toolCallStream);
        await LMStudioChatService(Dio()..interceptors.add(interceptor))
            .sendMessage(
              server: _server,
              modelId: 'model',
              messages: [
                ..._messages,
                _messages.single.copyWith(
                  id: 'm2',
                  role: MessageRole.assistant,
                  content: '',
                ),
              ],
              params: _params,
              tools: [_tool('calc.add')],
              continueGeneration: continueGeneration,
            )
            .drain<void>();
        return (interceptor.capturedRequest!.data as Map)['messages'] as List;
      }

      expect(await sentMessages(false), hasLength(1));
      expect(await sentMessages(true), hasLength(2));
    });

    test('cancelStream cancels the delegated request', () async {
      final interceptor = CapturingStreamInterceptor(_toolCallStream);
      final service = LMStudioChatService(Dio()..interceptors.add(interceptor));
      final done = service
          .sendMessage(
            server: _server,
            modelId: 'model',
            messages: _messages,
            params: _params,
            tools: [_tool('calc.add')],
          )
          .drain<void>();
      await pumpEventQueue();

      service.cancelStream();
      await done;

      expect(interceptor.capturedRequest!.cancelToken!.isCancelled, isTrue);
    });
  });

  group('LM Studio native request', () {
    for (final (label, tools) in [
      ('null tools', null),
      ('no tools', <ToolDefinition>[]),
    ]) {
      test('is used with $label', () async {
        final (request, _) = await _send(
          LMStudioChatService.new,
          lines: _nativeStream,
          tools: tools,
        );

        expect(request.path, 'http://localhost:1234/api/v1/chat');
        final body = request.data as Map<String, dynamic>;
        expect(body['input'], 'User: What is on Saturday?');
        for (final key in [
          'messages',
          'tools',
          'stream_options',
          'system_prompt',
        ]) {
          expect(body.containsKey(key), isFalse, reason: key);
        }
      });
    }

    test('with integrations names the app tools that are not sent', () async {
      final (request, _) = await _send(
        LMStudioChatService.new,
        lines: _nativeStream,
        integrations: _integrations,
        tools: [
          _tool('calc.add'),
          _tool('calendar.create_event'),
          _tool('web.search'),
          _tool('remote_thing', ToolProviderType.mcp),
        ],
      );

      expect(request.path, 'http://localhost:1234/api/v1/chat');
      final body = request.data as Map<String, dynamic>;
      expect(body['integrations'], hasLength(1));
      expect(body.containsKey('tools'), isFalse);
      expect(
        body['system_prompt'],
        'These app tools are unavailable in this reply, so do not claim to '
        'have used them: calendar.create_event, web.search.',
      );
    });

    test('puts the note after the system prompt', () async {
      final (request, _) = await _send(
        LMStudioChatService.new,
        lines: _nativeStream,
        params: _params.copyWith(systemPrompt: 'You are a chef.'),
        integrations: _integrations,
        tools: [_tool('web.search')],
      );

      expect(
        (request.data as Map)['system_prompt'],
        startsWith('You are a chef.\n\nThese app tools are unavailable'),
      );
    });

    test('adds no note when only calc tools are left out', () async {
      final (request, _) = await _send(
        LMStudioChatService.new,
        lines: _nativeStream,
        integrations: _integrations,
        tools: [_tool('calc.add')],
      );

      expect((request.data as Map).containsKey('system_prompt'), isFalse);
    });
  });

  test('an OpenAI-compatible server gets the same request as before', () async {
    final server = _server.copyWith(type: ServerType.openAICompatible);
    final (request, responses) = await _send(
      OpenAICompatibleChatService.new,
      server: server,
      tools: [_tool('calc.add')],
    );

    expect(request.path, server.chatEndpoint);
    expect((request.data as Map).keys.toSet(), {
      'model',
      'messages',
      'temperature',
      'top_p',
      'max_tokens',
      'stream',
      'tools',
    });
    expect(
      responses.singleWhere((r) => r.type == ChatResponseType.done).stats,
      isNull,
    );
  });

  group('first response timeout', () {
    Future<List<ChatResponseType>> types(Duration? timeout) async {
      final dio = Dio()..interceptors.add(_SlowInterceptor());
      final responses =
          await OpenAICompatibleChatService(dio, firstResponseTimeout: timeout)
              .sendMessage(
                server: _server,
                modelId: 'model',
                messages: _messages,
                params: _params,
              )
              .toList();
      return [for (final response in responses) response.type];
    }

    test('gives up after the limit', () async {
      expect(
        await types(const Duration(milliseconds: 1)),
        contains(ChatResponseType.timeoutError),
      );
    });

    test('waits for as long as it takes without one', () async {
      expect(await types(null), [
        ChatResponseType.message,
        ChatResponseType.done,
      ]);
    });
  });
}

/// Answers only after 30 ms, like a server that is still loading a model.
class _SlowInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: ResponseBody(
          Stream.fromFuture(
            Future.delayed(
              const Duration(milliseconds: 30),
              () => Uint8List.fromList(
                utf8.encode(
                  'data: {"choices":[{"delta":{"content":"Hi"}}]}\n\n'
                  'data: [DONE]\n\n',
                ),
              ),
            ),
          ),
          200,
        ),
      ),
    );
  }
}
