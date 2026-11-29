import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/onboarding/screens/onboarding_server_type_screen.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/views/add_server_screen.dart';
import 'package:localmind/features/servers/views/components/https_scheme_hint.dart';
import 'package:localmind/features/servers/views/components/server_type_selector.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget _wrapWithApp(Widget child) {
  return ProviderScope(
    child: ShadTheme(
      data: AppTheme.lightShadTheme,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void main() {
  testWidgets('shows OpenAI Compatible on the onboarding server picker', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithApp(const OnboardingServerTypeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('OpenAI Compatible'), findsWidgets);
    expect(find.text('Add more'), findsOneWidget);
    expect(find.text('on GitHub'), findsOneWidget);
  });

  testWidgets('does not reuse API keys when switching Standard Compute type', (
    tester,
  ) async {
    final server = Server(
      id: 'standard-compute',
      name: 'My cloud server',
      type: ServerType.standardCompute,
      host: '',
      port: 443,
      apiKey: 'standard-compute-test-key',
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(_wrapWithApp(AddServerScreen(editServer: server)));
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    final keyInput = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.obscureText,
    );

    Future<void> selectType(String label) async {
      final tile = find.descendant(
        of: find.byType(ServerTypeSelector),
        matching: find.text(label),
      );
      await tester.scrollUntilVisible(tile, -250, scrollable: scrollable);
      await Scrollable.ensureVisible(tester.element(tile), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tile.hitTestable());
      await tester.pumpAndSettle();
    }

    Future<void> showKeyInput() async {
      await tester.scrollUntilVisible(keyInput, 250, scrollable: scrollable);
      await Scrollable.ensureVisible(tester.element(keyInput), alignment: 0.5);
      await tester.pumpAndSettle();
    }

    await selectType('Standard Compute');
    await showKeyInput();
    expect(tester.widget<TextField>(keyInput).controller!.text, server.apiKey);

    await selectType('OpenRouter');
    await showKeyInput();
    expect(tester.widget<TextField>(keyInput).controller!.text, isEmpty);
    await tester.enterText(keyInput, 'other-provider-test-key');

    await selectType('Standard Compute');
    await showKeyInput();
    expect(tester.widget<TextField>(keyInput).controller!.text, isEmpty);
  });

  testWidgets('shows the HTTPS hint only for https hosts', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrapWithApp(Material(child: HttpsSchemeHint(controller: controller))),
    );

    expect(find.text('HTTPS requires SSL'), findsNothing);
    expect(find.text('Most local setups use http://'), findsNothing);

    controller.text = 'https://localhost:1234';
    await tester.pump();

    expect(find.text('HTTPS requires SSL'), findsOneWidget);
    expect(find.text('Most local setups use http://'), findsOneWidget);

    controller.text = 'http://localhost:1234';
    await tester.pump();

    expect(find.text('HTTPS requires SSL'), findsNothing);
    expect(find.text('Most local setups use http://'), findsNothing);
  });
}
