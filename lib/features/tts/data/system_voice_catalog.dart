import 'package:flutter_tts/flutter_tts.dart';

import 'system_voice.dart';

/// Pure ranking, filtering and lookup helpers for [SystemVoice] lists.
class SystemVoiceCatalog {
  const SystemVoiceCatalog._();

  /// Best first: real voices before novelty, higher tier, offline before
  /// network, then name.
  static int compare(SystemVoice a, SystemVoice b) {
    if (a.isNovelty != b.isNovelty) return a.isNovelty ? 1 : -1;
    final tier = b.quality.index.compareTo(a.quality.index);
    if (tier != 0) return tier;
    if (a.requiresNetwork != b.requiresNetwork) {
      return a.requiresNetwork ? 1 : -1;
    }
    final name = a.displayName.toLowerCase().compareTo(
      b.displayName.toLowerCase(),
    );
    if (name != 0) return name;
    return a.locale.compareTo(b.locale);
  }

  static List<SystemVoice> rank(Iterable<SystemVoice> voices) =>
      voices.toList()..sort(compare);

  /// Selectable voices for [appLanguage], ranked. Falls back to
  /// [deviceLanguage], then to every selectable voice, when none match.
  static List<SystemVoice> forLanguage(
    Iterable<SystemVoice> voices, {
    required String appLanguage,
    String? deviceLanguage,
  }) {
    final usable = voices.where((v) => v.isSelectable).toList();
    for (final language in [appLanguage, ?deviceLanguage]) {
      final code = language.toLowerCase();
      final matches = usable.where((v) => v.language == code);
      if (matches.isNotEmpty) return rank(matches);
    }
    return rank(usable);
  }

  /// Everything in [voices] not in [shown], ranked, for a "show all" list.
  static List<SystemVoice> remaining(
    Iterable<SystemVoice> voices,
    Iterable<SystemVoice> shown,
  ) {
    final shownKeys = shown.map((v) => v.key).toSet();
    return rank(
      voices.where((v) => v.isSelectable && !shownKeys.contains(v.key)),
    );
  }

  /// True when [voices] has no offline high-quality voice, so the
  /// "get better voices" hint is worth showing.
  static bool needsBetterVoices(Iterable<SystemVoice> voices) =>
      !voices.any((v) => v.isHighQualityOffline && !v.isNovelty);

  /// The device voice [ref] points to, or null when it is gone or
  /// not downloaded.
  static SystemVoice? resolve(
    Iterable<SystemVoice> voices,
    SystemVoiceRef? ref,
  ) {
    if (ref == null) return null;
    for (final voice in voices) {
      if (voice.isSelectable && voice.matches(ref)) return voice;
    }
    return null;
  }
}

/// Applies the saved system voice to a [FlutterTts], silently falling back to
/// the device default when the voice is gone.
class SystemVoiceApplier {
  bool _applied = false;

  Future<void> apply(FlutterTts tts, SystemVoiceRef? ref) async {
    try {
      if (ref != null) {
        final result = await tts.setVoice(ref.toSetVoiceArgs());
        if (result == 1 || result == true) {
          _applied = true;
          return;
        }
      }
      // No saved voice, or it no longer exists: return to the default, but
      // only if we changed it (clearing reads the default voice natively).
      if (_applied) {
        _applied = false;
        await tts.clearVoice();
      }
    } catch (_) {
      // A voice problem must never stop speech; the default voice speaks.
    }
  }
}
