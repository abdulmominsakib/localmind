import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/logger/app_logger.dart';
import '../../../core/providers/storage_providers.dart';
import '../data/library_repository.dart';
import '../data/models/library_document.dart';
import '../utils/library_context_builder.dart';
import '../utils/library_search_index.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepository(
    db: ref.watch(databaseProvider),
    libraryDirectory: () async {
      final docs = await ref.read(storageDirectoryProvider.future);
      return Directory(p.join(docs.path, 'library'));
    },
  );
});

final libraryDocumentsProvider =
    AsyncNotifierProvider<LibraryDocumentsNotifier, List<LibraryDocument>>(
      LibraryDocumentsNotifier.new,
    );

class LibraryDocumentsNotifier extends AsyncNotifier<List<LibraryDocument>> {
  LibraryRepository get _repo => ref.read(libraryRepositoryProvider);

  @override
  Future<List<LibraryDocument>> build() async => _repo.listDocuments();

  Future<LibraryImportResult> addFiles(List<File> files) async {
    ref.read(libraryImportingProvider.notifier).set(true);
    try {
      final result = await _repo.importFiles(files);
      if (ref.mounted) state = AsyncData(_repo.listDocuments());
      return result;
    } finally {
      if (ref.mounted) ref.read(libraryImportingProvider.notifier).set(false);
    }
  }

  Future<void> delete(String id) async {
    await _repo.deleteDocument(id);
    if (ref.mounted) state = AsyncData(_repo.listDocuments());
  }
}

/// True while files are being read and indexed.
final libraryImportingProvider = NotifierProvider<_FlagNotifier, bool>(
  _FlagNotifier.new,
);

class _FlagNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// The search index, rebuilt whenever documents are added or removed.
final librarySearchIndexProvider = FutureProvider<LibrarySearchIndex>((
  ref,
) async {
  await ref.watch(libraryDocumentsProvider.future);
  return ref.read(libraryRepositoryProvider).buildIndex();
});

final libraryDocumentCountProvider = Provider<int>((ref) {
  return ref.watch(libraryDocumentsProvider).value?.length ?? 0;
});

/// The text typed into the library screen's search field.
final libraryQueryProvider = NotifierProvider<LibraryQueryNotifier, String>(
  LibraryQueryNotifier.new,
);

class LibraryQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final librarySearchResultsProvider = FutureProvider<List<LibraryHit>>((
  ref,
) async {
  final query = ref.watch(libraryQueryProvider).trim();
  if (query.isEmpty) return const [];
  final index = await ref.watch(librarySearchIndexProvider.future);
  return index.search(query, limit: 10);
});

/// Searches the library for [query] and formats the best passages to send
/// ahead of that message. Never throws: a failure becomes a note for the model.
Future<String> buildLibraryContext(Ref ref, String query) async {
  try {
    final index = await ref.read(librarySearchIndexProvider.future);
    return LibraryContextBuilder.build(index.search(query, limit: 5));
  } catch (e) {
    Log.warning('Library search for the message failed: $e');
    return 'I asked you to search my document library, but the search '
        'failed. Tell me the library search did not work.';
  }
}
