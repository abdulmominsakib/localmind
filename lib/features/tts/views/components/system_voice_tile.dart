import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/system_voice.dart';
import 'voice_tile.dart';

/// One selectable row in the device voice list.
class SystemVoiceTile extends StatelessWidget {
  const SystemVoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.voice,
    this.previewing = false,
    this.onPreview,
  });

  final String title;
  final String? subtitle;

  /// Null for the "Default" row.
  final SystemVoice? voice;
  final bool selected;
  final bool previewing;
  final VoidCallback onTap;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: VoiceTile(
        title: title,
        subtitle: subtitle,
        badge: voice == null ? null : SystemVoiceQualityBadge(voice: voice!),
        selected: selected,
        onSelect: onTap,
        actionIcon: onPreview == null
            ? null
            : previewing
            ? HugeIcons.strokeRoundedStop
            : HugeIcons.strokeRoundedPlay,
        actionTooltip: previewing ? l10n.stop : l10n.sys_voice_preview,
        onAction: onPreview,
      ),
    );
  }
}

/// Small pill naming a voice's quality tier or that it needs internet.
class SystemVoiceQualityBadge extends StatelessWidget {
  const SystemVoiceQualityBadge({super.key, required this.voice});

  final SystemVoice voice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = switch ((voice.requiresNetwork, voice.quality)) {
      (true, _) => l10n.sys_voice_needs_internet,
      (_, SystemVoiceQuality.premium) => l10n.sys_voice_quality_premium,
      (_, SystemVoiceQuality.enhanced) => l10n.sys_voice_quality_enhanced,
      (_, SystemVoiceQuality.high) => l10n.sys_voice_quality_high,
      _ => null,
    };
    if (label == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final color = voice.requiresNetwork
        ? theme.colorScheme.onSurface.withValues(alpha: 0.6)
        : theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
