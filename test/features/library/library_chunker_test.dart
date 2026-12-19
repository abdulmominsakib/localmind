import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/library/utils/library_chunker.dart';

void main() {
  const chunker = LibraryChunker(targetChars: 100, overlapChars: 20);

  test('empty text yields no chunks', () {
    expect(chunker.split('  \n\n '), isEmpty);
  });

  test('short text is one chunk', () {
    expect(chunker.split('Hello world.'), ['Hello world.']);
  });

  test('long text is split on sentence ends without cutting words', () {
    final text = List.generate(
      20,
      (i) => 'Sentence number $i talks about apples.',
    ).join(' ');
    final chunks = chunker.split(text);

    expect(chunks.length, greaterThan(3));
    for (final chunk in chunks) {
      expect(chunk.length, lessThanOrEqualTo(100));
      expect(chunk, isNot(startsWith(' ')));
    }
    // Every chunk but the last ends at a sentence boundary.
    for (final chunk in chunks.take(chunks.length - 1)) {
      expect(chunk, endsWith('.'));
    }
    // All of the text is covered.
    expect(chunks.last, endsWith('Sentence number 19 talks about apples.'));
    expect(chunks.first, startsWith('Sentence number 0'));
  });

  test('consecutive chunks overlap so context is not lost at a cut', () {
    final text = List.generate(40, (i) => 'word$i').join(' ');
    final chunks = chunker.split(text);
    for (var i = 1; i < chunks.length; i++) {
      final firstWordOfNext = chunks[i].split(' ').first;
      expect(chunks[i - 1], contains(firstWordOfNext));
    }
  });

  test('text without any whitespace still terminates', () {
    final chunks = chunker.split('x' * 450);
    expect(chunks.join().length, greaterThanOrEqualTo(450));
  });

  test('large unspaced documents preserve the full overlap', () {
    final text = '文' * 512000;
    final chunks = const LibraryChunker().split(text);
    expect(chunks, hasLength(683));
    expect(
      chunks.first + chunks.skip(1).map((c) => c.substring(150)).join(),
      text,
    );
  });
}
