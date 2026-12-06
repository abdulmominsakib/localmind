import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › Voice: the read-aloud engine, voice and playback.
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

    return [
      SettingsSectionCard(
        children: [
          TtsEngineDropdown(
            current: settings.ttsEngine,
            onChanged: notifier.setTtsEngine,
          ),
          if (settings.ttsEngine != EngineId.system) ...[
            VoiceSelector(
              engine: settings.ttsEngine,
              currentVoiceId: settings.ttsVoiceId,
              onChanged: (voice) => notifier.setTtsVoiceId(voice?.id),
            ),
            SliderSetting(
              label: l10n.tts_speed,
              value: settings.ttsSpeed,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              description: l10n.tts_speed_desc,
              onChanged: notifier.setTtsSpeed,
              valueFormat: (value) => '${value.toStringAsFixed(2)}x',
            ),
          ],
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
          SettingActionRow(
            icon: HugeIcons.strokeRoundedVoice,
            label: l10n.manage_tts_models,
            onPressed: () => context.push(AppRoutes.ttsModels),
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
