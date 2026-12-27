import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/src/backends/llama_cpp/image_token_cap.dart';

import 'gguf_test_file.dart';

void main() {
  test('caps only the projectors with a 4096 token limit', () {
    for (final type in [
      'qwen2vl_merger',
      'qwen2.5vl_merger',
      'qwen3vl_merger',
      'lfm3vl',
    ]) {
      expect(imageTokenCapFor(type), localMindImageMaxTokens, reason: type);
    }
    for (final type in ['lfm2', 'gemma4v', 'gemma3', 'qwen2a', null]) {
      expect(imageTokenCapFor(type), isNull, reason: '$type');
    }
  });

  test('keeps a model\'s own pixel limits when the cap would break them', () {
    const patchSize = 16;
    const capPixels = localMindImageMaxTokens * patchSize * patchSize * 4;
    int? capFor({int? min, int? max, String type = 'qwen3vl_merger'}) =>
        imageTokenCapForMetadata({
          'clip.projector_type': type,
          'clip.vision.patch_size': patchSize,
          'clip.vision.image_min_pixels': ?min,
          'clip.vision.image_max_pixels': ?max,
        });

    expect(capFor(), localMindImageMaxTokens);
    expect(capFor(min: 65536, max: capPixels * 8), localMindImageMaxTokens);
    expect(capFor(max: capPixels), isNull);
    expect(capFor(min: capPixels + 1), isNull);
    // Without the patch size an lfm3vl minimum cannot be checked.
    expect(imageTokenCapForMetadata({'clip.projector_type': 'lfm3vl'}), isNull);
  });

  test('reads the cap from a projector file header', () async {
    final dir = await Directory.systemTemp.createTemp('token_cap_');
    addTearDown(() => dir.delete(recursive: true));
    Future<int?> read(Map<String, Object> metadata) async {
      final file = File('${dir.path}/mmproj.gguf');
      await writeGgufHeader(file, metadata: metadata);
      return readImageTokenCap(file.path);
    }

    // The limits follow the type key, so reading must not stop at it.
    expect(
      await read({
        'clip.projector_type': 'qwen3vl_merger',
        'clip.vision.patch_size': 16,
        'clip.vision.image_max_pixels': 4096 * 1024,
      }),
      localMindImageMaxTokens,
    );
    expect(
      await read({
        'clip.projector_type': 'qwen3vl_merger',
        'clip.vision.patch_size': 16,
        'clip.vision.image_min_pixels': 1024 * 1024,
      }),
      isNull,
    );
    expect(await read({'clip.projector_type': 'gemma4v'}), isNull);

    final junk = await File('${dir.path}/junk.gguf').writeAsString('not gguf');
    expect(await readImageTokenCap(junk.path), isNull);
    expect(await readImageTokenCap('${dir.path}/missing.gguf'), isNull);
  });
}
