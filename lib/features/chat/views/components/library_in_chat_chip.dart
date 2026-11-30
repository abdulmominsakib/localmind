import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/providers/library_in_chat_provider.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Shown inside the composer while "Use my library" is on for this chat,
/// with a cross to turn it off.
class LibraryInChatChip extends ConsumerWidget {
  const LibraryInChatChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(useLibraryInChatProvider)) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return Padding(
      key: const ValueKey('library_in_chat_chip'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      child: Material(
        color: isDark ? AppColors.darkSurfaceInput : const Color(0xFFF2F2F3),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 4, 2),
          child: Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedLibrary,
                size: 16,
                color: muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.library_chip,
                  style: TextStyle(fontSize: 12.5, color: fg),
                ),
              ),
              IconButton(
                key: const ValueKey('library_in_chat_clear'),
                tooltip: l10n.library_chip_off,
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    ref.read(useLibraryInChatProvider.notifier).set(false),
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedCancel01,
                  size: 16,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
