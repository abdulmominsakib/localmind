import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:localmind/features/settings/views/components/settings_list.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// "Voice  Kokoro · Bella ›": the current engine and voice; opens the
/// Voice screen where both are chosen.
class VoiceSummaryRow extends StatelessWidget implements SettingsSearchable {
  const VoiceSummaryRow({
    super.key,
    required this.icon,
    required this.engineName,
    required this.voiceName,
    required this.onPressed,
  });

  final List<List<dynamic>> icon;
  final String engineName;
  final String voiceName;
  final VoidCallback onPressed;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [
    l10n.voice,
    l10n.tts_engine,
    l10n.tts_speed,
    l10n.manage_tts_models,
    engineName,
    voiceName,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = settingsMutedColor(context);
    return Semantics(
      button: true,
      label: '${l10n.voice}: $engineName, $voiceName',
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        key: const ValueKey('voiceSummaryRow'),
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
              Expanded(
                child: SettingRowLabel(
                  label: l10n.voice,
                  description: '$engineName · $voiceName',
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: 16,
                color: muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
