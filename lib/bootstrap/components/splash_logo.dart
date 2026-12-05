import 'package:cue/cue.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../features/chat/utils/ascii_logo.dart';
import '../../features/chat/views/components/message_list/ascii_logo_view.dart';

/// The splash logo: it opens on the line-art brain the native launch screen
/// shows (`splash_brain` on Android, `LaunchBrain` on iOS), at the same size
/// and place, then grows and dissolves it into the scrambling ASCII logo.
///
/// Must sit under a [Cue] and be centred on the whole screen, like the
/// native splash, for the handoff to line up.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, required this.semanticLabel});

  final String semanticLabel;

  /// The logo's box, as [AsciiLogoView] draws it.
  static const size = Size(252, 250);

  /// Side of the brain's square on the native splash, in logical pixels.
  /// Keep in step with the native assets `tool/generate_splash_brain.py`
  /// writes: 180 fits inside Android 12's 192dp splash icon circle.
  static const nativeSide = 180.0;

  /// The line-art brain, white, to be tinted.
  static const brain = AssetImage('assets/images/splash_brain.png');

  static const _startScale = nativeSide / 250;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ascii = AsciiLogoView(
      logo: AsciiLogo.localMind,
      semanticLabel: semanticLabel,
    );
    if (MediaQuery.disableAnimationsOf(context)) return ascii;

    return SizedBox.fromSize(
      size: size,
      child: Stack(
        alignment: .center,
        children: [
          Actor(
            motion: .easeOut(const Duration(milliseconds: 700)),
            acts: [
              .fadeIn(motion: .easeOut(const Duration(milliseconds: 350))),
              .scale(from: _startScale),
            ],
            child: ascii,
          ),
          IgnorePointer(
            child: Actor(
              motion: .easeOut(const Duration(milliseconds: 700)),
              acts: [
                .fadeOut(delay: const Duration(milliseconds: 120)),
                .scale(from: _startScale),
              ],
              child: Image(
                image: brain,
                width: 250,
                height: 250,
                color: isDark
                    ? AppColors.darkPrimaryText
                    : AppColors.lightPrimaryText,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
