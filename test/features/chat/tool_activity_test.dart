import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/providers/chat_notifier.dart';
import 'package:localmind/features/chat/utils/tool_activity.dart';
import 'package:localmind/features/chat/views/components/chat_bubble/tool_bubble/tool_activity_list.dart';
import 'package:localmind/features/chat/views/components/message_actions_sheet.dart';
import 'package:localmind/features/chat/views/components/message_list/message_list.dart';
import 'package:localmind/features/saved_messages/providers/saved_message_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/tts/providers/tts_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';

// A reply's working turns shown as one list of steps.

Message _message(
  String id,
  MessageRole role,
  String content, {
  String? reasoning,
  List<ToolCallData>? toolCalls,
  List<ToolEvent>? toolEvents,
  String? toolCallId,
  String? variantGroupId,
  int variantIndex = 0,
  bool isActiveVariant = true,
}) => Message(
  id: id,
  conversationId: 'chat',
  role: role,
  content: content,
  createdAt: DateTime.utc(2026, 12, 11),
  reasoningContent: reasoning,
  toolCalls: toolCalls,
  toolEvents: toolEvents,
  toolCallId: toolCallId,
  variantGroupId: variantGroupId,
  variantIndex: variantIndex,
  isActiveVariant: isActiveVariant,
);

ToolEvent _event(String call, ToolEventStatus status, {String? result}) =>
    ToolEvent(
      eventId: '$call.${status.name}',
      timestamp: DateTime.utc(2026, 12, 11),
      status: status,
      toolName: call.split('_').last,
      providerType: ToolProviderType.builtIn,
      arguments: const {'query': 'weather in Paris'},
      result: result,
    );

/// An assistant turn that called `web.search` and has its result.
Message _searchTurn(String id, {String text = '', String? reasoning}) =>
    _message(
      id,
      MessageRole.assistant,
      text,
      reasoning: reasoning,
      toolCalls: [
        ToolCallData(
          id: 'call_$id',
          toolName: 'web.search',
          arguments: const {'query': 'weather in Paris'},
          result: 'Sunny, 21 degrees',
        ),
      ],
      toolEvents: [
        _event('s_1_web.search', ToolEventStatus.running),
        _event(
          's_1_web.search',
          ToolEventStatus.completed,
          result: 'Sunny, 21 degrees',
        ),
      ],
    );

Message _result(String id, String callId) =>
    _message(id, MessageRole.tool, 'Sunny, 21 degrees', toolCallId: callId);

