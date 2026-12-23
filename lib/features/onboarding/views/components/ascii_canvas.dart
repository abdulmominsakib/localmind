import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../utils/ascii_scenes.dart';

const _cellWidth = 8.0;
const _cellHeight = 13.0;
const _frame = Duration(milliseconds: 50);

/// Longest step the animation takes at once. Native model loading can stall
/// the UI thread, and resuming must not look like a jump.
const _maxStep = 0.25;

const _ramp = '.:-=+*#%@';
const _scramble = r'<>/\|{}01';

/// Colour steps between the dim and bright theme colours.
const _shades = 32;

/// What an [AsciiCanvas] draws.
abstract class AsciiFrameSource {
  const AsciiFrameSource();

  /// Height at the bottom taken by text. Figures are centred between it and
  /// the app bar.
  double get textInset;

  /// Largest figure radius as a share of the width.
  double get widthShare => 0.36;

  /// Moment shown when animations are disabled.
  double get stillTime => 2.2;

  /// Repaints the canvas in addition to its own clock.
  Listenable? get repaint => null;

  /// Fills `from` for time `t`. A result above zero dissolves that far into
  /// `to`, which must then be filled too. `since` is the time since the canvas
  /// was settled, null before that.
  double fill(
    AsciiSceneRenderer renderer,
    Float32List from,
    Float32List to,
    AsciiGrid grid,
    double t,
    double? since,
  );

  bool differsFrom(covariant AsciiFrameSource old);
}

/// Full-bleed animated ASCII art, capped at 20 frames a second.
class AsciiCanvas extends StatefulWidget {
  const AsciiCanvas({super.key, required this.source, this.settled = false});

  final AsciiFrameSource source;

  /// Marks the moment the source measures its `since` from.
  final bool settled;

  @override
  State<AsciiCanvas> createState() => _AsciiCanvasState();
}

class _AsciiCanvasState extends State<AsciiCanvas>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  final _field = _AsciiField();
  var _last = Duration.zero;
  var _clock = 0.0;
  var _still = false;
  double? _settledAt;

  // Muted by TickerMode and idle while the app is in the background.
  late final Ticker _ticker = createTicker(_onTick);

  /// Repaints only when the clock crosses into the next frame step.
  void _onTick(Duration elapsed) {
    final delta = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _clock += delta.clamp(0.0, _maxStep);
    final perSecond = 1000 / _frame.inMilliseconds;
    _time.value = (_clock * perSecond).floor() / perSecond;
  }

  @override
  void initState() {
    super.initState();
    if (widget.settled) _settledAt = 0;
  }

  @override
  void didUpdateWidget(AsciiCanvas old) {
    super.didUpdateWidget(old);
    if (!widget.settled) {
      _settledAt = null;
    } else if (!old.settled) {
      _settledAt = _time.value;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _ticker.stop();
      _time.value = widget.source.stillTime;
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _AsciiPainter(
              field: _field,
              time: _time,
              source: widget.source,
              settledAt: _settledAt,
              still: _still,
              bright: colors.primary,
              dim: colors.onSurfaceVariant,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
              topInset: MediaQuery.paddingOf(context).top,
            ),
          ),
        ),
      ),
    );
  }
}

/// Glyph atlas and per-frame buffers, kept between paints.
class _AsciiField {
  final renderer = AsciiSceneRenderer();
  Float32List from = Float32List(0);
  Float32List to = Float32List(0);
  Float32List transforms = Float32List(0);
  Float32List rects = Float32List(0);
  Int32List colors = Int32List(0);

  ui.Image? _atlas;
  double _atlasRatio = 0;

  void reserve(int cells) {
    if (colors.length >= cells) return;
    from = Float32List(cells);
    to = Float32List(cells);
    transforms = Float32List(cells * 4);
    rects = Float32List(cells * 4);
    colors = Int32List(cells);
  }

  /// White glyphs in one row, rasterised at device resolution.
  ui.Image atlas(double ratio) {
    final current = _atlas;
    if (current != null && _atlasRatio == ratio) return current;
    current?.dispose();

    const glyphs = '$_ramp$_scramble';
    final width = (_cellWidth * ratio).ceil();
    final height = (_cellHeight * ratio).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var i = 0; i < glyphs.length; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: glyphs[i],
          style: TextStyle(
            fontFamily: 'Menlo',
            fontFamilyFallback: const ['Courier', 'monospace'],
            fontSize: 11.5 * ratio,
            fontWeight: FontWeight.w700,
            height: 1,
            color: const Color(0xFFFFFFFF),
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      final cell = Rect.fromLTWH(
        (i * width).toDouble(),
        0,
        width.toDouble(),
        height.toDouble(),
      );
      canvas.save();
      canvas.clipRect(cell);
      painter.paint(
        canvas,
        cell.center - Offset(painter.width / 2, painter.height / 2),
      );
      canvas.restore();
      painter.dispose();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width * glyphs.length, height);
    picture.dispose();
    _atlasRatio = ratio;
    return _atlas = image;
  }

