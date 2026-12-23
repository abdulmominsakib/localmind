import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/onboarding/utils/ascii_scenes.dart';

const _grid = AsciiGrid(
  cols: 52,
  rows: 70,
  cellWidth: 8,
  cellHeight: 13,
  centerX: 206,
  centerY: 311,
  radius: 148,
);

Float32List _render(AsciiScene scene, double t, [AsciiGrid grid = _grid]) {
  final out = Float32List(grid.length);
  AsciiSceneRenderer().fill(scene, out, grid, t);
  return out;
}

int _differences(Float32List a, Float32List b) {
  var count = 0;
  for (var i = 0; i < a.length; i++) {
    if ((a[i] - b[i]).abs() > 0.2) count++;
  }
  return count;
}

void main() {
  for (final scene in AsciiScene.values) {
    test('${scene.name} is bounded, deterministic and animated', () {
      for (final t in [0.0, 0.7, 2.2, 13.5, 3600.0]) {
        final frame = _render(scene, t);
        expect(frame.every((v) => v.isFinite && v >= 0 && v <= 1), isTrue);
        expect(frame.where((v) => v > 0.5).length, greaterThan(40));
      }
      expect(_render(scene, 2.2), _render(scene, 2.2));
      expect(
        _differences(_render(scene, 2.2), _render(scene, 3.0)),
        greaterThan(20),
      );
    });

    test('${scene.name} reaches the screen edges faintly', () {
      final frame = _render(scene, 2.2);
      final top = frame.sublist(0, _grid.cols * 4);
      final bottom = frame.sublist(_grid.length - _grid.cols * 4);
      expect(top.where((v) => v > 0.02).length, greaterThan(top.length ~/ 2));
      expect(
        bottom.where((v) => v > 0.02).length,
        greaterThan(bottom.length ~/ 2),
      );
    });
  }

  group('chip', () {
    Float32List chip(double t, {double? since}) {
      final out = Float32List(_grid.length);
      AsciiSceneRenderer().fillChip(out, _grid, t, since: since);
      return out;
    }

    test('is bounded, deterministic and animated in both phases', () {
      for (final t in [0.0, 2.2, 13.5, 3600.0]) {
        for (final since in [null, 0.0, 0.3, 1.0, 30.0]) {
          final frame = chip(t, since: since);
          expect(frame.every((v) => v.isFinite && v >= 0 && v <= 1), isTrue);
          expect(frame.where((v) => v > 0.5).length, greaterThan(100));
        }
      }
      expect(chip(2.2), chip(2.2));
      expect(_differences(chip(2.2), chip(3.0)), greaterThan(20));
      expect(_differences(chip(2.2, since: 10), chip(2.2)), greaterThan(40));
    });

    test('never claims to finish until loading has', () {
      var previous = 0.0;
      for (final t in [0.0, 1.0, 5.0, 20.0, 3600.0]) {
        final fill = chipFill(t);
        expect(fill, greaterThanOrEqualTo(previous));
        expect(fill, lessThanOrEqualTo(chipMountingCeiling));
        previous = fill;
      }
      expect(chipFill(4, since: 0), closeTo(chipFill(4), 1e-9));
      expect(chipFill(4.6, since: 0.6), 1);
    });

    test('differs from every tour figure', () {
      for (final scene in AsciiScene.values) {
        expect(_differences(chip(2.2), _render(scene, 2.2)), greaterThan(200));
      }
    });
  });

  test('figures are distinct', () {
    final frames = [for (final s in AsciiScene.values) _render(s, 2.2)];
    for (var i = 0; i < frames.length; i++) {
      for (var j = i + 1; j < frames.length; j++) {
        expect(_differences(frames[i], frames[j]), greaterThan(200));
      }
    }
  });

  test('a renderer can be reused across grid sizes', () {
    final renderer = AsciiSceneRenderer();
    for (final grid in const [
      AsciiGrid(
        cols: 4,
        rows: 3,
        cellWidth: 8,
        cellHeight: 13,
        centerX: 16,
        centerY: 13,
        radius: 32,
      ),
      _grid,
    ]) {
      for (final scene in AsciiScene.values) {
        final out = Float32List(grid.length);
        renderer.fill(scene, out, grid, 1);
        expect(out, _render(scene, 1, grid));
      }
    }
  });
}
