import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/engine_display.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../providers/tts_engine_providers.dart';
import 'engine_details_panel.dart';
import 'engine_menu_entries.dart';
import 'engine_overflow_menu.dart';
import 'engine_row.dart';

/// The engines in their fixed order. Only one row is open at a time.
class EngineList extends ConsumerWidget {
  const EngineList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final selected = ref.watch(settingsProvider.select((s) => s.ttsEngine));
    final expanded = ref.watch(ttsExpandedEngineProvider) ?? selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Actor(
          delay: 80.ms,
          acts: [.fadeIn()],
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
            child: Text(
              l10n.tts_engines_title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        for (var i = 0; i < engineDisplayOrder.length; i++)
          Actor(
            delay: (120 + 60 * i).ms,
            acts: [.fadeIn(), .slideY(from: 0.08)],
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EngineListItem(
                engine: engineDisplayOrder[i],
                selected: engineDisplayOrder[i] == selected,
                expanded: engineDisplayOrder[i] == expanded,
              ),
            ),
          ),
      ],
    );
  }
}

/// One engine row wired to its install status and the controller.
class EngineListItem extends ConsumerWidget {
  const EngineListItem({
    super.key,
    required this.engine,
    required this.selected,
    required this.expanded,
  });

  final EngineId engine;
  final bool selected;
  final bool expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = ref.watch(ttsEngineStatusProvider(engine));
    final spec = engine == EngineId.system
        ? l10n.tts_engine_built_in
        : l10n.tts_engine_spec_compact(
            (status.sizeBytes / (1024 * 1024)).round().toString(),
            voicesForEngine(engine).length,
          );

    final menuEntries = expanded
        ? engineMenuEntries(context, ref, engine)
        : const <EngineMenuEntry>[];

    return EngineRow(
      engine: engine,
      spec: spec,
      installed: status.installed,
      selected: selected,
      onTap: () =>
          ref.read(ttsEngineControllerProvider.notifier).tapEngine(engine),
      trailing: menuEntries.isEmpty
          ? null
          : EngineOverflowMenu(entries: menuEntries),
      details: expanded
          ? Cue.onMount(
              motion: .smooth(),
              acts: [.fadeIn(), .slideY(from: -0.04)],
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: EngineDetailsPanel(engine: engine),
              ),
            )
          : null,
    );
  }
}
