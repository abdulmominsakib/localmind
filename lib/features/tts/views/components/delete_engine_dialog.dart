import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Confirms removing a downloaded model before [onConfirm] runs.
Future<void> showDeleteEngineDialog(
  BuildContext context, {
  required String title,
  required String body,
  required VoidCallback onConfirm,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('confirmDeleteEngine'),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            onConfirm();
          },
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
}
