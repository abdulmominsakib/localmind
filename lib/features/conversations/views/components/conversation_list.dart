import 'package:cue/cue.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/data_backup_service.dart';
import 'package:localmind/core/services/export_choice_dialog.dart';
import 'package:localmind/core/services/share_service.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../chat/providers/chat_providers.dart';
import '../../data/models/conversation.dart';
import '../../providers/conversation_providers.dart';
import 'rename_conversation_dialog.dart';
import 'date_section_header.dart';
import 'conversation_tags_sheet.dart';
import 'conversation_tile.dart';

class ConversationList extends ConsumerWidget {
  const ConversationList({
    super.key,
    required this.groupedConversations,
    required this.activeConversation,
  });

  final Map<String, List<Conversation>> groupedConversations;
  final Conversation? activeConversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final generatingConversationIds = ref.watch(
      activeGenerationsProvider.select(
        (generations) => generations.keys.toSet(),
      ),
    );
    final selectionMode = ref.watch(historySelectionModeProvider);
    final selectedIds = ref.watch(historySelectedIdsProvider);
    final sectionOrder = [
      l10n.pinned_section,
      l10n.today_section,
      l10n.yesterday_section,
      l10n.previous_7_days,
      l10n.previous_30_days,
      l10n.older_section,
    ];
    final sortedSections = groupedConversations.keys.toList()
      ..sort((a, b) {
        final aIndex = sectionOrder.indexOf(a);
        final bIndex = sectionOrder.indexOf(b);
        return (aIndex == -1 ? 999 : aIndex).compareTo(
          bIndex == -1 ? 999 : bIndex,
        );
      });

    // What the user asked to see. Changing any of it rebuilds the list from
    // scratch, at the top. Edits to the chats themselves leave it alone.
    final viewKey = ValueKey((
      ref.watch(conversationSearchProvider),
      ref.watch(historyFolderFilterProvider),
      ref.watch(historyTagFilterProvider),
      ref.watch(historyListFilterProvider),
      ref.watch(historySortOptionProvider),
    ));

