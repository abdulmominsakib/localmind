import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:localmind/l10n/app_localizations.dart';

abstract interface class SettingsSearchable {
  List<String> searchTerms(AppLocalizations l10n);
}

/// The settings search query, read by every section.
class SettingsQuery extends InheritedWidget {
  const SettingsQuery({super.key, required this.query, required super.child});

  final String query;

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsQuery>()?.query ?? '';

  @override
  bool updateShouldNotify(SettingsQuery oldWidget) => oldWidget.query != query;
}

bool settingsQueryMatches(String query, Iterable<String?> terms) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return terms.any((t) => t != null && t.toLowerCase().contains(q));
}

/// A titled group of rows: a small heading over one rounded card, rows
/// split by hairlines. While searching, it keeps only matching rows and
/// hides itself when none match.
class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    this.title,
    required this.children,
    this.badges = const [],
    this.footer,
  });

  /// Small heading over the card; leave it out when the page title already
  /// names the group.
  final String? title;
  final List<Widget> children;
  final List<Widget> badges;
  final String? footer;

  /// The rows a search for [query] keeps: all of them when the query is
  /// empty or matches the title, otherwise only the matching rows.
  List<Widget> visibleChildren(String query, AppLocalizations l10n) {
    if (query.trim().isEmpty || settingsQueryMatches(query, [title])) {
      return children;
    }
    return [
      for (final child in children)
        if (child is SettingsSearchable &&
            settingsQueryMatches(
              query,
              (child as SettingsSearchable).searchTerms(l10n),
            ))
          child,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = visibleChildren(SettingsQuery.of(context), l10n);
    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: settingsMutedColor(context),
                      ),
                    ),
                  ),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    ...badges,
                  ],
                ],
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: settingsSurfaceColor(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: settingsOutlineColor(context, alpha: 0.9),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      color: settingsOutlineColor(context, alpha: 0.7),
                    ),
                  visible[i],
                ],
              ],
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                footer!,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: settingsMutedColor(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The padding every row in a section shares.
class SettingPanel extends StatelessWidget {
  const SettingPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Align(alignment: AlignmentDirectional.centerStart, child: child),
      ),
    );
  }
}

/// Title and optional description for a row, in list-row type.
class SettingRowLabel extends StatelessWidget {
  const SettingRowLabel({
    super.key,
    required this.label,
    this.description,
    this.badges = const [],
    this.color,
  });

  final String label;
  final String? description;
  final List<Widget> badges;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: color ?? theme.colorScheme.onSurface,
              ),
            ),
            ...badges,
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: 2),
          Text(
            description!,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: settingsMutedColor(context),
            ),
          ),
        ],
      ],
    );
  }
}

class SliderSetting extends StatelessWidget implements SettingsSearchable {
  const SliderSetting({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.description,
    required this.onChanged,
    this.valueFormat,
    this.previewText,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String description;
  final ValueChanged<double> onChanged;
  final String Function(double)? valueFormat;
  final String? previewText;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label, description];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final displayValue = valueFormat != null
        ? valueFormat!(value)
        : value.toStringAsFixed(2);

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SettingRowLabel(label: label)),
              Text(
                displayValue,
                style: TextStyle(
                  fontSize: 15,
                  color: settingsMutedColor(context),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              activeTrackColor: onSurface,
              thumbColor: onSurface,
              overlayColor: onSurface.withValues(alpha: 0.08),
              inactiveTrackColor: settingsOutlineColor(context, alpha: 0.9),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
          if (previewText != null)
            Text(
              previewText!,
              style: TextStyle(
                fontSize: value.clamp(12.0, 24.0),
                height: 1.4,
                color: settingsMutedColor(context),
              ),
            )
          else
            Text(
              description,
              style: TextStyle(
                fontSize: 13,
                color: settingsMutedColor(context),
              ),
            ),
        ],
      ),
    );
  }
}

class ToggleSetting extends StatelessWidget implements SettingsSearchable {
  const ToggleSetting({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.badges = const [],
  });

  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final List<Widget> badges;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label, ?description];

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: SettingPanel(
          child: Row(
            children: [
              Expanded(
                child: SettingRowLabel(
                  label: label,
                  description: description,
                  badges: badges,
                ),
              ),
              const SizedBox(width: 12),
              Switch.adaptive(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureBadge extends StatelessWidget {
  const FeatureBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.22)),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: const Color(0xFFB45309),
          fontWeight: FontWeight.w800,
          letterSpacing: 0.45,
        ),
      ),
    );
  }
}

/// A label on the left and a compact dropdown showing the current value on
/// the right, in place of a header over a full-width field.
class InlineDropdownSetting<T> extends StatelessWidget {
  const InlineDropdownSetting({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.description,
    this.hint,
  });

