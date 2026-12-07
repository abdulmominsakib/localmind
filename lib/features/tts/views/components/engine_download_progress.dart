import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// A download's progress bar with percent and size, and a Cancel button.
class EngineDownloadProgress extends StatelessWidget {
  const EngineDownloadProgress({
    super.key,
    required this.fraction,
    required this.receivedBytes,
    required this.totalBytes,
    required this.onCancel,
  });

  final double fraction;
  final int receivedBytes;
  final int totalBytes;
  final VoidCallback onCancel;

  static String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final known = totalBytes > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            key: const ValueKey('engineDownloadBar'),
            value: known ? fraction : null,
            minHeight: 6,
            color: theme.colorScheme.primary,
            backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                known
                    ? l10n.tts_download_progress(
                        (fraction * 100).toStringAsFixed(0),
                        _mb(receivedBytes),
                        _mb(totalBytes),
                      )
                    : l10n.downloading_status,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            ShadButton.outline(
              key: const ValueKey('engineDownloadCancel'),
              size: ShadButtonSize.sm,
              onPressed: onCancel,
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
