import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../data/tools/tool_grant.dart';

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
  final List<ToolGrant> tools;
  final ValueChanged<ToolGrant> onRemove;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.toolName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                    // Two servers can have a tool of the same name, so the
                    // row says whose tool this is.
                    if (tool.serverLabel case final server?)
                      Text(
                        l10n.tool_approval_server(server),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('auto_approved_tool_remove_${tool.id}'),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.auto_approved_tool_remove(tool.toolName),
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
