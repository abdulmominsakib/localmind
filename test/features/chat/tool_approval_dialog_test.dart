import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/data/tools/adapters/tool_transport_adapter.dart';
import 'package:localmind/features/chat/views/components/tool_approval_dialog.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  /// Opens the dialog and returns a reader for the choice it closed with.
  Future<ToolApprovalChoice? Function()> openDialog(WidgetTester tester) async {
    ToolApprovalChoice? choice;
    await tester.pumpWidget(
      ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                choice = await showShadDialog<ToolApprovalChoice>(
                  context: context,
                  builder: (_) => const ToolApprovalDialog(
                    toolCall: ParsedToolCall(
                      id: 'call-1',
                      name: 'web.search',
                      arguments: {'query': 'weather'},
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => choice;
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('both steps fit a phone screen', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await openDialog(tester);
    expect(tester.takeException(), isNull);

    await tap(tester, 'tool_approval_always');
    expect(tester.takeException(), isNull);
  });

  testWidgets('approve runs the call once', (tester) async {
    final choice = await openDialog(tester);
    expect(find.textContaining('web.search'), findsOneWidget);
    expect(find.textContaining('weather'), findsOneWidget);

    await tap(tester, 'tool_approval_approve');

    expect(choice(), ToolApprovalChoice.once);
  });

  testWidgets('reject rejects', (tester) async {
    final choice = await openDialog(tester);

    await tap(tester, 'tool_approval_reject');

    expect(choice(), ToolApprovalChoice.reject);
  });

  testWidgets('always accept asks where, then answers for the conversation', (
    tester,
  ) async {
    final choice = await openDialog(tester);

    await tap(tester, 'tool_approval_always');
    expect(choice(), isNull);
    expect(
      find.text(l10n.tool_always_accept_title('web.search')),
      findsOneWidget,
    );

    await tap(tester, 'tool_approval_always_conversation');

    expect(choice(), ToolApprovalChoice.alwaysInConversation);
  });

  testWidgets('always accept can apply to all conversations', (tester) async {
    final choice = await openDialog(tester);

    await tap(tester, 'tool_approval_always');
    await tap(tester, 'tool_approval_always_everywhere');

    expect(choice(), ToolApprovalChoice.alwaysEverywhere);
  });

  testWidgets('back returns to the first step without answering', (
    tester,
  ) async {
    final choice = await openDialog(tester);

    await tap(tester, 'tool_approval_always');
    await tap(tester, 'tool_approval_back');

    expect(choice(), isNull);
    expect(find.byKey(const ValueKey('tool_approval_approve')), findsOneWidget);
  });
}
