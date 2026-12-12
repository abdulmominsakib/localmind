import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/models/components/model_tile.dart';

void main() {
  test('compactContext shortens round context sizes', () {
    expect(ModelTile.compactContext(128000), '128K');
    expect(ModelTile.compactContext(131072), '128K');
    expect(ModelTile.compactContext(262144), '256K');
    expect(ModelTile.compactContext(4096), '4K');
    expect(ModelTile.compactContext(4000), '4K');
    expect(ModelTile.compactContext(32768), '32K');
    expect(ModelTile.compactContext(1500), '1500');
    expect(ModelTile.compactContext(999000), '999K');
  });

  test('compactContext shows a million tokens or more in millions', () {
    expect(ModelTile.compactContext(1000000), '1M');
    expect(ModelTile.compactContext(1048576), '1M');
    expect(ModelTile.compactContext(1100000), '1.1M');
    expect(ModelTile.compactContext(1800000), '1.8M');
    expect(ModelTile.compactContext(2000000), '2M');
    expect(ModelTile.compactContext(2097152), '2M');
    expect(ModelTile.compactContext(1234567), '1.2M');
    expect(ModelTile.compactContext(1950000), '2M');
    expect(ModelTile.compactContext(1572864), '1.5M');
    expect(ModelTile.compactContext(10485760), '10M');
  });
}
