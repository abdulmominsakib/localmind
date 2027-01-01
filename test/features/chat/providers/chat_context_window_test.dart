import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart' show Message;
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_registry.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/chat_notifier.dart';
import 'package:localmind/features/chat/providers/chat_params_providers.dart';
import 'package:localmind/features/chat/providers/chat_service_providers.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';
import 'package:localmind/features/chat/providers/tooling_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a capped chat still sends an earlier tool turn (#199)', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final chatService = _ControllableChatService();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        activeServerProvider.overrideWith(_RemoteServerNotifier.new),
        activeChatTargetProvider.overrideWithValue(
          ActiveChatTarget(
            server: _remoteServer,
            selectedModel: null,
            effectiveModelId: 'model',
            modelLabel: 'Model',
          ),
        ),
        chatProvider.overrideWith(_TestChatNotifier.new),
        chatServiceProvider.overrideWithValue(chatService),
        chatServiceFactoryProvider.overrideWithValue((_) => chatService),
        chatParamsProvider.overrideWithValue(
          ChatParameters.defaults().copyWith(contextHistoryLimit: 4),
        ),
        chatMcpConfigProvider.overrideWith(_DisabledMcpNotifier.new),
        toolRegistryProvider.overrideWithValue(ToolRegistry(providers: [])),
        chatBackgroundServiceProvider.overrideWithValue(
          _TestChatBackgroundService(),
        ),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        voiceModeProvider.overrideWith(_IdleVoiceModeNotifier.new),
        conv.conversationsProvider.overrideWith(_FakeConversationsNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    await container.read(conv.conversationsProvider.future);
    final notifier = container.read(chatProvider.notifier);
    await notifier.loadConversation(_conversation);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);

    Future<void> pump() => Future<void>.delayed(Duration.zero);
    List<String> lastRequest() => [
      for (final message in chatService.requests.last)
        if (message.role != MessageRole.system &&
            message.status != MessageStatus.streaming)
          message.toolCalls == null ? message.content : 'calls',
    ];

    await notifier.sendMessage('Check my tools.');
    chatService.emitToolResult('first_tool', 'First result');
    chatService.emitToolResult('second_tool', 'Second result');
    await chatService.finish();
    await pump();

    const toolTurn = [
      'Check my tools.',
      'calls',
      'First result',
      'Second result',
    ];
    expect(chatService.requests, hasLength(2));
    expect(lastRequest(), toolTurn);

    chatService.emit('Here is the answer.');
    await chatService.finish();
    await pump();
    await notifier.sendMessage('Follow-up question.');

    expect(lastRequest(), [
      ...toolTurn,
      'Here is the answer.',
      'Follow-up question.',
    ]);
    await chatService.finish();
    await pump();
  });
}

final _remoteServer = Server(
  id: 'remote',
  name: 'Remote',
  type: ServerType.ollama,
  host: '127.0.0.1',
  port: 11434,
  createdAt: DateTime.utc(2026, 9, 28),
  lastConnectedAt: DateTime.utc(2026, 9, 28),
  status: ConnectionStatus.connected,
);

final _conversation = Conversation(
  id: 'conversation',
  title: 'Chat',
  createdAt: DateTime.utc(2026, 9, 28),
  updatedAt: DateTime.utc(2026, 9, 28),
);

class _TestChatNotifier extends ChatNotifier {
  @override
  ChatState build() => const ChatState();

  @override
  void enqueueCheckpoint(Message message) {}

  @override
  Future<void> flushCheckpoints() async {}

  @override
  Future<List<Message>> loadConversationMessages(String conversationId) async =>
      const [];

  @override
  Future<void> persistMessage(Message message) async {}
}

class _ControllableChatService implements ChatService {
  final List<StreamController<ChatResponse>> controllers = [];
  final List<List<Message>> requests = [];

  void emit(String content) {
    controllers.last.add(
      ChatResponse(type: ChatResponseType.message, content: content),
    );
  }

  void emitToolResult(
    String name,
    String? output, {
    Map<String, dynamic> arguments = const {},
  }) {
    controllers.last.add(
      ChatResponse(
        type: ChatResponseType.toolCall,
        toolCall: ToolCallData(
          tool: name,
          arguments: arguments,
          output: output,
        ),
      ),
    );
  }

  Future<void> finish() async {
    controllers.last.add(const ChatResponse(type: ChatResponseType.done));
    await controllers.last.close();
  }

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) {
    final controller = StreamController<ChatResponse>();
    controllers.add(controller);
    requests.add(messages);
    return controller.stream;
  }

  @override
  void cancelStream() {}
}

class _FakeConversationsNotifier extends conv.ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => [_conversation];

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

class _RemoteServerNotifier extends ActiveServerNotifier {
  @override
  Server? build() => _remoteServer;
}

class _DisabledMcpNotifier extends ChatMcpConfigNotifier {
  @override
  ChatMcpConfig build() => const ChatMcpConfig(enabled: false);
}

class _TestChatBackgroundService extends ChatBackgroundService {
  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}

class _TestSettingsNotifier extends SettingsNotifier {
  @override
  AppSettings build() => AppSettings(
    mcpEnabled: false,
    newChatMcpEnabled: false,
    resumeLastChat: false,
    autoGenerateTitle: false,
  );
}

class _IdleVoiceModeNotifier extends VoiceModeNotifier {
  @override
  VoiceModeState build() => const VoiceModeState();
}
