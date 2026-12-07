import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/tts/providers/tts_engine_providers.dart';
import 'package:localmind/features/tts/views/tts_model_manager_screen.dart';

import 'tts_test_harness.dart';

const _screen = Scaffold(body: TtsModelManagerScreen());

Finder _row(EngineId engine) =>
    find.byKey(ValueKey('engineRow:${engine.name}'));

void main() {
  testWidgets('lists engines in a fixed order with the recommended badge', (
    tester,
  ) async {
    await pumpTts(tester, _screen);

    final order = [
      EngineId.kokoro,
      EngineId.system,
      EngineId.kitten,
      EngineId.piper,
    ];
    final tops = [for (final e in order) tester.getTopLeft(_row(e)).dy];
    expect(tops, [...tops]..sort());
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Built-in · no download'), findsOneWidget);
    expect(find.text('Smallest'), findsOneWidget);
    // System shows "Built in", never "0 MB".
    expect(find.text('Built in'), findsOneWidget);
    expect(find.textContaining('0 voices'), findsNothing);
    expect(find.textContaining('RAM'), findsNothing);
    // The active engine is visible in the Now speaking card.
    expect(find.text('Now speaking'), findsOneWidget);
    expect(find.text('Device default'), findsOneWidget);
  });

  testWidgets('selecting an installed engine updates the settings', (
    tester,
  ) async {
    final h = await pumpTts(tester, _screen, kokoroInstalled: true);
    expect(h.container.read(settingsProvider).ttsEngine, EngineId.system);

    await tester.tap(_row(EngineId.kokoro));
    await tester.pumpAndSettle();

    expect(h.container.read(settingsProvider).ttsEngine, EngineId.kokoro);
    // Its voice picker opens, and the Now speaking card follows.
    expect(find.byKey(const ValueKey('voiceTile:af_bella')), findsOneWidget);
    expect(find.text('Default'), findsWidgets);
    // The accent is a subtitle, not part of the name.
    expect(find.text('US English'), findsWidgets);
    expect(find.text('UK English'), findsWidgets);
    expect(find.text('Bella (US)'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('voiceTile:af_bella')));
    await tester.pumpAndSettle();
    expect(h.container.read(settingsProvider).ttsVoiceId, 'af_bella');
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('nowSpeakingVoice'))).data,
      'Bella',
    );
  });

  testWidgets('an uninstalled engine opens with Install and is not selected', (
    tester,
  ) async {
    final h = await pumpTts(tester, _screen);

    await tester.tap(_row(EngineId.kitten));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('engineInstall')), findsOneWidget);
    expect(find.textContaining('Install'), findsWidgets);
    expect(h.container.read(settingsProvider).ttsEngine, EngineId.system);

    // Only one row is open at a time.
    await tester.tap(_row(EngineId.piper));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engineInstall')), findsOneWidget);
  });

  testWidgets('voice tiles and preview buttons meet touch target sizes', (
    tester,
  ) async {
    await pumpTts(tester, _screen, kokoroInstalled: true);
    await tester.tap(_row(EngineId.kokoro));
    await tester.pumpAndSettle();

    final tile = tester.getSize(find.byKey(const ValueKey('voiceTile:af_sky')));
    expect(tile.height, greaterThanOrEqualTo(48));
    final play = tester.getSize(
      find.byKey(const ValueKey('voicePreview:af_sky')),
    );
    expect(play.width, greaterThanOrEqualTo(44));
    expect(play.height, greaterThanOrEqualTo(44));
    // Two columns: Bella and Nicole sit side by side.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('voiceTile:af'))).dy,
      tester.getTopLeft(find.byKey(const ValueKey('voiceTile:af_bella'))).dy,
    );
  });

  testWidgets('Preview speaks the sample and toggles to Stop', (tester) async {
    final h = await pumpTts(tester, _screen);

    await tester.tap(find.byKey(const ValueKey('nowSpeakingPreview')));
    await tester.pumpAndSettle();
    expect(h.tts.spoken, hasLength(1));
    expect(find.text('Stop'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nowSpeakingPreview')));
    await tester.pumpAndSettle();
    expect(h.tts.stops, 1);
    expect(find.text('Preview'), findsOneWidget);
  });

  testWidgets('speed lives on this screen', (tester) async {
    final h = await pumpTts(tester, _screen);
    final slider = find.byKey(const ValueKey('ttsSpeedSlider'));
    await tester.drag(slider, const Offset(120, 0));
    await tester.pump();
    expect(h.container.read(settingsProvider).ttsSpeed, greaterThan(1.0));
  });

  testWidgets('custom text is behind an expander', (tester) async {
    final h = await pumpTts(tester, _screen);
    expect(find.byKey(const ValueKey('customTextField')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('customTextToggle')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('customTextField')),
      'Hello there',
    );
    await tester.tap(find.byKey(const ValueKey('customTextSpeak')));
    await tester.pumpAndSettle();
    expect(h.tts.spoken, ['Hello there']);
  });

  testWidgets('shows a back button when pushed and a menu when a root', (
    tester,
  ) async {
    await pumpTts(tester, _screen);
    expect(find.byKey(const ValueKey('ttsMenuButton')), findsOneWidget);
    expect(find.byKey(const ValueKey('ttsBackButton')), findsNothing);
  });

  testWidgets('pushed on top of another page, the header goes back', (
    tester,
  ) async {
    await pumpTts(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => _screen)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ttsBackButton')), findsOneWidget);
    expect(find.byKey(const ValueKey('ttsMenuButton')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('ttsBackButton')));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  group('after a download finishes', () {
    testWidgets('Device voices hands over to the new engine', (tester) async {
      final h = await pumpTts(tester, _screen);
      h.container
          .read(ttsEngineControllerProvider.notifier)
          .applyInstallResult(EngineId.kokoro, installed: true);
      await tester.pumpAndSettle();
      expect(h.container.read(settingsProvider).ttsEngine, EngineId.kokoro);
    });

    testWidgets('another engine stays active and offers "Use now"', (
      tester,
    ) async {
      final h = await pumpTts(tester, _screen, kokoroInstalled: true);
      h.container.read(settingsProvider.notifier).setTtsEngine(EngineId.kitten);
      final controller = h.container.read(ttsEngineControllerProvider.notifier);
      controller.applyInstallResult(EngineId.kokoro, installed: true);
      await tester.pumpAndSettle();
      expect(h.container.read(settingsProvider).ttsEngine, EngineId.kitten);

      // Open Kokoro without selecting it by checking the offer on state.
      expect(
        h.container.read(ttsEngineControllerProvider).offerEngine,
        EngineId.kokoro,
      );
      controller.useEngine(EngineId.kokoro);
      await tester.pumpAndSettle();
      expect(h.container.read(settingsProvider).ttsEngine, EngineId.kokoro);
      expect(h.container.read(ttsEngineControllerProvider).offerEngine, isNull);
    });

    testWidgets('a failed download changes nothing', (tester) async {
      final h = await pumpTts(tester, _screen);
      h.container
          .read(ttsEngineControllerProvider.notifier)
          .applyInstallResult(EngineId.kokoro, installed: false);
      expect(h.container.read(settingsProvider).ttsEngine, EngineId.system);
    });
  });

  testWidgets('delete is behind the overflow menu and confirms first', (
    tester,
  ) async {
    await pumpTts(tester, _screen, kokoroInstalled: true);
    await tester.tap(_row(EngineId.kokoro));
    await tester.pumpAndSettle();
    expect(find.text('Delete Kokoro'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('engineOverflowMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Kokoro'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Model'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Model'), findsNothing);
  });
}