  void dispose() {
    _atlas?.dispose();
    _atlas = null;
  }
}

class _AsciiPainter extends CustomPainter {
  _AsciiPainter({
    required this.field,
    required this.time,
    required this.source,
    required this.settledAt,
    required this.still,
    required this.bright,
    required this.dim,
    required this.pixelRatio,
    required this.topInset,
  }) : super(repaint: Listenable.merge([time, source.repaint]));

  final _AsciiField field;
  final ValueNotifier<double> time;
  final AsciiFrameSource source;
  final double? settledAt;
  final bool still;
  final Color bright;
  final Color dim;
  final double pixelRatio;
  final double topInset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cols = (size.width / _cellWidth).ceil();
    final rows = (size.height / _cellHeight).ceil();
    final textTop = size.height - source.textInset;
    final stage = math.max(0.0, textTop - topInset);
    // Figures reach about 1.15 radii above and below their centre.
    final radius = math.max(
      32.0,
      math.min(size.width * source.widthShare, stage * 0.42),
    );
    final grid = AsciiGrid(
      cols: cols,
      rows: rows,
      cellWidth: _cellWidth,
      cellHeight: _cellHeight,
      centerX: size.width / 2,
      centerY: topInset + math.max(stage / 2, radius * 1.05),
      radius: radius,
    );
    field.reserve(grid.length);

    final t = time.value;
    final since = settledAt == null
        ? null
        // A still frame shows the settled state, not its first instant.
        : (still ? 10.0 : math.max(0.0, t - settledAt!));
    final mix = source.fill(
      field.renderer,
      field.from,
      field.to,
      grid,
      t,
      since,
    );

    final atlas = field.atlas(pixelRatio);
    final glyphWidth = (_cellWidth * pixelRatio).ceilToDouble();
    final glyphHeight = (_cellHeight * pixelRatio).ceilToDouble();
    final scale = 1 / pixelRatio;
    final tick = (t * 20).floor();
    // Short viewports have text over the figure, so the whole field recedes.
    final presence = 0.4 + 0.6 * ((size.height - 300) / 220).clamp(0.0, 1.0);

    final shades = [
      for (var i = 0; i <= _shades; i++)
        Color.lerp(dim, bright, i / _shades)!.toARGB32() & 0x00FFFFFF,
    ];

    var count = 0;
    for (var row = 0; row < rows; row++) {
      final y = (row + 0.5) * _cellHeight;
      // Recede under the app bar and under the slide text.
      final underBar = topInset <= 0
          ? 1.0
          : 0.35 + 0.65 * (y / (topInset * 1.3)).clamp(0.0, 1.0);
      final underText = 1 - 0.8 * ((y - textTop + 24) / 48).clamp(0.0, 1.0);
      final fade = presence * underBar * underText;

      for (var col = 0; col < cols; col++) {
        final cell = row * cols + col;
        var level = field.from[cell];
        var glyph = -1;
        if (mix > 0) {
          final threshold = asciiHash(col, row);
          final next = field.to[cell];
          if ((threshold - mix).abs() < 0.09 && math.max(level, next) > 0.14) {
            level = math.max(0.45, math.max(level, next));
            glyph =
                _ramp.length +
                (asciiHash(cell, tick) * _scramble.length).floor();
          } else if (threshold < mix) {
            level = next;
          }
        }
        if (level <= 0.02) continue;
        if (glyph < 0) glyph = (level * (_ramp.length - 1)).round();

        final i = count * 4;
        field.transforms[i] = scale;
        field.transforms[i + 1] = 0;
        field.transforms[i + 2] = col * _cellWidth;
        field.transforms[i + 3] = row * _cellHeight;
        field.rects[i] = glyph * glyphWidth;
        field.rects[i + 1] = 0;
        field.rects[i + 2] = (glyph + 1) * glyphWidth;
        field.rects[i + 3] = glyphHeight;
        // Alpha has a floor so the faint field stays visible.
        final alpha = (0.14 + 0.86 * level * math.sqrt(level)) * fade;
        field.colors[count] =
            ((alpha * 255).round() << 24) | shades[(level * _shades).round()];
        count++;
      }
    }

    canvas.drawRawAtlas(
      atlas,
      Float32List.sublistView(field.transforms, 0, count * 4),
      Float32List.sublistView(field.rects, 0, count * 4),
      Int32List.sublistView(field.colors, 0, count),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_AsciiPainter old) =>
      source.differsFrom(old.source) ||
      old.settledAt != settledAt ||
      old.still != still ||
      old.bright != bright ||
      old.dim != dim ||
      old.pixelRatio != pixelRatio ||
      old.topInset != topInset;
}
