import 'package:localmind/core/storage/entities.dart';

/// A file in the user's document library, with its indexing stats.
class LibraryDocument {
  const LibraryDocument({
    required this.id,
    required this.name,
    required this.extension,
    required this.storedPath,
    required this.sizeBytes,
    required this.characterCount,
    required this.chunkCount,
    required this.addedAt,
  });

  final String id;
  final String name;
  final String extension;
  final String storedPath;
  final int sizeBytes;
  final int characterCount;
  final int chunkCount;
  final DateTime addedAt;

  factory LibraryDocument.fromEntity(LibraryDocumentEntity e) =>
      LibraryDocument(
        id: e.id,
        name: e.name,
        extension: e.extension,
        storedPath: e.storedPath,
        sizeBytes: e.sizeBytes,
        characterCount: e.characterCount,
        chunkCount: e.chunkCount,
        addedAt: e.addedAt,
      );
}

/// A passage that matched a library search.
class LibraryHit {
  const LibraryHit({
    required this.documentId,
    required this.documentName,
    required this.ordinal,
    required this.text,
    required this.score,
  });

  final String documentId;
  final String documentName;
  final int ordinal;
  final String text;
  final double score;
}
