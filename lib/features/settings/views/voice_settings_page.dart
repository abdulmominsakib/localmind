import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:localmind/core/models/engine_display.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/voice_selection_provider.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/features/settings/views/components/voice_summary_row.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › Voice: a summary of the chosen voice (picked on the Voice
/// screen) and the playback options.
class VoiceSettingsPage extends ConsumerWidget {
  const VoiceSettingsPage({super.key});

  /// This page's cards, shared with the main search.
  static List<SettingsSectionCard> sections(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final selection = ref.watch(voiceSelectionProvider);

    return [
      SettingsSectionCard(
        children: [
          VoiceSummaryRow(
            icon: selection.engine.icon,
            engineName: selection.engine.displayName(l10n),
            voiceName: selection.voiceName ?? l10n.tts_device_default_voice,
            onPressed: () => context.push(AppRoutes.ttsModels),
          ),
          ToggleSetting(
            label: l10n.settings_concise_voice_responses,
            description: l10n.settings_concise_voice_responses_desc,
            value: settings.conciseVoiceResponsesEnabled,
            onChanged: notifier.setConciseVoiceResponsesEnabled,
          ),
          ToggleSetting(
            label: l10n.tts_process_markdown,
            description: l10n.tts_process_markdown_desc,
            value: settings.ttsProcessMarkdown,
            onChanged: notifier.setTtsProcessMarkdown,
          ),
          TtsSkipSecondsSetting(
            value: settings.ttsSkipSeconds,
            onChanged: notifier.setTtsSkipSeconds,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_section_voice,
      children: sections(context, ref),
    );
  }
}
