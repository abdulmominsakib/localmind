import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// The tools the user chose "Always accept" for, each with a button that
/// makes the app ask again before it runs.
class AutoApprovedToolsList extends StatelessWidget {
  const AutoApprovedToolsList({
    super.key,
    required this.title,
    required this.tools,
    required this.onRemove,
  });

  final String title;
  final List<String> tools;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        for (final tool in tools)
          Row(
            children: [
              Expanded(
                child: Text(
                  tool,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
              IconButton(
                key: ValueKey('auto_approved_tool_remove_$tool'),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.auto_approved_tool_remove(tool),
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedCancel01,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: () => onRemove(tool),
              ),
            ],
          ),
      ],
    );
  }
}
