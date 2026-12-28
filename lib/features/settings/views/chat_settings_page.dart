import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › Chat: how chats start and reply, the composer, and the system
/// prompt and sampling options that used to sit under "More chat options".
class ChatSettingsPage extends ConsumerWidget {
  const ChatSettingsPage({super.key});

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
          ToggleSetting(
            label: l10n.streaming_responses,
            value: settings.streamingEnabled,
            onChanged: notifier.setStreamingEnabled,
          ),
          ToggleSetting(
            label: l10n.auto_generate_titles,
            value: settings.autoGenerateTitle,
            onChanged: notifier.setAutoGenerateTitle,
          ),
          ToggleSetting(
            label: l10n.resume_last_chat,
            description: l10n.resume_last_chat_desc,
            value: settings.resumeLastChat,
            onChanged: notifier.setResumeLastChat,
          ),
          ToggleSetting(
            label: l10n.keep_persona_on_new_chat,
            description: l10n.keep_persona_on_new_chat_desc,
            value: settings.keepPersonaOnNewChat,
            onChanged: notifier.setKeepPersonaOnNewChat,
          ),
        ],
      ),
      SettingsSectionCard(
        title: l10n.settings_group_replies,
        children: [
          ToggleSetting(
            label: l10n.enable_smart_reply,
            value: settings.smartReplyEnabled,
            onChanged: notifier.setSmartReplyEnabled,
          ),
          if (settings.smartReplyEnabled)
            ToggleSetting(
              label: l10n.smart_replies_use_persona,
              description: l10n.smart_replies_use_persona_desc,
              value: settings.smartRepliesUsePersona,
              onChanged: notifier.setSmartRepliesUsePersona,
            ),
          ToggleSetting(
            label: l10n.auto_collapse_thinking,
            description: l10n.auto_collapse_thinking_desc,
            value: settings.autoCollapseThinking,
            onChanged: notifier.setAutoCollapseThinking,
          ),
          ToggleSetting(
            label: l10n.auto_collapse_tool_calls,
            description: l10n.auto_collapse_tool_calls_desc,
            value: settings.autoCollapseToolCalls,
            onChanged: notifier.setAutoCollapseToolCalls,
          ),
          ToggleSetting(
            label: l10n.show_system_messages_in_chat,
            description: l10n.show_system_messages_in_chat_desc,
            value: settings.showSystemMessagesInChat,
            onChanged: notifier.setShowSystemMessagesInChat,
          ),
        ],
      ),
      SettingsSectionCard(
        title: l10n.settings_group_composer,
        children: [
          ToggleSetting(
            label: l10n.send_on_enter,
            value: settings.sendOnEnter,
            onChanged: notifier.setSendOnEnter,
          ),
          ToggleSetting(
            label: l10n.role_swap_button_enabled,
            description: l10n.role_swap_button_enabled_desc,
            value: settings.roleSwapButtonEnabled,
            onChanged: notifier.setRoleSwapButtonEnabled,
          ),
          ToggleSetting(
            label: l10n.ai_user_response_enabled,
            description: l10n.ai_user_response_enabled_desc,
            value: settings.aiUserResponseEnabled,
            badges: [FeatureBadge(label: l10n.experimental_label)],
            onChanged: notifier.setAiUserResponseEnabled,
          ),
          ToggleSetting(
            label: l10n.prompt_processing_indicator_enabled,
            description: l10n.prompt_processing_indicator_enabled_desc,
            value: settings.showPromptProcessingIndicator,
            onChanged: notifier.setShowPromptProcessingIndicator,
          ),
          ToggleSetting(
            label: l10n.always_show_context_usage,
            description: l10n.always_show_context_usage_desc,
            value: settings.alwaysShowContextUsage,
            onChanged: notifier.setAlwaysShowContextUsage,
          ),
          ToggleSetting(
            label: l10n.temp_chat_keyboard_incognito,
            description: l10n.temp_chat_keyboard_incognito_desc,
            value: settings.tempChatKeyboardIncognito,
            onChanged: notifier.setTempChatKeyboardIncognito,
          ),
          ToggleSetting(
            label: l10n.enable_image_compression,
            description: l10n.enable_image_compression_desc,
            value: settings.imageCompressionEnabled,
            onChanged: notifier.setImageCompressionEnabled,
          ),
          if (settings.imageCompressionEnabled)
            ImageCompressionLevelSetting(
              value: settings.imageCompressionLevel,
              onChanged: notifier.setImageCompressionLevel,
            ),
          ToggleSetting(
            label: l10n.read_images_on_device,
            description: l10n.read_images_on_device_desc,
            value: settings.readImagesOnDevice,
            onChanged: notifier.setReadImagesOnDevice,
          ),
        ],
      ),
      SettingsSectionCard(
        title: l10n.settings_group_prompt,
        footer: l10n.send_sampling_params_desc,
        children: [
          ToggleSetting(
            label: l10n.show_system_messages,
            description: l10n.show_system_messages_desc,
            value: settings.showSystemMessages,
            onChanged: notifier.setShowSystemMessages,
          ),
          DefaultSystemPromptSetting(
            currentPrompt: settings.defaultSystemPrompt,
            onSave: notifier.setDefaultSystemPrompt,
          ),
          ToggleSetting(
            label: l10n.limit_max_tokens,
            description: l10n.limit_max_tokens_desc,
            value: settings.sendMaxTokens,
            onChanged: notifier.setSendMaxTokens,
          ),
          DefaultMaxTokensSetting(
            value: settings.maxTokens,
            enabled: settings.sendMaxTokens,
            onChanged: notifier.setMaxTokens,
          ),
          ToggleSetting(
            label: l10n.send_temperature_to_api,
            value: settings.sendTemperature,
            onChanged: notifier.setSendTemperature,
          ),
          ToggleSetting(
            label: l10n.send_top_p_to_api,
            value: settings.sendTopP,
            onChanged: notifier.setSendTopP,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_section_chat,
      children: sections(context, ref),
    );
  }
}
