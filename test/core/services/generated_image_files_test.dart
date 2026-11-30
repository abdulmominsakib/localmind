import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/services/generated_image_files.dart';

void main() {
  test('resolves a generated image after the app container moves', () {
    final storage = GeneratedImageFiles(Directory('/new/Documents'));
    const original = '/old/Documents/attachments/generated-image-abcdef.png';
    expect(
      storage.resolvePath(original),
      '/new/Documents/attachments/generated-image-abcdef.png',
    );
    const userAttachment = '/old/Documents/attachments/photo.png';
    expect(storage.resolvePath(userAttachment), userAttachment);
    const outsideAttachments = '/old/Documents/generated-image-abcdef.png';
    expect(storage.resolvePath(outsideAttachments), outsideAttachments);
  });

  test('picture-tag images are stored files with a tag index', () async {
    const id = '0f8b2c1e-9a7d-4c3b-8e2f-1a2b3c4d5e6f';
    const tagged = '/docs/attachments/generated-image-$id-p2.png';
    expect(GeneratedImageFiles.isStoredPath(tagged), isTrue);
    expect(GeneratedImageFiles.pictureIndexOf(tagged, id), 2);
    expect(
      GeneratedImageFiles.pictureIndexOf(
        '/docs/attachments/generated-image-$id.png',
        id,
      ),
      isNull,
    );
    expect(
      GeneratedImageFiles.pictureIndexOf(
        '/docs/attachments/generated-image-other-p0.png',
        id,
      ),
      isNull,
    );

    final directory = await Directory.systemTemp.createTemp('picture-tags-');
    addTearDown(() => directory.delete(recursive: true));
    final file = await GeneratedImageFiles(directory).write(
      messageId: id,
      bytes: Uint8List.fromList([1]),
      extension: 'webp',
      pictureIndex: 0,
      isCancelled: () => false,
    );
    expect(file?.path, endsWith('/attachments/generated-image-$id-p0.webp'));
    expect(GeneratedImageFiles.isStoredPath(file!.path), isTrue);
  });

  test('publishes a completed image under the attachment directory', () async {
    final directory = await Directory.systemTemp.createTemp(
      'generated-images-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final storage = GeneratedImageFiles(directory);
    final bytes = Uint8List.fromList([1, 2, 3]);

    final file = await storage.write(
      messageId: 'abcdef',
      bytes: bytes,
      extension: 'png',
      isCancelled: () => false,
    );
    expect(file?.path, endsWith('/attachments/generated-image-abcdef.png'));
    expect(await file!.readAsBytes(), bytes);
    expect(await storage.directory.list().length, 1);
  });

  for (final cancelCheck in [2, 3]) {
    test(
      'discards staging or final files when cancelled at check $cancelCheck',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'generated-images-',
        );
        addTearDown(() => directory.delete(recursive: true));
        final storage = GeneratedImageFiles(directory);
        var checks = 0;

        final file = await storage.write(
          messageId: 'abcdef',
          bytes: Uint8List.fromList([1, 2, 3]),
          extension: 'png',
          isCancelled: () => ++checks >= cancelCheck,
        );
        expect(file, isNull);
        expect(await storage.directory.list().isEmpty, isTrue);
      },
    );
  }
}
