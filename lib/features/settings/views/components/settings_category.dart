import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// One entry on the main Settings list: the page it opens, what it is
/// currently set to, and the section cards search looks through.
class SettingsCategory {
  const SettingsCategory({
    required this.id,
    required this.icon,
    required this.label,
    required this.onOpen,
    this.value,
    this.keywords = const [],
    this.sections = const [],
  });

  /// Stable name for keys, such as `chat`.
  final String id;
  final List<List<dynamic>> icon;
  final String label;
  final void Function(BuildContext context) onOpen;

  /// Short current value shown at the end of the row, such as "Light".
  final String? value;

  /// Extra words the row answers to in search.
  final List<String> keywords;

  /// The page's section cards, filled in only while searching.
  final List<SettingsSectionCard> sections;
}

/// A row on the main Settings list: icon tile, label, current value, chevron.
class SettingsCategoryRow extends StatelessWidget
    implements SettingsSearchable {
  const SettingsCategoryRow({super.key, required this.category});

  final SettingsCategory category;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [
    category.label,
    ...category.keywords,
  ];

  @override
  Widget build(BuildContext context) {
    final muted = settingsMutedColor(context);
    final value = category.value;
    return InkWell(
      key: ValueKey('settings_category_${category.id}'),
      onTap: () => category.onOpen(context),
      child: SettingPanel(
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: settingsTrackColor(context),
                borderRadius: BorderRadius.circular(9),
              ),
              child: HugeIcon(
                icon: category.icon,
                size: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: SettingRowLabel(label: category.label)),
            if (value != null && value.isNotEmpty)
              ConstrainedBox(
                // Long values (a server name) shorten instead of pushing the
                // label off the row; short ones keep chevrons aligned.
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 15, color: muted),
                ),
              ),
            const SizedBox(width: 6),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 16,
              color: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// The main Settings list: each group of categories in one card.
class SettingsCategoryList extends StatelessWidget {
  const SettingsCategoryList({super.key, required this.groups});

  final List<List<SettingsCategory>> groups;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups)
          SettingsSectionCard(
            children: [
              for (final category in group)
                SettingsCategoryRow(category: category),
            ],
          ),
      ],
    );
  }
}
