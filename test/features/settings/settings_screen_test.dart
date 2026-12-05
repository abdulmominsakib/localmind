import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/personas/data/models/persona.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/views/settings_screen.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoServers extends ServersNotifier {
  @override
  Future<List<Server>> build() async => const [];
}

class _NoPersonas extends PersonasNotifier {
  @override
  Future<List<Persona>> build() async => const [];
}

Future<ProviderContainer> _pump(WidgetTester tester) async {
  // The test font draws every glyph a full em wide; give rows room.
  tester.view.physicalSize = const Size(700, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      packageInfoProvider.overrideWith(
        (ref) async => PackageInfo(
          appName: 'LocalMind',
          packageName: 'test',
          version: '1.0.0',
          buildNumber: '1',
        ),
      ),
      serversProvider.overrideWith(_NoServers.new),
      personasNotifierProvider.overrideWith(_NoPersonas.new),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SettingsViews()),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

Future<void> _openGeneral(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('settings_category_general')));
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const ValueKey('settings_search')), query);
  await tester.pump();
}

void main() {
  testWidgets('the main list shows categories, not individual settings', (
    tester,
  ) async {
    await _pump(tester);
    for (final id in [
      'general',
      'chat',
      'memory',
      'voice',
      'models',
      'on_device',
      'data',
      'about',
    ]) {
      expect(find.byKey(ValueKey('settings_category_$id')), findsOneWidget);
    }
    expect(find.text('Haptic Feedback'), findsNothing);
    // The About row shows the app version.
    expect(find.text('1.0.0'), findsOneWidget);
  });

  testWidgets('search keeps matching rows and hides the rest', (tester) async {
    await _pump(tester);
    await _search(tester, 'haptic');
    expect(find.text('Haptic Feedback'), findsOneWidget);
    expect(find.text('Streaming Responses'), findsNothing);
    expect(find.text('Language'), findsNothing);
  });

  testWidgets('search finds settings on any page directly', (tester) async {
    await _pump(tester);
    await _search(tester, 'temperature');
    expect(find.text('Send temperature'), findsOneWidget);
    expect(find.text('Haptic Feedback'), findsNothing);
  });

  testWidgets('search finds the Memory page', (tester) async {
    await _pump(tester);
    await _search(tester, 'memory');
    expect(find.byKey(const ValueKey('settings_category_memory')), findsOne);
  });

  testWidgets('a search with no matches says so', (tester) async {
    await _pump(tester);
    await _search(tester, 'zzqxv');
    expect(find.byKey(const ValueKey('settings_search_empty')), findsOne);
    expect(find.text('No results found'), findsOneWidget);
  });

  testWidgets('the AI user message option lives on the Chat page', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('settings_category_chat')));
    await tester.pumpAndSettle();
    final option = find.text('AI user message (hold send)');
    await tester.scrollUntilVisible(option, 200);
    expect(option, findsOneWidget);
  });

  testWidgets('the theme control switches the app theme', (tester) async {
    final container = await _pump(tester);
    await _openGeneral(tester);
    await tester.tap(find.text('Dark').first);
    await tester.pump();
    expect(container.read(themeModeProvider), AppThemeType.dark);
  });

  for (final (code, name) in [('pl', 'Polski'), ('vi', 'Tiếng Việt')]) {
    testWidgets('the language dropdown saves $name', (tester) async {
      final container = await _pump(tester);
      await _openGeneral(tester);
      final language = find.byWidgetPredicate(
        (widget) =>
            widget is DropdownButton<String?> &&
            widget.items!.any((item) => item.value == code),
      );

      await tester.tap(language);
      await tester.pumpAndSettle();
      final option = find.text(name).last;
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).localeCode, code);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getString('appSettings'), contains('"localeCode":"$code"'));
    });
  }

  testWidgets('switch rows toggle from anywhere on the row', (tester) async {
    final container = await _pump(tester);
    await _openGeneral(tester);
    final before = container.read(settingsProvider).hapticFeedbackEnabled;
    await tester.tap(find.text('Haptic Feedback'));
    await tester.pump();
    expect(container.read(settingsProvider).hapticFeedbackEnabled, !before);
  });
}
