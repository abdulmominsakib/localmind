import 'dart:math';

import '../data/models/library_document.dart';

/// A passage as the index sees it.
class IndexedChunk {
  const IndexedChunk({
    required this.documentId,
    required this.documentName,
    required this.ordinal,
    required this.text,
  });

  final String documentId;
  final String documentName;
  final int ordinal;
  final String text;
}

/// Offline keyword retrieval over library passages, ranked with BM25.
///
/// It needs no embedding model, so it works with every server type and on
/// device. The document name counts as part of each passage, so asking about
/// "the lease" finds passages from `lease.pdf`.
class LibrarySearchIndex {
  LibrarySearchIndex(List<IndexedChunk> chunks, {this.k1 = 1.2, this.b = 0.75})
    : _chunks = chunks {
    var totalLength = 0;
    for (final chunk in chunks) {
      final terms = tokenize('${chunk.documentName} ${chunk.text}');
      final freqs = <String, int>{};
      for (final term in terms) {
        freqs[term] = (freqs[term] ?? 0) + 1;
      }
      _termFreqs.add(freqs);
      _lengths.add(terms.length);
      totalLength += terms.length;
      for (final term in freqs.keys) {
        _docFreqs[term] = (_docFreqs[term] ?? 0) + 1;
      }
    }
    _avgLength = chunks.isEmpty ? 0 : totalLength / chunks.length;
  }

  final double k1;
  final double b;
  final List<IndexedChunk> _chunks;
  final _termFreqs = <Map<String, int>>[];
  final _lengths = <int>[];
  final _docFreqs = <String, int>{};
  double _avgLength = 0;

  int get length => _chunks.length;

  List<LibraryHit> search(String query, {int limit = 5}) {
    final queryTerms = tokenize(query).toSet();
    if (queryTerms.isEmpty || _chunks.isEmpty) return const [];

    final n = _chunks.length;
    final scored = <(int, double)>[];
    for (var i = 0; i < n; i++) {
      final freqs = _termFreqs[i];
      var score = 0.0;
      for (final term in queryTerms) {
        final tf = freqs[term];
        if (tf == null) continue;
        final df = _docFreqs[term]!;
        final idf = log(1 + (n - df + 0.5) / (df + 0.5));
        final norm = 1 - b + b * (_lengths[i] / max(_avgLength, 1));
        score += idf * (tf * (k1 + 1)) / (tf + k1 * norm);
      }
      if (score > 0) scored.add((i, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));

    return [
      for (final (i, score) in scored.take(limit))
        LibraryHit(
          documentId: _chunks[i].documentId,
          documentName: _chunks[i].documentName,
          ordinal: _chunks[i].ordinal,
          text: _chunks[i].text,
          score: score,
        ),
    ];
  }

  static final _splitter = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static final _cjk = RegExp(r'[぀-ヿ㐀-䶿一-鿿가-힯]');

  /// Lowercased words, minus common English stopwords. Scripts written
  /// without spaces (Chinese, Japanese, Korean) are split into single
  /// characters so they still match.
  static List<String> tokenize(String text) {
    final terms = <String>[];
    for (final word in text.toLowerCase().split(_splitter)) {
      if (word.isEmpty) continue;
      if (_cjk.hasMatch(word)) {
        for (final rune in word.runes) {
          final char = String.fromCharCode(rune);
          if (char.trim().isNotEmpty) terms.add(char);
        }
        continue;
      }
      if (word.length < 2 || _stopwords.contains(word)) continue;
      terms.add(_stem(word));
    }
    return terms;
  }

  /// [text] from the first line that contains a word of [query], so a
  /// preview shows why the passage matched rather than its opening lines.
  static String snippet(String text, String query) {
    final terms = tokenize(query).toSet();
    if (terms.isEmpty) return text;
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      if (tokenize(lines[i]).any(terms.contains)) {
        return i == 0 ? text : '…${lines.sublist(i).join('\n')}';
      }
    }
    return text;
  }

  /// A light plural/suffix fold so "invoices" matches "invoice".
  static String _stem(String word) {
    if (word.length > 4 && word.endsWith('ies')) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (word.length > 3 &&
        word.endsWith('s') &&
        !word.endsWith('ss') &&
        !word.endsWith('us')) {
      return word.substring(0, word.length - 1);
    }
    return word;
  }

  static const _stopwords = {
    'a',
    'an',
    'and',
    'are',
    'as',
    'at',
    'be',
    'but',
    'by',
    'can',
    'did',
    'do',
    'does',
    'for',
    'from',
    'had',
    'has',
    'have',
    'he',
    'her',
    'his',
    'how',
    'if',
    'in',
    'into',
    'is',
    'it',
    'its',
    'me',
    'my',
    'no',
    'not',
    'of',
    'on',
    'or',
    'our',
    'she',
    'so',
    'than',
    'that',
    'the',
    'their',
    'them',
    'then',
    'there',
    'these',
    'they',
    'this',
    'to',
    'was',
    'we',
    'were',
    'what',
    'when',
    'where',
    'which',
    'who',
    'why',
    'will',
    'with',
    'would',
    'you',
    'your',
    'about',
    'tell',
    'please',
    'any',
  };
}
