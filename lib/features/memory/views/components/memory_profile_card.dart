import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';

import 'memory_section_card.dart';

class MemoryProfileCard extends StatelessWidget {
  const MemoryProfileCard({
    super.key,
    required this.profile,
    required this.onEdit,
  });

  final String profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasProfile = profile.trim().isNotEmpty;
    return MemorySectionCard(
      child: InkWell(
        key: const ValueKey('memory_profile_card'),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedUserCircle,
                    size: 20,
                    color: scheme.onSurface,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.memory_about_you,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedPencilEdit01,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                hasProfile ? profile : l10n.memory_about_you_empty,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: hasProfile
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
