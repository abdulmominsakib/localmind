/// Splits extracted document text into overlapping passages for search.
///
/// Passages break on paragraph, then sentence, then word boundaries so a
/// retrieved chunk reads as whole text rather than a mid-word slice.
class LibraryChunker {
  const LibraryChunker({this.targetChars = 900, this.overlapChars = 150})
    : assert(overlapChars < targetChars);

  final int targetChars;
  final int overlapChars;

  List<String> split(String text) {
    final normalized = text
        .replaceAll('\r\n', '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    if (normalized.isEmpty) return const [];
    if (normalized.length <= targetChars) return [normalized];

    final chunks = <String>[];
    var start = 0;
    while (start < normalized.length) {
      var end = start + targetChars;
      if (end >= normalized.length) {
        chunks.add(normalized.substring(start).trim());
        break;
      }
      end = _breakPoint(normalized, start, end);
      final chunk = normalized.substring(start, end).trim();
      if (chunk.isNotEmpty) chunks.add(chunk);

      var next = end - overlapChars;
      if (next <= start) next = end;
      // Start the overlap on a word so the next chunk doesn't open mid-word.
      // Searching the entire suffix on each iteration is quadratic for
      // unspaced scripts and long tokens. Only the overlap matters here.
      final space = normalized.substring(next, end).indexOf(_whitespace);
      start = space < 0 ? next : next + space + 1;
    }
    return chunks;
  }

  static final _whitespace = RegExp(r'\s');

  /// The best place to end a chunk that would otherwise end at [end]: the
  /// last paragraph break, sentence end, or space in its second half.
  int _breakPoint(String text, int start, int end) {
    final minEnd = start + targetChars ~/ 2;
    final window = text.substring(minEnd, end);
    for (final pattern in [
      RegExp(r'\n\n'),
      RegExp(r'[.!?。！？]\s'),
      RegExp(r'\n'),
      _whitespace,
    ]) {
      final matches = pattern.allMatches(window);
      if (matches.isNotEmpty) return minEnd + matches.last.end;
    }
    return end;
  }
}
