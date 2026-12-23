import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../utils/ascii_scenes.dart';
import 'ascii_canvas.dart';

/// Full-bleed animated ASCII figures that follow the carousel's page position,
/// dissolving from one scene into the next as it is swiped.
class AsciiTourBackground extends StatelessWidget {
  const AsciiTourBackground({
    super.key,
    required this.controller,
    required this.textInset,
  });

  /// Page `n` shows scene `n % 5`.
  final PageController controller;

  /// Height at the bottom taken by the slide text. Figures are centred
  /// between it and the app bar.
  final double textInset;

  @override
  Widget build(BuildContext context) =>
      AsciiCanvas(source: _TourFrames(controller, textInset));
}

class _TourFrames extends AsciiFrameSource {
  const _TourFrames(this.controller, this.textInset);

  final PageController controller;

  @override
  final double textInset;

  @override
  Listenable get repaint => controller;

  double get _page {
    if (controller.positions.length == 1 &&
        controller.position.hasContentDimensions) {
      return controller.page!;
    }
    return controller.initialPage.toDouble();
  }

  @override
  double fill(
    AsciiSceneRenderer renderer,
    Float32List from,
    Float32List to,
    AsciiGrid grid,
    double t,
    double? since,
  ) {
    const scenes = AsciiScene.values;
    final page = _page;
    var index = page.floor();
    var mix = page - index;
    if (mix > 0.999) {
      index++;
      mix = 0;
    }
    if (mix < 0.001) mix = 0;
    renderer.fill(scenes[index % scenes.length], from, grid, t);
    if (mix > 0) {
      renderer.fill(scenes[(index + 1) % scenes.length], to, grid, t);
    }
    return mix;
  }

  @override
  bool differsFrom(_TourFrames old) =>
      old.controller != controller || old.textInset != textInset;
}
