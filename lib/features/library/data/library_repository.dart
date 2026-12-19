import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../../core/services/pdf_text_service.dart';
import '../../../core/storage/entities.dart';
import '../../../core/storage/objectbox_store.dart';
import '../../../objectbox.g.dart';
import '../utils/library_chunker.dart';
import '../utils/library_search_index.dart';
import 'models/library_document.dart';

/// Why a file was not added to the library.
enum LibraryImportFailure { unsupported, empty, unreadable }

class LibraryImportResult {
  const LibraryImportResult({required this.added, required this.failed});

  final List<LibraryDocument> added;

  /// File name to the reason it was skipped.
  final Map<String, LibraryImportFailure> failed;
}

/// Stores library files, their extracted text passages, and builds the
/// search index from them.
class LibraryRepository {
  LibraryRepository({
    required this.db,
    required this.libraryDirectory,
    Future<String?> Function(String path)? readPdf,
    this.chunker = const LibraryChunker(),
  }) : _readPdf = readPdf ?? PdfTextService.instance.read;

  final ObjectBoxStore db;

  /// Where the library keeps its own copies of added files.
  final Future<Directory> Function() libraryDirectory;
  final Future<String?> Function(String path) _readPdf;
  final LibraryChunker chunker;

  static const textExtensions = {
    'txt',
    'md',
    'markdown',
    'csv',
    'tsv',
    'json',
    'yaml',
    'yml',
    'xml',
    'html',
    'htm',
    'log',
    'rst',
    'tex',
  };
  static const supportedExtensions = [...textExtensions, 'pdf'];

  static String extensionOf(String path) {
    final ext = p.extension(path);
    return ext.isEmpty ? '' : ext.substring(1).toLowerCase();
  }

  List<LibraryDocument> listDocuments() {
    final query = db.libraryDocumentBox
        .query()
        .order(LibraryDocumentEntity_.addedAt, flags: Order.descending)
        .build();
    try {
      return query.find().map(LibraryDocument.fromEntity).toList();
    } finally {
      query.close();
    }
  }

  Future<LibraryImportResult> importFiles(List<File> files) async {
    final added = <LibraryDocument>[];
    final failed = <String, LibraryImportFailure>{};
    for (final file in files) {
      final name = p.basename(file.path);
      final ext = extensionOf(file.path);
      if (!supportedExtensions.contains(ext)) {
        failed[name] = LibraryImportFailure.unsupported;
        continue;
      }
      final String? text;
      try {
        text = ext == 'pdf'
            ? await _readPdf(file.path)
            : await file.readAsString();
      } catch (_) {
        failed[name] = LibraryImportFailure.unreadable;
        continue;
      }
      if (text == null) {
        failed[name] = LibraryImportFailure.unreadable;
        continue;
      }
      final chunks = await _split(chunker, text);
      if (chunks.isEmpty) {
        failed[name] = LibraryImportFailure.empty;
        continue;
      }

      final id = _newId();
      final String storedPath;
      try {
        final dir = await libraryDirectory();
        if (!await dir.exists()) await dir.create(recursive: true);
        storedPath = p.join(dir.path, '${id}_$name');
        await file.copy(storedPath);
      } catch (_) {
        failed[name] = LibraryImportFailure.unreadable;
        continue;
      }

      final LibraryDocumentEntity entity;
      try {
        entity = LibraryDocumentEntity(
          id: id,
          name: name,
          extension: ext,
          storedPath: storedPath,
          sizeBytes: await File(storedPath).length(),
          characterCount: text.length,
          chunkCount: chunks.length,
          addedAt: DateTime.now(),
        );
        await db.store.runInTransactionAsync(TxMode.write, _insert, (
          entity,
          chunks,
        ));
      } catch (_) {
        try {
          final stored = File(storedPath);
          if (await stored.exists()) await stored.delete();
        } catch (_) {
          // A leftover copy is harmless.
        }
        failed[name] = LibraryImportFailure.unreadable;
        continue;
      }
      added.add(LibraryDocument.fromEntity(entity));
    }
    return LibraryImportResult(added: added, failed: failed);
  }

  // Keep the repository (and its native store) out of the isolate closure.
  static Future<List<String>> _split(LibraryChunker chunker, String text) =>
      Isolate.run(() => chunker.split(text));

  static void _insert(Store store, (LibraryDocumentEntity, List<String>) data) {
    final (entity, chunks) = data;
    store.box<LibraryDocumentEntity>().put(entity);
    store.box<LibraryChunkEntity>().putMany([
      for (var i = 0; i < chunks.length; i++)
        LibraryChunkEntity(documentId: entity.id, ordinal: i, text: chunks[i]),
    ]);
  }

  Future<void> deleteDocument(String id) async {
    final docQuery = db.libraryDocumentBox
        .query(LibraryDocumentEntity_.id.equals(id))
        .build();
    final chunkQuery = db.libraryChunkBox
        .query(LibraryChunkEntity_.documentId.equals(id))
        .build();
    String? storedPath;
    try {
      final doc = docQuery.findFirst();
      storedPath = doc?.storedPath;
      db.store.runInTransaction(TxMode.write, () {
        chunkQuery.remove();
        docQuery.remove();
      });
    } finally {
      docQuery.close();
      chunkQuery.close();
    }
    if (storedPath != null) {
      try {
        final file = File(storedPath);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // The record is gone; a leftover copy is harmless.
      }
    }
  }

  /// All passages of [documentId] in reading order.
  List<String> chunksOf(String documentId) {
    final query = db.libraryChunkBox
        .query(LibraryChunkEntity_.documentId.equals(documentId))
        .order(LibraryChunkEntity_.ordinal)
        .build();
    try {
      return query.find().map((c) => c.text).toList();
    } finally {
      query.close();
    }
  }

  Future<LibrarySearchIndex> buildIndex() =>
      db.store.runAsync(_buildIndex, null);

  static LibrarySearchIndex _buildIndex(Store store, void _) {
    final names = {
      for (final doc in store.box<LibraryDocumentEntity>().getAll())
        doc.id: doc.name,
    };
    return LibrarySearchIndex([
      for (final chunk in store.box<LibraryChunkEntity>().getAll())
        if (names[chunk.documentId] case final name?)
          IndexedChunk(
            documentId: chunk.documentId,
            documentName: name,
            ordinal: chunk.ordinal,
            text: chunk.text,
          ),
    ]);
  }

  static String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
