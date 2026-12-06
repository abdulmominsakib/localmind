import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/utils/picture_tags.dart';

void main() {
  group('parsePictureTags', () {
    test('finds tags in order with offsets and trimmed prompts', () {
      const content =
          'Here you go:\n[picture]  a red kite over hills \n[/picture]\n'
          'And [PICTURE]a lighthouse at dusk[/Picture].';
      final tags = parsePictureTags(content);
      expect(tags.map((t) => t.prompt), [
        'a red kite over hills',
        'a lighthouse at dusk',
      ]);
      expect(tags.map((t) => t.index), [0, 1]);
      expect(
        content.substring(tags.first.start, tags.first.end),
        '[picture]  a red kite over hills \n[/picture]',
      );
    });

    test('ignores tags in fenced code and empty tags', () {
      const content =
          '```\n[picture]not a tag[/picture]\n```\n'
          '[picture]   [/picture]\n'
          '[picture]a real one[/picture]';
      final tags = parsePictureTags(content);
      expect(tags, hasLength(1));
      expect(tags.single.prompt, 'a real one');
      expect(tags.single.index, 0);
    });

    test('only the first tags are drawn', () {
      final content = List.generate(
        maxDrawnPictureTags + 2,
        (i) => '[picture]image $i[/picture]',
      ).join('\n');
      final tags = parsePictureTags(content);
      expect(tags, hasLength(maxDrawnPictureTags + 2));
      expect(tags.where((t) => t.isDrawn), hasLength(maxDrawnPictureTags));
    });

    test('caps long prompts', () {
      final tags = parsePictureTags('[picture]${'a' * 5000}[/picture]');
      expect(tags.single.prompt.length, maxPictureTagPromptLength);
    });
  });

  group('splitPictureTags', () {
    test('splits text around slots', () {
      final parts = splitPictureTags('Before [picture]x[/picture] after');
      expect(parts, hasLength(3));
      expect((parts[0] as PictureTagText).text, 'Before ');
      expect((parts[1] as PictureTagSlot).tag!.prompt, 'x');
      expect((parts[2] as PictureTagText).text, ' after');
    });

    test('hides a tag that is still being streamed', () {
      const content = 'Look:\n[picture]a half-written descr';
      expect(hasPictureTags(content), isFalse);
      expect(hasPictureTags(content, streaming: true), isTrue);
      final parts = splitPictureTags(content, streaming: true);
      expect((parts.first as PictureTagText).text, 'Look:\n');
      expect((parts.last as PictureTagSlot).tag, isNull);
      // Once finished, an unclosed tag is plain text again.
      expect(splitPictureTags(content).single, isA<PictureTagText>());
    });

    test('an opener inside an open code fence stays code', () {
      const content = '```\n[picture]';
      expect(hasPictureTags(content, streaming: true), isFalse);
    });
  });

  test('stripPictureTags keeps each description in brackets', () {
    expect(
      stripPictureTags('A [picture] kite [/picture] for you.'),
      'A [kite] for you.',
    );
    expect(stripPictureTags('No tags here.'), 'No tags here.');
  });
}
