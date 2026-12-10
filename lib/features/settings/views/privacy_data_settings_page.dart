import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/features/settings/views/data_backup_actions.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › Privacy & data: sync, backups, and deleting or resetting data.
class PrivacyDataSettingsPage extends ConsumerWidget {
  const PrivacyDataSettingsPage({super.key});

  /// This page's cards, shared with the main search.
  static List<SettingsSectionCard> sections(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return [
      SettingsSectionCard(
        footer: l10n.privacy_info,
        children: [
          ToggleSetting(
            label: l10n.show_data_indicator,
            value: settings.showDataIndicator,
            onChanged: notifier.setShowDataIndicator,
          ),
          SettingActionRow(
            icon: HugeIcons.strokeRoundedCloud,
            label: l10n.cloud_sync,
            onPressed: () => context.push(AppRoutes.cloudSync),
          ),
          const SettingPanel(child: DataBackupActions()),
          DangerousActionSetting(
            label: l10n.delete_all_conversations,
            icon: HugeIcons.strokeRoundedDelete01,
            onConfirm: () async {
              final messenger = ScaffoldMessenger.maybeOf(context);
              try {
                await ref.read(chatProvider.notifier).cancelAllGenerations();
                await ref.read(conversationsProvider.notifier).deleteAll();
              } catch (error) {
                Log.warning('Failed to delete all conversations: $error');
                messenger?.showSnackBar(
                  SnackBar(
                    content: Text(l10n.error_with_message(error.toString())),
                  ),
                );
              }
            },
          ),
          DangerousActionSetting(
            label: l10n.reset_settings_defaults,
            icon: HugeIcons.strokeRoundedRefresh,
            onConfirm: notifier.resetToDefaults,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_section_data,
      children: sections(context, ref),
    );
  }
}
