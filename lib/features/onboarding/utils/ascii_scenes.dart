/// Brightness fields for the ASCII figures behind the download highlights.
///
/// Pure Dart: every frame is a deterministic function of scene, grid and time.
/// Figure space is centred on the figure and aspect corrected: `x` right, `y`
/// down, in units where the figure radius is about 1.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// One figure per highlight slide, in slide order.
enum AsciiScene { shield, globe, waveform, constellation, stream }

/// A character grid and the placement of the figure inside it, in logical
/// pixels.
class AsciiGrid {
  const AsciiGrid({
    required this.cols,
    required this.rows,
    required this.cellWidth,
    required this.cellHeight,
    required this.centerX,
    required this.centerY,
    required this.radius,
  });

  final int cols;
  final int rows;
  final double cellWidth;
  final double cellHeight;
  final double centerX;
  final double centerY;
  final double radius;

  int get length => cols * rows;

  double x(int col) => ((col + 0.5) * cellWidth - centerX) / radius;
  double y(int row) => ((row + 0.5) * cellHeight - centerY) / radius;
}

/// Renders scenes into `0..1` brightness buffers, reusing its depth buffer.
class AsciiSceneRenderer {
  Float32List _depth = Float32List(0);

  /// Fills `out` (at least [AsciiGrid.length] long, row major) for time `t`
  /// in seconds.
  void fill(AsciiScene scene, Float32List out, AsciiGrid grid, double t) {
    for (var row = 0; row < grid.rows; row++) {
      final y = grid.y(row);
      for (var col = 0; col < grid.cols; col++) {
        final x = grid.x(col);
        final level = switch (scene) {
          AsciiScene.shield => _shield(x, y, t),
          AsciiScene.globe => _globe(x, y, t, grid.cellWidth / grid.radius),
          AsciiScene.waveform => _waveform(grid, col, x, y, t),
          AsciiScene.constellation => _ambient(x, y, t),
          AsciiScene.stream => _stream(x, y, t),
        };
        out[row * grid.cols + col] = level.clamp(0.0, 1.0);
      }
    }
    switch (scene) {
      case AsciiScene.globe:
        _satellites(out, grid, t);
      case AsciiScene.constellation:
        _torus(out, grid, t);
        _sparks(out, grid, t);
      case AsciiScene.shield:
      case AsciiScene.waveform:
      case AsciiScene.stream:
        break;
    }
  }

  /// The processor shown while a model is mounted into memory. `since` is the
  /// time in seconds since loading finished, null while it is still running.
  void fillChip(Float32List out, AsciiGrid grid, double t, {double? since}) {
    final fill = chipFill(t, since: since);
    grid = _alignToPins(grid);
    for (var row = 0; row < grid.rows; row++) {
      final y = grid.y(row);
      for (var col = 0; col < grid.cols; col++) {
        final level = _chip(grid.x(col), y, t, since, fill, col, row);
        out[row * grid.cols + col] = level.clamp(0.0, 1.0);
      }
    }
  }

