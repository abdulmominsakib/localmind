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
import 'package:localmind/features/chat/providers/library_in_chat_provider.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/library/providers/library_providers.dart';
import 'package:localmind/features/library/utils/library_search_index.dart';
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

/// Sends one message with "Use my library" set to [useLibrary] and returns
/// the messages the model received, plus whether the toggle stayed on.
Future<(List<Message>, bool)> _send({required bool useLibrary}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final directory = await Directory.systemTemp.createTemp('localmind-lib-');
  addTearDown(() => directory.delete(recursive: true));
  final chat = _TextService();
  final index = LibrarySearchIndex(const [
    IndexedChunk(
      documentId: 'lease',
      documentName: 'lease.pdf',
      ordinal: 2,
      text: 'Rent is due on the first day of each month.',
    ),
    IndexedChunk(
      documentId: 'recipes',
      documentName: 'recipes.md',
      ordinal: 0,
      text: 'Knead the dough for ten minutes.',
    ),
  ]);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      storageDirectoryProvider.overrideWith((_) async => directory),
      serversProvider.overrideWith(_Servers.new),
      conversationsProvider.overrideWith(_Conversations.new),
      chatProvider.overrideWith(() => _ChatNotifier(false)),
      chatMcpConfigProvider.overrideWith(_McpConfig.new),
      chatBackgroundServiceProvider.overrideWithValue(_Background()),
      voiceModeProvider.overrideWith(_VoiceMode.new),
      chatServiceFactoryProvider.overrideWithValue((_) => chat),
      chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
      librarySearchIndexProvider.overrideWith((_) async => index),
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
  container.read(settingsProvider.notifier)
    ..setDefaultSystemPrompt('You are helpful.')
    ..setMemoryEnabled(false);
  await container
      .read(chatProvider.notifier)
      .loadConversation(
        Conversation(
          id: 'chat',
          title: 'Flat',
          serverId: _server.id,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
  container.read(useLibraryInChatProvider.notifier).set(useLibrary);
  await container
      .read(chatProvider.notifier)
      .sendMessage('When is the rent due?');
  final sent = await chat.messages.future.timeout(const Duration(seconds: 3));
  return (sent, container.read(useLibraryInChatProvider));
}

String? _systemText(List<Message> sent) => sent
    .where((m) => m.role == MessageRole.system)
    .map((m) => m.content)
    .firstOrNull;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('matching library passages go ahead of this turn\'s message', () async {
    final (sent, stillOn) = await _send(useLibrary: true);
    final user = sent.lastWhere((m) => m.role == MessageRole.user).content;

    // The system prompt stays the chat's own, so prompt caches still hit.
    expect(_systemText(sent), 'You are helpful.');
    expect(user, contains('[1] lease.pdf (part 3)'));
    expect(user, contains('Rent is due on the first day of each month.'));
    expect(user, isNot(contains('Knead the dough')));
    expect(user, endsWith('My message:\nWhen is the rent due?'));
    // Unlike web search, the library stays on for the rest of the chat.
    expect(stillOn, isTrue);
  });

  test('the library is not searched while the toggle is off', () async {
    final (sent, _) = await _send(useLibrary: false);

    expect(_systemText(sent), 'You are helpful.');
    expect(
      sent.lastWhere((m) => m.role == MessageRole.user).content,
      'When is the rent due?',
    );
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
