import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _server = Server(
  id: 'text',
  name: 'LM Studio',
  type: ServerType.lmStudio,
  host: '127.0.0.1',
  port: 1234,
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

/// Sends one message and returns the messages the model received.
Future<List<Message>> _send({
  bool temporary = false,
  bool memoryEnabled = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final directory = await Directory.systemTemp.createTemp('localmind-memory-');
  addTearDown(() => directory.delete(recursive: true));
  final chat = _TextService();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      storageDirectoryProvider.overrideWith((_) async => directory),
      serversProvider.overrideWith(_Servers.new),
      conversationsProvider.overrideWith(_Conversations.new),
      chatProvider.overrideWith(() => _ChatNotifier(temporary)),
      chatMcpConfigProvider.overrideWith(_McpConfig.new),
      chatBackgroundServiceProvider.overrideWithValue(_Background()),
      voiceModeProvider.overrideWith(_VoiceMode.new),
      chatServiceFactoryProvider.overrideWithValue((_) => chat),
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
  final settings = container.read(settingsProvider.notifier)
    ..setDefaultSystemPrompt('You are a chef.')
    ..setMemoryProfile('My name is Sam.')
    ..addMemory('I am vegetarian')
    ..setMemoryEnabled(memoryEnabled);
  expect(settings, isNotNull);
  if (!temporary) {
    await container
        .read(chatProvider.notifier)
        .loadConversation(
          Conversation(
            id: 'chat',
            title: 'Dinner',
            serverId: _server.id,
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
        );
  }
  await container.read(chatProvider.notifier).sendMessage('What for dinner?');
  return chat.messages.future.timeout(const Duration(seconds: 3));
}

String? _systemText(List<Message> sent) => sent
    .where((m) => m.role == MessageRole.system)
    .map((m) => m.content)
    .firstOrNull;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('profile and memories are added after the chat prompt (#114)', () async {
    final system = _systemText(await _send())!;

    expect(system, startsWith('You are a chef.'));
    expect(system, contains('My name is Sam.'));
    expect(system, contains('- I am vegetarian'));
  });

  test('turning memory off leaves the prompt alone', () async {
    final system = _systemText(await _send(memoryEnabled: false));

    expect(system, 'You are a chef.');
  });

  test('temporary chats never receive memory', () async {
    final system = _systemText(await _send(temporary: true)) ?? '';

    expect(system, isNot(contains('My name is Sam.')));
    expect(system, isNot(contains('vegetarian')));
  });
}

class _ChatNotifier extends ChatNotifier {
  _ChatNotifier(this.temporary);

  final bool temporary;
  final saved = <String, Message>{};

  @override
  ChatState build() => ChatState(isTemporary: temporary);

  @override
  Future<List<Message>> loadConversationMessages(String conversationId) async =>
      saved.values.where((m) => m.conversationId == conversationId).toList();

  @override
  Future<void> persistMessage(Message message) async {
    saved[message.id] = message;
  }
}

class _TextService implements ChatService {
  final messages = Completer<List<Message>>();

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) async* {
    if (!this.messages.isCompleted) this.messages.complete(messages);
    yield const ChatResponse(type: ChatResponseType.message, content: 'Dal.');
    yield const ChatResponse(type: ChatResponseType.done);
  }

  @override
  void cancelStream() {}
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

class _McpConfig extends ChatMcpConfigNotifier {
  @override
  ChatMcpConfig build() => const ChatMcpConfig(enabled: false);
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