  void _torus(Float32List out, AsciiGrid grid, double t) {
    const ring = 0.86;
    const tube = 0.31;
    const distance = 4.0;
    if (_depth.length < grid.length) _depth = Float32List(grid.length);
    _depth.fillRange(0, grid.length, 0);

    // Sample finer than a cell so the surface has no holes on large screens.
    final step = 0.55 * grid.cellWidth / grid.radius;
    final around = (math.pi * 2 * (ring + tube) / step).ceil().clamp(90, 800);
    final across = (math.pi * 2 * tube / step).ceil().clamp(30, 260);

    final tilt = 0.52 + 0.24 * math.sin(t * 0.45);
    final spin = t * 0.5;
    final ca = math.cos(tilt), sa = math.sin(tilt);
    final cb = math.cos(spin), sb = math.sin(spin);

    for (var i = 0; i < around; i++) {
      final phi = i * math.pi * 2 / around;
      final cp = math.cos(phi), sp = math.sin(phi);
      for (var j = 0; j < across; j++) {
        final theta = j * math.pi * 2 / across;
        final ct = math.cos(theta), st = math.sin(theta);
        // Point and normal: ring in the x/y plane, tilted about x, then
        // turned about the view axis.
        final px = (ring + tube * ct) * cp;
        final py = (ring + tube * ct) * sp;
        final pz = tube * st;
        final ty = py * ca - pz * sa;
        final tz = py * sa + pz * ca;
        final wx = px * cb - ty * sb;
        final wy = px * sb + ty * cb;
        final depth = 1 / (distance - tz);
        final scale = distance * depth;
        final col = ((grid.centerX + wx * scale * grid.radius) / grid.cellWidth)
            .floor();
        final row =
            ((grid.centerY + wy * scale * grid.radius) / grid.cellHeight)
                .floor();
        if (col < 0 || row < 0 || col >= grid.cols || row >= grid.rows) {
          continue;
        }
        final index = row * grid.cols + col;
        if (depth <= _depth[index]) continue;
        _depth[index] = depth;

        final nx = ct * cp, ny = ct * sp, nz = st;
        final tny = ny * ca - nz * sa;
        final tnz = ny * sa + nz * ca;
        final wnx = nx * cb - tny * sb;
        final wny = nx * sb + tny * cb;
        final diffuse = math.max(
          0.0,
          wnx * _lightX + wny * _lightY + tnz * _lightZ,
        );
        // Bands travelling round the ring make the rotation readable.
        final band = 0.5 + 0.5 * math.sin(phi * 9 - t * 3);
        out[index] = (0.14 + 0.78 * diffuse + 0.14 * band * diffuse).clamp(
          0.0,
          1.0,
        );
      }
    }
  }
}

const _lightX = -0.52;
const _lightY = -0.62;
const _lightZ = 0.59;

