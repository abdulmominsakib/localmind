import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Screen header: a back button when the screen was pushed on top of
/// something, the drawer's menu button when it is a shell destination.
class TtsHeader extends StatelessWidget {
  const TtsHeader({
    super.key,
    required this.title,
    required this.showBack,
    required this.onBack,
    required this.onMenu,
  });

  final String title;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final backIcon = rtl
        ? HugeIcons.strokeRoundedArrowRight01
        : HugeIcons.strokeRoundedArrowLeft01;

    return Container(
      padding: EdgeInsetsDirectional.only(
        start: 8,
        end: 16,
        top: MediaQuery.paddingOf(context).top + 8,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        children: [
          IconButton(
            key: ValueKey(showBack ? 'ttsBackButton' : 'ttsMenuButton'),
            tooltip: showBack
                ? MaterialLocalizations.of(context).backButtonTooltip
                : MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: showBack ? onBack : onMenu,
            icon: HugeIcon(
              icon: showBack ? backIcon : HugeIcons.strokeRoundedMenu01,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
