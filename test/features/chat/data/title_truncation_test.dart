import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/utils/text_truncation.dart';
import 'package:localmind/features/chat/data/title_generation_service.dart';

bool _wellFormed(String s) {
  // A lone surrogate makes Text throw "string is not well-formed UTF-16".
  final units = s.codeUnits;
  for (var i = 0; i < units.length; i++) {
    final u = units[i];
    if (u >= 0xD800 && u <= 0xDBFF) {
      if (i + 1 >= units.length) return false;
      final n = units[i + 1];
      if (n < 0xDC00 || n > 0xDFFF) return false;
      i++;
    } else if (u >= 0xDC00 && u <= 0xDFFF) {
      return false;
    }
  }
  return true;
}

void main() {
  group('first message title', () {
    final service = TitleGenerationService();

    test('does not split an emoji at the 50 unit cut', () {
      // 49 ASCII letters then an emoji: unit 49 is the high surrogate.
      final message = '${'a' * 49}😀 and more text after it';
      final title = service.truncateFirstMessageTitle(message);
      expect(_wellFormed(title), isTrue);
      expect(title, '${'a' * 49}😀...');
    });

    test('keeps a ZWJ family emoji whole', () {
      final message = '${'b' * 49}👨‍👩‍👧 tail tail tail';
      final title = service.truncateFirstMessageTitle(message);
      expect(_wellFormed(title), isTrue);
      expect(title.startsWith('${'b' * 49}👨‍👩‍👧'), isTrue);
    });

    test('truncates Arabic text unchanged in meaning', () {
      final message = 'مرحبا ' * 20;
      final title = service.truncateFirstMessageTitle(message);
      expect(title.endsWith('...'), isTrue);
      expect(_wellFormed(title), isTrue);
    });
  });

  group('truncateChars', () {
    test('returns short text untouched', () {
      expect(truncateChars('😀😀', 2), '😀😀');
    });

    test('counts graphemes for the 100 char preview', () {
      final text = '😀' * 150;
      final preview = truncateChars(text, 100);
      expect(_wellFormed(preview), isTrue);
      expect(preview, '${'😀' * 100}...');
    });

    test('returns exact-limit emoji string untouched without ellipsis', () {
      final text = '😀' * 30;
      expect(truncateChars(text, 30), text);
    });

    test('does not split an emoji at the 30 char app bar cut', () {
      final text = '${'a' * 29}😀 hello world';
      final result = truncateChars(text, 30);
      expect(_wellFormed(result), isTrue);
      expect(result, '${'a' * 29}😀...');
    });

    test('keeps flag emoji and combining marks whole', () {
      final flag = '${'a' * 9}🇯🇵 extra';
      expect(truncateChars(flag, 10), '${'a' * 9}🇯🇵...');
      final accented = '${'a' * 9}e\u0301 extra';
      expect(truncateChars(accented, 10), '${'a' * 9}e\u0301...');
    });

    test('trimRight strips trailing spaces before ellipsis', () {
      expect(
        truncateChars('hello world   more', 14, trimRight: true),
        'hello world...',
      );
      expect(truncateChars('hello ', 10, trimRight: true), 'hello ');
    });
  });
}
