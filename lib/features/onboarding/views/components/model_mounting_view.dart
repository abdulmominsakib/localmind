import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../utils/ascii_scenes.dart';
import 'ascii_canvas.dart';

enum MountPhase {
  /// The model is loading into memory.
  mounting,

  /// Loaded and waiting for the user's choice.
  ready,

  /// Opening chat.
  opening,

  /// Unloading to pick another model.
  unloading,
}

/// Height of the fade between the figure and the text.
const _fadeHeight = 32.0;

/// Full-screen ASCII processor shown while a model mounts, followed by the
/// choice to chat with it or unload it.
///
/// Expects to sit behind a transparent app bar.
class ModelMountingView extends StatefulWidget {
  const ModelMountingView({
    super.key,
    required this.modelName,
    required this.phase,
    required this.onTryChatting,
    required this.onUnload,
  });

  final String modelName;
  final MountPhase phase;
  final VoidCallback onTryChatting;
  final VoidCallback onUnload;

  @override
  State<ModelMountingView> createState() => _ModelMountingViewState();
}

class _ModelMountingViewState extends State<ModelMountingView> {
  /// Written during layout and read when the figure paints.
  final _textInset = ValueNotifier<double>(0);

  @override
  void dispose() {
    _textInset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final topInset = MediaQuery.paddingOf(context).top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight - topInset;
        // Short screens give the text priority over the figure and over
        // holding its place between phases.
        final compact = available < MediaQuery.textScalerOf(context).scale(460);
        final short = available < 420;
        final maxHeight = compact ? available : available * 0.85;
        final fade = short ? 8.0 : _fadeHeight;

        return Stack(
          fit: StackFit.expand,
          children: [
            AsciiCanvas(
              settled: widget.phase != MountPhase.mounting,
              source: _ChipFrames(_textInset),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _ReportHeight(
                onHeight: (height) =>
                    _textInset.value = math.max(0, height - fade),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        background.withValues(alpha: 0),
                        background.withValues(alpha: 0.82),
                        background.withValues(alpha: 0.94),
                      ],
                      stops: const [0, 0.14, 1],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxHeight),
                      child: Padding(
                        padding: .fromLTRB(24, fade, 24, short ? 4 : 12),
                        child: Center(
                          heightFactor: 1,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Cue.onMount(
                              motion: .smooth(),
                              child: Column(
                                mainAxisSize: .min,
                                crossAxisAlignment: .stretch,
                                children: [
                                  Flexible(
                                    child: SingleChildScrollView(
                                      child: Actor(
                                        acts: [.fadeIn(), .slideY(from: 0.08)],
                                        child: _MountingText(
                                          modelName: widget.modelName,
                                          mounting:
                                              widget.phase ==
                                              MountPhase.mounting,
                                          compact: compact,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: short ? 8 : 16),
                                  Actor(
                                    delay: 90.ms,
                                    acts: [.fadeIn(), .slideY(from: 0.08)],
                                    child: _MountingActions(
                                      phase: widget.phase,
                                      sideBySide:
                                          short && constraints.maxWidth >= 500,
                                      onTryChatting: widget.onTryChatting,
                                      onUnload: widget.onUnload,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChipFrames extends AsciiFrameSource {
  const _ChipFrames(this.inset);

  final ValueNotifier<double> inset;

  @override
  double get textInset => inset.value;

  @override
  Listenable get repaint => inset;

  // Leaves room at the sides for the traces.
  @override
  double get widthShare => 0.31;

  /// Late enough for the die to read as about half full.
  @override
  double get stillTime => 6;

  @override
  double fill(
    AsciiSceneRenderer renderer,
    Float32List from,
    Float32List to,
    AsciiGrid grid,
    double t,
    double? since,
  ) {
    renderer.fillChip(from, grid, t, since: since);
    return 0;
  }

  @override
  bool differsFrom(_ChipFrames old) => old.inset != inset;
}

/// Title, description and the low-end device note. Unless `compact`, both
/// phases take the same height so the figure holds still when loading
/// finishes.
class _MountingText extends StatelessWidget {
  const _MountingText({
    required this.modelName,
    required this.mounting,
    required this.compact,
  });

  final String modelName;
  final bool mounting;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final textTheme = theme.textTheme;
    final titleStyle =
        (compact ? textTheme.titleLarge : textTheme.headlineSmall)?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          height: 1.2,
        );
    final description = Padding(
      padding: const .only(top: 10),
      child: Text(
        l10n.setup_mounting_desc,
        textAlign: .center,
        style: (compact ? textTheme.bodyMedium : textTheme.bodyLarge)?.copyWith(
          height: 1.4,
        ),
      ),
    );

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        // In the ready phase the description's room moves above the title.
        if (!mounting && !compact)
          IndexedStack(index: 1, children: [description, const SizedBox()]),
        Semantics(
          key: const ValueKey('title'),
          container: true,
          liveRegion: true,
          header: true,
          child: IndexedStack(
            index: mounting ? 0 : 1,
            alignment: Alignment.bottomCenter,
            children: [
              for (final title in [
                l10n.setup_mounting_title(modelName),
                l10n.setup_mounted_title(modelName),
              ])
                Text(
                  title,
                  textAlign: .center,
                  maxLines: 3,
                  overflow: .ellipsis,
                  style: titleStyle,
                ),
            ],
          ),
        ),
        if (mounting) description,
        const SizedBox(height: 10),
        Text(
          l10n.setup_mounted_note,
          textAlign: .center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: muted,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _MountingActions extends StatelessWidget {
  const _MountingActions({
    required this.phase,
    required this.sideBySide,
    required this.onTryChatting,
    required this.onUnload,
  });

  final MountPhase phase;

  /// Saves height in landscape.
  final bool sideBySide;
  final VoidCallback onTryChatting;
  final VoidCallback onUnload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final ready = phase == MountPhase.ready;

    final primary = ShadButton(
      enabled: ready,
      onPressed: onTryChatting,
      expands: true,
      height: 0,
      padding: const .symmetric(vertical: 14, horizontal: 14),
      child: _BusyLabel(
        busy: phase == MountPhase.opening,
        color: colors.onPrimary,
        label: l10n.setup_try_chatting,
      ),
    );
    final unload = TextButton(
      style: TextButton.styleFrom(foregroundColor: colors.onSurfaceVariant),
      onPressed: ready ? onUnload : null,
      child: _BusyLabel(
        busy: phase == MountPhase.unloading,
        color: colors.onSurfaceVariant,
        label: l10n.unload,
      ),
    );

    if (sideBySide) {
      return Row(
        children: [
          Expanded(child: unload),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: primary),
        ],
      );
    }
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [primary, const SizedBox(height: 4), unload],
    );
  }
}

/// A button label that swaps to a spinner without changing size.
class _BusyLabel extends StatelessWidget {
  const _BusyLabel({
    required this.busy,
    required this.color,
    required this.label,
  });

  final bool busy;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: !busy,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(label, textAlign: .center),
        ),
        if (busy)
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: color,
              semanticsLabel: label,
            ),
          ),
      ],
    );
  }
}

/// Reports its child's height as soon as it has been laid out.
class _ReportHeight extends SingleChildRenderObjectWidget {
  const _ReportHeight({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportHeight(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportHeight renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderReportHeight extends RenderProxyBox {
  _RenderReportHeight(this.onHeight);

  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    onHeight(size.height);
  }
}
