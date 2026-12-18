import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/constants/app_constants.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/servers/data/models/server.dart';

/// Records the request's receive timeout and answers with a finished stream.
class _TimeoutCapturingInterceptor extends Interceptor {
  Duration? receiveTimeout;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    receiveTimeout = options.receiveTimeout;
    final controller = StreamController<Uint8List>();
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: ResponseBody(controller.stream, 200),
      ),
    );
    Future.microtask(() async {
      controller.add(Uint8List.fromList(utf8.encode('data: [DONE]\n')));
      await controller.close();
    });
  }
}

Future<Duration?> _captureTimeout(
  ChatService Function(Dio dio) build,
  ServerType type,
) async {
  final interceptor = _TimeoutCapturingInterceptor();
  // Mirrors the app-wide Dio, whose short receive timeout broke slow servers.
  final dio = Dio(
    BaseOptions(
      receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeoutMs),
    ),
  )..interceptors.add(interceptor);
  final service = build(dio);
  await service
      .sendMessage(
        server: Server(
          id: 'test-${type.name}',
          name: 'Test',
          type: type,
          host: 'localhost',
          port: 8080,
          createdAt: DateTime.utc(2026, 12, 18),
          lastConnectedAt: DateTime.utc(2026, 12, 18),
        ),
        modelId: 'test-model',
        messages: [
          Message(
            id: 'm1',
            conversationId: 'c1',
            role: MessageRole.user,
            content: 'hi',
            createdAt: DateTime.utc(2026, 12, 18),
          ),
        ],
        params: ChatParameters.defaults(),
      )
      .toList();
  return interceptor.receiveTimeout;
}

void main() {
  // #189: Ollama on a CPU-only host can take over a minute to process a long
  // prompt before sending any bytes, so chat streams must not inherit the
  // app-wide 60 s receive timeout.
  final cases = <String, (ChatService Function(Dio), ServerType)>{
    'Ollama': (OllamaChatService.new, ServerType.ollama),
    'LM Studio': (LMStudioChatService.new, ServerType.lmStudio),
    'OpenAI-compatible': (
      OpenAICompatibleChatService.new,
      ServerType.openAICompatible,
    ),
    'OpenRouter': (OpenRouterChatService.new, ServerType.openRouter),
  };

  for (final entry in cases.entries) {
    test('${entry.key} chat stream waits longer than the default timeout '
        '(#189)', () async {
      final timeout = await _captureTimeout(entry.value.$1, entry.value.$2);
      expect(timeout, AppConstants.chatStreamReceiveTimeout);
      expect(
        timeout! > Duration(milliseconds: AppConstants.receiveTimeoutMs),
        isTrue,
      );
    });
  }
}
