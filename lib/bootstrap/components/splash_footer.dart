import 'package:cue/cue.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../bootstrap_screen.dart';
import 'bootstrap_error_view.dart';

/// What hangs under the splash logo: the wordmark, which fades in as the
/// logo settles, then the startup stage or the error with its retry.
///
/// Must sit under a [Cue].
class SplashFooter extends StatelessWidget {
  const SplashFooter({
    super.key,
    required this.title,
    required this.status,
    required this.isDark,
    required this.isError,
    required this.showStatus,
    this.error,
    this.onRetry,
  });

  final String title;
  final String status;
  final bool isDark;
  final bool isError;
  final bool showStatus;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        Actor(
          delay: BootstrapScreen.wordmarkDelay,
          acts: [.fadeIn(), .slideY(from: 0.3)],
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'Menlo',
              fontFamilyFallback: const ['Courier', 'monospace'],
              fontSize: 22,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: isDark
                  ? AppColors.darkPrimaryText
                  : AppColors.lightPrimaryText,
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (isError)
          BootstrapErrorView(error: error, isDark: isDark, onRetry: onRetry)
        else
          // Fixed height: nothing shifts when the status appears.
          SizedBox(
            height: 24,
            child: Cue.onToggle(
              toggled: showStatus,
              motion: .smooth(),
              acts: [.fadeIn()],
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.darkMutedText
                      : AppColors.lightMutedText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
