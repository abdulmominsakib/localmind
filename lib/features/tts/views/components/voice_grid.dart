import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/models/enums.dart';
import '../../../../l10n/app_localizations.dart';
import 'voice_tile.dart';

/// A neural engine's voices in two columns, grouped by gender.
class VoiceGrid extends StatelessWidget {
  const VoiceGrid({
    super.key,
    required this.voices,
    required this.selectedId,
    required this.previewingId,
    required this.onSelect,
    required this.onPreview,
    this.downloadedIds,
    this.onDownload,
  });

  final List<Voice> voices;
  final String? selectedId;

  /// The voice whose preview is playing, if any.
  final String? previewingId;
  final ValueChanged<Voice> onSelect;
  final ValueChanged<Voice> onPreview;

  /// Voices that are on the device; null means all of them (voices that are
  /// not offer [onDownload] instead of a preview).
  final Set<String>? downloadedIds;
  final ValueChanged<Voice>? onDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = [
      (l10n.voice_female, voices.where((v) => v.gender == 'f').toList()),
      (l10n.voice_male, voices.where((v) => v.gender == 'm').toList()),
      (
        l10n.voice_other,
        voices.where((v) => v.gender != 'f' && v.gender != 'm').toList(),
      ),
    ].where((group) => group.$2.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, group) in groups) ...[
          VoiceGroupLabel(label: label),
          VoiceTileWrap(
            children: [
              for (final voice in group)
                VoiceGridTile(
                  key: ValueKey('voiceTile:${voice.id}'),
                  voice: voice,
                  selected: voice.id == selectedId,
                  previewing: voice.id == previewingId,
                  downloaded: downloadedIds?.contains(voice.id) ?? true,
                  onSelect: () => onSelect(voice),
                  onPreview: () => onPreview(voice),
                  onDownload: onDownload == null
                      ? null
                      : () => onDownload!(voice),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class VoiceGroupLabel extends StatelessWidget {
  const VoiceGroupLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Lays children out in two equal columns.
class VoiceTileWrap extends StatelessWidget {
  const VoiceTileWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 8.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class VoiceGridTile extends StatelessWidget {
  const VoiceGridTile({
    super.key,
    required this.voice,
    required this.selected,
    required this.previewing,
    required this.downloaded,
    required this.onSelect,
    required this.onPreview,
    this.onDownload,
  });

  final Voice voice;
  final bool selected;
  final bool previewing;
  final bool downloaded;
  final VoidCallback onSelect;
  final VoidCallback onPreview;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canDownload = !downloaded && onDownload != null;
    return VoiceTile(
      title: voice.name,
      subtitle: switch (voice.accent) {
        'US' => l10n.tts_accent_us,
        'UK' => l10n.tts_accent_uk,
        _ => null,
      },
      selected: selected && downloaded,
      onSelect: downloaded ? onSelect : (onDownload ?? () {}),
      actionKey: ValueKey('voicePreview:${voice.id}'),
      actionIcon: canDownload
          ? HugeIcons.strokeRoundedDownload01
          : previewing
          ? HugeIcons.strokeRoundedStop
          : HugeIcons.strokeRoundedPlay,
      actionTooltip: canDownload
          ? l10n.install
          : previewing
          ? l10n.stop
          : l10n.tts_preview_voice_tooltip(voice.name),
      onAction: canDownload ? onDownload : onPreview,
    );
  }
}
