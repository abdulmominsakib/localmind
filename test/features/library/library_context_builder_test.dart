import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/library/data/models/library_document.dart';
import 'package:localmind/features/library/utils/library_context_builder.dart';

LibraryHit _hit(int ordinal, String text) => LibraryHit(
  documentId: 'd',
  documentName: 'lease.pdf',
  ordinal: ordinal,
  text: text,
  score: 1,
);

void main() {
  test('numbers passages and names their documents for citation', () {
    final context = LibraryContextBuilder.build([
      _hit(0, 'Rent is due on the 1st.'),
      _hit(3, 'Pets need a deposit.'),
    ]);
    expect(
      context,
      contains('[1] lease.pdf (part 1)\nRent is due on the 1st.'),
    );
    expect(context, contains('[2] lease.pdf (part 4)\nPets need a deposit.'));
  });

  test('tells the model when nothing matched', () {
    expect(LibraryContextBuilder.build(const []), contains('no passage'));
  });

  test('caps the size of the added context', () {
    final hits = List.generate(20, (i) => _hit(i, 'x' * 900));
    final context = LibraryContextBuilder.build(hits);
    expect(
      context.length,
      lessThanOrEqualTo(LibraryContextBuilder.maxContextChars),
    );
    expect(context, contains('[1]'));
  });

  test('always keeps the best passage even if it alone is long', () {
    final context = LibraryContextBuilder.build([_hit(0, 'y' * 8000)]);
    expect(context, contains('y' * 8000));
  });

  test('puts the user\'s message after the passages', () {
    expect(
      LibraryContextBuilder.withMessage('PASSAGES', 'When is rent due?'),
      'PASSAGES\n\n---\nMy message:\nWhen is rent due?',
    );
    expect(LibraryContextBuilder.withMessage('PASSAGES', '  '), 'PASSAGES');
  });
}
