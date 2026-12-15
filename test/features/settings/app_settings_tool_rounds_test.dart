import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

void main() {
  test('the tool round limit round-trips', () {
    final restored = AppSettings.fromMap(
      AppSettings(maxToolRounds: 40).toMap(),
    );

    expect(restored.maxToolRounds, 40);
    expect(restored.copyWith(maxToolRounds: 3).maxToolRounds, 3);
  });

  test('a saved limit above the most the app allows is brought down', () {
    for (final saved in <Object?>[101, 5000, 1e12]) {
      final restored = AppSettings.fromMap({'maxToolRounds': saved});

      expect(restored.maxToolRounds, AppSettings.maxToolRoundsLimit);
    }
    expect(
      AppSettings.fromMap({
        'maxToolRounds': AppSettings.maxToolRoundsLimit,
      }).maxToolRounds,
      AppSettings.maxToolRoundsLimit,
    );
  });

  test('settings saved without a usable limit get the default', () {
    for (final saved in <Object?>[null, 0, -4, 'many']) {
      final restored = AppSettings.fromMap({'maxToolRounds': saved});

      expect(restored.maxToolRounds, AppSettings.defaultMaxToolRounds);
    }
  });
}
