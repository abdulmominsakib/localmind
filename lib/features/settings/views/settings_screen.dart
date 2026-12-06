import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/core/utils/system_insets.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/views/about_settings_page.dart';
import 'package:localmind/features/settings/views/chat_settings_page.dart';
import 'package:localmind/features/settings/views/components/settings_category.dart';
import 'package:localmind/features/settings/views/components/settings_header.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_search_results.dart';
import 'package:localmind/features/settings/views/general_settings_page.dart';
import 'package:localmind/features/settings/views/models_settings_page.dart';
import 'package:localmind/features/settings/views/on_device_settings_page.dart';
import 'package:localmind/features/settings/views/privacy_data_settings_page.dart';
import 'package:localmind/features/settings/views/voice_settings_page.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// The main Settings list: a few grouped rows, each opening its own page.
/// Search looks through every page and shows matching settings in place.
class SettingsViews extends ConsumerStatefulWidget {
  const SettingsViews({super.key});

  @override
  ConsumerState<SettingsViews> createState() => _SettingsViewsState();
}

class _SettingsViewsState extends ConsumerState<SettingsViews> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static void Function(BuildContext) _openPage(Widget page) =>
      (context) => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => page));

  String _themeLabel(AppLocalizations l10n, AppThemeType type) =>
      switch (type) {
        AppThemeType.system => l10n.theme_system,
        AppThemeType.light => l10n.theme_light,
        AppThemeType.dark => l10n.theme_dark,
        AppThemeType.claude => l10n.theme_claude,
      };

  String _engineLabel(AppLocalizations l10n, EngineId engine) =>
      switch (engine) {
        EngineId.system => l10n.tts_engine_system,
        EngineId.kitten => l10n.tts_engine_kitten,
        EngineId.piper => EngineMeta.piper.name,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final query = _search.text;
    final searching = query.trim().isNotEmpty;
    final defaultServer = (ref.watch(serversProvider).value ?? const <Server>[])
        .where((server) => server.isDefault)
        .firstOrNull;
    final version = ref.watch(packageInfoProvider).value?.version;

    // Pages build their cards only while searching, so the list stays cheap.
    List<SettingsSectionCard> cards(
      List<SettingsSectionCard> Function(BuildContext, WidgetRef) sections,
    ) => searching ? sections(context, ref) : const [];

    final general = SettingsCategory(
      id: 'general',
      icon: HugeIcons.strokeRoundedSettings02,
      label: l10n.settings_section_general,
      value: _themeLabel(l10n, ref.watch(themeModeProvider)),
      onOpen: _openPage(const GeneralSettingsPage()),
      sections: cards(GeneralSettingsPage.sections),
    );
    final chat = SettingsCategory(
      id: 'chat',
      icon: HugeIcons.strokeRoundedMessage01,
      label: l10n.settings_section_chat,
      onOpen: _openPage(const ChatSettingsPage()),
      sections: cards(ChatSettingsPage.sections),
    );
    final memory = SettingsCategory(
      id: 'memory',
      icon: HugeIcons.strokeRoundedAiBrain02,
      label: l10n.memory_title,
      keywords: [l10n.memory_about_you, l10n.memory_saved],
      onOpen: (context) => context.push(AppRoutes.memory),
    );
    final voice = SettingsCategory(
      id: 'voice',
      icon: HugeIcons.strokeRoundedVoice,
      label: l10n.settings_section_voice,
      value: _engineLabel(l10n, settings.ttsEngine),
      onOpen: _openPage(const VoiceSettingsPage()),
      sections: cards(VoiceSettingsPage.sections),
    );
    final models = SettingsCategory(
      id: 'models',
      icon: HugeIcons.strokeRoundedComputer,
      label: l10n.settings_section_models,
      value: defaultServer?.name,
      onOpen: _openPage(const ModelsSettingsPage()),
      sections: cards(ModelsSettingsPage.sections),
    );
    final onDevice = SettingsCategory(
      id: 'on_device',
      icon: HugeIcons.strokeRoundedSmartPhone01,
      label: l10n.settings_on_device,
      onOpen: _openPage(const OnDeviceSettingsPage()),
      sections: cards(OnDeviceSettingsPage.sections),
    );
    final data = SettingsCategory(
      id: 'data',
      icon: HugeIcons.strokeRoundedShield01,
      label: l10n.settings_section_data,
      onOpen: _openPage(const PrivacyDataSettingsPage()),
      sections: cards(PrivacyDataSettingsPage.sections),
    );
    final about = SettingsCategory(
      id: 'about',
      icon: HugeIcons.strokeRoundedInformationCircle,
      label: l10n.settings_about,
      value: version,
      onOpen: _openPage(const AboutSettingsPage()),
      sections: cards(AboutSettingsPage.sections),
    );

    final groups = [
      [general, chat, memory, voice],
      [models, onDevice],
      [data, about],
    ];

    return SettingsQuery(
      query: query,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: SettingsHeader(
              controller: _search,
              onQueryChanged: (_) => setState(() {}),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              24 + bottomSystemInset(context),
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: searching
                      ? SettingsSearchResults(
                          query: query,
                          categories: [for (final g in groups) ...g],
                        )
                      : SettingsCategoryList(groups: groups),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
