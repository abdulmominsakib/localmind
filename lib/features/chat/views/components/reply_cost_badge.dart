import 'package:flutter/material.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/utils/cost_formatter.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Compact muted label showing the provider-reported USD cost for a single
/// assistant reply (for example, OpenRouter's per-reply usage cost).
class ReplyCostBadge extends StatelessWidget {
  const ReplyCostBadge({super.key, required this.costUsd, this.onTap});

  final double costUsd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = formatReplyCost(
      costUsd,
      freeLabel: l10n.openrouter_pricing_free,
    );
    if (label == null) return const SizedBox.shrink();

    final detailed = formatDetailedReplyCost(
      costUsd,
      freeLabel: l10n.openrouter_pricing_free,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final badge = InkWell(
      key: const ValueKey('reply_cost_badge'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: TextStyle(
            fontSize: 11.5,
            color: muted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );

    if (detailed == null) return badge;
    return Tooltip(message: l10n.reply_cost_tooltip(detailed), child: badge);
  }
}
