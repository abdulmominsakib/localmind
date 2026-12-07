import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';
import 'app_providers.dart';

/// The engine and voice read-aloud currently uses, for display.
class VoiceSelection {
  const VoiceSelection({required this.engine, this.voiceId, this.voiceName});

  final EngineId engine;

  /// The resolved voice id for neural engines; null for System.
  final String? voiceId;

  /// The voice's display name; null means the device default voice.
  final String? voiceName;

  @override
  bool operator ==(Object other) =>
      other is VoiceSelection &&
      other.engine == engine &&
      other.voiceId == voiceId &&
      other.voiceName == voiceName;

  @override
  int get hashCode => Object.hash(engine, voiceId, voiceName);
}

/// Resolves the saved engine and voice, falling back to the engine's first
/// voice the way playback does.
final voiceSelectionProvider = Provider<VoiceSelection>((ref) {
  final engine = ref.watch(settingsProvider.select((s) => s.ttsEngine));
  final savedVoiceId = ref.watch(settingsProvider.select((s) => s.ttsVoiceId));
  final systemVoice = ref.watch(
    settingsProvider.select((s) => s.systemTtsVoice),
  );

  if (engine == EngineId.system) {
    return VoiceSelection(
      engine: engine,
      voiceName: _systemVoiceName(systemVoice),
    );
  }
  final voice =
      voiceFromSettings(savedVoiceId, engine) ??
      voicesForEngine(engine).firstOrNull;
  return VoiceSelection(
    engine: engine,
    voiceId: voice?.id,
    voiceName: voice?.name,
  );
});

/// The saved device voice is a JSON blob owned by the tts feature; only the
/// display name is needed here.
String? _systemVoiceName(String? encoded) {
  if (encoded == null || encoded.trim().isEmpty) return null;
  try {
    final map = jsonDecode(encoded);
    final name = map is Map ? map['name'] : null;
    return name is String && name.trim().isNotEmpty ? name : null;
  } on FormatException {
    return null;
  }
}
