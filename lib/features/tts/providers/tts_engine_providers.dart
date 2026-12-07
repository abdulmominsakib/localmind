import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/app_providers.dart';
import '../data/kitten_tts_model.dart';
import '../data/kokoro_tts_model.dart';
import '../data/piper_tts_model.dart';
import '../data/system_voice.dart';
import 'tts_model_providers.dart';
import 'tts_providers.dart';

// ── Engine status ──

/// Whether an engine can be used now, and how far its download has got.
class EngineStatus {
  const EngineStatus({
    required this.installed,
    required this.sizeBytes,
    this.downloading = false,
    this.receivedBytes = 0,
    this.totalBytes = 0,
  });

  final bool installed;

  /// Download size of the engine's active model; 0 for System.
  final int sizeBytes;
  final bool downloading;
  final int receivedBytes;
  final int totalBytes;

  /// 0.0 to 1.0; indeterminate downloads report 0.
  double get fraction => totalBytes > 0
      ? (receivedBytes / totalBytes).clamp(0.0, 1.0).toDouble()
      : 0.0;

  @override
  bool operator ==(Object other) =>
      other is EngineStatus &&
      other.installed == installed &&
      other.sizeBytes == sizeBytes &&
      other.downloading == downloading &&
      other.receivedBytes == receivedBytes &&
      other.totalBytes == totalBytes;

  @override
  int get hashCode =>
      Object.hash(installed, sizeBytes, downloading, receivedBytes, totalBytes);
}

typedef _FileProgress = ({int received, int total, bool complete});

EngineStatus _statusFor({
  required bool installed,
  required int sizeBytes,
  required Iterable<_FileProgress> files,
}) {
  final list = files.toList();
  final downloading = list.isNotEmpty && !list.every((f) => f.complete);
  return EngineStatus(
    installed: installed,
    sizeBytes: sizeBytes,
    downloading: downloading,
    receivedBytes: downloading ? list.fold(0, (sum, f) => sum + f.received) : 0,
    totalBytes: downloading
        ? list.fold(0, (sum, f) => sum + f.total).clamp(0, 1 << 40)
        : 0,
  );
}

/// The Piper variant a saved voice id points at (Lessac when unset).
PiperTtsModelVariant piperVariantFor(String? voiceId) =>
    PiperTtsModelVariant.values.firstWhere(
      (variant) => variant.id == voiceId,
      orElse: () => PiperTtsModelVariant.enUsLessacMedium,
    );

/// The Kitten model for a variant.
KittenTtsModel kittenModelFor(KittenTtsModelVariant variant) =>
    KittenTtsModel.allModels.firstWhere((m) => m.variant == variant);

final ttsEngineStatusProvider = Provider.family<EngineStatus, EngineId>((
  ref,
  engine,
) {
  switch (engine) {
    case EngineId.system:
      return const EngineStatus(installed: true, sizeBytes: 0);
    case EngineId.kokoro:
      final progress = ref.watch(kokoroTtsDownloadProgressProvider);
      return _statusFor(
        installed: ref.watch(kokoroTtsDownloadedProvider).value ?? false,
        sizeBytes: KokoroTtsModel.totalSizeBytes,
        files: progress.values.map(
          (f) => (
            received: f.receivedBytes,
            total: f.totalBytes,
            complete: f.isComplete,
          ),
        ),
      );
    case EngineId.kitten:
      final variant = ref.watch(
        settingsProvider.select((s) => s.kittenTtsModelVariant),
      );
      final progress = ref.watch(ttsDownloadProgressProvider)[variant];
      return _statusFor(
        installed:
            ref
                .watch(downloadedKittenTtsVariantsProvider)
                .value
                ?.contains(variant) ??
            false,
        sizeBytes: variant.totalSizeBytes,
        files: (progress?.values ?? const []).map(
          (f) => (
            received: f.receivedBytes,
            total: f.totalBytes,
            complete: f.isComplete,
          ),
        ),
      );
    case EngineId.piper:
      final voiceId = ref.watch(settingsProvider.select((s) => s.ttsVoiceId));
      final all = ref.watch(piperTtsDownloadProgressProvider);
      final downloaded =
          ref.watch(downloadedPiperTtsVariantsProvider).value ?? const {};
      final active = all.entries
          .where(
            (e) =>
                e.value.isNotEmpty &&
                !e.value.values.every((f) => f.isComplete),
          )
          .map((e) => e.value)
          .firstOrNull;
      return _statusFor(
        installed: downloaded.isNotEmpty,
        sizeBytes: piperVariantFor(voiceId).totalSizeBytes,
        files: (active ?? const {}).values.map(
          (f) => (
            received: f.receivedBytes,
            total: f.totalBytes,
            complete: f.isComplete,
          ),
        ),
      );
  }
});

// ── Which engine row is open ──

/// The row the user opened last; null means "the selected engine". Reset
/// every time the screen is left.
final ttsExpandedEngineProvider =
    NotifierProvider.autoDispose<TtsExpandedEngineNotifier, EngineId?>(
      TtsExpandedEngineNotifier.new,
    );

