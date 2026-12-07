import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/models/engine_display.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/voice_selection_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/piper_tts_model.dart';
import '../../providers/tts_engine_providers.dart';
import '../../providers/tts_model_providers.dart';
import 'engine_download_progress.dart';
import 'engine_install_panel.dart';
import 'system_voice_picker.dart';
import 'voice_grid.dart';

String _mb(int bytes) => (bytes / (1024 * 1024)).round().toString();

/// The opened part of an engine row: install or download state, then the
/// voice picker. Device voices shows its own picker.
class EngineDetailsPanel extends ConsumerWidget {
  const EngineDetailsPanel({super.key, required this.engine});

  final EngineId engine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (engine == EngineId.system) return const SystemVoicePicker();

    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(ttsEngineControllerProvider.notifier);
    final status = ref.watch(ttsEngineStatusProvider(engine));
    final offered = ref.watch(
      ttsEngineControllerProvider.select((s) => s.offerEngine),
    );
    final activeEngine = ref.watch(settingsProvider.select((s) => s.ttsEngine));
    final selectedVoiceId = activeEngine == engine
        ? ref.watch(voiceSelectionProvider.select((s) => s.voiceId))
        : null;
    final previewKey = ref.watch(ttsPreviewProvider.select((s) => s.key));
    final voices = voicesForEngine(engine);
    final previewingId = voices
        .where((v) => TtsPreviewNotifier.voiceKey(v) == previewKey)
        .map((v) => v.id)
        .firstOrNull;

    final piperDownloaded = engine == EngineId.piper
        ? ref.watch(downloadedPiperTtsVariantsProvider).value ??
              const <PiperTtsModelVariant>{}
        : const <PiperTtsModelVariant>{};

    final description = switch (engine) {
      EngineId.kokoro => l10n.tts_kokoro_desc('${_mb(status.sizeBytes)} MB'),
      EngineId.kitten => l10n.tts_kitten_desc('${_mb(status.sizeBytes)} MB'),
      EngineId.piper => l10n.tts_piper_desc('${_mb(status.sizeBytes)} MB'),
      EngineId.system => l10n.tts_system_desc,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status.downloading)
          EngineDownloadProgress(
            fraction: status.fraction,
            receivedBytes: status.receivedBytes,
            totalBytes: status.totalBytes,
            onCancel: () => controller.cancelInstall(engine),
          )
        else if (!status.installed)
          EngineInstallPanel(
            description: description,
            sizeLabel: '${_mb(status.sizeBytes)} MB',
            onInstall: () => controller.install(engine),
          ),
        if (status.installed) ...[
          if (offered == engine && activeEngine != engine)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ShadButton(
                key: const ValueKey('useEngineNow'),
                onPressed: () => controller.useEngine(engine),
                child: Text(l10n.tts_use_engine_now(engine.displayName(l10n))),
              ),
            ),
          VoiceGrid(
            voices: voices,
            selectedId: selectedVoiceId,
            previewingId: previewingId,
            onSelect: (voice) => controller.selectVoice(voice.id),
            onPreview: (voice) =>
                ref.read(ttsPreviewProvider.notifier).previewVoice(voice),
            downloadedIds: engine == EngineId.piper
                ? piperDownloaded.map((v) => v.id).toSet()
                : null,
            onDownload: engine == EngineId.piper
                ? (voice) {
                    if (status.downloading) return;
                    controller.install(
                      EngineId.piper,
                      piperVariant: piperVariantFor(voice.id),
                    );
                  }
                : null,
          ),
        ],
      ],
    );
  }
}
