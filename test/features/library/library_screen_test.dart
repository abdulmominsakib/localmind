import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/library/data/library_repository.dart';
import 'package:localmind/features/library/data/models/library_document.dart';
import 'package:localmind/features/library/providers/library_providers.dart';
import 'package:localmind/features/library/utils/library_search_index.dart';
import 'package:localmind/features/library/views/library_screen.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

LibraryDocument _doc(String id, String name, {int chunks = 3}) =>
    LibraryDocument(
      id: id,
      name: name,
      extension: name.split('.').last,
      storedPath: '/tmp/$name',
      sizeBytes: 2048,
      characterCount: 1000,
      chunkCount: chunks,
      addedAt: DateTime(2026, 11, 30),
    );

class _FakeDocuments extends LibraryDocumentsNotifier {
  _FakeDocuments(this._docs);
  List<LibraryDocument> _docs;
  final deleted = <String>[];

  @override
  Future<List<LibraryDocument>> build() async => _docs;

  @override
  Future<LibraryImportResult> addFiles(List<File> files) async =>
      const LibraryImportResult(added: [], failed: {});

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    _docs = _docs.where((d) => d.id != id).toList();
    state = AsyncData(_docs);
  }
}

Future<_FakeDocuments> _pump(
  WidgetTester tester,
  List<LibraryDocument> docs,
) async {
  final fake = _FakeDocuments(docs);
  final index = LibrarySearchIndex([
    for (final d in docs)
      IndexedChunk(
        documentId: d.id,
        documentName: d.name,
        ordinal: 0,
        text: d.id == 'lease'
            ? 'Rent is due on the first day of the month.'
            : 'Knead the dough for ten minutes.',
      ),
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        libraryDocumentsProvider.overrideWith(() => fake),
        librarySearchIndexProvider.overrideWith((ref) async => index),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ShadTheme(
          data: AppTheme.lightShadTheme,
          child: const Scaffold(body: LibraryScreen()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  testWidgets('an empty library invites adding documents', (tester) async {
    await _pump(tester, const []);
    expect(find.text('Your document library'), findsOneWidget);
    expect(find.byKey(const ValueKey('library_empty_add')), findsOneWidget);
    expect(find.byKey(const ValueKey('library_search')), findsNothing);
  });

  testWidgets('lists documents with their size and passage count', (
    tester,
  ) async {
    await _pump(tester, [
      _doc('lease', 'lease.pdf', chunks: 1),
      _doc('r', 'recipes.md'),
    ]);
    expect(find.text('lease.pdf'), findsOneWidget);
    expect(find.text('2 KB · 1 passage'), findsOneWidget);
    expect(find.text('2 KB · 3 passages'), findsOneWidget);
  });

  testWidgets('search shows matching passages', (tester) async {
    await _pump(tester, [_doc('lease', 'lease.pdf'), _doc('r', 'recipes.md')]);
    await tester.enterText(
      find.byKey(const ValueKey('library_search')),
      'when is rent due',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Rent is due on the first day of the month.'),
      findsOneWidget,
    );
    expect(find.text('Knead the dough for ten minutes.'), findsNothing);
  });

  testWidgets('removing a document asks first', (tester) async {
    final fake = await _pump(tester, [_doc('lease', 'lease.pdf')]);
    await tester.tap(find.byKey(const ValueKey('library_delete_lease')));
    await tester.pumpAndSettle();
    expect(find.text('Remove document?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('library_delete_confirm')));
    await tester.pumpAndSettle();
    expect(fake.deleted, ['lease']);
    expect(find.text('Your document library'), findsOneWidget);
  });
}