double _smooth(double from, double to, double value) {
  final u = ((value - from) / (to - from)).clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

/// Stable pseudo random value in `0..1`.
double asciiHash(int a, [int b = 0]) {
  var h = (a * 374761393 + b * 668265263) & 0x7fffffff;
  h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
  return ((h ^ (h >> 16)) & 0xffff) / 0x10000;
}

/// Very faint drifting field reaching the screen edges.
double _ambient(double x, double y, double t) {
  final wave =
      math.sin(x * 2.3 + y * 1.1 + t * 0.35) +
      math.sin(y * 3.1 - x * 0.7 - t * 0.27);
  return 0.062 + 0.026 * wave;
}

double _shield(double x, double y, double t) {
  const half = 0.92;
  final ax = x.abs();
  final top = -1.04 + 0.13 * math.pow((ax / half).clamp(0.0, 1.0), 0.7);
  final u = ((y + 0.12) / 1.27).clamp(0.0, 1.0);
  final width = half * (1 - math.pow(u, 2.1));
  final side = width - ax;
  final inside = math.min(side, math.min(y - top, 1.15 - y));

  if (inside <= 0) {
    final distance = math.sqrt(x * x + y * y);
    final ripple = math.pow(math.max(0.0, math.sin(distance * 9 - t * 2.4)), 8);
    final halo = inside > -0.09 ? 0.0 : 1.0;
    return halo *
        math.max(
          _ambient(x, y, t),
          0.3 * ripple * (1 - _smooth(1.2, 2.4, distance)),
        );
  }

  // A diagonal band of light crossing the face every few seconds.
  final sweep = (t * 0.9) % 4.2 - 2.1;
  final offset = (x + y * 0.55 - sweep) / 0.2;
  final gleam = math.exp(-offset * offset);

  if (inside < 0.14) {
    // Raised rim lit from the upper left.
    final facing = y - top < side ? 0.95 : (x < 0 ? 0.86 : 0.62);
    return facing + 0.3 * gleam;
  }
  if (inside < 0.23) return 0.08 + 0.25 * gleam;

  final hy = y + 0.16;
  final hole = math.sqrt(x * x + hy * hy) - 0.23;
  final stemHalf = 0.09 + 0.10 * ((y + 0.02) / 0.48);
  final stem = math.max(ax - stemHalf, math.max(-0.02 - y, y - 0.46));
  final keyhole = math.min(hole, stem);
  if (keyhole < 0) return 0;
  if (keyhole < 0.1) return 0.92 - 0.2 * (x + hy);

  // Two faceted halves give the face its bevel.
  final facet = x < 0 ? 0.50 : 0.30;
  return facet - 0.10 * y + 0.42 * gleam;
}

const _globeRadius = 0.93;

double _globe(double x, double y, double t, double cell) {
  final nx = x / _globeRadius, ny = y / _globeRadius;
  final rr = nx * nx + ny * ny;
  if (rr >= 1) {
    // A dark moat keeps the silhouette crisp.
    final edge = math.sqrt(rr);
    if (edge < 1.13) return 0;
    return _ambient(x, y, t);
  }
  final nz = math.sqrt(1 - rr);
  final diffuse = math.max(0.0, nx * _lightX + ny * _lightY + nz * _lightZ);

  // Tip the north pole towards the viewer, then spin about the axis.
  const tilt = 0.42;
  final gy = ny * math.cos(tilt) - nz * math.sin(tilt);
  final gz = ny * math.sin(tilt) + nz * math.cos(tilt);
  final lat = math.asin(gy.clamp(-1.0, 1.0));
  final lon = math.atan2(nx, gz) - t * 0.35;

  const spacing = math.pi / 6;
  double toLine(double angle) =>
      (angle - (angle / spacing).roundToDouble() * spacing).abs();
  final width = cell * 0.42 / math.max(0.45, nz);
  final onGrid =
      toLine(lat) < width ||
      (lat.abs() < 1.35 && toLine(lon) * math.cos(lat) < width);

  final land =
      math.sin(lon * 2 + math.sin(lat * 3) * 1.6) +
      math.sin(lat * 4 + lon) +
      math.sin(lon * 3 - lat * 2);
  if (rr > 0.87) return 0.52 + 0.46 * diffuse;
  if (onGrid) return 0.55 + 0.43 * diffuse;
  // A floor under the unlit half keeps the disc reading as a solid ball.
  return 0.23 + (land > 0.45 ? 0.3 : 0.1) * diffuse;
}

void _satellites(Float32List out, AsciiGrid grid, double t) {
  void splat(double x, double y, double size, double level) {
    final left = ((grid.centerX + (x - size) * grid.radius) / grid.cellWidth)
        .floor();
    final right = ((grid.centerX + (x + size) * grid.radius) / grid.cellWidth)
        .floor();
    final top = ((grid.centerY + (y - size) * grid.radius) / grid.cellHeight)
        .floor();
    final bottom = ((grid.centerY + (y + size) * grid.radius) / grid.cellHeight)
        .floor();
    for (var row = math.max(0, top); row <= bottom && row < grid.rows; row++) {
      for (
        var col = math.max(0, left);
        col <= right && col < grid.cols;
        col++
      ) {
        final dx = grid.x(col) - x, dy = grid.y(row) - y;
        if (dx * dx + dy * dy > size * size) continue;
        final index = row * grid.cols + col;
        if (level > out[index]) out[index] = level;
      }
    }
  }

  // radius, inclination, roll, speed
  const orbits = [
    (1.32, 0.30, -0.38, 0.9),
    (1.22, 0.52, 0.62, -0.65),
    (1.45, 0.16, 0.12, 0.45),
  ];
  for (var i = 0; i < orbits.length; i++) {
    final (radius, inclination, roll, speed) = orbits[i];
    void orbitPoint(double angle, double size, double level) {
      final ox = math.cos(angle) * radius;
      final oy = math.sin(angle) * radius * inclination;
      final z = math.sin(angle);
      final x = ox * math.cos(roll) - oy * math.sin(roll);
      final y = ox * math.sin(roll) + oy * math.cos(roll);
      // Hidden while behind the planet.
      if (z < 0 && x * x + y * y < _globeRadius * _globeRadius) return;
      splat(x, y, size, level);
    }

    final head = t * speed + i * 2.1;
    for (var k = 0; k < 90; k++) {
      orbitPoint(k * math.pi * 2 / 90, 0.032, 0.3);
    }
    for (var k = 8; k > 0; k--) {
      orbitPoint(head - speed.sign * k * 0.07, 0.04, 0.75 - k * 0.065);
    }
    orbitPoint(head, 0.11, 1);
  }
}

double _waveform(AsciiGrid grid, int col, double x, double y, double t) {
  double height(double at, double phase) {
    final window = math.exp(-math.pow(at / 1.14, 6).toDouble());
    final voice =
        math.sin(at * 3.4 - t * 2.6 + phase) * 0.6 +
        math.sin(at * 8.3 + t * 3.9 + phase * 2) * 0.4;
    final swell = 0.78 + 0.22 * math.sin(t * 1.7 + at * 2.2 + phase);
    return window * (0.26 + 1.0 * voice.abs()) * swell;
  }

  // Bars two cells wide, with a dim taller layer showing through the gaps.
  final front = col % 3 != 2;
  final barX = grid.x(col - col % 3) + 0.5 * grid.cellWidth / grid.radius;
  final h = front ? height(barX, 0) : height(x, 1.9) * 1.2;
  final ay = y.abs();
  final cell = grid.cellHeight / grid.radius;
  if (ay < cell * 0.55) return front ? 0.66 : 0.42;
  if (ay <= h) {
    if (!front) return 0.17 + 0.13 * (1 - ay / h);
    final lit = col % 3 == 0 ? 0.0 : 0.08;
    return ay > h - cell ? 0.94 : 0.86 - 0.22 * (ay / h) - lit;
  }
  // Faint reflection lines beyond the bars.
  final echo = math.pow(math.max(0.0, math.cos((ay - h) * 13 - t * 3)), 10);
  return math.max(_ambient(x, y, t), 0.2 * echo * math.exp(-(ay - h) * 2.2));
}

double _stream(double x, double y, double t) {
  final ax = x.abs();

  // Download arrow dropping into a tray.
  final shaft = math.max(ax - 0.21, math.max(-0.78 - y, y - 0.06));
  final head = math.max(
    (ax - 0.66 * ((0.62 - y) / 0.56)) * 0.65,
    math.max(0.06 - y, y - 0.62),
  );
  final arrow = math.min(shaft, head);
  if (arrow <= 0) {
    final flow = math.pow(0.5 + 0.5 * math.sin(y * 8 - t * 6), 2);
    return (x < 0 ? 0.74 : 0.56) + 0.4 * flow;
  }
  final base = math.max(ax - 1.0, math.max(0.86 - y, y - 1.08));
  final walls = math.max((ax - 0.915).abs() - 0.085, (y - 0.82).abs() - 0.26);
  final tray = math.min(base, walls);
  if (tray <= 0) return y < 0.95 ? 0.9 : 0.55;

  // Glyph rain, funnelled into the arrow above it.
  final spread = 0.42 + 0.95 * _smooth(-0.6, -2.4, y) + _smooth(-0.6, 0.6, y);
  final u = x / spread * 11;
  final lane = u.floor();
  final speed = 0.55 + asciiHash(lane, 3) * 0.75;
  final length = 0.6 + asciiHash(lane, 7) * 0.9;
  final period = length + 0.5 + asciiHash(lane, 11);
  final behind = (t * speed + asciiHash(lane, 13) * period - y) % period;
  var rain = 0.0;
  if (behind < length) {
    final fade = 1 - behind / length;
    rain = behind < 0.09 ? 0.95 : 0.55 * fade * fade + 0.06;
  }
  final focus = 1 - _smooth(0.5, 1.5, ax);
  final calm = 1 - 0.75 * _smooth(0.0, 0.5, y);
  rain *= (0.38 + 0.62 * focus) * calm;
  if (math.min(arrow, tray) < 0.1) return 0;
  return math.max(_ambient(x, y, t), rain);
}

void _sparks(Float32List out, AsciiGrid grid, double t) {
  for (var i = 0; i < 26; i++) {
    final angle = asciiHash(i, 1) * math.pi * 2 + t * 0.06;
    final reach = 1.28 + asciiHash(i, 2) * 0.9;
    final glow = math.sin(t * (1.2 + asciiHash(i, 3) * 2) + i * 2.4);
    if (glow <= 0) continue;
    final col =
        ((grid.centerX + math.cos(angle) * reach * grid.radius) /
                grid.cellWidth)
            .floor();
    final row =
        ((grid.centerY + math.sin(angle) * reach * grid.radius) /
                grid.cellHeight)
            .floor();
    void light(int c, int r, double level) {
      if (c < 0 || r < 0 || c >= grid.cols || r >= grid.rows) return;
      final index = r * grid.cols + c;
      if (level > out[index]) out[index] = level;
    }

    light(col, row, 0.25 + 0.75 * glow);
    if (glow > 0.75) {
      light(col - 1, row, 0.3);
      light(col + 1, row, 0.3);
      light(col, row - 1, 0.3);
      light(col, row + 1, 0.3);
    }
  }
}

/// Puts the pins a whole number of columns apart and the centre on a cell
/// corner, so every pin covers the same cells and the package is symmetric.
AsciiGrid _alignToPins(AsciiGrid grid) {
  final columns = (_pinPitch * grid.radius / grid.cellWidth).round();
  double snap(double at, double cell) => (at / cell).roundToDouble() * cell;
  return AsciiGrid(
    cols: grid.cols,
    rows: grid.rows,
    cellWidth: grid.cellWidth,
    cellHeight: grid.cellHeight,
    centerX: snap(grid.centerX, grid.cellWidth),
    centerY: snap(grid.centerY, grid.cellHeight),
    radius: columns < 2 ? grid.radius : columns * grid.cellWidth / _pinPitch,
  );
}

/// How full the die is, `0..1`. Native loading reports no progress, so while
/// mounting it eases towards [chipMountingCeiling] and never claims to finish.
double chipFill(double t, {double? since}) {
  double mounting(double at) => math.min(
    chipMountingCeiling,
    0.06 + (chipMountingCeiling - 0.06) * (1 - math.exp(-math.max(0, at) / 7)),
  );
  if (since == null) return mounting(t);
  final from = mounting(t - since);
  return from + (1 - from) * _smooth(0, 0.6, since);
}

const chipMountingCeiling = 0.85;

const _chipHalf = 0.74;
const _dieHalf = 0.44;
const _pinTip = 0.98;
const _pinPitch = 0.22;

/// Outermost pin centre; six pins a side.
const _pinReach = 2.5 * _pinPitch;

double _chip(
  double x,
  double y,
  double t,
  double? since,
  double fill,
  int col,
  int row,
) {
  final level = _chipBoard(x, y, t, since, fill, col, row);
  if (since == null || since < 0.4 || since > 2.2) return level;
  // One ring leaving the package as the model arrives.
  final progress = (since - 0.4) / 1.8;
  final off = (math.sqrt(x * x + y * y) - 0.6 - progress * 2.3).abs();
  final ring = math.max(0.0, 1 - off / 0.16) * (1 - progress);
  return math.max(level, ring);
}

double _chipBoard(
  double x,
  double y,
  double t,
  double? since,
  double fill,
  int col,
  int row,
) {
  final ax = x.abs(), ay = y.abs();
  final edge = math.max(ax, ay);
  final breath = 0.5 + 0.5 * math.sin(t * 1.8);
  final settled = since == null ? 0.0 : _smooth(0.4, 1.1, since);

  // Square package with clipped corners.
  if (edge <= _chipHalf && ax + ay <= _chipHalf * 2 - 0.1) {
    final rim = math.min(_chipHalf - edge, (_chipHalf * 2 - 0.1 - ax - ay));
    if (rim < 0.11) {
      final lit = ay > ax ? y < 0 : x < 0;
      return (lit ? 0.96 : 0.66) - 0.08 * settled * (1 - breath);
    }
    if (edge <= _dieHalf) return _die(x, y, t, fill, settled, col, row);
    if (edge <= _dieHalf + 0.085) {
      return 0.6 - 0.14 * settled * (1 - breath);
    }
    // Pin one marker, then bond wires from the die to each pin.
    final mx = x + 0.535, my = y + 0.535;
    if (mx * mx + my * my < 0.0045) return 0.85;
    final lateral = ax > ay ? y : x;
    if (edge > _dieHalf + 0.13 && _laneOffset(lateral) < 0.035) return 0.3;
    return 0.1;
  }

  // Pins and the traces that feed them, one sector for each side.
  var level = 0.0;
  var clear = false;
  void side(int index, double u, double v) {
    if (u <= _chipHalf) return;
    // Traces fan out on their way to the screen edge.
    final spread = 1 + 0.9 * ((u - 1.08) / 0.4).clamp(0.0, 1.0);
    final lane = v / spread;
    if (lane.abs() > _pinReach + _pinPitch / 2) return;
    final pin = ((lane / _pinPitch) + 2.5).round().clamp(0, 5);
    final offset = (v - (pin - 2.5) * _pinPitch * spread).abs();
    if (u <= _pinTip) {
      if (offset < 0.056) {
        level = math.max(level, 0.8);
      } else {
        clear = true;
      }
      return;
    }
    if (offset >= 0.046) {
      if (offset < 0.085) clear = true;
      return;
    }
    final id = index * 6 + pin;
    final speed = 0.55 + asciiHash(id, 3) * 0.6;
    final length = 0.35 + asciiHash(id, 7) * 0.3;
    final period = length + 0.45 + asciiHash(id, 11) * 0.7;
    // `u` falls as time passes, so packets run into the pins head first.
    final behind = (u + t * speed + asciiHash(id, 13) * period) % period;
    var data = 0.0;
    if (behind < length) {
      final churn = asciiHash(col * 131 + row, (t * 9).floor());
      data = behind < 0.1
          ? 0.98
          : (0.85 - 0.5 * behind / length) * (0.6 + 0.4 * churn);
    }
    final flow = since == null ? 1.0 : 1 - _smooth(0.0, 0.6, since);
    final rest = 0.18 + 0.08 * settled * breath;
    level = math.max(level, math.max(rest, data * flow));
  }

  side(0, -x, y);
  side(1, x, y);
  side(2, -y, x);
  side(3, y, x);
  if (level > 0) return level;
  if (clear || edge < _pinTip + 0.05) return 0;
  return _ambient(x, y, t);
}

/// Distance from `v` to the nearest pin centre line.
double _laneOffset(double v) {
  final pin = ((v / _pinPitch) + 2.5).round().clamp(0, 5);
  return (v - (pin - 2.5) * _pinPitch).abs();
}

double _die(
  double x,
  double y,
  double t,
  double fill,
  double settled,
  int col,
  int row,
) {
  // Glyphs rising from the bottom under a rippling surface.
  final surface =
      _dieHalf -
      fill * _dieHalf * 2 +
      0.028 * math.sin(x * 11 + t * 4) * (1 - fill * fill);
  var active = 0.05;
  if (fill >= 1 || y > surface) {
    final shimmer = asciiHash(col * 92821 + row, (t * 7 + col * 0.37).floor());
    active = y - surface < 0.09 && fill < 1 ? 1 : 0.5 + 0.42 * shimmer;
  }
  if (settled <= 0) return active;

  // A breathing glow with a check mark cut into it.
  final mark = math.min(
    _segment(x, y, -0.27, 0.01, -0.09, 0.21),
    _segment(x, y, -0.09, 0.21, 0.28, -0.21),
  );
  // Kept faint so the mark stands out.
  final glow =
      0.07 +
      0.13 * (0.5 + 0.5 * math.sin(t * 1.8)) +
      0.08 * (1 - math.sqrt(x * x + y * y) / _dieHalf).clamp(0.0, 1.0);
  final calm = mark < 0.082 ? 1.0 : (mark < 0.17 ? 0.0 : glow);
  return active + (calm - active) * settled;
}

double _segment(
  double x,
  double y,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final dx = x2 - x1, dy = y2 - y1;
  final along = (((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)).clamp(
    0.0,
    1.0,
  );
  final ex = x - x1 - dx * along, ey = y - y1 - dy * along;
  return math.sqrt(ex * ex + ey * ey);
}
