import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Copies the GGUF engine and generation report so a user can attach it to
/// a bug report about slow on-device replies.
class GgufDiagnosticsButton extends ConsumerWidget {
  const GgufDiagnosticsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            key: const ValueKey('copy_gguf_diagnostics'),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final report = ref.read(ggufDiagnosticsProvider).report();
              await Clipboard.setData(ClipboardData(text: report));
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.gguf_diagnostics_copied)),
              );
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedBug01,
              color: theme.colorScheme.primary,
              size: 18,
            ),
            label: Text(l10n.gguf_diagnostics_copy),
          ),
          Text(
            l10n.gguf_diagnostics_copy_hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
