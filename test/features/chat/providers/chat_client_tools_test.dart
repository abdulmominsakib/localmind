import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _server = Server(
  id: 'lms',
  name: 'LM Studio',
  type: ServerType.lmStudio,
  host: '127.0.0.1',
  port: 1234,
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

/// Sends one message through the real LM Studio service, approving tool calls,
/// and returns the chat requests made once [requests] of them have arrived.
Future<List<RequestOptions>> _send({
  required bool toolsOn,
  required int requests,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final directory = await Directory.systemTemp.createTemp('localmind-tools-');
  addTearDown(() => directory.delete(recursive: true));
  final server = _LmStudio(requests);
  final service = LMStudioChatService(Dio()..interceptors.add(server));
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      storageDirectoryProvider.overrideWith((_) async => directory),
      serversProvider.overrideWith(_Servers.new),
      conversationsProvider.overrideWith(_Conversations.new),
      chatProvider.overrideWith(_ChatNotifier.new),
      chatBackgroundServiceProvider.overrideWithValue(_Background()),
      voiceModeProvider.overrideWith(_VoiceMode.new),
      chatServiceFactoryProvider.overrideWithValue((_) => service),
      chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
      activeChatTargetProvider.overrideWithValue(
        ActiveChatTarget(
          server: _server,
          selectedModel: ModelInfo(
            id: 'qwen',
            name: 'Qwen',
            serverType: _server.type,
            serverId: _server.id,
          ),
          effectiveModelId: 'qwen',
          modelLabel: 'Qwen',
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(serversProvider.future);
  container.listen(chatProvider, (_, state) {
    final approval = state.pendingToolApproval;
    if (approval != null) {
      scheduleMicrotask(
        () => container.read(chatProvider.notifier).approveTool(approval, true),
      );
    }
  });
  await container
      .read(chatProvider.notifier)
      .loadConversation(
        Conversation(
          id: 'chat',
          title: 'Sums',
          serverId: _server.id,
          mcpEnabled: toolsOn,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
  await container.read(chatProvider.notifier).sendMessage('What is 2 + 3?');
  return server.done.future.timeout(const Duration(seconds: 5));
}

final _dateLine = RegExp(
  r'Today is \w+day, \d{4}-\d{2}-\d{2} \(UTC[+-]\d{2}:\d{2}\)\.\n',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an app tool call runs and its result goes back to LM Studio', () async {
    final sent = await _send(toolsOn: true, requests: 2);

    expect(sent.map((r) => r.uri.path), everyElement('/v1/chat/completions'));
    final first = (sent.first.data as Map)['messages'] as List;
    expect(first.first['role'], 'system');
    expect(first.first['content'], contains(_dateLine));

    final followUp = (sent.last.data as Map)['messages'] as List;
    final call = followUp.singleWhere((m) => m['tool_calls'] != null);
    final result = followUp.singleWhere((m) => m['role'] == 'tool');
    expect(result['tool_call_id'], call['tool_calls'].single['id']);
    expect(result['content'], '5');
  });

  test('without tools the request is native and has no date', () async {
    final sent = await _send(toolsOn: false, requests: 1);

    expect(sent.single.uri.path, '/api/v1/chat');
    expect(
      (sent.single.data as Map)['system_prompt'] as String? ?? '',
      isNot(contains(_dateLine)),
    );
  });
}

/// Calls `calc.add` on the first tool request, then answers.
class _LmStudio extends Interceptor {
  _LmStudio(this.expected);

  final int expected;
  final requests = <RequestOptions>[];
  final done = Completer<List<RequestOptions>>();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add(options);
    final String stream;
    if (options.uri.path == '/api/v1/chat') {
      stream =
          'event: message.delta\n'
          'data: {"type":"message.delta","content":"Hi"}\n\n'
          'event: chat.end\n'
          'data: {"type":"chat.end","result":{}}\n\n';
    } else if (requests.length == 1) {
      stream =
          'data: {"choices":[{"delta":{"tool_calls":[{"index":0,"id":"x",'
          '"function":{"name":"calc.add",'
          '"arguments":"{\\"a\\":2,\\"b\\":3}"}}]}}]}\n\n'
          'data: [DONE]\n\n';
    } else {
      stream =
          'data: {"choices":[{"delta":{"content":"It is 5."}}]}\n\n'
          'data: [DONE]\n\n';
    }
    if (requests.length == expected) done.complete(List.of(requests));
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: ResponseBody(
          Stream.value(Uint8List.fromList(utf8.encode(stream))),
          200,
        ),
      ),
    );
  }
}

class _ChatNotifier extends ChatNotifier {
  final saved = <String, Message>{};

  @override
  ChatState build() => ChatState();

  @override
  Future<List<Message>> loadConversationMessages(String conversationId) async =>
      saved.values.where((m) => m.conversationId == conversationId).toList();

  @override
  Future<void> persistMessage(Message message) async {
    saved[message.id] = message;
  }
}

class _Servers extends ServersNotifier {
  @override
  Future<List<Server>> build() async => [_server];
}

class _Conversations extends ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => [];

  @override
  Future<void> syncConversationStats(
    String id, {
    required int messageCount,
    required int characterCount,
    String? preview,
  }) async {}

  @override
  Future<void> updateTokenCount(String id, int totalTokenCount) async {}

  @override
  Future<void> incrementPromptsProcessed(String id) async {}
}

class _Background extends ChatBackgroundService {
  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}

class _VoiceMode extends VoiceModeNotifier {
  @override
  VoiceModeState build() => const VoiceModeState();
}
