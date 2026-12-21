import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Controls context shifting (sliding history window) inside Chat Settings.
class ContextSlidingSection extends StatelessWidget {
  const ContextSlidingSection({
    super.key,
    required this.enabled,
    required this.historyLimit,
    required this.isDark,
    required this.onEnabledChanged,
    required this.onHistoryLimitChanged,
  });

  static const List<int?> historyLimitOptions = [null, 4, 8, 12, 20];

  final bool enabled;
  final int? historyLimit;
  final bool isDark;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<int?> onHistoryLimitChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final titleColor = isDark ? Colors.white : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.context_sliding_title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.context_sliding_desc,
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ShadSwitch(
              key: const ValueKey('context_sliding_switch'),
              value: enabled,
              onChanged: onEnabledChanged,
            ),
          ],
        ),
        if (enabled) ...[
          const SizedBox(height: 12),
          Text(
            l10n.context_history_limit_label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final limit in historyLimitOptions)
                ChoiceChip(
                  key: ValueKey('context_history_limit_${limit ?? 'auto'}'),
                  label: Text(
                    limit == null
                        ? l10n.context_history_limit_auto
                        : l10n.context_history_limit_count(limit),
                  ),
                  selected: historyLimit == limit,
                  onSelected: (_) => onHistoryLimitChanged(limit),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