class TtsExpandedEngineNotifier extends Notifier<EngineId?> {
  @override
  EngineId? build() => null;

  void expand(EngineId engine) => state = engine;
}

// ── Installing, selecting and deleting engines ──

class TtsEngineControllerState {
  const TtsEngineControllerState({this.offerEngine, this.offerVoiceId});

  /// An engine that finished installing while another neural engine was
  /// active; the UI offers a "Use the engine now" button for it.
  final EngineId? offerEngine;
  final String? offerVoiceId;
}

final ttsEngineControllerProvider =
    NotifierProvider<TtsEngineController, TtsEngineControllerState>(
      TtsEngineController.new,
    );

class TtsEngineController extends Notifier<TtsEngineControllerState> {
  @override
  TtsEngineControllerState build() => const TtsEngineControllerState();

  EngineId get _currentEngine => ref.read(settingsProvider).ttsEngine;

  /// A row was tapped: open it, and make it the engine if it is installed.
  void tapEngine(EngineId engine) {
    ref.read(ttsExpandedEngineProvider.notifier).expand(engine);
    state = const TtsEngineControllerState();
    if (ref.read(ttsEngineStatusProvider(engine)).installed) _select(engine);
  }

  /// Makes [engine] the active one, picking an installed Piper voice since
  /// Piper is installed per voice.
  void _select(EngineId engine) {
    final settings = ref.read(settingsProvider.notifier);
    if (_currentEngine != engine) settings.setTtsEngine(engine);
    if (engine == EngineId.piper) {
      final downloaded =
          ref.read(downloadedPiperTtsVariantsProvider).value ?? const {};
      final selected = piperVariantFor(ref.read(settingsProvider).ttsVoiceId);
      if (downloaded.isNotEmpty && !downloaded.contains(selected)) {
        final first = PiperTtsModelVariant.values.firstWhere(
          downloaded.contains,
        );
        settings.setTtsVoiceId(first.id);
      }
    }
  }

  /// The "Use the engine now" button.
  void useEngine(EngineId engine) {
    final voiceId = state.offerEngine == engine ? state.offerVoiceId : null;
    _select(engine);
    if (voiceId != null) {
      ref.read(settingsProvider.notifier).setTtsVoiceId(voiceId);
    }
    state = const TtsEngineControllerState();
    ref.read(ttsExpandedEngineProvider.notifier).expand(engine);
  }

  void selectVoice(String voiceId) =>
      ref.read(settingsProvider.notifier).setTtsVoiceId(voiceId);

  void selectKittenVariant(KittenTtsModelVariant variant) =>
      ref.read(settingsProvider.notifier).setKittenTtsModelVariant(variant);

  Future<void> install(
    EngineId engine, {
    PiperTtsModelVariant? piperVariant,
  }) async {
    var installed = false;
    String? voiceId;
    switch (engine) {
      case EngineId.system:
        return;
      case EngineId.kokoro:
        await ref
            .read(kokoroTtsDownloadProgressProvider.notifier)
            .startDownload();
        if (!ref.mounted) return;
        installed = await ref.read(kokoroTtsDownloadedProvider.future);
      case EngineId.kitten:
        final variant = ref.read(settingsProvider).kittenTtsModelVariant;
        await ref
            .read(ttsDownloadProgressProvider.notifier)
            .startDownload(kittenModelFor(variant));
        if (!ref.mounted) return;
        installed = (await ref.read(
          downloadedKittenTtsVariantsProvider.future,
        )).contains(variant);
      case EngineId.piper:
        final variant =
            piperVariant ??
            piperVariantFor(ref.read(settingsProvider).ttsVoiceId);
        voiceId = variant.id;
        await ref
            .read(piperTtsDownloadProgressProvider.notifier)
            .startDownload(variant);
        if (!ref.mounted) return;
        installed = (await ref.read(
          downloadedPiperTtsVariantsProvider.future,
        )).contains(variant);
    }
    if (!ref.mounted) return;
    applyInstallResult(engine, installed: installed, voiceId: voiceId);
  }

  void cancelInstall(EngineId engine, {PiperTtsModelVariant? piperVariant}) {
    switch (engine) {
      case EngineId.system:
        return;
      case EngineId.kokoro:
        ref.read(kokoroTtsDownloadProgressProvider.notifier).cancelDownload();
      case EngineId.kitten:
        ref
            .read(ttsDownloadProgressProvider.notifier)
            .cancelDownload(ref.read(settingsProvider).kittenTtsModelVariant);
      case EngineId.piper:
        final notifier = ref.read(piperTtsDownloadProgressProvider.notifier);
        for (final variant in PiperTtsModelVariant.values) {
          if (notifier.isDownloading(variant)) notifier.cancelDownload(variant);
        }
    }
  }

