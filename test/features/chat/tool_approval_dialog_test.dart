import 'dart:async';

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
  Future<ToolApprovalChoice? Function()> openDialog(
    WidgetTester tester, {
    Map<String, dynamic> arguments = const {'query': 'weather'},
    String? serverLabel,
    bool canAlwaysAccept = true,
    Future<void>? requestClosed,
    void Function()? onClosed,
  }) async {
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
                  builder: (_) => ToolApprovalDialog(
                    toolCall: ParsedToolCall(
                      id: 'call-1',
                      name: 'web.search',
                      arguments: arguments,
                    ),
                    serverLabel: serverLabel,
                    canAlwaysAccept: canAlwaysAccept,
                    requestClosed: requestClosed,
                  ),
                );
                onClosed?.call();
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

  testWidgets('the system Back gesture on the second step goes back a step', (
    tester,
  ) async {
    var closed = false;
    final choice = await openDialog(tester, onClosed: () => closed = true);

    await tap(tester, 'tool_approval_always');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Still open, on the first step, with the call unanswered.
    expect(closed, isFalse);
    expect(choice(), isNull);
    expect(find.byKey(const ValueKey('tool_approval_approve')), findsOneWidget);

    // On the first step Back closes the dialog without a choice.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(choice(), isNull);
  });

  testWidgets('closes unanswered when its request stops waiting', (
    tester,
  ) async {
    for (final onSecondStep in [false, true]) {
      final request = Completer<void>();
      var closed = false;
      final choice = await openDialog(
        tester,
        requestClosed: request.future,
        onClosed: () => closed = true,
      );
      if (onSecondStep) await tap(tester, 'tool_approval_always');

      request.complete();
      await tester.pumpAndSettle();

      expect(closed, isTrue, reason: 'second step: $onSecondStep');
      expect(choice(), isNull);
      expect(find.byType(ToolApprovalDialog), findsNothing);
      // Only the dialog closed, not the screen under it.
      expect(find.text('open'), findsOneWidget);
    }
  });

  testWidgets('an answered dialog is not closed a second time', (tester) async {
    final request = Completer<void>();
    final choice = await openDialog(tester, requestClosed: request.future);

    await tester.tap(find.byKey(const ValueKey('tool_approval_approve')));
    // The answer completes the request while the dialog is still animating
    // out. That must not pop the screen under it.
    request.complete();
    await tester.pumpAndSettle();

    expect(choice(), ToolApprovalChoice.once);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('names the MCP server the tool comes from', (tester) async {
    await openDialog(tester, serverLabel: 'Home tools');
    expect(find.text(l10n.tool_approval_server('Home tools')), findsOneWidget);

    await tap(tester, 'tool_approval_always');
    expect(
      find.textContaining(l10n.tool_always_accept_server_only('Home tools')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('offers no always accept when there is no tool to cover', (
    tester,
  ) async {
    final choice = await openDialog(tester, canAlwaysAccept: false);

    expect(find.byKey(const ValueKey('tool_approval_always')), findsNothing);
    await tap(tester, 'tool_approval_approve');
    expect(choice(), ToolApprovalChoice.once);
  });

  testWidgets('removes the dialog when another route is above it on close', (
    tester,
  ) async {
    final request = Completer<void>();
    var closed = false;
    final choice = await openDialog(
      tester,
      requestClosed: request.future,
      onClosed: () => closed = true,
    );

    final dialogContext = tester.element(find.byType(ToolApprovalDialog));
    Navigator.of(dialogContext).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('top route'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('top route'), findsOneWidget);

    request.complete();
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(choice(), isNull);
    expect(find.byType(ToolApprovalDialog), findsNothing);
    expect(find.text('top route'), findsOneWidget);

    await tester.tap(find.text('top route'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('huge arguments scroll vertically inside a bounded box', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bigArgs = {
      for (var i = 0; i < 60; i++) 'key_$i': 'value_${i}_${'x' * 40}',
    };
    await openDialog(tester, arguments: bigArgs);

    expect(tester.takeException(), isNull);
    final argsText = find.textContaining('key_0');
    final box = tester.getSize(
      find.ancestor(of: argsText, matching: find.byType(Container)).first,
    );
    expect(box.height, lessThanOrEqualTo(240));

    final choiceButton = find.byKey(const ValueKey('tool_approval_approve'));
    expect(choiceButton, findsOneWidget);
  });
}
