import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/voice_selection_provider.dart';
import '../../providers/tts_engine_providers.dart';
import 'custom_text_tester.dart';
import 'now_speaking_card.dart';

/// Connects [NowSpeakingCard] to the saved voice, speed and previews.
class NowSpeakingSection extends ConsumerWidget {
  const NowSpeakingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(voiceSelectionProvider);
    final speed = ref.watch(settingsProvider.select((s) => s.ttsSpeed));
    final previewKey = ref.watch(ttsPreviewProvider.select((s) => s.key));
    final preview = ref.read(ttsPreviewProvider.notifier);

    return NowSpeakingCard(
      engine: selection.engine,
      voiceName: selection.voiceName,
      previewing: previewKey == TtsPreviewNotifier.currentKey,
      onPreview: preview.previewCurrent,
      speed: speed,
      onSpeedChanged: ref.read(settingsProvider.notifier).setTtsSpeed,
      customText: CustomTextTester(
        speaking: previewKey == TtsPreviewNotifier.customKey,
        onSpeak: preview.speakCustom,
        onStop: preview.stop,
      ),
    );
  }
}
