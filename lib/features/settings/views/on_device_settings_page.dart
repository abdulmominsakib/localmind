import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › On-device: models that run on this phone and how they load
/// and download.
class OnDeviceSettingsPage extends ConsumerWidget {
  const OnDeviceSettingsPage({super.key});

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
        children: [
          SettingActionRow(
            icon: HugeIcons.strokeRoundedSmartPhone01,
            label: l10n.manage_on_device_models,
            onPressed: () => context.push(AppRoutes.onDeviceModels),
          ),
          if (AppRoutes.supportsLocalApi)
            SettingActionRow(
              icon: HugeIcons.strokeRoundedApi,
              label: l10n.localApiTitle,
              onPressed: () => context.push(AppRoutes.localApi),
            ),
          ToggleSetting(
            label: l10n.unload_models_before_load,
            value: settings.unloadModelsBeforeLoad,
            onChanged: notifier.setUnloadModelsBeforeLoad,
          ),
          ToggleSetting(
            label: l10n.settings_allow_background_downloads,
            description: l10n.settings_allow_background_downloads_desc,
            value: settings.allowBackgroundDownloads,
            onChanged: notifier.setAllowBackgroundDownloads,
          ),
          ToggleSetting(
            label: l10n.settings_download_over_wifi_only,
            description: l10n.settings_download_over_wifi_only_desc,
            value: settings.downloadOverWifiOnly,
            onChanged: notifier.setDownloadOverWifiOnly,
          ),
          HuggingFaceTokenSetting(
            currentToken: settings.huggingFaceToken,
            onSave: (value) {
              notifier.setHuggingFaceToken(value);
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(
                  content: Text(
                    value == null || value.isEmpty
                        ? l10n.settings_huggingface_token_cleared
                        : l10n.settings_huggingface_token_set,
                  ),
                ),
              );
            },
          ),
          const SettingPanel(child: OnDeviceEngineStatusCard()),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_on_device,
      children: sections(context, ref),
    );
  }
}
