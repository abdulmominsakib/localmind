import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// One selectable voice: the whole tile selects, and a separate 48px button
/// on its end previews (or downloads) it.
class VoiceTile extends StatelessWidget {
  const VoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onSelect,
    this.subtitle,
    this.badge,
    this.actionIcon,
    this.actionTooltip,
    this.actionKey,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final Widget? badge;
  final bool selected;
  final VoidCallback onSelect;

  /// Icon of the end button; null hides the button.
  final List<List<dynamic>>? actionIcon;
  final String? actionTooltip;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: [title, ?subtitle].join(', '),
      onTap: onSelect,
      excludeSemantics: true,
      child: Stack(
        children: [
          Material(
            color: selected
                ? primary.withValues(alpha: 0.08)
                : Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selected
                    ? primary
                    : theme.colorScheme.outline.withValues(alpha: 0.6),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              onTap: onSelect,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: 12,
                    end: actionIcon == null ? 12 : 52,
                    top: 8,
                    bottom: 8,
                  ),
                  child: Row(
                    children: [
                      HugeIcon(
                        icon: selected
                            ? HugeIcons.strokeRoundedCheckmarkCircle01
                            : HugeIcons.strokeRoundedCircle,
                        size: 18,
                        color: selected ? primary : muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: selected ? primary : null,
                                  ),
                                ),
                                ?badge,
                              ],
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (actionIcon != null)
            PositionedDirectional(
              end: 2,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  key: actionKey,
                  tooltip: actionTooltip,
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: onAction,
                  icon: HugeIcon(icon: actionIcon!, size: 20, color: muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
