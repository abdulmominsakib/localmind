import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/l10n/app_localizations.dart';
import '../../providers/saved_message_providers.dart';

Future<void> showSavedMessageMoveToFolderSheet(
  BuildContext context,
  WidgetRef ref,
  String savedMessageId,
) {
  return showSavedMessagesBulkMoveToFolderSheet(context, ref, {savedMessageId});
}

Future<void> showSavedMessagesBulkMoveToFolderSheet(
  BuildContext context,
  WidgetRef ref,
  Set<String> savedMessageIds,
) async {
  final l10n = AppLocalizations.of(context)!;
  final folders = ref.read(savedMessageFoldersProvider).value ?? [];
  final messenger = ScaffoldMessenger.maybeOf(context);

  Future<void> moveAll(String? folderId) async {
    try {
      for (final id in savedMessageIds) {
        await ref
            .read(savedMessagesProvider.notifier)
            .moveToFolder(id, folderId);
      }
    } catch (error) {
      Log.warning('Failed to move saved messages: $error');
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.error_with_message(error.toString()))),
      );
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedFolder01),
              title: Text(l10n.remove_from_folder),
              onTap: () async {
                Navigator.pop(ctx);
                await moveAll(null);
              },
            ),
            ...folders.map(
              (folder) => ListTile(
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedFolder01),
                title: Text(folder.name),
                onTap: () async {
                  Navigator.pop(ctx);
                  await moveAll(folder.id);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
