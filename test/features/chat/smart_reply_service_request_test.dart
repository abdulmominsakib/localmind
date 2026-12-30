import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/mcp_integration.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/smart_reply_service.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/servers/data/models/server.dart';

void main() {
  group('suggestion request', () {
    test(
      'is the chat as sent, with the instruction added at the end',
      () async {
        final chatService = _RecordingChatService('["Yes", "No", "Maybe"]');
        final chat = [
          _message('system-1', MessageRole.system, 'You are Mech, a robot.'),
          _message('user-1', MessageRole.user, 'Are you awake?'),
          _message('assistant-1', MessageRole.assistant, 'Regrettably.'),
        ];

        final replies = await SmartReplyService().suggestRepliesWithLLM(
          chatService: chatService,
          server: _server(),
          modelId: 'model-1',
          messages: chat,
          params: _params(systemPrompt: 'You are Mech, a robot.'),
        );

        expect(replies, ['Yes', 'No', 'Maybe']);
        final sent = chatService.messages!;
        // Everything the server has already read comes first, untouched.
        expect(sent.take(3).map((m) => m.id), [
          'system-1',
          'user-1',
          'assistant-1',
        ]);
        expect(sent.take(3).map((m) => m.content), chat.map((m) => m.content));
        expect(sent, hasLength(4));
        expect(sent.last.role, MessageRole.user);
        expect(sent.last.content, contains('JSON array'));
        // The chat's system prompt is not swapped for one of our own.
        expect(chatService.params!.systemPrompt, 'You are Mech, a robot.');
      },
    );

    test(
      'offers the chat\'s tools and asks the model not to call them',
      () async {
        final chatService = _RecordingChatService('["Yes"]');
        final tools = [
          const ToolDefinition(
            name: 'get_weather',
            description: 'Weather for a city',
            inputSchema: {'type': 'object'},
            providerType: ToolProviderType.builtIn,
          ),
        ];

        await SmartReplyService().suggestRepliesWithLLM(
          chatService: chatService,
          server: _server(),
          modelId: 'model-1',
          messages: [_message('assistant-1', MessageRole.assistant, 'Hello.')],
          params: _params(),
          tools: tools,
        );

        expect(chatService.tools, tools);
        expect(
          chatService.messages!.last.content,
          contains('Do not call any tools'),
        );
      },
    );

    test(
      'sends no tool list and no tool sentence when the chat has none',
      () async {
        final chatService = _RecordingChatService('["Yes"]');

        await SmartReplyService().suggestRepliesWithLLM(
          chatService: chatService,
          server: _server(),
          modelId: 'model-1',
          messages: [_message('assistant-1', MessageRole.assistant, 'Hello.')],
          params: _params(),
          tools: const [],
        );

        expect(chatService.tools, isNull);
        expect(
          chatService.messages!.last.content,
          isNot(contains('Do not call any tools')),
        );
      },
    );

    test('asks for a plain voice unless the persona tone is wanted', () {
      final plain = SmartReplyService.instructionFor(
        matchPersonaTone: false,
        hasTools: false,
      );
      final persona = SmartReplyService.instructionFor(
        matchPersonaTone: true,
        hasTools: false,
      );

      expect(plain, contains('plain, neutral voice'));
      expect(persona, contains('Match the tone'));
      expect(persona, isNot(contains('plain, neutral voice')));
    });

    test('a tool call in place of an answer gives no suggestions', () async {
      final chatService = _RecordingChatService(null);

      final replies = await SmartReplyService().suggestRepliesWithLLM(
        chatService: chatService,
        server: _server(),
        modelId: 'model-1',
        messages: [_message('assistant-1', MessageRole.assistant, 'Hello.')],
        params: _params(),
      );

      expect(replies, isEmpty);
    });

    test('discards preamble text emitted before a tool call', () async {
      final chatService = _RecordingChatService(
        'Let me check your calendar.',
        emitToolCall: true,
      );

      final replies = await SmartReplyService().suggestRepliesWithLLM(
        chatService: chatService,
        server: _server(),
        modelId: 'model-1',
        messages: [_message('assistant-1', MessageRole.assistant, 'Hello.')],
        params: _params(),
      );

      expect(replies, isEmpty);
    });
  });

  group('suggestion parameters', () {
    test('use a low temperature and leave room to finish', () {
      final params = SmartReplyService.suggestionParams(
        _params(temperature: 1.2, maxTokens: 4096),
      );

      expect(params.temperature, 0.2);
      expect(params.maxTokens, 512);
    });

    test('send the output limit even when the chat sends none', () {
      final params = SmartReplyService.suggestionParams(
        _params().copyWith(sendMaxTokens: false),
      );

      expect(params.sendMaxTokens, isTrue);
      expect(params.maxTokens, 512);
    });

    test('turn thinking off when the model can run without it', () {
      expect(
        SmartReplyService.suggestionParams(
          _params(reasoningEnabled: true),
        ).reasoningEnabled,
        isFalse,
      );
      expect(
        SmartReplyService.suggestionParams(
          _params(reasoningEnabled: true, allowed: ['off', 'on']),
        ).reasoningEnabled,
        isFalse,
      );
      expect(
        SmartReplyService.suggestionParams(
          _params(
            reasoningEnabled: true,
            allowed: ['none', 'low', 'medium', 'high'],
          ),
        ).reasoningEnabled,
        isFalse,
      );
    });

    test('leave thinking as the chat has it when it cannot be turned off', () {
      // The model only thinks.
      expect(
        SmartReplyService.suggestionParams(
          _params(reasoningEnabled: true),
          reasoningMandatory: true,
        ).reasoningEnabled,
        isTrue,
      );
      // The server offers effort levels but no "off".
      expect(
        SmartReplyService.suggestionParams(
          _params(reasoningEnabled: true, allowed: ['low', 'medium', 'high']),
        ).reasoningEnabled,
        isTrue,
      );
    });

    test('send no reasoning setting to a model without reasoning', () {
      expect(
        SmartReplyService.suggestionParams(_params()).reasoningEnabled,
        isNull,
      );
    });
  });
}

