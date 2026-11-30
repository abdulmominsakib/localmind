import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../data/models/library_document.dart';
import '../../utils/library_format.dart';

class LibraryDocumentTile extends StatelessWidget {
  const LibraryDocumentTile({
    super.key,
    required this.document,
    required this.onTap,
    required this.onDelete,
  });

  final LibraryDocument document;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return ListTile(
      key: ValueKey('library_doc_${document.id}'),
      onTap: onTap,
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceInput : const Color(0xFFF2F2F3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: HugeIcon(
          icon: document.extension == 'pdf'
              ? HugeIcons.strokeRoundedPdf01
              : HugeIcons.strokeRoundedFile01,
          size: 20,
          color: fg,
        ),
      ),
      title: Text(
        document.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 15, color: fg),
      ),
      subtitle: Text(
        '${formatLibraryFileSize(document.sizeBytes)} · '
        '${l10n.library_passages(document.chunkCount)}',
        style: TextStyle(fontSize: 12.5, color: muted),
      ),
      trailing: IconButton(
        key: ValueKey('library_delete_${document.id}'),
        tooltip: l10n.library_remove,
        onPressed: onDelete,
        icon: HugeIcon(
          icon: HugeIcons.strokeRoundedDelete02,
          size: 18,
          color: muted,
        ),
      ),
    );
  }
}
