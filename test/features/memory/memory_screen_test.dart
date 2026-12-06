import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/memory/views/memory_screen.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(body: MemoryScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _enterAndSave(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('memory_text_field')), text);
  await tester.tap(find.byKey(const ValueKey('memory_text_save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds, edits and deletes memories (#114)', (tester) async {
    final container = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('memory_add_button')));
    await tester.pumpAndSettle();
    await _enterAndSave(tester, '  I am vegetarian  ');

    var memories = container.read(settingsProvider).memories;
    expect(memories.single.text, 'I am vegetarian');
    expect(find.text('I am vegetarian'), findsOneWidget);

    await tester.tap(find.text('I am vegetarian'));
    await tester.pumpAndSettle();
    await _enterAndSave(tester, 'I am vegan');
    memories = container.read(settingsProvider).memories;
    expect(memories.single.text, 'I am vegan');

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).memories, isEmpty);
  });

  testWidgets('saves the profile and forgets everything', (tester) async {
    final container = await _pump(tester);
    expect(find.byKey(const ValueKey('memory_clear_button')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('memory_profile_card')));
    await tester.pumpAndSettle();
    await _enterAndSave(tester, 'My name is Sam.');
    expect(container.read(settingsProvider).memoryProfile, 'My name is Sam.');
    expect(find.text('My name is Sam.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('memory_clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_clear_confirm')));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).memoryProfile, isEmpty);
  });

  testWidgets('the switch turns memory off', (tester) async {
    final container = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('memory_enabled_switch')));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).memoryEnabled, isFalse);
  });
}
