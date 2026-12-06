import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/features/settings/views/components/settings_category.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Search results across every Settings page. Matching rows show under the
/// name of the page they live on, and work right here; a page that matches
/// by name alone shows as its row on the main list.
class SettingsSearchResults extends StatelessWidget {
  const SettingsSearchResults({
    super.key,
    required this.query,
    required this.categories,
  });

  final String query;
  final List<SettingsCategory> categories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hits = [
      for (final category in categories)
        (
          category: category,
          sections: [
            for (final section in category.sections)
              if (section.visibleChildren(query, l10n).isNotEmpty) section,
          ],
          nameMatches: settingsQueryMatches(query, [
            category.label,
            ...category.keywords,
          ]),
        ),
    ].where((hit) => hit.sections.isNotEmpty || hit.nameMatches).toList();

    if (hits.isEmpty) return const SettingsSearchEmpty();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final hit in hits)
          if (hit.sections.isEmpty)
            SettingsSectionCard(
              children: [SettingsCategoryRow(category: hit.category)],
            )
          else ...[
            SettingsSearchGroupHeader(category: hit.category),
            ...hit.sections,
          ],
      ],
    );
  }
}

/// The page name over a group of search results; tapping it opens the page.
class SettingsSearchGroupHeader extends StatelessWidget {
  const SettingsSearchGroupHeader({super.key, required this.category});

  final SettingsCategory category;

  @override
  Widget build(BuildContext context) {
    final muted = settingsMutedColor(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => category.onOpen(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Row(
          children: [
            HugeIcon(icon: category.icon, size: 16, color: muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 14,
              color: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when no setting matches the search.
class SettingsSearchEmpty extends StatelessWidget {
  const SettingsSearchEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = settingsMutedColor(context);
    return Padding(
      key: const ValueKey('settings_search_empty'),
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedSearchRemove,
            size: 28,
            color: muted,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.no_results_found,
            style: TextStyle(fontSize: 15, color: muted),
          ),
        ],
      ),
    );
  }
}
