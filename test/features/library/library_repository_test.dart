import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/storage/objectbox_store.dart';
import 'package:localmind/features/library/data/library_repository.dart';
import 'package:localmind/objectbox.g.dart';

/// Host tests need the ObjectBox native library
/// (https://docs.objectbox.io/getting-started); the app bundles its own.
final _objectBoxSkip = () {
  final dir = Directory.systemTemp.createTempSync('objectbox_probe');
  try {
    Store(getObjectBoxModel(), directory: dir.path).close();
    return null;
  } catch (_) {
    return 'ObjectBox native library is not installed for host tests';
  } finally {
    dir.deleteSync(recursive: true);
  }
}();

void main() {
  late Directory tmp;
  late ObjectBoxStore db;
  late LibraryRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('library_repo_test');
    db = ObjectBoxStore.fromStore(await openStore(directory: '${tmp.path}/db'));
    repo = LibraryRepository(
      db: db,
      libraryDirectory: () async => Directory('${tmp.path}/library'),
      readPdf: (path) async => 'PDF text about invoices and payment terms.',
    );
  });

  tearDown(() async {
    db.store.close();
    await tmp.delete(recursive: true);
  });

  Future<File> write(String name, String content) async {
    final file = File('${tmp.path}/$name');
    await file.writeAsString(content);
    return file;
  }

  test(
    'imports, indexes, searches and deletes documents',
    skip: _objectBoxSkip,
    () async {
      final notes = await write(
        'notes.md',
        'The wifi password is on the fridge.',
      );
      final pdf = await write('bill.pdf', 'binary');
      final unsupported = await write('photo.png', 'png');
      final empty = await write('blank.txt', '   ');

      final result = await repo.importFiles([notes, pdf, unsupported, empty]);

      expect(result.added.map((d) => d.name), ['notes.md', 'bill.pdf']);
      expect(result.failed, {
        'photo.png': LibraryImportFailure.unsupported,
        'blank.txt': LibraryImportFailure.empty,
      });
      expect(repo.listDocuments(), hasLength(2));

      final added = result.added.first;
      expect(File(added.storedPath).existsSync(), isTrue);
      expect(repo.chunksOf(added.id), ['The wifi password is on the fridge.']);

      final hits = (await repo.buildIndex()).search(
        'payment terms of the invoice',
      );
      expect(hits.first.documentName, 'bill.pdf');

      await repo.deleteDocument(added.id);
      expect(repo.listDocuments().map((d) => d.name), ['bill.pdf']);
      expect(repo.chunksOf(added.id), isEmpty);
      expect(File(added.storedPath).existsSync(), isFalse);
      expect((await repo.buildIndex()).search('wifi password'), isEmpty);
    },
  );

  test(
    'a PDF without extractable text is reported unreadable',
    skip: _objectBoxSkip,
    () async {
      repo = LibraryRepository(
        db: db,
        libraryDirectory: () async => Directory('${tmp.path}/library'),
        readPdf: (_) async => null,
      );
      final result = await repo.importFiles([await write('scan.pdf', 'x')]);
      expect(result.added, isEmpty);
      expect(result.failed, {'scan.pdf': LibraryImportFailure.unreadable});
    },
  );
}
