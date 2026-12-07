import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/models/engine_display.dart';
import '../../../../core/models/enums.dart';
import '../../../../l10n/app_localizations.dart';

/// The active engine and voice at a glance, with Preview, speed and a
/// custom-text tester.
class NowSpeakingCard extends StatelessWidget {
  const NowSpeakingCard({
    super.key,
    required this.engine,
    required this.voiceName,
    required this.previewing,
    required this.onPreview,
    required this.speed,
    required this.onSpeedChanged,
    required this.customText,
  });

  final EngineId engine;

  /// Null shows "Device default".
  final String? voiceName;
  final bool previewing;
  final VoidCallback onPreview;
  final double speed;
  final ValueChanged<double> onSpeedChanged;

  /// The expandable "Try your own text" section.
  final Widget customText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: HugeIcon(icon: engine.icon, size: 24, color: primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tts_now_speaking,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      engine.displayName(l10n),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      voiceName ?? l10n.tts_device_default_voice,
                      key: const ValueKey('nowSpeakingVoice'),
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ShadButton(
            key: const ValueKey('nowSpeakingPreview'),
            onPressed: onPreview,
            leading: HugeIcon(
              icon: previewing
                  ? HugeIcons.strokeRoundedStop
                  : HugeIcons.strokeRoundedPlay,
              size: 18,
              color: theme.colorScheme.onPrimary,
            ),
            child: Text(previewing ? l10n.stop : l10n.preview),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(l10n.tts_speed, style: theme.textTheme.bodyMedium),
              const Spacer(),
              Text(
                '${speed.toStringAsFixed(2)}x',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          // Zero padding aligns the track with the label; the height keeps a
          // 44px touch target.
          SizedBox(
            height: 44,
            child: Slider(
              padding: EdgeInsets.zero,
              key: const ValueKey('ttsSpeedSlider'),
              value: speed.clamp(0.5, 2.0),
              min: 0.5,
              max: 2.0,
              divisions: 15,
              label: '${speed.toStringAsFixed(2)}x',
              onChanged: onSpeedChanged,
            ),
          ),
          customText,
        ],
      ),
    );
  }
}
