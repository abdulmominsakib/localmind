import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/models/engine_display.dart';
import '../../../../core/models/enums.dart';
import '../../../../l10n/app_localizations.dart';
import 'engine_badge.dart';

/// A selectable engine: radio semantics, the whole header taps, and the
/// opened row shows its [details] beneath.
class EngineRow extends StatelessWidget {
  const EngineRow({
    super.key,
    required this.engine,
    required this.spec,
    required this.installed,
    required this.selected,
    required this.onTap,
    this.trailing,
    this.details,
  });

  final EngineId engine;

  /// Compact specs line, e.g. "99 MB · 11 voices".
  final String spec;
  final bool installed;
  final bool selected;
  final VoidCallback onTap;

  /// Sits in the header before the selection radio, e.g. the ⋯ menu.
  final Widget? trailing;

  /// Shown when the row is open.
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final name = engine.displayName(l10n);
    final badge = engine.badge?.label(l10n);

    return Container(
      decoration: BoxDecoration(
        color: selected ? primary.withValues(alpha: 0.05) : null,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? primary
              : theme.colorScheme.outline.withValues(alpha: 0.6),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Semantics(
                container: true,
                button: true,
                checked: selected,
                inMutuallyExclusiveGroup: true,
                label: [
                  name,
                  ?badge,
                  spec,
                  if (installed && engine != EngineId.system) l10n.installed,
                ].join(', '),
                onTap: onTap,
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey('engineRow:${engine.name}'),
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 72),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: (selected ? primary : muted).withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: HugeIcon(
                                icon: engine.icon,
                                size: 22,
                                color: selected ? primary : muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (badge != null)
                                      EngineBadgePill(label: badge),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  spec,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                                if (installed && engine != EngineId.system)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        HugeIcon(
                                          icon: HugeIcons.strokeRoundedTick02,
                                          size: 14,
                                          color: muted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          l10n.installed,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(color: muted),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: trailing == null ? 8 : 52),
                          HugeIcon(
                            icon: selected
                                ? HugeIcons.strokeRoundedCheckmarkCircle01
                                : HugeIcons.strokeRoundedCircle,
                            size: 22,
                            color: selected ? primary : muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (trailing != null)
                PositionedDirectional(
                  end: 36,
                  top: 0,
                  bottom: 0,
                  child: Center(child: trailing),
                ),
            ],
          ),
          if (details != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: details,
            ),
        ],
      ),
    );
  }
}
