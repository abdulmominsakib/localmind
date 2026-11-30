import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import 'library_add_flow.dart';

class LibraryEmptyState extends ConsumerWidget {
  const LibraryEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final fg = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Cue.onMount(
          motion: .smooth(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Actor(
                acts: [.fadeIn(), .scale(from: 0.9)],
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedLibrary,
                  size: 44,
                  color: muted.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),
              Actor(
                delay: 60.ms,
                acts: [.fadeIn(), .slideY(from: 0.1)],
                child: Text(
                  l10n.library_empty_title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Actor(
                delay: 120.ms,
                acts: [.fadeIn(), .slideY(from: 0.1)],
                child: Text(
                  l10n.library_empty_body,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.5, height: 1.45, color: muted),
                ),
              ),
              const SizedBox(height: 20),
              Actor(
                delay: 180.ms,
                acts: [.fadeIn(), .slideY(from: 0.1)],
                child: ShadButton(
                  key: const ValueKey('library_empty_add'),
                  leading: const HugeIcon(
                    icon: HugeIcons.strokeRoundedFileAdd,
                    size: 18,
                  ),
                  onPressed: () => pickAndAddLibraryDocuments(context, ref),
                  child: Text(l10n.library_add),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