void main() {
  final user = _message('u1', MessageRole.user, 'What is the weather?');
  final answer = _message('a3', MessageRole.assistant, 'It is sunny.');

  group('groupToolActivity', () {
    List<String> shape(List<ChatListItem> items) => [
      for (final item in items)
        item.steps != null
            ? 'steps(${item.steps!.map((m) => m.id).join(',')})'
            : item.message!.id,
    ];

    test('puts the working turns of a reply in one item', () {
      final items = groupToolActivity([
        user,
        _searchTurn('a1'),
        _result('t1', 'call_a1'),
        _searchTurn('a2'),
        _result('t2', 'call_a2'),
        answer,
      ]);

      expect(shape(items), ['u1', 'steps(a1,t1,a2,t2)', 'a3']);
    });

    test('leaves a chat without tool calls as it is', () {
      expect(shape(groupToolActivity([user, answer])), ['u1', 'a3']);
    });

    test('a reply that ended on a tool call keeps its bubbles', () {
      final items = groupToolActivity([
        user,
        _searchTurn('a1'),
        _result('t1', 'call_a1'),
      ]);

      expect(shape(items), ['u1', 'a1', 't1']);
    });

    test('and keeps them once the user has written after it', () {
      final items = groupToolActivity([
        user,
        _searchTurn('a1'),
        _result('t1', 'call_a1'),
        _message('u2', MessageRole.user, 'And tomorrow?'),
        _searchTurn('a2'),
        _result('t2', 'call_a2'),
        answer,
      ]);

      expect(shape(items), ['u1', 'a1', 't1', 'u2', 'steps(a2,t2)', 'a3']);
    });

    test('a call that is running is a step already', () {
      final running = _message(
        'a1',
        MessageRole.assistant,
        'Let me look.',
        toolEvents: [_event('s_1_web.search', ToolEventStatus.running)],
      );

      expect(shape(groupToolActivity([user, running], liveMessageId: 'a1')), [
        'u1',
        'steps(a1)',
      ]);
      // The same message once the reply is over, with no result: a failed
      // call, shown as a normal bubble.
      expect(shape(groupToolActivity([user, running])), ['u1', 'a1']);
    });

    test('the thinking of the turn after the steps joins them', () {
      final thoughtful = _message(
        'a3',
        MessageRole.assistant,
        'It is sunny.',
        reasoning: 'The search says sunny.',
      );
      final items = groupToolActivity([
        user,
        _searchTurn('a1'),
        _result('t1', 'call_a1'),
        thoughtful,
      ]);

      expect(shape(items), ['u1', 'steps(a1,t1)', 'a3']);
      expect(items[1].continuation?.id, 'a3');
      expect(items[2].reasoningInSteps, isTrue);
      expect(items[0].reasoningInSteps, isFalse);
    });

    test('thinking with no answer stays in its own bubble', () {
      final onlyThinking = _message(
        'a3',
        MessageRole.assistant,
        '',
        reasoning: 'The answer lived inside the thinking block',
      );
      final turns = [user, _searchTurn('a1'), _result('t1', 'call_a1')];

      final finished = groupToolActivity([...turns, onlyThinking]);
      expect(finished[1].continuation, isNull);
      expect(finished[2].reasoningInSteps, isFalse);

      // While it is still being written it is a step, shown as active.
      final live = groupToolActivity([
        ...turns,
        onlyThinking,
      ], liveMessageId: 'a3');
      expect(live[1].continuation?.id, 'a3');
      expect(live[2].reasoningInSteps, isTrue);
      final last = toolActivitySteps(
        live[1].steps!,
        continuation: live[1].continuation,
        liveMessageId: 'a3',
      ).last;
      expect(last, isA<ThinkingStep>());
      expect((last as ThinkingStep).isActive, isTrue);
    });

    test('the turn that is still being written stays a bubble', () {
      final writing = _message('a2', MessageRole.assistant, 'It is');
      final items = groupToolActivity([
        user,
        _searchTurn('a1'),
        _result('t1', 'call_a1'),
        writing,
      ], liveMessageId: 'a2');

      expect(shape(items), ['u1', 'steps(a1,t1)', 'a2']);
    });
  });

  group('toolActivitySteps', () {
    test('lists thinking, text and calls in the order they happened', () {
      final steps = toolActivitySteps([
        _searchTurn('a1', text: 'Let me look.', reasoning: 'I should search.'),
        _result('t1', 'call_a1'),
        _searchTurn('a2'),
        _result('t2', 'call_a2'),
      ]);

      expect(steps.map((s) => s.runtimeType), [
        ThinkingStep,
        TextStep,
        ToolCallStep,
        ToolCallStep,
      ]);
      final call = (steps[2] as ToolCallStep).call;
      expect(call.toolName, 'web.search');
      expect(call.status, ToolEventStatus.completed);
      expect(call.result, 'Sunny, 21 degrees');
      expect(steps.map((s) => s.id).toSet(), hasLength(4));
    });

    test('uses the saved calls when a turn has no events', () {
      final turn = _message(
        'a1',
        MessageRole.assistant,
        '',
        toolCalls: [
          ToolCallData(
            id: 'call_1',
            toolName: 'calc.add',
            arguments: const {'a': 1, 'b': 2},
            result: '3',
          ),
        ],
      );

      final call = (toolActivitySteps([turn]).single as ToolCallStep).call;
      expect(call.toolName, 'calc.add');
      expect(call.result, '3');
      expect(call.status, ToolEventStatus.completed);
    });

    test('shows a result whose call is not among the turns', () {
      final steps = toolActivitySteps([_result('t9', 'call_lost')]);

      expect((steps.single as ToolCallStep).call.result, 'Sunny, 21 degrees');
    });
  });

  test('toolArgumentsPreview is the argument values on one line', () {
    expect(toolArgumentsPreview(null), '');
    expect(toolArgumentsPreview(const {}), '');
    expect(
      toolArgumentsPreview(const {'query': 'weather\n in Paris', 'count': 5}),
      'weather in Paris, 5',
    );
  });

  group('ToolActivityList', () {
    Future<void> pump(
      WidgetTester tester,
      List<Message> turns, {
      Message? continuation,
      String? liveMessageId,
      List<Message> allMessages = const [],
      void Function(String messageId, int direction)? onCycleVariant,
      void Function(Message turn)? onTurnActions,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ToolActivityList(
                turns: turns,
                continuation: continuation,
                liveMessageId: liveMessageId,
                allMessages: allMessages,
                onCycleVariant: onCycleVariant,
                onTurnActions: onTurnActions,
              ),
            ),
          ),
        ),
      );
    }

    final l10n = lookupAppLocalizations(const Locale('en'));

    testWidgets('shows one line per step and no details', (tester) async {
      await pump(tester, [
        _searchTurn('a1', text: 'Let me look.', reasoning: 'I should search.'),
        _result('t1', 'call_a1'),
      ]);

      expect(find.text(l10n.thinking), findsOneWidget);
      expect(find.textContaining('Let me look.'), findsOneWidget);
      expect(find.textContaining('web.search'), findsOneWidget);
      expect(find.textContaining('weather in Paris'), findsOneWidget);
      expect(find.textContaining('I should search.'), findsNothing);
      expect(find.textContaining('Sunny, 21 degrees'), findsNothing);
    });

    testWidgets('tapping a step opens and closes its details', (tester) async {
      await pump(tester, [
        _searchTurn('a1', reasoning: 'I should search.'),
        _result('t1', 'call_a1'),
      ]);
      final thinking = find.byKey(
        const ValueKey('tool_activity_step_a1:thinking'),
      );
      final call = find.byKey(
        const ValueKey('tool_activity_step_a1:s_1_web.search'),
      );

      await tester.tap(call);
      await tester.pump();
      expect(find.textContaining('Sunny, 21 degrees'), findsOneWidget);
      expect(find.textContaining('I should search.'), findsNothing);

      await tester.tap(thinking);
      await tester.pump();
      expect(find.textContaining('I should search.'), findsOneWidget);

      await tester.tap(call);
      await tester.pump();
      expect(find.textContaining('Sunny, 21 degrees'), findsNothing);
    });

    testWidgets('a call that is running says so', (tester) async {
      await pump(tester, [
        _message(
          'a1',
          MessageRole.assistant,
          '',
          toolEvents: [_event('s_1_web.search', ToolEventStatus.running)],
        ),
      ]);

      expect(find.textContaining(l10n.tool_status_running), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('a long press on a step opens the actions of its turn', (
      tester,
    ) async {
      final opened = <String>[];
      final first = _searchTurn(
        'a1',
        text: 'Let me look.',
        reasoning: 'I should search.',
      );
      final second = _searchTurn('a2');
      final last = _message(
        'a3',
        MessageRole.assistant,
        'It is sunny.',
        reasoning: 'Now I know.',
      );
      await pump(
        tester,
        [first, _result('t1', 'call_a1'), second, _result('t2', 'call_a2')],
        continuation: last,
        onTurnActions: (turn) => opened.add(turn.id),
      );

      for (final step in [
        'a1:thinking',
        'a1:text',
        'a1:s_1_web.search',
        'a2:s_1_web.search',
        // The turn after the steps has its own bubble and actions.
        'a3:thinking',
      ]) {
        await tester.longPress(
          find.byKey(ValueKey('tool_activity_step_$step')),
        );
        await tester.pump();
      }

      expect(opened, ['a1', 'a1', 'a1', 'a2']);
    });

    testWidgets('a turn with other versions gets the version switcher', (
      tester,
    ) async {
      final cycled = <(String, int)>[];
      final older = _message(
        'a0',
        MessageRole.assistant,
        'It is cloudy.',
        variantGroupId: 'reply',
        isActiveVariant: false,
      );
      final current = _searchTurn('a1').copyWith(
        variantGroupId: 'reply',
        variantIndex: 1,
        isActiveVariant: true,
      );
      await pump(
        tester,
        [current, _result('t1', 'call_a1')],
        allMessages: [user, older, current, _result('t1', 'call_a1'), answer],
        onCycleVariant: (id, direction) => cycled.add((id, direction)),
      );

      expect(find.text('2 / 2'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('tool_activity_versions')),
          matching: find.byType(IconButton).first,
        ),
      );
      expect(cycled, [('a1', -1)]);
    });

    testWidgets('no switcher for a turn with one version', (tester) async {
      final turn = _searchTurn('a1');
      await pump(
        tester,
        [turn, _result('t1', 'call_a1')],
        allMessages: [user, turn, _result('t1', 'call_a1'), answer],
        onCycleVariant: (_, _) {},
      );

      expect(
        find.byKey(const ValueKey('tool_activity_versions')),
        findsNothing,
      );
    });

    testWidgets('two results of one turn are not two versions', (tester) async {
      final turn = _searchTurn('a1');
      // Saved the way the app saves them: same group, same parent.
      final results = [
        for (final id in ['t1', 't2'])
          _result(
            id,
            'call_a1',
          ).copyWith(variantGroupId: 'reply', parentMessageId: 'a1'),
      ];
      await pump(
        tester,
        [turn, ...results],
        allMessages: [user, turn, ...results, answer],
        onCycleVariant: (_, _) {},
      );

      expect(
        find.byKey(const ValueKey('tool_activity_versions')),
        findsNothing,
      );
    });

    testWidgets(
      'keeps the version switcher on earlier replies while another streams',
      (tester) async {
        final older = _message(
          'a0',
          MessageRole.assistant,
          'It is cloudy.',
          variantGroupId: 'reply',
          isActiveVariant: false,
        );
        final current = _searchTurn('a1').copyWith(
          variantGroupId: 'reply',
          variantIndex: 1,
          isActiveVariant: true,
        );
        final continuation = _message('a3', MessageRole.assistant, 'Sunny.');
        final all = [
          user,
          older,
          current,
          _result('t1', 'call_a1'),
          continuation,
        ];

        await pump(
          tester,
          [current, _result('t1', 'call_a1')],
          continuation: continuation,
          liveMessageId: 'later_streaming_msg',
          allMessages: all,
          onCycleVariant: (_, _) {},
        );
        expect(
          find.byKey(const ValueKey('tool_activity_versions')),
          findsOneWidget,
        );

        await pump(
          tester,
          [current, _result('t1', 'call_a1')],
          continuation: continuation,
          liveMessageId: 'a3',
          allMessages: all,
          onCycleVariant: (_, _) {},
        );
        expect(
          find.byKey(const ValueKey('tool_activity_versions')),
          findsNothing,
        );

        await pump(
          tester,
          [current, _result('t1', 'call_a1')],
          continuation: continuation,
          liveMessageId: 'a1',
          allMessages: all,
          onCycleVariant: (_, _) {},
        );
        expect(
          find.byKey(const ValueKey('tool_activity_versions')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'hides expand chevron and skips empty box when call has no details',
      (tester) async {
        final emptyCallTurn = _message(
          'a1',
          MessageRole.assistant,
          '',
          toolCalls: [
            ToolCallData(
              id: 'call_empty',
              toolName: 'ping',
              arguments: const {},
            ),
          ],
          toolEvents: [
            ToolEvent(
              eventId: 's_1_ping.completed',
              timestamp: DateTime.utc(2026, 12, 11),
              status: ToolEventStatus.completed,
              toolName: 'ping',
              providerType: ToolProviderType.builtIn,
            ),
          ],
        );

        await pump(tester, [emptyCallTurn]);

        final step = find.byKey(
          const ValueKey('tool_activity_step_a1:s_1_ping'),
        );
        expect(step, findsOneWidget);
        expect(
          find.descendant(
            of: step,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is HugeIcon &&
                  (widget.icon == HugeIcons.strokeRoundedArrowDown01 ||
                      widget.icon == HugeIcons.strokeRoundedArrowUp01),
            ),
          ),
          findsNothing,
        );

        await tester.tap(step);
        await tester.pump();

        expect(find.byType(SelectableText), findsNothing);
      },
    );

    testWidgets(
      'long-pressing an intermediate step in MessageList omits delete and branch',
      (tester) async {
        final intermediate = _searchTurn('a1', text: 'Checking weather...');
        final toolResult = _result('t1', 'call_a1');
        final messages = [user, intermediate, toolResult, answer];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              chatProvider.overrideWith(_StubChatNotifier.new),
              settingsProvider.overrideWith(
                () => _StubSettingsNotifier(
                  AppSettings(autoCollapseToolCalls: true),
                ),
              ),
              ttsProvider.overrideWith(_StubTtsNotifier.new),
              isMessageSavedProvider.overrideWith((ref, id) => false),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: MessageList(
                  scrollController: ScrollController(),
                  messages: messages,
                  allMessages: messages,
                  isStreaming: false,
                  onRetry: (_) {},
                  onDelete: (_) {},
                  onEdit: (_, _) {},
                  onEditAssistant: (_, _) {},
                  onBranch: (_) {},
                  onContinue: (_) {},
                  onCycleVariant: (_, _) {},
                  onModelPicker: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.longPress(
          find.byKey(const ValueKey('tool_activity_step_a1:text')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MessageActionsSheet), findsOneWidget);
        expect(find.text(l10n.copy), findsOneWidget);
        expect(find.text(l10n.delete), findsNothing);
        expect(find.text(l10n.branch_chat), findsNothing);
      },
    );
  });
}

class _StubChatNotifier extends ChatNotifier {
  @override
  ChatState build() => const ChatState();
}

class _StubSettingsNotifier extends SettingsNotifier {
  _StubSettingsNotifier(this._initial);
  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _StubTtsNotifier extends TtsNotifier {
  @override
  TtsState build() => const TtsState();
}