    return ListView.builder(
      key: viewKey,
      // Room for the floating "New chat" button over the last row.
      padding: EdgeInsets.only(
        bottom: 96 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: sortedSections.length,
      itemBuilder: (context, sectionIndex) {
        final section = sortedSections[sectionIndex];
        final conversations = groupedConversations[section]!;

        if (section == l10n.pinned_section && conversations.isEmpty) {
          return const SizedBox.shrink();
        }

        // Cue.onScrollVisible measures its offset once and only re-checks on
        // scroll, so a tile that changes rows needs a new state or it can stay
        // invisible. The row number in each key does that.
        var row = sortedSections
            .take(sectionIndex)
            .fold(0, (sum, s) => sum + 1 + groupedConversations[s]!.length);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Cue.onScrollVisible(
              key: ValueKey((section, row)),
              acts: [.fadeIn(), .slideY(from: 0.05)],
              child: DateSectionHeader(title: section),
            ),
            ...conversations.map((conversation) {
              row++;
              return Cue.onScrollVisible(
                key: ValueKey((conversation.id, row)),
                acts: [.fadeIn(), .slideX(from: -0.04)],
                child: ConversationTile(
                  conversation: conversation,
                  isActive: activeConversation?.id == conversation.id,
                  selectionMode: selectionMode,
                  isSelected: selectedIds.contains(conversation.id),
                  isGenerating: generatingConversationIds.contains(
                    conversation.id,
                  ),
                  onEnterSelectionMode: () {
                    ref.read(historySelectionModeProvider.notifier).enable();
                    ref
                        .read(historySelectedIdsProvider.notifier)
                        .toggle(conversation.id);
                  },
                  onTap: () {
                    if (selectionMode) {
                      ref
                          .read(historySelectedIdsProvider.notifier)
                          .toggle(conversation.id);
                      return;
                    }
                    ref
                        .read(chatProvider.notifier)
                        .loadConversation(conversation);
                    ref
                        .read(chatOriginProvider.notifier)
                        .set(ChatOrigin.history);
                    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                      Navigator.pop(context);
                    }
                    context.go(AppRoutes.home);
                  },
                  onRename: () {
                    _showRenameDialog(context, ref, l10n, conversation);
                  },
                  onTogglePin: () {
                    ref
                        .read(conversationsProvider.notifier)
                        .togglePin(conversation.id);
                  },
                  onDelete: () {
                    _showDeleteConfirmation(context, ref, l10n, conversation);
                  },
                  onDuplicate: () {
                    ref
                        .read(conversationsProvider.notifier)
                        .duplicateConversation(conversation.id);
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(content: Text(l10n.duplicate_chat_success)),
                    );
                  },
                  onMoveToFolder: () {
                    showMoveToFolderSheet(context, ref, l10n, conversation);
                  },
                  onEditTags: () {
                    showConversationTagsSheet(context, conversation);
                  },
                  onExport: () {
                    _exportConversation(context, ref, l10n, conversation);
                  },
                  onArchive: () {
                    ref
                        .read(conversationsProvider.notifier)
                        .setArchived(conversation.id, !conversation.isArchived);
                  },
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Conversation conversation,
  ) {
    showRenameConversationDialog(context, ref, conversation: conversation);
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Conversation conversation,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.delete_conversation_title),
          content: Text(l10n.delete_conversation_body(conversation.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                Navigator.pop(context);
                await _runReportingErrors(messenger, l10n, () async {
                  // Stop a reply still generating for this chat first so it
                  // doesn't write messages into a deleted conversation.
                  await ref
                      .read(chatProvider.notifier)
                      .cancelGenerationFor(conversation.id);
                  await ref
                      .read(conversationsProvider.notifier)
                      .deleteConversation(conversation.id);
                });
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportConversation(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Conversation conversation,
  ) async {
    final db = ref.read(databaseProvider);
    final json = DataBackupService().exportConversationAsJson(
      db.store,
      conversation.id,
    );
    if (!context.mounted) return;
    await showExportChoiceDialog(
      context,
      content: json,
      subject: conversation.title,
      format: ShareTextFormat.json,
    );
  }
}

/// Shown from a single conversation's overflow menu (in history, or from
/// the chat screen itself) to move it into a folder or remove it from one.
void showMoveToFolderSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  Conversation conversation,
) {
  final folders = ref.read(conversationFoldersProvider).value ?? [];
  final messenger = ScaffoldMessenger.maybeOf(context);

  showModalBottomSheet<void>(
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
                await _runReportingErrors(
                  messenger,
                  l10n,
                  () => ref
                      .read(conversationsProvider.notifier)
                      .moveConversationToFolder(conversation.id, null),
                );
              },
            ),
            ...folders.map(
              (folder) => ListTile(
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedFolder01),
                title: Text(folder.name),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _runReportingErrors(
                    messenger,
                    l10n,
                    () => ref
                        .read(conversationsProvider.notifier)
                        .moveConversationToFolder(conversation.id, folder.id),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showBulkMoveToFolderSheet(
  BuildContext context,
  WidgetRef ref,
  Set<String> conversationIds,
) async {
  final l10n = AppLocalizations.of(context)!;
  final folders = ref.read(conversationFoldersProvider).value ?? [];
  final messenger = ScaffoldMessenger.maybeOf(context);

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
                await _runReportingErrors(messenger, l10n, () async {
                  for (final id in conversationIds) {
                    await ref
                        .read(conversationsProvider.notifier)
                        .moveConversationToFolder(id, null);
                  }
                });
              },
            ),
            ...folders.map(
              (folder) => ListTile(
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedFolder01),
                title: Text(folder.name),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _runReportingErrors(messenger, l10n, () async {
                    for (final id in conversationIds) {
                      await ref
                          .read(conversationsProvider.notifier)
                          .moveConversationToFolder(id, folder.id);
                    }
                  });
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> runBulkExportConversations(
  BuildContext context,
  WidgetRef ref,
  Set<String> conversationIds,
) async {
  final l10n = AppLocalizations.of(context)!;
  final db = ref.read(databaseProvider);
  final json = DataBackupService().exportConversationsForIdsAsJson(
    db.store,
    conversationIds,
  );
  if (!context.mounted) return;
  await showExportChoiceDialog(
    context,
    content: json,
    subject: l10n.bulk_export_conversations_success(conversationIds.length),
    format: ShareTextFormat.json,
  );
}

Future<void> runBulkAiRename(
  BuildContext context,
  WidgetRef ref,
  List<String> conversationIds,
) async {
  final l10n = AppLocalizations.of(context)!;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.bulk_ai_rename_confirm_title),
      content: Text(l10n.bulk_ai_rename_confirm_body(conversationIds.length)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  if (!context.mounted) return;

  final progress = ValueNotifier<int>(0);

  // Back must not dismiss the progress dialog: the loop below closes it, and
  // closing it early would make that close pop whatever is underneath.
  ModalRoute<void>? dialogRoute;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      dialogRoute = ModalRoute.of(ctx);
      return PopScope(
        canPop: false,
        child: AlertDialog(
          content: ValueListenableBuilder<int>(
            valueListenable: progress,
            builder: (context, done, _) => Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n.bulk_ai_rename_progress(done, conversationIds.length),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  try {
    await _renameAllWithAi(context, ref, conversationIds, progress);
  } finally {
    // Close this dialog specifically, even if another route went on top.
    final route = dialogRoute;
    if (route != null && route.isActive) {
      if (route.isCurrent) {
        route.navigator?.pop();
      } else {
        route.navigator?.removeRoute(route);
      }
    }
  }
}

Future<void> _renameAllWithAi(
  BuildContext context,
  WidgetRef ref,
  List<String> conversationIds,
  ValueNotifier<int> progress,
) async {
  for (final id in conversationIds) {
    try {
      // Guard every ref-touching statement post-await — the user may pop
      // this screen while the AI rename loop is running.
      if (!context.mounted) return;
      final title = await ref
          .read(chatProvider.notifier)
          .generateTitleWithAi(id);
      if (!context.mounted) return;
      if (title != null && title.isNotEmpty) {
        await ref
            .read(conversationsProvider.notifier)
            .renameConversation(id, title);
      }
    } catch (_) {
      // continue renaming remaining conversations
    }
    progress.value += 1;
  }
}

/// Runs [action], logging a failure and showing it in a snackbar instead of
/// letting it reach the zone's crash handler.
Future<void> _runReportingErrors(
  ScaffoldMessengerState? messenger,
  AppLocalizations l10n,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    Log.warning('Conversation action failed: $error');
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.error_with_message(error.toString()))),
    );
  }
}
