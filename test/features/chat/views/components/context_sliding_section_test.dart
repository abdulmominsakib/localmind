import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/views/components/context_sliding_section.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('toggles context shifting and selects history limit chips', (
    tester,
  ) async {
    var enabled = true;
    int? historyLimit;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => ShadTheme(
          data: AppTheme.lightShadTheme,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: ContextSlidingSection(
                  enabled: enabled,
                  historyLimit: historyLimit,
                  isDark: false,
                  onEnabledChanged: (v) => setState(() => enabled = v),
                  onHistoryLimitChanged: (v) =>
                      setState(() => historyLimit = v),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Context shifting'), findsOneWidget);
    expect(find.byKey(const ValueKey('context_history_limit_4')), findsOne);

    await tester.tap(find.byKey(const ValueKey('context_history_limit_4')));
    await tester.pumpAndSettle();
    expect(historyLimit, 4);

    await tester.tap(find.byKey(const ValueKey('context_sliding_switch')));
    await tester.pumpAndSettle();
    expect(enabled, isFalse);
    expect(find.byKey(const ValueKey('context_history_limit_4')), findsNothing);
  });
}
