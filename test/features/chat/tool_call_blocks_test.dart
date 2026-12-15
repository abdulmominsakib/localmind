import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/views/components/chat_bubble/tool_bubble/tool_bubble.dart';
import 'package:localmind/features/chat/views/components/chat_bubble/tool_bubble/tool_timeline.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';

// Tool call blocks in a chat can start collapsed, like thinking blocks.

Widget _wrap(Widget child, {required AppSettings settings}) {
  return ProviderScope(
    overrides: [
      settingsProvider.overrideWith(() => _SettingsNotifier(settings)),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

class _SettingsNotifier extends SettingsNotifier {
  _SettingsNotifier(this._initial);

  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

final _collapsed = AppSettings(autoCollapseToolCalls: true);
final _expanded = AppSettings(autoCollapseToolCalls: false);

final _result = Message(
  id: 'tool-1',
  conversationId: 'chat',
  role: MessageRole.tool,
  content: 'Page text the tool returned',
  createdAt: DateTime.utc(2026, 12, 11),
  toolCallId: 'call_1797036894206_1_web.fetch.completed_completed',
);

ToolEvent _event(ToolEventStatus status, {String? error}) => ToolEvent(
  eventId: 'session_1_web.fetch.${status.name}',
  timestamp: DateTime.utc(2026, 12, 11),
  status: status,
  toolName: 'web.fetch',
  providerType: ToolProviderType.builtIn,
  arguments: const {'url': 'https://example.com'},
  result: status == ToolEventStatus.completed ? 'Page text' : null,
  error: error,
);

void main() {
  final header = find.byKey(const ValueKey('tool_bubble_header'));
  final timelineHeader = find.byKey(const ValueKey('tool_timeline_header'));

  group('ToolBubble', () {
    testWidgets('shows the result when tool calls are not collapsed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(ToolBubble(message: _result), settings: _expanded),
      );

      expect(find.text('Page text the tool returned'), findsOneWidget);
    });

    testWidgets('starts collapsed with the setting and opens on tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(ToolBubble(message: _result), settings: _collapsed),
      );

      expect(find.textContaining('web.fetch'), findsOneWidget);
      expect(find.text('Page text the tool returned'), findsNothing);

      await tester.tap(header);
      await tester.pump();
      expect(find.text('Page text the tool returned'), findsOneWidget);

      await tester.tap(header);
      await tester.pump();
      expect(find.text('Page text the tool returned'), findsNothing);
    });

    testWidgets('a long call id fits a narrow screen', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(ToolBubble(message: _result), settings: _expanded),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('ToolTimeline', () {
    testWidgets('lists the calls when tool calls are not collapsed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ToolTimeline(events: [_event(ToolEventStatus.completed)]),
          settings: _expanded,
        ),
      );

      expect(find.text('web.fetch'), findsOneWidget);
    });

    testWidgets('starts collapsed with the setting and opens on tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ToolTimeline(events: [_event(ToolEventStatus.completed)]),
          settings: _collapsed,
        ),
      );

      expect(find.text('1 action'), findsOneWidget);
      expect(find.text('web.fetch'), findsNothing);

      await tester.tap(timelineHeader);
      await tester.pump();
      expect(find.text('web.fetch'), findsOneWidget);
    });

    testWidgets('a failed call stays open', (tester) async {
      await tester.pumpWidget(
        _wrap(
          ToolTimeline(
            events: [_event(ToolEventStatus.failed, error: 'Timed out')],
          ),
          settings: _collapsed,
        ),
      );

      expect(find.text('web.fetch'), findsOneWidget);
    });

    testWidgets(
      'expands when updated with a newly failed event and stays open when user expanded',
      (tester) async {
        final completed = _event(ToolEventStatus.completed);
        await tester.pumpWidget(
          _wrap(ToolTimeline(events: [completed]), settings: _collapsed),
        );
        expect(find.text('web.fetch'), findsNothing);

        final failed = ToolEvent(
          eventId: 'session_2_web.search.failed',
          timestamp: DateTime.utc(2026, 12, 11),
          status: ToolEventStatus.failed,
          toolName: 'web.search',
          providerType: ToolProviderType.builtIn,
          error: 'Network error',
        );
        await tester.pumpWidget(
          _wrap(
            ToolTimeline(events: [completed, failed]),
            settings: _collapsed,
          ),
        );
        expect(find.text('web.search'), findsOneWidget);

        // User-expanded timeline stays open across updates.
        await tester.pumpWidget(
          _wrap(
            ToolTimeline(
              key: const ValueKey('user_expanded_timeline'),
              events: [completed],
            ),
            settings: _collapsed,
          ),
        );
        await tester.tap(timelineHeader);
        await tester.pump();
        expect(find.text('web.fetch'), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            ToolTimeline(
              key: const ValueKey('user_expanded_timeline'),
              events: [completed, completed],
            ),
            settings: _collapsed,
          ),
        );
        expect(find.text('web.fetch'), findsOneWidget);
      },
    );
  });

  test('the setting round-trips and is off for older saved settings', () {
    expect(
      AppSettings.fromMap(_collapsed.toMap()).autoCollapseToolCalls,
      isTrue,
    );
    expect(
      AppSettings.fromMap(const <String, dynamic>{}).autoCollapseToolCalls,
      isFalse,
    );
  });
}
