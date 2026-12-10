import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › Models: what a new chat starts with, and the image model that
/// draws pictures in replies.
class ModelsSettingsPage extends ConsumerWidget {
  const ModelsSettingsPage({super.key});

  /// This page's cards, shared with the main search.
  static List<SettingsSectionCard> sections(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final serverList = ref.watch(serversProvider).value ?? const <Server>[];
    final servers = serverList
        .map((server) => (server.id, server.name))
        .toList();
    // The same default the Servers screen's "Set as Default" marks (#165).
    final markedDefaultServerId = serverList
        .where((server) => server.isDefault)
        .firstOrNull
        ?.id;
    final personas = (ref.watch(personasNotifierProvider).value ?? [])
        .map((persona) => (persona.id, '${persona.emoji} ${persona.name}'))
        .toList();

    // The default model dropdown lists models from the server used as the
    // default (the configured default server, falling back to the first one).
    final defaultServerId =
        markedDefaultServerId ?? (servers.isNotEmpty ? servers.first.$1 : null);
    final availableModels = defaultServerId != null
        ? (ref.watch(availableModelsProvider(defaultServerId)).value ??
                  const <dynamic>[])
              .cast<ModelInfo>()
        : <ModelInfo>[];
    final models = availableModels
        .where((model) => !model.isImageGeneration)
        .map((model) => (model.id, model.displayName))
        .toList();
    final isDefaultModelForServer =
        settings.defaultModelServerId != null &&
        settings.defaultModelServerId == defaultServerId;

    return [
      SettingsSectionCard(
        children: [
          DropdownSetting(
            label: l10n.settings_default_server,
            currentValue: markedDefaultServerId,
            items: servers,
            onChanged: (id) =>
                ref.read(serversProvider.notifier).setDefault(id),
            icon: HugeIcons.strokeRoundedComputer,
          ),
          DropdownSetting(
            label: l10n.settings_default_model,
            description: l10n.settings_default_model_desc,
            currentValue: isDefaultModelForServer
                ? settings.defaultModelId
                : null,
            items: models,
            onChanged: (value) => notifier.setDefaultModel(
              serverId: defaultServerId,
              modelId: value,
            ),
            icon: HugeIcons.strokeRoundedSmartPhone01,
          ),
          DropdownSetting(
            label: l10n.settings_default_persona,
            currentValue: settings.defaultPersonaId,
            items: personas,
            onChanged: notifier.setDefaultPersona,
            icon: HugeIcons.strokeRoundedRobot01,
          ),
          SettingActionRow(
            icon: HugeIcons.strokeRoundedRefresh,
            label: l10n.restore_builtin_personas,
            onPressed: () async {
              try {
                await ref
                    .read(personasNotifierProvider.notifier)
                    .restoreBuiltInPersonas();
                if (context.mounted) {
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      content: Text(l10n.restore_builtin_personas_success),
                    ),
                  );
                }
              } catch (error) {
                Log.warning('Failed to restore built-in personas: $error');
                if (context.mounted) {
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      content: Text(l10n.error_with_message(error.toString())),
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      SettingsSectionCard(
        title: l10n.picture_tags_title,
        footer: l10n.picture_tags_desc,
        children: [
          ToggleSetting(
            label: l10n.picture_tags_enable,
            value: settings.pictureTagsEnabled,
            onChanged: notifier.setPictureTagsEnabled,
          ),
          if (settings.pictureTagsEnabled) const PictureTagModelSetting(),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_section_models,
      children: sections(context, ref),
    );
  }
}
