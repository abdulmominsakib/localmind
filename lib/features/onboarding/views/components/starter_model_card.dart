import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/app_localizations.dart';

class StarterModelCard extends StatelessWidget {
  const StarterModelCard({
    super.key,
    required this.name,
    required this.size,
    required this.onStart,
    required this.onCancel,
    this.progress,
    this.error,
    this.paused = false,
  });

  final String name;
  final String? size;
  final VoidCallback onStart;
  final VoidCallback onCancel;
  final double? progress;
  final String? error;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = size == null
        ? l10n.setup_chat
        : paused
        ? l10n.resume
        : error != null
        ? l10n.retry
        : l10n.setup_download;
    return Container(
      padding: const .all(20),
      decoration: BoxDecoration(
        borderRadius: .circular(14),
        border: Border.all(color: colors.primary.withValues(alpha: 0.45)),
        color: colors.primary.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedSmartPhone01,
                size: 20,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.recommended,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: .w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            name,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: .w700),
          ),
          const SizedBox(height: 8),
          Text(
            size == null
                ? l10n.new_chat_on_device_detail
                : l10n.setup_phone_detail,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          if (size != null) ...[
            const SizedBox(height: 12),
            Text(size!, style: theme.textTheme.labelLarge),
          ],
          const SizedBox(height: 22),
          if (progress != null) ...[
            LinearProgressIndicator(
              value: progress,
              borderRadius: .circular(6),
              minHeight: 6,
            ),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text('${(progress! * 100).round()}%'),
                TextButton(onPressed: onCancel, child: Text(l10n.cancel)),
              ],
            ),
          ] else ...[
            if (error != null)
              Padding(
                padding: const .only(bottom: 12),
                child: Text(error!, style: TextStyle(color: colors.error)),
              ),
            ShadButton(
              expands: true,
              height: 0,
              padding: const .symmetric(vertical: 14, horizontal: 12),
              onPressed: onStart,
              child: Text(label, textAlign: .center),
            ),
          ],
        ],
      ),
    );
  }
}
