import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/library/utils/library_search_index.dart';

IndexedChunk _chunk(String doc, int ordinal, String text) => IndexedChunk(
  documentId: doc,
  documentName: '$doc.txt',
  ordinal: ordinal,
  text: text,
);

void main() {
  final index = LibrarySearchIndex([
    _chunk('recipes', 0, 'Bake the bread at 220 degrees for thirty minutes.'),
    _chunk('recipes', 1, 'Mix flour, water, salt and yeast into a dough.'),
    _chunk('lease', 0, 'The tenant pays rent on the first day of each month.'),
    _chunk('lease', 1, 'Pets are allowed with a deposit of 300 dollars.'),
  ]);

  test('ranks the passage that matches the question first', () {
    final hits = index.search('When is the rent due each month?');
    expect(hits.first.documentId, 'lease');
    expect(hits.first.ordinal, 0);
  });

  test('matches plurals against singulars', () {
    final hits = index.search('pet deposits');
    expect(hits.first.text, contains('Pets are allowed'));
  });

  test('document names are searchable', () {
    final hits = index.search('recipes');
    expect(hits.map((h) => h.documentId).toSet(), {'recipes'});
  });

  test('stopword-only or unrelated queries return nothing', () {
    expect(index.search('what is the'), isEmpty);
    expect(index.search('quantum chromodynamics'), isEmpty);
  });

  test('respects the limit', () {
    expect(index.search('the dough bread rent pets', limit: 2), hasLength(2));
  });

  test('CJK text without spaces still matches', () {
    final cjk = LibrarySearchIndex([
      _chunk('notes', 0, '明天下午三点开会'),
      _chunk('notes', 1, '买牛奶和面包'),
    ]);
    expect(cjk.search('开会').first.ordinal, 0);
  });

  test('empty index returns nothing', () {
    expect(LibrarySearchIndex(const []).search('anything'), isEmpty);
  });

  test('snippet starts at the first line that matches the query', () {
    const text =
        '# Lease\n\n## Rent\nRent is due monthly.\n## Pets\nPets need a deposit.';
    expect(
      LibrarySearchIndex.snippet(text, 'pet deposit'),
      '…## Pets\nPets need a deposit.',
    );
    expect(LibrarySearchIndex.snippet(text, 'lease'), text);
    expect(LibrarySearchIndex.snippet(text, 'nothing here'), text);
  });
}
