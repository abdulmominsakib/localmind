import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart'
    hide ToolCallData;
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/mcp_integration.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/title_generation_service.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/providers/chat_notifier.dart';
import 'package:localmind/features/servers/data/models/server.dart';

// A chat gets its title after its first answer, also when the model called
// tools on the way to it.

Message _message(
  String id,
  MessageRole role,
  String content, {
  List<ToolCallData>? toolCalls,
  String? toolCallId,
}) => Message(
  id: id,
  conversationId: 'chat',
  role: role,
  content: content,
  createdAt: DateTime.utc(2026, 12, 12),
  toolCalls: toolCalls,
  toolCallId: toolCallId,
);

final _user = _message('u1', MessageRole.user, 'What is the weather?');
final _callTurn = _message(
  'a1',
  MessageRole.assistant,
  '',
  toolCalls: [
    ToolCallData(
      id: 'call_1',
      toolName: 'web.search',
      arguments: const {'query': 'weather'},
      result: 'Sunny',
    ),
  ],
);
final _result = _message('t1', MessageRole.tool, 'Sunny', toolCallId: 'call_1');
final _answer = _message('a2', MessageRole.assistant, 'It is sunny.');

void main() {
  group('ChatNotifier.hasOneAnswer', () {
    test('a plain first reply is one answer', () {
      expect(
        ChatNotifier.hasOneAnswer([
          _user,
          _message('a1', MessageRole.assistant, 'Hello.'),
        ]),
        isTrue,
      );
    });

    test('a first reply that used tools is one answer', () {
      expect(
        ChatNotifier.hasOneAnswer([_user, _callTurn, _result, _answer]),
        isTrue,
      );
      expect(
        ChatNotifier.hasOneAnswer([
          _user,
          _callTurn,
          _result,
          _callTurn.copyWith(id: 'a1b'),
          _result.copyWith(id: 't1b'),
          _answer,
        ]),
        isTrue,
      );
    });

    test('a reply still working on its tools is not an answer yet', () {
      expect(ChatNotifier.hasOneAnswer([_user, _callTurn, _result]), isFalse);
      expect(ChatNotifier.hasOneAnswer([_user]), isFalse);
    });

    test('a second answer is past the point of titling', () {
      expect(
        ChatNotifier.hasOneAnswer([
          _user,
          _callTurn,
          _result,
          _answer,
          _message('u2', MessageRole.user, 'And tomorrow?'),
          _message('a3', MessageRole.assistant, 'Rain.'),
        ]),
        isFalse,
      );
    });
  });

  test('the title request leaves out tool calls and their results', () async {
    final chatService = _RecordingChatService();

    final title = await TitleGenerationService().generateTitleWithLLM(
      chatService: chatService,
      server: Server(
        id: 'server',
        name: 'Server',
        type: ServerType.openAICompatible,
        host: 'server.test',
        port: 8080,
        createdAt: DateTime.utc(2026, 12, 12),
        lastConnectedAt: DateTime.utc(2026, 12, 12),
        status: ConnectionStatus.connected,
      ),
      modelId: 'model',
      messages: [_user, _callTurn, _result, _answer],
      params: ChatParameters.defaults(),
    );

    expect(title, 'Weather check');
    final sent = chatService.requests.single;
    expect(sent.map((m) => m.id).take(2), ['u1', 'a2']);
    expect(sent, hasLength(3));
    expect(sent.last.role, MessageRole.user);
    expect(sent.any((m) => m.role == MessageRole.tool), isFalse);
    expect(sent.any((m) => m.toolCalls?.isNotEmpty ?? false), isFalse);
  });
}

class _RecordingChatService implements ChatService {
  final requests = <List<Message>>[];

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
    requests.add(messages);
    yield const ChatResponse(
      type: ChatResponseType.message,
      content: 'Weather check',
    );
    yield const ChatResponse(type: ChatResponseType.done);
  }

  @override
  void cancelStream() {}
}
