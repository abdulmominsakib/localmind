import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../l10n/app_localizations.dart';

/// One item of an engine's overflow menu.
class EngineMenuEntry {
  const EngineMenuEntry({
    required this.label,
    required this.onSelected,
    this.checked = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onSelected;

  /// Marks the current choice in a list of options.
  final bool checked;
  final bool destructive;
}

/// The ⋯ menu holding an engine's variants and its delete action.
class EngineOverflowMenu extends StatelessWidget {
  const EngineOverflowMenu({super.key, required this.entries});

  final List<EngineMenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return PopupMenuButton<int>(
      key: const ValueKey('engineOverflowMenu'),
      tooltip: l10n.tts_more_options,
      constraints: const BoxConstraints(minWidth: 200),
      icon: HugeIcon(
        icon: HugeIcons.strokeRoundedMoreVertical,
        size: 20,
        color: muted,
      ),
      onSelected: (index) => entries[index].onSelected(),
      itemBuilder: (context) => [
        for (var i = 0; i < entries.length; i++) ...[
          if (entries[i].destructive && i > 0) const PopupMenuDivider(),
          PopupMenuItem<int>(
            value: i,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: entries[i].checked
                      ? HugeIcon(
                          icon: HugeIcons.strokeRoundedTick02,
                          size: 16,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    entries[i].label,
                    style: entries[i].destructive
                        ? TextStyle(color: theme.colorScheme.error)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
