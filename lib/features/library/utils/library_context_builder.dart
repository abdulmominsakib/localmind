import '../data/models/library_document.dart';

/// Turns library search hits into a block the model can cite, sent ahead of
/// the user's message for that turn.
class LibraryContextBuilder {
  LibraryContextBuilder._();

  /// Keeps the added context from crowding out the chat on small local
  /// context windows.
  static const maxContextChars = 6000;

  static String build(List<LibraryHit> hits) {
    if (hits.isEmpty) {
      return 'I asked you to use my document library, but no passage in it '
          'matched my message below. Answer normally and mention that the '
          'library had nothing relevant.';
    }
    final buffer = StringBuffer(
      'Passages from my document library that may help with my message '
      'below. Use them when they are relevant, cite them like [1] with the '
      'document name, and say so when they do not answer the question.\n',
    );
    var used = buffer.length;
    for (var i = 0; i < hits.length; i++) {
      final hit = hits[i];
      final entry =
          '\n[${i + 1}] ${hit.documentName} (part ${hit.ordinal + 1})\n'
          '${hit.text}\n';
      if (i > 0 && used + entry.length > maxContextChars) break;
      buffer.write(entry);
      used += entry.length;
    }
    return buffer.toString().trimRight();
  }

  /// [context] followed by the user's own [message] for that turn.
  static String withMessage(String context, String message) {
    if (message.trim().isEmpty) return context;
    return '$context\n\n---\nMy message:\n$message';
  }
}
