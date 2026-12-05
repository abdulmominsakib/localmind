import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/android_assistant_service.dart';
import 'package:localmind/core/services/app_haptics.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › General: theme, language, text size, haptics and code colors.
class GeneralSettingsPage extends ConsumerWidget {
  const GeneralSettingsPage({super.key});

  /// This page's cards, shared with the main search.
  static List<SettingsSectionCard> sections(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final assistantService = ref.watch(androidAssistantServiceProvider);

    return [
      SettingsSectionCard(
        children: [
          ThemeToggleSetting(ref: ref),
          LanguageSetting(
            current: settings.localeCode,
            onChanged: notifier.setLocaleCode,
          ),
          SliderSetting(
            label: l10n.font_size,
            value: settings.fontSize,
            min: 12.0,
            max: 24.0,
            divisions: 12,
            description: l10n.font_size_desc,
            onChanged: notifier.setFontSize,
            valueFormat: (value) => value.toStringAsFixed(0),
            previewText: l10n.font_preview,
          ),
          ToggleSetting(
            label: l10n.haptic_feedback,
            value: settings.hapticFeedbackEnabled,
            onChanged: (value) {
              notifier.setHapticFeedback(value);
              if (value) ref.read(appHapticsProvider).medium();
            },
          ),
          CodeThemeDropdown(
            label: l10n.code_theme_dark,
            current: settings.codeThemeDark,
            onChanged: notifier.setCodeThemeDark,
          ),
          CodeThemeDropdown(
            label: l10n.code_theme_light,
            current: settings.codeThemeLight,
            onChanged: notifier.setCodeThemeLight,
          ),
        ],
      ),
      if (assistantService.isSupportedPlatform)
        SettingsSectionCard(
          title: l10n.settings_android_assistant,
          badges: [FeatureBadge(label: l10n.beta_label)],
          children: const [AndroidAssistantSetting()],
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_section_general,
      children: sections(context, ref),
    );
  }
}
