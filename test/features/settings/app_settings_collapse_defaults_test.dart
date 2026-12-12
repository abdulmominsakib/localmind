import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

void main() {
  test('a new install starts with thinking and tool calls collapsed', () {
    final settings = AppSettings();

    expect(settings.autoCollapseThinking, isTrue);
    expect(settings.autoCollapseToolCalls, isTrue);
  });

  test('settings saved before the defaults changed keep both open', () {
    final restored = AppSettings.fromMap(const <String, dynamic>{});

    expect(restored.autoCollapseThinking, isFalse);
    expect(restored.autoCollapseToolCalls, isFalse);
  });

  test('a saved choice is kept either way', () {
    for (final collapse in [true, false]) {
      final restored = AppSettings.fromMap(
        AppSettings(
          autoCollapseThinking: collapse,
          autoCollapseToolCalls: collapse,
        ).toMap(),
      );

      expect(restored.autoCollapseThinking, collapse);
      expect(restored.autoCollapseToolCalls, collapse);
    }
  });
}
