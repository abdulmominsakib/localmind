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
  // Name → (raw model output, expected suggestions).
  const cases = <String, (String, List<String>)>{
    'a complete array': ('["Yes", "No", "Maybe"]', ['Yes', 'No', 'Maybe']),
    'a fenced complete array': ('```json\n["Yes", "No"]\n```', ['Yes', 'No']),
    'a fenced truncated array': (
      '```json\n["Yes", "No", "Tell me mo',
      ['Yes', 'No'],
    ),
    'a multi-line truncated array': (
      '[\n  "Reply 1",\n  "Reply 2",\n  "Rep',
      ['Reply 1', 'Reply 2'],
    ),
    'an unfenced truncated array': ('["Yes", "No', ['Yes']),
    'an array with no finished string': ('["Tell me', []),
    'prose around the array': (
      'Here are some replies [as asked]:\n["Yes", "No"]\nHope this helps!',
      ['Yes', 'No'],
    ),
    'a trailing comma in the array': ('["Yes", "No",]', ['Yes', 'No']),
    'more than three in JSON': ('["a", "b", "c", "d", "e"]', ['a', 'b', 'c']),
    'more than three in a broken array': (
      '["a", "b", "c", "d", "e',
      ['a', 'b', 'c'],
    ),
    'more than three lines': ('a\nb\nc\nd', ['a', 'b', 'c']),
    'an array of objects': (
      '[{"text": "Yes"}, {"id": "2", "reply": "No"}, {"n": 3}]',
      ['Yes', 'No'],
    ),
    'a truncated array of objects': ('[{"text": "Yes"}, {"text": "No', ['Yes']),
    'non-English text': (
      '```json\n["হ্যাঁ, বলুন", "¿Por qué?", "もっと',
      ['হ্যাঁ, বলুন', '¿Por qué?'],
    ),
    'apostrophes and escaped quotes': (
      r'["I'
          "'"
          r'm in", "Say \"hi\"", "Why',
      ["I'm in", 'Say "hi"'],
    ),
    'a numbered list': (
      '1. Tell me more\n2) What\'s next?\n3. Why [1]?',
      ['Tell me more', "What's next?", 'Why [1]?'],
    ),
    'a bulleted list': ('- Yes\n* No\n+ 👍', ['Yes', 'No', '👍']),
    'quoted lines with commas': (
      '"Reply 1",\n\'Reply 2\',\nSay "hi"',
      ['Reply 1', 'Reply 2', 'Say "hi"'],
    ),
    'unquoted items in brackets': ('[\nYes,\nNo\n]', ['Yes', 'No']),
    'only a fence': ('```json', []),
    'only a fence and a bracket': ('```json\n[\n```', []),
  };

  for (final MapEntry(key: name, value: (raw, expected)) in cases.entries) {
    test('parses $name', () async {
      final replies = await SmartReplyService().suggestRepliesWithLLM(
        chatService: _ReplyingChatService(raw),
        server: Server(
          id: 'on-device',
          name: 'On-Device',
          type: ServerType.onDevice,
          host: '',
          port: 0,
          createdAt: DateTime.utc(2026, 8, 9),
          lastConnectedAt: DateTime.utc(2026, 8, 9),
          status: ConnectionStatus.connected,
        ),
        modelId: 'qwen3-0.6b',
        messages: [
          Message(
            id: 'assistant-1',
            conversationId: 'conversation-1',
            role: MessageRole.assistant,
            content: 'How can I help?',
            createdAt: DateTime.utc(2026, 8, 9),
          ),
        ],
        params: ChatParameters.defaults(),
      );

      expect(replies, expected);
    });
  }
}

class _ReplyingChatService implements ChatService {
  _ReplyingChatService(this.reply);
  final String reply;

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) => Stream.fromIterable([
    ChatResponse(type: ChatResponseType.message, content: reply),
    const ChatResponse(type: ChatResponseType.done),
  ]);

  @override
  void cancelStream() {}
}