  final String label;
  final String? description;
  final T value;
  final List<(T value, String text, Widget? leading)> items;
  final ValueChanged<T?> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = settingsMutedColor(context);
    return SettingPanel(
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: SettingRowLabel(label: label, description: description),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 4,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                alignment: AlignmentDirectional.centerEnd,
                borderRadius: BorderRadius.circular(14),
                dropdownColor: theme.colorScheme.surface,
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowDown01,
                  size: 16,
                  color: muted,
                ),
                hint: hint == null
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(hint!, style: TextStyle(color: muted)),
                      ),
                selectedItemBuilder: (context) => [
                  for (final item in items)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, color: muted),
                      ),
                    ),
                ],
                items: [
                  for (final item in items)
                    DropdownMenuItem<T>(
                      value: item.$1,
                      child: Row(
                        children: [
                          if (item.$3 != null) ...[
                            item.$3!,
                            const SizedBox(width: 10),
                          ],
                          Flexible(
                            child: Text(
                              item.$2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DropdownSetting extends StatelessWidget implements SettingsSearchable {
  const DropdownSetting({
    super.key,
    required this.label,
    required this.currentValue,
    required this.items,
    required this.onChanged,
    required this.icon,
    this.description,
  });

  final String label;
  final String? currentValue;
  final List<(String id, String name)> items;
  final ValueChanged<String?> onChanged;
  final List<List<dynamic>> icon;
  final String? description;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label, ?description];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A saved id that no longer exists (a deleted server, say) reads as none
    // rather than tripping the dropdown's value check.
    final known = items.any((item) => item.$1 == currentValue);
    return InlineDropdownSetting<String?>(
      label: label,
      description: description,
      value: known ? currentValue : null,
      onChanged: onChanged,
      items: [
        (null, l10n.none, null),
        for (final item in items) (item.$1, item.$2, null),
      ],
    );
  }
}

class DangerousActionSetting extends StatelessWidget
    implements SettingsSearchable {
  const DangerousActionSetting({
    super.key,
    required this.label,
    required this.icon,
    required this.onConfirm,
  });

  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback onConfirm;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const red = Color(0xFFDC2626);

    return InkWell(
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (dialogContext) {
            final dialogL10n = AppLocalizations.of(dialogContext)!;
            return AlertDialog(
              title: Text(label),
              content: Text(dialogL10n.cannot_undo),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(dialogL10n.cancel),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    onConfirm();
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(content: Text(l10n.label_completed(label))),
                    );
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: Text(dialogL10n.confirm),
                ),
              ],
            );
          },
        );
      },
      child: SettingPanel(
        child: Row(
          children: [
            HugeIcon(icon: icon, color: red, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: SettingRowLabel(label: label, color: red),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row that opens something: icon, label, optional value, chevron.
class SettingActionRow extends StatelessWidget implements SettingsSearchable {
  const SettingActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.keywords = const [],
    this.external = false,
  });

  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback onPressed;

  /// Extra words this row answers to, such as the options it leads to.
  final List<String> keywords;

  /// Opens outside the app, so it shows an arrow out instead of a chevron.
  final bool external;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label, ...keywords];

  @override
  Widget build(BuildContext context) {
    final muted = settingsMutedColor(context);
    return InkWell(
      onTap: onPressed,
      child: SettingPanel(
        child: Row(
          children: [
            HugeIcon(
              icon: icon,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 12),
            Expanded(child: SettingRowLabel(label: label)),
            HugeIcon(
              icon: external
                  ? HugeIcons.strokeRoundedArrowUpRight01
                  : HugeIcons.strokeRoundedArrowRight01,
              size: 16,
              color: muted,
            ),
          ],
        ),
      ),
    );
  }
}

class SettingHeader extends StatelessWidget {
  const SettingHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class SettingInputShell extends StatelessWidget {
  const SettingInputShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: settingsSurfaceColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: settingsOutlineColor(context, alpha: 0.8)),
      ),
      child: child,
    );
  }
}

Color settingsPanelColor(BuildContext context) {
  final scheme = ShadTheme.of(context).colorScheme;
  return scheme.secondary;
}

/// A soft grey that shows against both the page and the section cards.
Color settingsTrackColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06);

Color settingsSurfaceColor(BuildContext context) {
  return ShadTheme.of(context).colorScheme.card;
}

Color settingsOutlineColor(BuildContext context, {double alpha = 0.6}) {
  return ShadTheme.of(context).colorScheme.border.withValues(alpha: alpha);
}

Color settingsMutedColor(BuildContext context) {
  return ShadTheme.of(context).colorScheme.mutedForeground;
}
