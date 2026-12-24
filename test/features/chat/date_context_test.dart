import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/utils/date_context.dart';

void main() {
  test('names today and lists the coming week, without a clock time', () {
    expect(
      dateContext(
        DateTime(2026, 12, 24, 23, 59),
        offset: const Duration(hours: 6),
      ),
      'Today is Thursday, 2026-12-24 (UTC+06:00).\n'
      'Dates of the coming days:\n'
      '- today: 2026-12-24\n'
      '- tomorrow: 2026-12-25\n'
      '- Saturday: 2026-12-26\n'
      '- Sunday: 2026-12-27\n'
      '- Monday: 2026-12-28\n'
      '- Tuesday: 2026-12-29\n'
      '- Wednesday: 2026-12-30\n'
      '- Thursday: 2026-12-31',
    );
  });

  test('pads the date and handles negative and half-hour offsets', () {
    String line(Duration offset) =>
        dateContext(DateTime(2027, 1, 3), offset: offset);

    expect(line(Duration.zero), contains('Sunday, 2027-01-03 (UTC+00:00)'));
    expect(line(const Duration(hours: -8)), contains('(UTC-08:00)'));
    expect(
      line(const Duration(hours: -3, minutes: -30)),
      contains('(UTC-03:30)'),
    );
    expect(line(const Duration(minutes: -30)), contains('(UTC-00:30)'));
    expect(
      line(const Duration(hours: 5, minutes: 45)),
      contains('(UTC+05:45)'),
    );
  });

  test('defaults to the offset of the date', () {
    expect(dateContext(DateTime.utc(2026, 12, 24)), contains('(UTC+00:00)'));
  });

  test('the coming days cross months and leap days', () {
    final text = dateContext(DateTime(2028, 2, 27), offset: Duration.zero);

    expect(text, contains('- tomorrow: 2028-02-28\n- Tuesday: 2028-02-29'));
    expect(text, endsWith('- Sunday: 2028-03-05'));
  });
}
