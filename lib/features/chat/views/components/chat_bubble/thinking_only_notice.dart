import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Notice shown below a finished thinking block when the model emitted
/// reasoning without any final answer text.
class ThinkingOnlyNotice extends StatelessWidget {
  const ThinkingOnlyNotice({super.key, required this.hitTokenLimit});

  final bool hitTokenLimit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final background = isDark
        ? AppColors.darkSurfaceInput
        : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedInformationCircle,
              size: 16,
              color: muted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hitTokenLimit
                  ? l10n.thinking_only_max_tokens_notice
                  : l10n.thinking_only_no_answer_notice,
              style: TextStyle(fontSize: 12, height: 1.4, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
