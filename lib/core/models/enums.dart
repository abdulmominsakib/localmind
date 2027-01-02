import '../constants/app_constants.dart';

enum EngineId { system, kitten, piper, kokoro }

class EngineMeta {
  final String name;
  final String tagline;
  final int sizeMb;
  final int ramMb;
  final int voiceCount;
  final int accentColor;

  const EngineMeta({
    required this.name,
    required this.tagline,
    required this.sizeMb,
    required this.ramMb,
    required this.voiceCount,
    required this.accentColor,
  });

  static const system = EngineMeta(
    name: 'System TTS',
    tagline: 'Built-in device engine',
    sizeMb: 0,
    ramMb: 0,
    voiceCount: 0,
    accentColor: 0xFF9E9E9E,
  );

  static const kitten = EngineMeta(
    name: 'Kitten TTS',
    tagline: 'High-speed neural TTS',
    sizeMb: 57,
    ramMb: 120,
    voiceCount: 8,
    accentColor: 0xFFFF9800,
  );

  static const piper = EngineMeta(
    name: 'Sherpa ONNX VITS',
    tagline: 'Offline Piper voices',
    sizeMb: 50,
    ramMb: 100,
    voiceCount: 2,
    accentColor: 0xFF4CAF50,
  );

  static const kokoro = EngineMeta(
    name: 'Kokoro',
    tagline: 'Most natural offline voices',
    sizeMb: 99,
    ramMb: 350,
    voiceCount: 11,
    accentColor: 0xFF7C4DFF,
  );

  static EngineMeta forEngine(EngineId engine) {
    switch (engine) {
      case EngineId.kokoro:
        return kokoro;
      case EngineId.kitten:
        return kitten;
      case EngineId.piper:
        return piper;
      default:
        return system;
    }
  }
}

class Voice {
  final String id;
  final String name;
  final EngineId engine;
  final String family;
  final String? language;
  final String gender;

  /// Accent code shown as a subtitle: 'US' or 'UK'; null shows none.
  final String? accent;

  const Voice({
    required this.id,
    required this.name,
    required this.engine,
    required this.family,
    this.language,
    required this.gender,
    this.accent,
  });
}

List<Voice> voicesForEngine(EngineId engine) {
  switch (engine) {
    case EngineId.kitten:
      return kittenVoices;
    case EngineId.piper:
      return piperVoices;
    case EngineId.kokoro:
      return kokoroVoices;
    default:
      return [];
  }
}

Map<String, List<Voice>> voicesGroupedByFamily(EngineId engine) {
  final result = <String, List<Voice>>{};
  for (final voice in voicesForEngine(engine)) {
    result.putIfAbsent(voice.family, () => <Voice>[]).add(voice);
  }
  return result;
}

const List<Voice> kittenVoices = [
  Voice(
    id: 'Jasper',
    name: 'Jasper',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'm',
  ),
  Voice(
    id: 'Bella',
    name: 'Bella',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'f',
  ),
  Voice(
    id: 'Bruno',
    name: 'Bruno',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'm',
  ),
  Voice(
    id: 'Luna',
    name: 'Luna',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'f',
  ),
  Voice(
    id: 'Hugo',
    name: 'Hugo',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'm',
  ),
  Voice(
    id: 'Rosie',
    name: 'Rosie',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'f',
  ),
  Voice(
    id: 'Leo',
    name: 'Leo',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'm',
  ),
  Voice(
    id: 'Kiki',
    name: 'Kiki',
    engine: EngineId.kitten,
    family: 'Kitten',
    language: 'en',
    gender: 'f',
  ),
];

const List<Voice> piperVoices = [
  Voice(
    id: 'en_US-lessac-medium',
    name: 'Lessac',
    engine: EngineId.piper,
    family: 'Piper',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'en_US-ryan-medium',
    name: 'Ryan',
    engine: EngineId.piper,
    family: 'Piper',
    language: 'en',
    gender: 'm',
    accent: 'US',
  ),
  Voice(
    id: 'pt_BR-faber-medium',
    name: 'Faber',
    engine: EngineId.piper,
    family: 'Piper',
    language: 'pt',
    gender: 'm',
    accent: 'BR',
  ),
];

/// Kokoro v0.19 speakers. The order is the model's speaker id (sid) order,
/// 0 through 10, so the index of a voice here is the sid sent to sherpa-onnx.
const List<Voice> kokoroVoices = [
  Voice(
    id: 'af',
    name: 'Default',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'af_bella',
    name: 'Bella',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'af_nicole',
    name: 'Nicole',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'af_sarah',
    name: 'Sarah',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'af_sky',
    name: 'Sky',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'US',
  ),
  Voice(
    id: 'am_adam',
    name: 'Adam',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'm',
    accent: 'US',
  ),
  Voice(
    id: 'am_michael',
    name: 'Michael',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'm',
    accent: 'US',
  ),
  Voice(
    id: 'bf_emma',
    name: 'Emma',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'UK',
  ),
  Voice(
    id: 'bf_isabella',
    name: 'Isabella',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'f',
    accent: 'UK',
  ),
  Voice(
    id: 'bm_george',
    name: 'George',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'm',
    accent: 'UK',
  ),
  Voice(
    id: 'bm_lewis',
    name: 'Lewis',
    engine: EngineId.kokoro,
    family: 'Kokoro',
    language: 'en',
    gender: 'm',
    accent: 'UK',
  ),
];

EngineId engineIdFromString(String value) {
  switch (value) {
    case 'kitten':
      return EngineId.kitten;
    case 'piper':
      return EngineId.piper;
    case 'kokoro':
      return EngineId.kokoro;
    default:
      return EngineId.system;
  }
}

Voice? voiceFromSettings(String? voiceId, EngineId engine) {
  if (voiceId == null || voiceId.isEmpty) return null;
  final voices = voicesForEngine(engine);
  try {
    return voices.firstWhere((v) => v.id == voiceId);
  } catch (_) {
    return null;
  }
}

enum ServerType {
  lmStudio,
  openAICompatible,
  ollama,
  ollamaCloud,
  openRouter,
  onDevice,
  requesty,
  standardCompute,

  /// Automatic1111-style Stable Diffusion API (`/sdapi/v1`). Image only:
  /// it has no chat endpoint, and every model it lists draws images.
  stableDiffusion,

  /// Local Dream HTTP backend: connects to Host Mode control API (`:8808`)
  /// and native `/generate` SSE backend (`:8081`), or directly to `:8081`.
  /// Image only.
  localDream,
  quickSilverPro,
}

extension ServerTypeLogoExtension on ServerType {
  String? get logoAsset {
    switch (this) {
      case ServerType.lmStudio:
        return AppConstants.lmStudioLogoAsset;
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        return AppConstants.ollamaLogoAsset;
      case ServerType.openRouter:
        return AppConstants.openRouterLogoAsset;
      case ServerType.requesty:
        return AppConstants.requestyLogoAsset;
      case ServerType.openAICompatible:
      case ServerType.onDevice:
      case ServerType.standardCompute:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
      case ServerType.quickSilverPro:
        return null;
    }
  }

  bool get hasLogo => logoAsset != null;
}

enum ConnectionStatus { connected, disconnected, checking, error }

enum MessageRole { user, assistant, system, tool }

enum MessageStatus { sending, streaming, complete, error, cancelled }

enum ModelStatus { unloaded, loading, loaded, preloaded, thinking }

enum OnDeviceEngineStatus { notLoaded, loading, loaded, error }
