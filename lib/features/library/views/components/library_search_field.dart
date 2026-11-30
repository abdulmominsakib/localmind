import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../providers/library_providers.dart';

/// Searches the library the same way chats do, so the user can check what
/// a question would pull in.
class LibrarySearchField extends ConsumerStatefulWidget {
  const LibrarySearchField({super.key});

  @override
  ConsumerState<LibrarySearchField> createState() => _LibrarySearchFieldState();
}

class _LibrarySearchFieldState extends ConsumerState<LibrarySearchField> {
  late final _controller = TextEditingController(
    text: ref.read(libraryQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final hasQuery = ref.watch(libraryQueryProvider).isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        key: const ValueKey('library_search'),
        controller: _controller,
        onChanged: ref.read(libraryQueryProvider.notifier).set,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.library_search_hint,
          isDense: true,
          filled: true,
          fillColor: isDark
              ? AppColors.darkSurfaceInput
              : const Color(0xFFF2F2F3),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              size: 18,
              color: muted,
            ),
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  onPressed: () {
                    _controller.clear();
                    ref.read(libraryQueryProvider.notifier).set('');
                  },
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedCancel01,
                    size: 16,
                    color: muted,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