class _RecordingChatService implements ChatService {
  _RecordingChatService(this.answer, {this.emitToolCall = false});

  /// The text the model answers with, or null for a tool call and no text.
  final String? answer;

  /// When true alongside non-null [answer], emits preamble text then a tool call.
  final bool emitToolCall;

  List<Message>? messages;
  ChatParameters? params;
  List<ToolDefinition>? tools;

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
    this.messages = messages;
    this.params = params;
    this.tools = tools;
    if (answer == null) {
      yield const ChatResponse(type: ChatResponseType.toolCall);
    } else {
      yield ChatResponse(type: ChatResponseType.message, content: answer);
      if (emitToolCall) {
        yield const ChatResponse(type: ChatResponseType.toolCall);
      }
    }
    yield const ChatResponse(type: ChatResponseType.done);
  }

  @override
  void cancelStream() {}
}

Message _message(String id, MessageRole role, String content) => Message(
  id: id,
  conversationId: 'conversation-1',
  role: role,
  content: content,
  status: MessageStatus.complete,
  createdAt: DateTime.utc(2026, 12, 12),
);

ChatParameters _params({
  double temperature = 0.7,
  int maxTokens = 2048,
  String? systemPrompt,
  bool? reasoningEnabled,
  List<String>? allowed,
}) => ChatParameters(
  temperature: temperature,
  topP: 0.9,
  maxTokens: maxTokens,
  contextLength: 8192,
  systemPrompt: systemPrompt,
  reasoningEnabled: reasoningEnabled,
  reasoningAllowedOptions: allowed,
);

Server _server() => Server(
  id: 'server-1',
  name: 'Server',
  type: ServerType.openAICompatible,
  host: 'localhost',
  port: 1234,
  createdAt: DateTime.utc(2026, 12, 12),
  lastConnectedAt: DateTime.utc(2026, 12, 12),
  status: ConnectionStatus.connected,
);
