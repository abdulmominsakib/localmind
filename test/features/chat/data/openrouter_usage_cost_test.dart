import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/servers/data/models/server.dart';

class _SseInterceptor extends Interceptor {
  _SseInterceptor(this.lines);

  final List<String> lines;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final controller = StreamController<Uint8List>();
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: ResponseBody(controller.stream, 200),
      ),
    );
    Future.microtask(() async {
      for (final line in lines) {
        controller.add(Uint8List.fromList(utf8.encode('$line\n')));
      }
      await controller.close();
    });
  }
}

Server _openRouterServer() => Server(
  id: 'openrouter-test',
  name: 'OpenRouter',
  type: ServerType.openRouter,
  host: 'openrouter.ai',
  port: 443,
  createdAt: DateTime.utc(2026, 12, 8),
  lastConnectedAt: DateTime.utc(2026, 12, 8),
);

final _messages = [
  Message(
    id: 'm1',
    conversationId: 'c1',
    role: MessageRole.user,
    content: 'hi',
    createdAt: DateTime.utc(2026, 12, 8),
  ),
];

Future<List<ChatResponse>> _runStream(List<String> lines) async {
  final dio = Dio()..interceptors.add(_SseInterceptor(lines));
  final service = OpenRouterChatService(dio);
  return service
      .sendMessage(
        server: _openRouterServer(),
        modelId: 'openai/gpt-4o-mini',
        messages: _messages,
        params: ChatParameters.defaults(),
      )
      .toList();
}

void main() {
  group('OpenRouterChatService usage & cost accounting', () {
    test(
      'captures usage tokens and cost from terminal chunk with choice',
      () async {
        final responses = await _runStream([
          'data: ${jsonEncode({
            'choices': [
              {
                'delta': {'content': 'Hello!'},
              },
            ],
          })}',
          'data: ${jsonEncode({
            'choices': [
              {'delta': {}},
            ],
            'usage': {
              'prompt_tokens': 120,
              'completion_tokens': 45,
              'total_tokens': 165,
              'completion_tokens_details': {'reasoning_tokens': 12},
              'cost': 0.00042,
            },
          })}',
          'data: [DONE]',
        ]);

        final done = responses.lastWhere(
          (r) => r.type == ChatResponseType.done,
        );
        expect(done.stats, isNotNull);
        expect(done.stats!.inputTokens, 120);
        expect(done.stats!.totalOutputTokens, 45);
        expect(done.stats!.reasoningOutputTokens, 12);
        expect(done.stats!.costUsd, closeTo(0.00042, 1e-9));
      },
    );

    test('captures usage when terminal chunk has empty choices', () async {
      final responses = await _runStream([
        'data:${jsonEncode({
          'choices': [
            {
              'delta': {'content': 'Hi'},
            },
          ],
        })}',
        'data:${jsonEncode({
          'choices': [],
          'usage': {'prompt_tokens': 10, 'completion_tokens': 2, 'cost': 0.0015},
        })}',
        'data: [DONE]',
      ]);

      final done = responses.lastWhere((r) => r.type == ChatResponseType.done);
      expect(done.stats, isNotNull);
      expect(done.stats!.inputTokens, 10);
      expect(done.stats!.totalOutputTokens, 2);
      expect(done.stats!.costUsd, closeTo(0.0015, 1e-9));
    });

    test('captures zero cost for free models', () async {
      final responses = await _runStream([
        'data: ${jsonEncode({
          'choices': [
            {
              'delta': {'content': 'Free reply'},
            },
          ],
        })}',
        'data: ${jsonEncode({
          'choices': [
            {'delta': {}},
          ],
          'usage': {'prompt_tokens': 30, 'completion_tokens': 15, 'cost': 0},
        })}',
        'data: [DONE]',
      ]);

      final done = responses.lastWhere((r) => r.type == ChatResponseType.done);
      expect(done.stats?.costUsd, 0.0);
    });

    test('uses upstream_inference_cost for BYOK when cost is 0', () async {
      final responses = await _runStream([
        'data: ${jsonEncode({
          'choices': [
            {
              'delta': {'content': 'BYOK'},
            },
          ],
        })}',
        'data: ${jsonEncode({
          'choices': [
            {'delta': {}},
          ],
          'usage': {
            'prompt_tokens': 50,
            'completion_tokens': 25,
            'is_byok': true,
            'cost': 0,
            'cost_details': {'upstream_inference_cost': 0.0042},
          },
        })}',
        'data: [DONE]',
      ]);

      final done = responses.lastWhere((r) => r.type == ChatResponseType.done);
      expect(done.stats?.costUsd, closeTo(0.0042, 1e-9));
    });

    test('adds OpenRouter fee and upstream_inference_cost for BYOK', () async {
      final responses = await _runStream([
        'data: ${jsonEncode({
          'choices': [
            {'delta': {}},
          ],
          'usage': {
            'prompt_tokens': 50,
            'completion_tokens': 25,
            'is_byok': true,
            'cost': 0.0002,
            'cost_details': {'upstream_inference_cost': 0.004},
          },
        })}',
        'data: [DONE]',
      ]);

      final done = responses.lastWhere((r) => r.type == ChatResponseType.done);
      expect(done.stats?.costUsd, closeTo(0.0042, 1e-9));
    });

    test(
      'does not double-count upstream_inference_cost when is_byok is false',
      () async {
        final responses = await _runStream([
          'data: ${jsonEncode({
            'choices': [
              {'delta': {}},
            ],
            'usage': {
              'prompt_tokens': 50,
              'completion_tokens': 25,
              'is_byok': false,
              'cost': 0.005,
              'cost_details': {'upstream_inference_cost': 0.0045},
            },
          })}',
          'data: [DONE]',
        ]);

        final done = responses.lastWhere(
          (r) => r.type == ChatResponseType.done,
        );
        expect(done.stats?.costUsd, closeTo(0.005, 1e-9));
      },
    );

    test(
      'emits stats on fallback done when stream ends without [DONE]',
      () async {
        final responses = await _runStream([
          'data: ${jsonEncode({
            'choices': [
              {
                'delta': {'content': 'Partial'},
              },
            ],
          })}',
          'data: ${jsonEncode({
            'choices': [],
            'usage': {'prompt_tokens': 12, 'completion_tokens': 4, 'cost': 0.0009},
          })}',
        ]);

        final done = responses.lastWhere(
          (r) => r.type == ChatResponseType.done,
        );
        expect(done.stats, isNotNull);
        expect(done.stats!.inputTokens, 12);
        expect(done.stats!.totalOutputTokens, 4);
        expect(done.stats!.costUsd, closeTo(0.0009, 1e-9));
      },
    );

    test(
      'leaves stats null when usage is missing and ignores negative cost',
      () async {
        final noUsage = await _runStream([
          'data: ${jsonEncode({
            'choices': [
              {
                'delta': {'content': 'No usage'},
              },
            ],
          })}',
          'data: [DONE]',
        ]);
        expect(
          noUsage.lastWhere((r) => r.type == ChatResponseType.done).stats,
          isNull,
        );

        final negativeCost = await _runStream([
          'data: ${jsonEncode({
            'choices': [],
            'usage': {'prompt_tokens': 10, 'completion_tokens': 5, 'cost': -0.01},
          })}',
          'data: [DONE]',
        ]);
        final done = negativeCost.lastWhere(
          (r) => r.type == ChatResponseType.done,
        );
        expect(done.stats, isNotNull);
        expect(done.stats!.costUsd, isNull);
      },
    );
  });
}
