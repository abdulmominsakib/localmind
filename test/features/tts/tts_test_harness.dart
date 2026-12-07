import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/tts/data/piper_tts_model.dart';
import 'package:localmind/features/tts/data/system_voice.dart';
import 'package:localmind/features/tts/providers/system_voice_providers.dart';
import 'package:localmind/features/tts/providers/tts_model_providers.dart';
import 'package:localmind/features/tts/providers/tts_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePlayer extends Fake implements AudioPlayer {
  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();
  @override
  Stream<PlaybackEvent> get playbackEventStream => const Stream.empty();
  @override
  Stream<int?> get currentIndexStream => const Stream.empty();
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Stream<Duration?> get durationStream => const Stream.empty();
  @override
  Future<void> dispose() async {}
}

/// Records what the screen asks to speak instead of playing audio.
class FakeTts extends TtsNotifier {
  FakeTts() : super(player: FakePlayer());

  final spoken = <String>[];
  int stops = 0;

  @override
  Future<void> speak(
    String text, {
    EngineId? engineId,
    String? voiceId,
    SystemVoiceRef? systemVoice,
    bool isPreview = false,
    String? messageId,
    String? conversationId,
  }) async {
    spoken.add(text);
    state = state.copyWith(isSpeaking: true, isPreview: isPreview);
  }

  @override
  Future<void> previewVoice(Voice voice) async {
    spoken.add('voice:${voice.id}');
    state = state.copyWith(isSpeaking: true, isPreview: true);
  }

  @override
  Future<void> stop() async {
    stops++;
    state = state.copyWith(isSpeaking: false, isPreview: false);
  }
}

class TtsHarness {
  TtsHarness(this.container);

  final ProviderContainer container;

  FakeTts get tts => container.read(ttsProvider.notifier) as FakeTts;
}

/// Pumps [home] with fakes for playback and the model-download state.
Future<TtsHarness> pumpTts(
  WidgetTester tester,
  Widget home, {
  bool kokoroInstalled = false,
  Set<PiperTtsModelVariant> piperInstalled = const {},
  Size size = const Size(420, 1800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      ttsProvider.overrideWith(FakeTts.new),
      systemVoiceLoaderProvider.overrideWithValue(() async => const []),
      kokoroTtsDownloadedProvider.overrideWith((ref) async => kokoroInstalled),
      downloadedKittenTtsVariantsProvider.overrideWith((ref) async => {}),
      downloadedPiperTtsVariantsProvider.overrideWith(
        (ref) async => piperInstalled,
      ),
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
          home: home,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return TtsHarness(container);
}
