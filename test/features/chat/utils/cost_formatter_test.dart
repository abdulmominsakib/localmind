import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/utils/cost_formatter.dart';

void main() {
  group('formatReplyCost', () {
    test('returns null for null, negative, or non-finite values', () {
      expect(formatReplyCost(null, freeLabel: 'Free'), isNull);
      expect(formatReplyCost(-0.001, freeLabel: 'Free'), isNull);
      expect(formatReplyCost(double.nan, freeLabel: 'Free'), isNull);
      expect(formatReplyCost(double.infinity, freeLabel: 'Free'), isNull);
    });

    test('formats zero as freeLabel', () {
      expect(formatReplyCost(0.0, freeLabel: 'Free'), 'Free');
    });

    test('formats sub-ten-thousandth values with <\$0.0001', () {
      expect(formatReplyCost(0.000032, freeLabel: 'Free'), '<\$0.0001');
      expect(formatReplyCost(0.000099, freeLabel: 'Free'), '<\$0.0001');
    });

    test(
      'formats small, medium, and larger costs with appropriate precision',
      () {
        expect(formatReplyCost(0.0004, freeLabel: 'Free'), '\$0.0004');
        expect(formatReplyCost(0.0036, freeLabel: 'Free'), '\$0.0036');
        expect(formatReplyCost(0.015, freeLabel: 'Free'), '\$0.015');
        expect(formatReplyCost(0.12, freeLabel: 'Free'), '\$0.12');
        expect(formatReplyCost(1.25, freeLabel: 'Free'), '\$1.25');
      },
    );
  });

  group('formatDetailedReplyCost', () {
    test('returns null for null, negative, or non-finite values', () {
      expect(formatDetailedReplyCost(null, freeLabel: 'Free'), isNull);
      expect(formatDetailedReplyCost(-1, freeLabel: 'Free'), isNull);
      expect(formatDetailedReplyCost(double.nan, freeLabel: 'Free'), isNull);
      expect(
        formatDetailedReplyCost(double.negativeInfinity, freeLabel: 'Free'),
        isNull,
      );
    });

    test('formats zero as freeLabel', () {
      expect(formatDetailedReplyCost(0.0, freeLabel: 'Free'), 'Free');
    });

    test('formats tiny values up to 6 decimals and caps below \$0.000001', () {
      expect(
        formatDetailedReplyCost(0.0000004, freeLabel: 'Free'),
        '<\$0.000001',
      );
      expect(
        formatDetailedReplyCost(0.000032, freeLabel: 'Free'),
        '\$0.000032',
      );
      expect(formatDetailedReplyCost(0.0004, freeLabel: 'Free'), '\$0.0004');
      expect(formatDetailedReplyCost(0.00125, freeLabel: 'Free'), '\$0.00125');
    });

    test('formats larger values cleanly', () {
      expect(formatDetailedReplyCost(0.015, freeLabel: 'Free'), '\$0.015');
      expect(formatDetailedReplyCost(0.12, freeLabel: 'Free'), '\$0.12');
      expect(formatDetailedReplyCost(1.25, freeLabel: 'Free'), '\$1.25');
    });
  });
}
