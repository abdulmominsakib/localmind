import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../data/models/user_memory.dart';
import 'memory_section_card.dart';

class MemoryListSection extends StatelessWidget {
  const MemoryListSection({
    super.key,
    required this.memories,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<UserMemory> memories;
  final VoidCallback onAdd;
  final ValueChanged<UserMemory> onEdit;
  final ValueChanged<UserMemory> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.memory_saved, style: theme.textTheme.titleSmall),
            ),
            TextButton.icon(
              key: const ValueKey('memory_add_button'),
              onPressed: onAdd,
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedAdd01,
                size: 18,
              ),
              label: Text(l10n.memory_add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        MemorySectionCard(
          child: memories.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.memory_empty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < memories.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      MemoryTile(
                        memory: memories[i],
                        onEdit: () => onEdit(memories[i]),
                        onDelete: () => onDelete(memories[i]),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class MemoryTile extends StatelessWidget {
  const MemoryTile({
    super.key,
    required this.memory,
    required this.onEdit,
    required this.onDelete,
  });

  final UserMemory memory;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      key: ValueKey('memory_tile_${memory.id}'),
      onTap: onEdit,
      title: Text(memory.text),
      trailing: IconButton(
        tooltip: l10n.delete,
        onPressed: onDelete,
        icon: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02, size: 20),
      ),
    );
  }
}
