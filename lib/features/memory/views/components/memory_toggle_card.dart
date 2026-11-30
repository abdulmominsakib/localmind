import 'package:flutter/material.dart';
import 'package:localmind/l10n/app_localizations.dart';

import 'memory_section_card.dart';

class MemoryToggleCard extends StatelessWidget {
  const MemoryToggleCard({
    super.key,
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MemorySectionCard(
      child: SwitchListTile(
        key: const ValueKey('memory_enabled_switch'),
        value: enabled,
        onChanged: onChanged,
        title: Text(l10n.memory_enabled),
        subtitle: Text(l10n.memory_enabled_desc),
      ),
    );
  }
}
