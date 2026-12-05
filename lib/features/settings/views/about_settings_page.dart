import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/features/settings/views/components/settings_subpage.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Settings › About: version, source code and reporting a problem.
class AboutSettingsPage extends ConsumerWidget {
  const AboutSettingsPage({super.key});

  /// The version line, such as "LocalMind 1.12.0 (100)".
  static String versionLabel(AppLocalizations l10n, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider).value;
    return '${l10n.app_name} ${info?.version ?? l10n.app_version} (${info?.buildNumber ?? ''})';
  }

  /// This page's cards, shared with the main search.
  static List<SettingsSectionCard> sections(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return [
      SettingsSectionCard(
        children: [
          AboutPanel(
            title: versionLabel(l10n, ref),
            subtitle: l10n.open_source_desc,
          ),
          SettingActionRow(
            icon: HugeIcons.strokeRoundedGithub,
            label: l10n.star_on_github,
            external: true,
            onPressed: () => openRepository(context),
          ),
          SettingActionRow(
            icon: HugeIcons.strokeRoundedAlertCircle,
            label: l10n.report_a_problem,
            external: true,
            onPressed: () => openFeedbackIssue(context),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSubpage(
      title: AppLocalizations.of(context)!.settings_about,
      children: [...sections(context, ref), const PrivacyPolicyLink()],
    );
  }
}
