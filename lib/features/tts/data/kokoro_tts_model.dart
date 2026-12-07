/// The Kokoro-82M English bundle (v0.19, int8) published by sherpa-onnx.
class KokoroTtsModel {
  const KokoroTtsModel._();

  static const String bundleDirName = 'kokoro-int8-en-v0_19';
  static const String modelFileName = 'model.int8.onnx';
  static const String voicesFileName = 'voices.bin';
  static const String tokensFileName = 'tokens.txt';
  static const String dataDirName = 'espeak-ng-data';

  static const String tarballUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/$bundleDirName.tar.bz2';

  /// Size of the .tar.bz2 archive, as served by the release.
  static const int totalSizeBytes = 103248205;

  static const String displayName = 'Kokoro 82M (English, int8)';
}

class KokoroTtsFileProgress {
  final String fileName;
  final int receivedBytes;
  final int totalBytes;
  final bool isComplete;

  const KokoroTtsFileProgress({
    required this.fileName,
    required this.receivedBytes,
    required this.totalBytes,
    required this.isComplete,
  });

  double get fraction {
    if (totalBytes <= 0) return 0;
    return (receivedBytes / totalBytes).clamp(0.0, 1.0);
  }
}
