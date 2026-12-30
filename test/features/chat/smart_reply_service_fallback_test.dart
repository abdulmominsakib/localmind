import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/data/smart_reply_service.dart';

void main() {
  group('keyword fallback', () {
    final service = SmartReplyService();

    test('does not take ordinary words for code', () {
      for (final text in [
        'A dysfunctional family can still love each other.',
        'The function of sleep is not fully understood.',
        'I was in a class of thirty students.',
        'Available\nfrom 9am to 5pm.',
        'Notes:\nfrom what I can see, it is fine.',
      ]) {
        expect(
          service.getFallbackReplies(text),
          isNot(contains('Explain this code')),
          reason: text,
        );
      }
    });

    test('still recognises code', () {
      for (final text in [
        'Try this:\n```dart\nprint(1);\n```',
        'Use function add(a, b) { return a + b; } here.',
        'Start with def main(): and go from there.',
        'import os\nprint(os.getcwd())',
        'from pathlib import Path',
        'Declare it as const total = 3; first.',
      ]) {
        expect(
          service.getFallbackReplies(text),
          contains('Explain this code'),
          reason: text,
        );
      }
    });

    test('does not turn a personal problem into a bug report', () {
      for (final text in [
        'That sounds like a real problem between you two.',
        'The issue is that you both feel unheard.',
        'It is not broken, and you have not failed.',
      ]) {
        expect(
          service.getFallbackReplies(text),
          isNot(contains('How do I fix this error?')),
          reason: text,
        );
      }
    });

    test('still recognises errors', () {
      expect(
        service.getFallbackReplies('That exception means the file is missing.'),
        contains('How do I fix this error?'),
      );
      expect(
        service.getFallbackReplies('The app crashed on two errors.'),
        contains('How do I fix this error?'),
      );
      expect(
        service.getFallbackReplies('Try debugging the loop first.'),
        contains('How do I fix this error?'),
      );
      expect(
        service.getFallbackReplies('We debugged that path yesterday.'),
        contains('How do I fix this error?'),
      );
    });

    test('matches whole words only', () {
      // "plan" in "explanation", "story" in "history", "table" in
      // "comfortable", "format" in "information".
      for (final text in [
        'That explanation covers it.',
        'The history of Rome is long.',
        'Make yourself comfortable.',
        'Here is some information.',
      ]) {
        expect(
          service.getFallbackReplies(text),
          contains('Tell me more'),
          reason: text,
        );
      }
    });

    test('keeps the topic replies for the words themselves', () {
      expect(
        service.getFallbackReplies('Here is a plan for the week.'),
        contains('Give me more options'),
      );
      expect(
        service.getFallbackReplies('We planned the trip last month.'),
        contains('Give me more options'),
      );
      expect(
        service.getFallbackReplies('I summarized the notes for you.'),
        contains('Can you make it shorter?'),
      );
      expect(
        service.getFallbackReplies('I translated the email into French.'),
        contains('Can you make it shorter?'),
      );
      expect(
        service.getFallbackReplies('I put the numbers in a table.'),
        contains('Format this as a markdown table'),
      );
      expect(
        service.getFallbackReplies('Here is a short story about a fox.'),
        contains('Can you make it shorter?'),
      );
      expect(
        service.getFallbackReplies('Thanks, see you tomorrow.'),
        contains('You\'re welcome!'),
      );
    });

    test('offers yes or no only for a yes-or-no question', () {
      expect(service.getFallbackReplies('Would you like an example?'), [
        'Yes, please.',
        'No, thank you.',
        'Can you explain more?',
      ]);
      // "is it" inside "this item".
      expect(
        service.getFallbackReplies('What about this item?'),
        contains('Sure, tell me more.'),
      );
    });
  });
}
