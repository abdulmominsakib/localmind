import 'package:flutter/material.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../data/models/library_document.dart';
import '../../utils/library_search_index.dart';

/// A passage that matched the library search.
class LibraryHitTile extends StatelessWidget {
  const LibraryHitTile({
    super.key,
    required this.hit,
    required this.query,
    required this.onTap,
  });

  final LibraryHit hit;

  /// The search text, used to start the preview at the matching line.
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${hit.documentName} · ${l10n.library_part(hit.ordinal + 1)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              LibrarySearchIndex.snippet(hit.text, query),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, height: 1.4, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
