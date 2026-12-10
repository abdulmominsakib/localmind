import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/core/components/anchored_menu.dart';
import 'package:localmind/l10n/app_localizations.dart';
import '../../data/huggingface_model_search_service.dart';
import '../../providers/unified_model_search_provider.dart';

/// Sort selector for the on-device model search. Changing the option re-runs
/// the current search when results are already on screen.
class ModelSearchSortButton extends StatelessWidget {
  const ModelSearchSortButton({
    super.key,
    required this.state,
    required this.notifier,
    required this.query,
  });

  final UnifiedModelSearchState state;
  final UnifiedModelSearchNotifier notifier;

  /// The text currently in the search field, used only when it matches the
  /// query that is already on screen.
  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Builder(
      builder: (buttonContext) => OutlinedButton.icon(
        key: const ValueKey('on_device_sort_button'),
        onPressed: () => _open(buttonContext, l10n),
        icon: state.isRefreshing
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const HugeIcon(icon: HugeIcons.strokeRoundedSorting01, size: 18),
        label: Text(_label(l10n, state.sort)),
      ),
    );
  }

  Future<void> _open(BuildContext context, AppLocalizations l10n) async {
    final action = await showAnchoredMenu(context, [
      AnchoredMenuEntry.header(l10n.onDeviceSortBy),
      for (final value in ModelSearchSort.values)
        AnchoredMenuEntry(
          value: value.name,
          icon: _icon(value),
          label: _label(l10n, value),
          isChecked: value == state.sort,
        ),
    ]);
    if (action == null) return;
    final value = ModelSearchSort.values.byName(action);
    if (value == state.sort) return;
    // Only pass the field text when it is the query already on screen; a sort
    // change must never start a search for unsubmitted text.
    final submittedQuery = query.trim() == state.query.trim() ? query : null;
    notifier.changeSort(value, query: submittedQuery);
  }

  List<List<dynamic>> _icon(ModelSearchSort value) {
    switch (value) {
      case ModelSearchSort.trending:
        return HugeIcons.strokeRoundedFire;
      case ModelSearchSort.mostLikes:
        return HugeIcons.strokeRoundedFavourite;
      case ModelSearchSort.mostDownloads:
        return HugeIcons.strokeRoundedDownload01;
      case ModelSearchSort.recentlyCreated:
        return HugeIcons.strokeRoundedCalendar01;
      case ModelSearchSort.recentlyUpdated:
        return HugeIcons.strokeRoundedRefresh;
      case ModelSearchSort.mostParameters:
        return HugeIcons.strokeRoundedArrowUp01;
      case ModelSearchSort.leastParameters:
        return HugeIcons.strokeRoundedArrowDown01;
    }
  }

  String _label(AppLocalizations l10n, ModelSearchSort value) {
    switch (value) {
      case ModelSearchSort.trending:
        return l10n.onDeviceSortTrending;
      case ModelSearchSort.mostLikes:
        return l10n.onDeviceSortMostLikes;
      case ModelSearchSort.mostDownloads:
        return l10n.onDeviceSortMostDownloads;
      case ModelSearchSort.recentlyCreated:
        return l10n.onDeviceSortRecentlyCreated;
      case ModelSearchSort.recentlyUpdated:
        return l10n.onDeviceSortRecentlyUpdated;
      case ModelSearchSort.mostParameters:
        return l10n.onDeviceSortMostParameters;
      case ModelSearchSort.leastParameters:
        return l10n.onDeviceSortLeastParameters;
    }
  }
}
