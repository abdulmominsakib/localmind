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

/// The empty reply the notifier appends before building a request.
Message _placeholder() => Message(
  id: 'reply',
  conversationId: 'conv-1',
  role: MessageRole.assistant,
  content: '',
  createdAt: DateTime.utc(2026, 12, 21),
  status: MessageStatus.streaming,
);

Message _user(String id, [String? content]) =>
    _msg(id, MessageRole.user, content ?? id);

Message _reply(String id, [String? content]) =>
    _msg(id, MessageRole.assistant, content ?? id);

/// An assistant message making [count] calls, followed by their results.
List<Message> _round(String id, {int count = 1, String result = 'ok'}) => [
  _msg(
    id,
    MessageRole.assistant,
    '',
    toolCalls: [
      for (var i = 0; i < count; i++)
        ToolCallData(id: '$id-$i', toolName: 'search', arguments: const {}),
    ],
  ),
  for (var i = 0; i < count; i++)
    _msg('$id-t$i', MessageRole.tool, result, toolCallId: '$id-$i'),
];

List<String> _ids(
  List<Message> history, {
  int contextLength = 1048576,
  int? cap,
}) => trimMessagesToContextWindow(
  messages: [_msg('sys', MessageRole.system, 'System'), ...history],
  contextLength: contextLength,
  maxHistoryMessages: cap,
).map((m) => m.id).toList();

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

  group('trimming by turns (#199)', () {
    /// Ids sent for [history] plus the placeholder, without the system prompt
    /// and the placeholder, after checking both are where they belong.
    List<String> sent(
      List<Message> history, {
      int contextLength = 1048576,
      int? cap,
    }) {
      final ids = _ids(
        [...history, _placeholder()],
        contextLength: contextLength,
        cap: cap,
      );
      expect(ids.first, 'sys');
      expect(ids.last, 'reply');
      return ids.sublist(1, ids.length - 1);
    }

    final toolHistory = [
      _user('u1'),
      ..._round('tc1'),
      ..._round('tc2', count: 2),
      _reply('a1'),
      _user('u2'),
    ];

    test('A: the placeholder takes no cap slot', () {
      final history = [
        _user('u1'),
        _reply('a1'),
        _user('u2'),
        _reply('a2'),
        _user('u3'),
      ];
      expect(sent(history, cap: 4), ['u2', 'a2', 'u3']);
    });

    for (final cap in [4, 8]) {
      test('B: tool traffic does not count towards a cap of $cap', () {
        expect(sent(toolHistory, cap: cap), toolHistory.map((m) => m.id));
      });
    }

    for (final calls in [2, 3]) {
      test('C/D: a follow-up with $calls calls keeps the question', () {
        final history = [
          _user('u0'),
          _reply('a0'),
          _user('u1'),
          ..._round('tc', count: calls),
        ];
        expect(sent(history, cap: 4), history.map((m) => m.id));
      });
    }

    final longHistory = [
      _user('u1'),
      _reply('a1'),
      _user('u2'),
      _reply('a2'),
      _user('u_long', 'x' * 50000),
    ];

    test('E: an over-budget new message is still sent', () {
      expect(sent(longHistory, contextLength: 16384), ['u_long']);
    });

    test("E': the same without a placeholder", () {
      expect(_ids(longHistory, contextLength: 16384), ['sys', 'u_long']);
    });

    test('a huge newest tool result is sent with its question and call', () {
      final history = [
        _user('u1'),
        _reply('a1'),
        _user('u2'),
        ..._round('tc', result: 'x' * 30000),
      ];
      expect(sent(history, contextLength: 4096), ['u2', 'tc', 'tc-t0']);
    });

    test('an over-budget current turn drops its oldest rounds only', () {
      final history = [
        _user('u1'),
        _reply('a1'),
        _user('u2'),
        for (final id in ['r1', 'r2', 'r3'])
          ..._round(id, count: 2, result: 'x' * 150),
      ];
      expect(sent(history, contextLength: 500), [
        'u2',
        for (final id in ['r2', 'r3']) ...[id, '$id-t0', '$id-t1'],
      ]);
    });

    test('an over-budget older tool turn is dropped whole', () {
      final history = [
        _user('u1'),
        ..._round('tc', result: 'x' * 30000),
        _reply('a1'),
        _user('u2'),
        _reply('a2'),
        _user('u3'),
      ];
      expect(sent(history, contextLength: 4096), ['u2', 'a2', 'u3']);
    });

    for (final content in ['Partial answer', '']) {
      test('Continue keeps the last assistant last ("$content")', () {
        final continued = _placeholder().copyWith(content: content);
        expect(_ids([_user('u1'), continued], cap: 1), ['sys', 'u1', 'reply']);
      });
    }

    test('without a user message, the same step rule applies', () {
      final history = [
        ..._round('r1', result: 'x' * 900),
        ..._round('r2', result: 'x' * 900),
      ];
      expect(sent(history, cap: 1), history.map((m) => m.id));
      expect(sent(history, contextLength: 500), ['r2', 'r2-t0']);
    });

    test('consecutive user messages are separate turns', () {
      final history = [_user('u1'), _user('u2')];
      expect(sent(history, cap: 1), ['u2']);
      expect(sent(history, cap: 2), ['u1', 'u2']);
    });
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
