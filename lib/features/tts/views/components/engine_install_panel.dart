import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// What an engine is and what installing it costs, with the Install button.
class EngineInstallPanel extends StatelessWidget {
  const EngineInstallPanel({
    super.key,
    required this.description,
    required this.sizeLabel,
    required this.onInstall,
  });

  final String description;
  final String sizeLabel;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        ShadButton(
          key: const ValueKey('engineInstall'),
          onPressed: onInstall,
          child: Text('${l10n.install} · $sizeLabel'),
        ),
      ],
    );
  }
}
