import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../providers/library_providers.dart';
import 'library_add_flow.dart';

class LibraryHeader extends ConsumerWidget {
  const LibraryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final importing = ref.watch(libraryImportingProvider);
    final topPadding = MediaQuery.paddingOf(context).top;

    return Padding(
      padding: EdgeInsets.only(left: 8, right: 8, top: topPadding + 4),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedMenu01),
              onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.library_title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkPrimaryText
                  : AppColors.lightPrimaryText,
            ),
          ),
          const Spacer(),
          IconButton(
            key: const ValueKey('library_add'),
            tooltip: l10n.library_add,
            onPressed: importing
                ? null
                : () => pickAndAddLibraryDocuments(context, ref),
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedFileAdd),
          ),
        ],
      ),
    );
  }
}
