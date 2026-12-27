import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

enum ImageCompressionLevel { low, medium, high }

class _CompressionConfig {
  const _CompressionConfig(this.maxPayloadBytes, this.dimensions);

  final int maxPayloadBytes;
  final List<int> dimensions;
}

/// Resize/compress images so vision-model requests stay under payload limits.
class ImageUploadUtils {
  ImageUploadUtils._();

  /// Kept for callers that don't care about the configured level.
  static const maxPayloadBytes = 750000;
  static const maxBase64Chars = 1000000;

  /// Longest side of an image handed to an on-device vision model. Encoding
  /// time grows with the pixel count and cannot be interrupted.
  static const onDeviceMaxImageDimension = 1024;

  static const Map<ImageCompressionLevel, _CompressionConfig> _configs = {
    ImageCompressionLevel.low: _CompressionConfig(1500000, [
      1920,
      1536,
      1280,
      1024,
    ]),
    ImageCompressionLevel.medium: _CompressionConfig(750000, [
      1536,
      1280,
      1024,
      768,
      512,
    ]),
    ImageCompressionLevel.high: _CompressionConfig(400000, [
      1024,
      768,
      512,
      384,
      256,
    ]),
  };

  static Future<Uint8List> prepareImageBytes(
    File file, {
    bool enabled = true,
    ImageCompressionLevel level = ImageCompressionLevel.medium,
  }) async {
    var bytes = await file.readAsBytes();
    if (!enabled) return bytes;

    final config = _configs[level]!;
    if (bytes.length <= config.maxPayloadBytes) return bytes;

    for (final dimension in config.dimensions) {
      final resized = await _resizeToPng(bytes, dimension);
      if (resized.length <= config.maxPayloadBytes) return resized;
      bytes = resized;
    }
    return bytes;
  }

  /// Bytes to feed an on-device model. The longest side is always capped at
  /// [onDeviceMaxImageDimension]; [compressionEnabled] additionally applies
  /// the user's compression [level]. Throws if the image cannot be decoded.
  static Future<Uint8List> prepareOnDeviceImageBytes(
    File file, {
    bool compressionEnabled = false,
    ImageCompressionLevel level = ImageCompressionLevel.medium,
  }) async {
    var bytes = await file.readAsBytes();
    if (compressionEnabled) {
      final compressed = await prepareImageBytes(file, level: level);
      // Its resize targets a fixed side, which enlarges a small heavy image.
      if (await _longestSide(compressed) <= await _longestSide(bytes)) {
        bytes = compressed;
      }
    }
    return _capDimension(bytes, onDeviceMaxImageDimension);
  }

  static Future<int> _longestSide(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      return math.max(descriptor.width, descriptor.height);
    } finally {
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  static Future<Uint8List> _capDimension(
    Uint8List bytes,
    int maxDimension,
  ) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final width = descriptor.width;
      final height = descriptor.height;
      if (width <= maxDimension && height <= maxDimension) return bytes;

      // Only the longer side is given so the aspect ratio is preserved.
      codec = await descriptor.instantiateCodec(
        targetWidth: width >= height ? maxDimension : null,
        targetHeight: width >= height ? null : maxDimension,
      );
      final image = (await codec.getNextFrame()).image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('Could not encode resized image');
        return data.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  static Future<File> prepareImageFile(
    File source, {
    bool enabled = true,
    ImageCompressionLevel level = ImageCompressionLevel.medium,
  }) async {
    final bytes = await prepareImageBytes(
      source,
      enabled: enabled,
      level: level,
    );
    final original = source.path.split(Platform.pathSeparator).last;
    final dot = original.lastIndexOf('.');
    final base = dot > 0 ? original.substring(0, dot) : original;
    final outPath =
        '${source.parent.path}${Platform.pathSeparator}upload_${DateTime.now().millisecondsSinceEpoch}_$base.png';
    final out = File(outPath);
    await out.writeAsBytes(bytes);
    return out;
  }

  static Future<Uint8List> _resizeToPng(
    Uint8List bytes,
    int maxDimension,
  ) async {
    final decodeCodec = await ui.instantiateImageCodec(bytes);
    final decodeFrame = await decodeCodec.getNextFrame();
    final origWidth = decodeFrame.image.width;
    final origHeight = decodeFrame.image.height;
    decodeFrame.image.dispose();
    int targetWidth, targetHeight;
    if (origWidth >= origHeight) {
      targetWidth = maxDimension;
      targetHeight = (origHeight * maxDimension / origWidth).round().clamp(
        1,
        maxDimension,
      );
    } else {
      targetHeight = maxDimension;
      targetWidth = (origWidth * maxDimension / origHeight).round().clamp(
        1,
        maxDimension,
      );
    }
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetWidth,
      targetHeight: targetHeight,
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    return data?.buffer.asUint8List() ?? bytes;
  }
}
