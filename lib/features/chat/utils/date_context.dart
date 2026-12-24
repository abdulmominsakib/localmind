const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Tells a model with tools what day it is, so it can work out dates such as
/// "Saturday". It has no clock time, so the prompt stays the same all day and
/// backends can reuse their prompt cache.
///
/// The coming week is spelled out, one day per line, because small models get
/// the date of a weekday wrong when they have to count from today.
///
/// [offset] is the UTC offset to show, by default that of [date].
String dateContext(DateTime date, {Duration? offset}) {
  String pad(int value, [int width = 2]) =>
      value.toString().padLeft(width, '0');
  String iso(DateTime day) =>
      '${pad(day.year, 4)}-${pad(day.month)}-${pad(day.day)}';

  final zone = offset ?? date.timeZoneOffset;
  final minutes = zone.inMinutes.abs();
  final sign = zone.isNegative ? '-' : '+';
  // UTC, so a daylight saving change can't skip or repeat a day.
  final days = [
    for (var i = 0; i <= 7; i++)
      DateTime.utc(date.year, date.month, date.day + i),
  ];
  return [
    'Today is ${_weekdays[date.weekday - 1]}, ${iso(date)} '
        '(UTC$sign${pad(minutes ~/ 60)}:${pad(minutes % 60)}).',
    'Dates of the coming days:',
    '- today: ${iso(days[0])}',
    '- tomorrow: ${iso(days[1])}',
    for (final day in days.skip(2))
      '- ${_weekdays[day.weekday - 1]}: ${iso(day)}',
  ].join('\n');
}
