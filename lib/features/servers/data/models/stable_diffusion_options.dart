import 'dart:convert';

/// Per-server `txt2img` settings for a Stable Diffusion (Automatic1111) server.
/// A1111 has no notion of "default size" in its API, so LocalMind sends these
/// with every request.
class StableDiffusionOptions {
  const StableDiffusionOptions({
    this.steps = defaultSteps,
    this.width = defaultSize,
    this.height = defaultSize,
  });

  static const defaultSteps = 25;
  static const defaultSize = 512;
  static const maxSteps = 150;
  static const minSize = 64;
  static const maxSize = 2048;

  final int steps;
  final int width;
  final int height;

  /// Parses form input. Empty fields keep their defaults; out-of-range values
  /// are clamped, and sizes are rounded down to the multiple of 8 that
  /// Stable Diffusion needs.
  factory StableDiffusionOptions.parse({
    required String steps,
    required String width,
    required String height,
  }) {
    int read(String text, int fallback, int min, int max) {
      final value = int.tryParse(text.trim());
      if (value == null) return fallback;
      return value.clamp(min, max);
    }

    int size(String text) => read(text, defaultSize, minSize, maxSize) ~/ 8 * 8;

    return StableDiffusionOptions(
      steps: read(steps, defaultSteps, 1, maxSteps),
      width: size(width),
      height: size(height),
    );
  }

  factory StableDiffusionOptions.decode(String? json) {
    if (json == null) return const StableDiffusionOptions();
    try {
      final map = jsonDecode(json);
      if (map is! Map) return const StableDiffusionOptions();
      return StableDiffusionOptions.parse(
        steps: '${map['steps'] ?? ''}',
        width: '${map['width'] ?? ''}',
        height: '${map['height'] ?? ''}',
      );
    } on FormatException {
      return const StableDiffusionOptions();
    }
  }

  bool get isDefault =>
      steps == defaultSteps && width == defaultSize && height == defaultSize;

  String encode() =>
      jsonEncode({'steps': steps, 'width': width, 'height': height});

  @override
  bool operator ==(Object other) =>
      other is StableDiffusionOptions &&
      other.steps == steps &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(steps, width, height);
}
