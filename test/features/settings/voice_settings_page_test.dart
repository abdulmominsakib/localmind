import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/settings/views/voice_settings_page.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(700, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const VoiceSettingsPage()),
      GoRoute(
        path: AppRoutes.ttsModels,
        builder: (_, _) => const Scaffold(body: Text('voice screen')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('shows one summary row that opens the Voice screen', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('voiceSummaryRow')), findsOneWidget);
    expect(find.text('Device voices · Device default'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('voiceSummaryRow')));
    await tester.pumpAndSettle();
    expect(find.text('voice screen'), findsOneWidget);
  });

  testWidgets('the summary follows the chosen engine and voice', (
    tester,
  ) async {
    final container = await _pump(tester);
    container.read(settingsProvider.notifier).setTtsEngine(EngineId.kokoro);
    container.read(settingsProvider.notifier).setTtsVoiceId('af_bella');
    await tester.pumpAndSettle();
    expect(find.text('Kokoro · Bella'), findsOneWidget);
  });

  testWidgets('engine, voice and speed controls moved to the Voice screen', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('TTS Engine'), findsNothing);
    expect(find.text('TTS Speed'), findsNothing);
    expect(find.text('Manage TTS Models'), findsNothing);
    expect(find.text('Process markdown for speech'), findsOneWidget);
    expect(find.text('Skip interval'), findsOneWidget);
  });
}
