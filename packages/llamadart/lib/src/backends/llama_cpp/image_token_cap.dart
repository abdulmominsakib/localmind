import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import '../../core/image/image_model_classifier.dart';

/// Most tokens one image may cost on the projectors capped here.
const int localMindImageMaxTokens = 512;

const int _metadataByteCap = 1 << 20;

/// The token cap for [projectorType], or null to keep mtmd's own limit.
///
/// Only projectors whose limit is otherwise 4096 are listed. mtmd treats
/// `image_max_tokens` as a replacement, so capping the others would raise or
/// reshape their smaller limits.
int? imageTokenCapFor(String? projectorType) => switch (projectorType) {
  'qwen2vl_merger' ||
  'qwen2.5vl_merger' ||
  'qwen3vl_merger' ||
  'lfm3vl' => localMindImageMaxTokens,
  _ => null,
};

/// [imageTokenCapFor] for a projector's GGUF [metadata], also leaving the
/// limit alone when the model's own pixel limits do not allow the cap: a
/// maximum already within it would be raised, and a minimum above it makes
/// mtmd refuse to load the projector.
int? imageTokenCapForMetadata(Map<String, Object?> metadata) {
  final type =
      metadata['clip.projector_type'] ?? metadata['clip.vision.projector_type'];
  final cap = imageTokenCapFor(type is String ? type : null);
  if (cap == null) return null;

  final patchSize = metadata['clip.vision.patch_size'];
  final minPixels = metadata['clip.vision.image_min_pixels'];
  final maxPixels = metadata['clip.vision.image_max_pixels'];
  if (patchSize is! int || patchSize <= 0) {
    return type == 'lfm3vl' ? null : cap;
  }
  // All the listed types merge 2x2 patches into one token.
  final capPixels = cap * patchSize * patchSize * 4;
  if (minPixels is int && minPixels > capPixels) return null;
  if (maxPixels is int && maxPixels > 0 && maxPixels <= capPixels) return null;
  return cap;
}

/// Reads the cap for the projector file at [path]; null when it is unreadable.
Future<int?> readImageTokenCap(String path) async {
  RandomAccessFile? file;
  try {
    final opened = file = File(path).openSync();
    final length = opened.lengthSync();
    final metadata = await readGgufMetadata((offset, count) async {
      if (offset < 0 || offset >= length || count <= 0) return Uint8List(0);
      opened.setPositionSync(offset);
      return opened.readSync(math.min(count, length - offset));
    }, maxBytes: _metadataByteCap);
    return imageTokenCapForMetadata(metadata);
  } catch (_) {
    return null;
  } finally {
    file?.closeSync();
  }
}
