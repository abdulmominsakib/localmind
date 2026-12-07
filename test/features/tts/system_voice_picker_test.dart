import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/tts/views/components/system_voice_picker.dart';
import 'package:localmind/features/tts/data/system_voice.dart';
import 'package:localmind/features/tts/providers/system_voice_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<SystemVoice> voices,
) async {
  tester.view.physicalSize = const Size(700, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      systemVoiceLoaderProvider.overrideWithValue(() async {
        return voices;
      }),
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
          home: Scaffold(
            body: SingleChildScrollView(child: const SystemVoicePicker()),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  const samantha = SystemVoice(
    name: 'Samantha',
    locale: 'en-US',
    identifier: 'id.sam',
    quality: SystemVoiceQuality.enhanced,
  );
  const alex = SystemVoice(
    name: 'Alex',
    locale: 'en-US',
    identifier: 'id.alex',
  );
  const hans = SystemVoice(
    name: 'Hans',
    locale: 'de-DE',
    identifier: 'id.hans',
  );

  testWidgets('lists ranked voices, hides other languages until expanded', (
    tester,
  ) async {
    await _pump(tester, [alex, hans, samantha]);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Samantha'), findsOneWidget);
    expect(find.text('Enhanced'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Samantha')).dy,
      lessThan(tester.getTopLeft(find.text('Alex')).dy),
    );
    expect(find.text('Hans'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('systemVoiceShowAll')));
    await tester.pump();
    expect(find.text('Hans'), findsOneWidget);
  });

  testWidgets('selecting persists, Default clears', (tester) async {
    final container = await _pump(tester, [alex, samantha]);
    await tester.tap(find.byKey(const ValueKey('systemVoice:id.sam')));
    await tester.pump();
    expect(
      SystemVoiceRef.decode(
        container.read(settingsProvider).systemTtsVoice,
      )?.name,
      'Samantha',
    );
    await tester.tap(find.byKey(const ValueKey('systemVoice:default')));
    await tester.pump();
    expect(container.read(settingsProvider).systemTtsVoice, isNull);
  });

  testWidgets('hint card shows without high-quality voices', (tester) async {
    await _pump(tester, [alex]);
    expect(
      find.byKey(const ValueKey('betterVoicesHintAction')),
      findsOneWidget,
    );
    // The standalone link is not repeated while the hint card shows.
    expect(find.byKey(const ValueKey('systemVoiceGetBetter')), findsNothing);
    expect(find.text('Get better voices'), findsOneWidget);
  });

  testWidgets('hint card hidden when a good voice exists', (tester) async {
    await _pump(tester, [alex, samantha]);
    expect(find.byKey(const ValueKey('betterVoicesHintAction')), findsNothing);
    expect(find.byKey(const ValueKey('systemVoiceGetBetter')), findsOneWidget);
  });

  testWidgets('get better voices opens the steps sheet', (tester) async {
    await _pump(tester, [alex, samantha]);
    await tester.tap(find.byKey(const ValueKey('systemVoiceGetBetter')));
    await tester.pumpAndSettle();
    expect(find.text('Download better voices'), findsOneWidget);
    expect(find.textContaining('Spoken Content'), findsOneWidget);
  });

  test('system voice survives engine switch and JSON round-trip', () {
    const ref = SystemVoiceRef(name: 'Samantha', locale: 'en-US');
    final settings = AppSettings().copyWith(
      systemTtsVoice: ref.encode(),
      ttsEngine: EngineId.system,
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(SystemVoiceRef.decode(restored.systemTtsVoice), ref);
    expect(
      restored.copyWith(ttsEngine: EngineId.kokoro).systemTtsVoice,
      ref.encode(),
    );
    expect(AppSettings().systemTtsVoice, isNull);
    expect(AppSettings.fromMap({'systemTtsVoice': 5}).systemTtsVoice, isNull);
  });
}
