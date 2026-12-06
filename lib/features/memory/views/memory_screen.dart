import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';

import 'components/memory_header.dart';
import 'components/memory_list_section.dart';
import 'components/memory_profile_card.dart';
import 'components/memory_text_dialog.dart';
import 'components/memory_toggle_card.dart';

/// Profile and saved memories that carry across chats (#114).
class MemoryScreen extends ConsumerWidget {
  const MemoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final enabled = ref.watch(settingsProvider.select((s) => s.memoryEnabled));
    final profile = ref.watch(settingsProvider.select((s) => s.memoryProfile));
    final memories = ref.watch(settingsProvider.select((s) => s.memories));
    final notifier = ref.read(settingsProvider.notifier);
    final hasAnything = profile.trim().isNotEmpty || memories.isNotEmpty;

    Future<void> editProfile() async {
      final text = await showMemoryTextDialog(
        context,
        title: l10n.memory_about_you,
        hint: l10n.memory_about_you_hint,
        initialText: profile,
        minLines: 4,
        maxLines: 10,
      );
      if (text != null) notifier.setMemoryProfile(text);
    }

    Future<void> addMemory() async {
      final text = await showMemoryTextDialog(
        context,
        title: l10n.memory_add,
        hint: l10n.memory_hint,
      );
      if (text != null) notifier.addMemory(text);
    }

    Future<void> confirmClear() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.memory_clear_all),
          content: Text(l10n.memory_clear_all_confirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const ValueKey('memory_clear_confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error,
              ),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (confirmed == true) notifier.clearMemory();
    }

    return Column(
      children: [
        MemoryHeader(title: l10n.memory_title),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.memory_intro,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      MemoryToggleCard(
                        enabled: enabled,
                        onChanged: notifier.setMemoryEnabled,
                      ),
                      const SizedBox(height: 16),
                      MemoryProfileCard(profile: profile, onEdit: editProfile),
                      const SizedBox(height: 24),
                      MemoryListSection(
                        memories: memories,
                        onAdd: addMemory,
                        onEdit: (memory) async {
                          final text = await showMemoryTextDialog(
                            context,
                            title: l10n.memory_edit,
                            hint: l10n.memory_hint,
                            initialText: memory.text,
                          );
                          if (text != null) {
                            notifier.updateMemory(memory.id, text);
                          }
                        },
                        onDelete: (memory) => notifier.removeMemory(memory.id),
                      ),
                      if (hasAnything) ...[
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const ValueKey('memory_clear_button'),
                            onPressed: confirmClear,
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.error,
                            ),
                            icon: HugeIcon(
                              icon: HugeIcons.strokeRoundedDelete01,
                              size: 18,
                              color: theme.colorScheme.error,
                            ),
                            label: Text(l10n.memory_clear_all),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
