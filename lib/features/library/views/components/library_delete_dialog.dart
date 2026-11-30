import 'package:flutter/material.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Asks before removing [name] from the library.
Future<bool> confirmLibraryDelete(BuildContext context, String name) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(l10n.library_delete_title),
        content: Text(l10n.library_delete_body(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('library_delete_confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.library_remove),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}