  /// What happens when a download ends. While Device voices is the engine
  /// (the default), the new engine is selected for the user; otherwise the
  /// current engine is left alone and a "Use the engine now" button is offered.
  void applyInstallResult(
    EngineId engine, {
    required bool installed,
    String? voiceId,
  }) {
    if (!installed) return;
    final settings = ref.read(settingsProvider.notifier);
    final current = _currentEngine;
    if (current == EngineId.system) {
      settings.setTtsEngine(engine);
      if (voiceId != null) settings.setTtsVoiceId(voiceId);
      state = const TtsEngineControllerState();
      ref.read(ttsExpandedEngineProvider.notifier).expand(engine);
    } else if (current == engine) {
      if (voiceId != null) settings.setTtsVoiceId(voiceId);
    } else {
      state = TtsEngineControllerState(
        offerEngine: engine,
        offerVoiceId: voiceId,
      );
    }
  }

  /// Deletes an engine's downloaded model (one voice for Piper) and moves
  /// off it when it was the active engine and nothing else of it remains.
  Future<void> delete(
    EngineId engine, {
    PiperTtsModelVariant? piperVariant,
  }) async {
    var remains = false;
    switch (engine) {
      case EngineId.system:
        return;
      case EngineId.kokoro:
        await ref
            .read(kokoroTtsDownloadProgressProvider.notifier)
            .deleteModel();
      case EngineId.kitten:
        await ref
            .read(ttsDownloadProgressProvider.notifier)
            .deleteVariant(ref.read(settingsProvider).kittenTtsModelVariant);
      case EngineId.piper:
        if (piperVariant == null) return;
        await ref
            .read(piperTtsDownloadProgressProvider.notifier)
            .deleteVariant(piperVariant);
        if (!ref.mounted) return;
        final left = await ref.read(downloadedPiperTtsVariantsProvider.future);
        remains = left.isNotEmpty;
        if (remains &&
            _currentEngine == EngineId.piper &&
            piperVariantFor(ref.read(settingsProvider).ttsVoiceId) ==
                piperVariant) {
          ref
              .read(settingsProvider.notifier)
              .setTtsVoiceId(
                PiperTtsModelVariant.values.firstWhere(left.contains).id,
              );
        }
    }
    if (!ref.mounted) return;
    if (!remains && _currentEngine == engine) {
      ref.read(settingsProvider.notifier).setTtsEngine(EngineId.system);
      ref.read(ttsExpandedEngineProvider.notifier).expand(EngineId.system);
    }
  }
}

// ── Previewing voices ──

class TtsPreviewState {
  const TtsPreviewState({this.key, this.error});

  /// Identifies what is playing: [TtsPreviewNotifier.currentKey],
  /// [TtsPreviewNotifier.customKey] or a voice key.
  final String? key;
  final String? error;
}

/// Tracks which preview (if any) the screen started, so the right button
/// shows Stop while it plays.
final ttsPreviewProvider =
    NotifierProvider.autoDispose<TtsPreviewNotifier, TtsPreviewState>(
      TtsPreviewNotifier.new,
    );

class TtsPreviewNotifier extends Notifier<TtsPreviewState> {
  static const currentKey = 'current';
  static const customKey = 'custom';

  static String voiceKey(Voice voice) =>
      'voice:${voice.engine.name}:${voice.id}';
  static String systemVoiceKey(SystemVoiceRef voice) =>
      'system:${voice.encode()}';

  @override
  TtsPreviewState build() {
    ref.listen(ttsProvider, (previous, next) {
      if (state.key == null) return;
      if (next.error != null) {
        state = TtsPreviewState(error: next.error);
      } else if (!next.isSpeaking && (previous?.isSpeaking ?? false)) {
        state = const TtsPreviewState();
      }
    });
    return const TtsPreviewState();
  }

  Future<void> _toggle(
    String key,
    Future<void> Function(TtsNotifier tts) play,
  ) async {
    final tts = ref.read(ttsProvider.notifier);
    if (state.key == key) {
      state = const TtsPreviewState();
      await tts.stop();
      return;
    }
    state = TtsPreviewState(key: key);
    try {
      await play(tts);
    } catch (error) {
      if (ref.mounted) state = TtsPreviewState(error: error.toString());
      return;
    }
    if (!ref.mounted || state.key != key) return;
    final playback = ref.read(ttsProvider);
    if (!playback.isSpeaking && !playback.isInitializing) {
      state = const TtsPreviewState();
    }
  }

  /// The sample sentence with the saved engine and voice.
  Future<void> previewCurrent() => _toggle(
    currentKey,
    (tts) => tts.speak(ttsPreviewSample, isPreview: true),
  );

  Future<void> previewVoice(Voice voice) =>
      _toggle(voiceKey(voice), (tts) => tts.previewVoice(voice));

  Future<void> previewSystemVoice(SystemVoiceRef voice) =>
      _toggle(systemVoiceKey(voice), (tts) => tts.previewSystemVoice(voice));

  Future<void> speakCustom(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return Future.value();
    return _toggle(customKey, (tts) => tts.speak(trimmed, isPreview: true));
  }

  Future<void> stop() async {
    state = const TtsPreviewState();
    await ref.read(ttsProvider.notifier).stop();
  }
}
