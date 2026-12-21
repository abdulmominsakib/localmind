import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/utils/context_window_trimmer.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

Message _msg(
  String id,
  MessageRole role,
  String content, {
  List<ToolCallData>? toolCalls,
  String? toolCallId,
  List<String>? attachmentPaths,
}) => Message(
  id: id,
  conversationId: 'conv-1',
  role: role,
  content: content,
  createdAt: DateTime.utc(2026, 12, 21),
  status: MessageStatus.complete,
  toolCalls: toolCalls,
  toolCallId: toolCallId,
  attachmentPaths: attachmentPaths,
);

void main() {
  group('estimateMessageTokens', () {
    test('uses conservative estimate including framing and images', () {
      final plain = _msg('1', MessageRole.user, 'Ciao mondo'); // 10 chars
      // ceil(10 / 3) + 12 = 16
      expect(estimateMessageTokens(plain), 16);

      final withImage = _msg(
        '2',
        MessageRole.user,
        'Ciao mondo',
        attachmentPaths: ['/tmp/photo.png'],
      );
      expect(estimateMessageTokens(withImage), 16 + 256);
    });

    test('counts tool call name and arguments', () {
      final msg = _msg(
        '1',
        MessageRole.assistant,
        '',
        toolCalls: [
          ToolCallData(
            id: 'call-1',
            toolName: 'search',
            arguments: {'q': 'localmind'},
          ),
        ],
      );
      // 'search' (6) + '{"q":"localmind"}' (17) = 23 -> ceil(23/3)+12 = 20
      expect(estimateMessageTokens(msg), 20);
    });
  });

  group('trimMessagesToContextWindow', () {
    test('preserves leading system prompt when history overflows', () {
      final system = _msg(
        'sys',
        MessageRole.system,
        'Translate from English to Italian faithfully.',
      );
      final messages = <Message>[
        system,
        for (var i = 0; i < 20; i++)
          _msg(
            'm$i',
            i.isEven ? MessageRole.user : MessageRole.assistant,
            'Messaggio numero $i con del testo italiano abbastanza lungo da riempire la finestra. ' *
                3,
          ),
        _msg('last', MessageRole.user, 'Translate: Good morning!'),
      ];

      final trimmed = trimMessagesToContextWindow(
        messages: messages,
        contextLength: 1024,
        maxOutputTokens: 256,
      );

      expect(trimmed.first.id, 'sys');
      expect(trimmed.last.id, 'last');
      expect(trimmed.length, lessThan(messages.length));
      final usedTokens = trimmed.fold<int>(
        0,
        (sum, m) => sum + estimateMessageTokens(m),
      );
      // Must fit inside contextLength minus the 256-token reply reserve.
      expect(usedTokens, lessThanOrEqualTo(1024 - 256));
    });

    test('reserves reply headroom when maxOutputTokens is null', () {
      final system = _msg('sys', MessageRole.system, 'Be concise.');
      final messages = <Message>[
        system,
        for (var i = 0; i < 12; i++)
          _msg(
            'm$i',
            i.isEven ? MessageRole.user : MessageRole.assistant,
            'x' * 300,
          ),
        _msg('last', MessageRole.user, 'x' * 300),
      ];

      // contextLength=1000, maxOutputTokens=null -> 20% default reserve (200)
      final trimmed = trimMessagesToContextWindow(
        messages: messages,
        contextLength: 1000,
      );
      final usedTokens = trimmed.fold<int>(
        0,
        (sum, m) => sum + estimateMessageTokens(m),
      );
      expect(trimmed.first.id, 'sys');
      expect(usedTokens, lessThanOrEqualTo(800));
    });

    test('always keeps the newest user message even if larger than budget', () {
      final system = _msg('sys', MessageRole.system, 'System prompt');
      final hugeLast = _msg('last', MessageRole.user, 'a' * 5000);
      final trimmed = trimMessagesToContextWindow(
        messages: [
          system,
          _msg('old', MessageRole.user, 'Earlier question'),
          hugeLast,
        ],
        contextLength: 512,
        maxOutputTokens: 256,
      );

      expect(trimmed.map((m) => m.id), ['sys', 'last']);
    });

    test('respects maxHistoryMessages cap', () {
      final system = _msg('sys', MessageRole.system, 'Translate EN->IT');
      final messages = <Message>[
        system,
        _msg('u1', MessageRole.user, 'One'),
        _msg('a1', MessageRole.assistant, 'Uno'),
        _msg('u2', MessageRole.user, 'Two'),
        _msg('a2', MessageRole.assistant, 'Due'),
        _msg('u3', MessageRole.user, 'Three'),
        _msg('a3', MessageRole.assistant, 'Tre'),
        _msg('u4', MessageRole.user, 'Four'),
      ];

      final trimmed = trimMessagesToContextWindow(
        messages: messages,
        contextLength: 4096,
        maxHistoryMessages: 4,
      );

      // Last 4 non-system messages are [a2, u3, a3, u4]; leading assistant a2
      // is stripped so history starts with a user turn.
      expect(trimmed.map((m) => m.id), ['sys', 'u3', 'a3', 'u4']);
    });

    test('drops orphaned leading tool and assistant messages', () {
      final system = _msg('sys', MessageRole.system, 'Helper');
      final messages = <Message>[
        system,
        _msg('u0', MessageRole.user, 'Old ' * 80),
        _msg(
          'a0',
          MessageRole.assistant,
          '',
          toolCalls: [
            ToolCallData(
              id: 'orphan-call',
              toolName: 'lookup',
              arguments: {'query': 'x' * 80},
            ),
          ],
        ),
        _msg(
          't0',
          MessageRole.tool,
          'tool output ' * 4,
          toolCallId: 'orphan-call',
        ),
        _msg('a1', MessageRole.assistant, 'Earlier reply'),
        _msg('u1', MessageRole.user, 'Follow up'),
        _msg('a2', MessageRole.assistant, 'Sure!'),
        _msg('u2', MessageRole.user, 'Thanks'),
      ];

      final trimmed = trimMessagesToContextWindow(
        messages: messages,
        contextLength: 190,
        maxOutputTokens: 64,
      );

      expect(trimmed.map((m) => m.id), ['sys', 'u1', 'a2', 'u2']);
    });

    test(
      'leaves all messages untouched when slidingWindowEnabled is false',
      () {
        final messages = [
          _msg('sys', MessageRole.system, 'System'),
          _msg('u1', MessageRole.user, 'a' * 2000),
          _msg('a1', MessageRole.assistant, 'b' * 2000),
          _msg('u2', MessageRole.user, 'c' * 2000),
        ];

        final trimmed = trimMessagesToContextWindow(
          messages: messages,
          contextLength: 512,
          slidingWindowEnabled: false,
        );

        expect(trimmed.map((m) => m.id), ['sys', 'u1', 'a1', 'u2']);
      },
    );
  });

  group('AppSettings context shifting persistence', () {
    test('round-trips contextSlidingEnabled and contextHistoryLimit', () {
      final initial = AppSettings();
      expect(initial.contextSlidingEnabled, isTrue);
      expect(initial.contextHistoryLimit, isNull);

      final updated = initial.copyWith(
        contextSlidingEnabled: false,
        contextHistoryLimit: 8,
      );
      final restored = AppSettings.fromJson(updated.toJson());
      expect(restored.contextSlidingEnabled, isFalse);
      expect(restored.contextHistoryLimit, 8);

      final cleared = restored.copyWith(contextHistoryLimit: null);
      expect(cleared.contextHistoryLimit, isNull);
    });
  });
}
