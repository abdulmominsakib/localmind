import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_request_retry.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart' as msg;
import 'package:localmind/features/servers/data/models/server.dart';

/// Gives each request the next of [replies], repeating the last one.
class _Server implements HttpClientAdapter {
  _Server(this.replies);

  final List<ResponseBody Function()> replies;
  final bodies = <Map<String, dynamic>>[];

  int get requests => bodies.length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    bodies.add(Map.of(options.data as Map<String, dynamic>));
    final next = requests <= replies.length ? requests - 1 : replies.length - 1;
    return replies[next]();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody Function() _status(int status, {String? retryAfter}) =>
    () => ResponseBody.fromString(
      '{"error":{"message":"status $status"}}',
      status,
      headers: {
        if (retryAfter != null) 'retry-after': [retryAfter],
      },
    );

typedef _Backend = ({
  ServerType type,
  ChatService Function(Dio dio, RetryDelay delay) service,
  String reply,
});

final _backends = <String, _Backend>{
  'OpenAI-compatible': (
    type: ServerType.openAICompatible,
    service: (dio, delay) =>
        OpenAICompatibleChatService(dio, retryDelay: delay),
    reply: 'data: {"choices":[{"delta":{"content":"Hi"}}]}\n\ndata: [DONE]\n\n',
  ),
  'OpenRouter': (
    type: ServerType.openRouter,
    service: (dio, delay) => OpenRouterChatService(dio, retryDelay: delay),
    reply: 'data: {"choices":[{"delta":{"content":"Hi"}}]}\n\ndata: [DONE]\n\n',
  ),
  'LM Studio': (
    type: ServerType.lmStudio,
    service: (dio, delay) => LMStudioChatService(dio, retryDelay: delay),
    reply:
        'event: message.delta\n'
        'data: {"type":"message.delta","content":"Hi"}\n\n'
        'event: chat.end\ndata: {"type":"chat.end","result":{}}\n\n',
  ),
  'Ollama': (
    type: ServerType.ollama,
    service: (dio, delay) => OllamaChatService(dio, retryDelay: delay),
    reply: '{"message":{"content":"Hi"},"done":false}\n{"done":true}\n',
  ),
};

void main() {
  for (final MapEntry(key: name, value: backend) in _backends.entries) {
    group(name, () {
      late List<Duration> waits;

      setUp(() => waits = []);

      Future<List<ChatResponse>> send(
        _Server server, {
        ChatParameters? params,
      }) => backend
          .service(
            Dio()..httpClientAdapter = server,
            (wait) async => waits.add(wait),
          )
          .sendMessage(
            server: Server(
              id: 's',
              name: 'Test',
              type: backend.type,
              host: 'localhost',
              port: 1234,
              createdAt: DateTime.utc(2026),
              lastConnectedAt: DateTime.utc(2026),
            ),
            modelId: 'model',
            messages: [
              msg.Message(
                id: 'm',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'Hi',
                createdAt: DateTime.utc(2026),
              ),
            ],
            // A context length the user did not set is not sent, so LM Studio's
            // own retry for it stays out of the way.
            params:
                params ??
                ChatParameters.defaults().copyWith(
                  contextLengthExplicit: false,
                ),
          )
          .toList();

      ResponseBody ok() => ResponseBody.fromString(backend.reply, 200);

      for (final status in [408, 429, 502, 503, 504]) {
        test('$status is retried', () async {
          final server = _Server([_status(status), ok]);
          final responses = await send(server);

          expect(server.requests, 2);
          expect(waits, [const Duration(seconds: 1)]);
          expect(responses.map((r) => r.content), contains('Hi'));
          expect(responses.last.type, ChatResponseType.done);
        });
      }

      test('the error is reported after two retries', () async {
        final server = _Server([_status(503)]);
        final responses = await send(server);

        expect(server.requests, 3);
        expect(waits, const [Duration(seconds: 1), Duration(seconds: 2)]);
        expect(responses.single.type, ChatResponseType.error);
      });

      for (final status in [400, 401, 404, 500]) {
        test('$status is not retried', () async {
          final server = _Server([_status(status), ok]);
          final responses = await send(server);

          expect(server.requests, 1);
          expect(responses.single.type, ChatResponseType.error);
        });
      }

      test('a short Retry-After is waited out', () async {
        await send(_Server([_status(429, retryAfter: '10'), ok]));
        expect(waits, [const Duration(seconds: 10)]);
      });

      test('a long Retry-After is not retried', () async {
        final server = _Server([_status(429, retryAfter: '11'), ok]);
        final responses = await send(server);

        expect(server.requests, 1);
        expect(waits, isEmpty);
        expect(responses.single.type, ChatResponseType.error);
      });

      test('a connection error is not retried', () async {
        final server = _Server([
          () => throw const SocketException('Connection refused'),
        ]);
        final responses = await send(server);

        expect(server.requests, 1);
        expect(responses.single.type, ChatResponseType.error);
      });

      test('a stream that fails midway is not retried', () async {
        final server = _Server([
          () => ResponseBody(() async* {
            yield Uint8List.fromList(utf8.encode(backend.reply.split('\n')[0]));
            throw const HttpException('Connection closed');
          }(), 200),
          ok,
        ]);
        final responses = await send(server);

        expect(server.requests, 1);
        expect(responses.last.type, ChatResponseType.error);
      });

      if (name == 'LM Studio') {
        test('a rejected context length is still dropped', () async {
          final server = _Server([_status(503), _status(404), ok]);
          final responses = await send(
            server,
            params: ChatParameters.defaults().copyWith(
              contextLength: 8192,
              contextLengthExplicit: true,
            ),
          );

          expect(server.bodies.map((body) => body['context_length']), [
            8192,
            8192,
            null,
          ]);
          expect(responses.last.type, ChatResponseType.done);
        });
      }
    });
  }
}
