import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/logger/app_logger.dart';
import '../../../../core/models/engine_display.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/kitten_tts_model.dart';
import '../../data/kokoro_tts_model.dart';
import '../../data/piper_tts_model.dart';
import '../../providers/tts_engine_providers.dart';
import '../../providers/tts_model_providers.dart';
import 'delete_engine_dialog.dart';
import 'engine_overflow_menu.dart';

/// Runs an engine delete without letting a storage failure reach the zone;
/// the failure is logged and shown as a snackbar.
Future<void> _guardedDelete(
  BuildContext context,
  Future<void> Function() delete,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context);
  try {
    await delete();
  } catch (error, stackTrace) {
    Log.warning('Could not delete TTS engine: $error\n$stackTrace');
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          l10n?.error_with_message(error.toString()) ?? error.toString(),
        ),
      ),
    );
  }
}

String _mb(int bytes) => (bytes / (1024 * 1024)).round().toString();

/// The ⋯ menu entries for [engine]: its variants and delete actions.
/// Empty when there is nothing to offer.
List<EngineMenuEntry> engineMenuEntries(
  BuildContext context,
  WidgetRef ref,
  EngineId engine,
) {
  final l10n = AppLocalizations.of(context)!;
  final controller = ref.read(ttsEngineControllerProvider.notifier);
  final status = ref.watch(ttsEngineStatusProvider(engine));
  final kittenVariant = ref.watch(
    settingsProvider.select((s) => s.kittenTtsModelVariant),
  );
  final piperDownloaded = engine == EngineId.piper
      ? ref.watch(downloadedPiperTtsVariantsProvider).value ??
            const <PiperTtsModelVariant>{}
      : const <PiperTtsModelVariant>{};

  return switch (engine) {
    EngineId.kitten => [
      for (final variant in KittenTtsModelVariant.values)
        EngineMenuEntry(
          label: '${variant.displayName} · ${_mb(variant.totalSizeBytes)} MB',
          checked: variant == kittenVariant,
          onSelected: () => controller.selectKittenVariant(variant),
        ),
      if (status.installed)
        EngineMenuEntry(
          label: l10n.tts_delete_engine(kittenVariant.displayName),
          destructive: true,
          onSelected: () => showDeleteEngineDialog(
            context,
            title: l10n.delete_model_title,
            body: l10n.delete_model_body_with_size(
              kittenVariant.displayName,
              '${_mb(kittenVariant.totalSizeBytes)} MB',
            ),
            onConfirm: () => _guardedDelete(
              context,
              () => controller.delete(EngineId.kitten),
            ),
          ),
        ),
    ],
    EngineId.kokoro => [
      if (status.installed)
        EngineMenuEntry(
          label: l10n.tts_delete_engine(engine.displayName(l10n)),
          destructive: true,
          onSelected: () => showDeleteEngineDialog(
            context,
            title: l10n.delete_model_title,
            body: l10n.delete_model_body_with_size(
              KokoroTtsModel.displayName,
              '${_mb(KokoroTtsModel.totalSizeBytes)} MB',
            ),
            onConfirm: () => _guardedDelete(
              context,
              () => controller.delete(EngineId.kokoro),
            ),
          ),
        ),
    ],
    EngineId.piper => [
      for (final variant in PiperTtsModelVariant.values)
        if (piperDownloaded.contains(variant))
          EngineMenuEntry(
            label: l10n.tts_delete_engine(variant.displayName),
            destructive: true,
            onSelected: () => showDeleteEngineDialog(
              context,
              title: l10n.delete_voice_title,
              body: l10n.delete_voice_body(
                variant.displayName,
                '${_mb(variant.totalSizeBytes)} MB',
              ),
              onConfirm: () => _guardedDelete(
                context,
                () => controller.delete(EngineId.piper, piperVariant: variant),
              ),
            ),
          ),
    ],
    EngineId.system => const <EngineMenuEntry>[],
  };
}
