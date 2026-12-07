import 'package:hugeicons/hugeicons.dart';

import '../../l10n/app_localizations.dart';
import 'enums.dart';

/// The order engines are listed in, best default first.
const engineDisplayOrder = [
  EngineId.kokoro,
  EngineId.system,
  EngineId.kitten,
  EngineId.piper,
];

/// A short highlight shown beside an engine's name.
enum EngineBadge { recommended, builtIn, smallest }

/// How each engine is presented: its name, icon and badge.
extension EngineDisplay on EngineId {
  List<List<dynamic>> get icon => switch (this) {
    EngineId.kokoro => HugeIcons.strokeRoundedAiVoiceGenerator,
    EngineId.system => HugeIcons.strokeRoundedSmartPhone01,
    EngineId.kitten => HugeIcons.strokeRoundedSparkles,
    EngineId.piper => HugeIcons.strokeRoundedCpu,
  };

  String displayName(AppLocalizations l10n) => switch (this) {
    EngineId.kokoro => 'Kokoro',
    EngineId.system => l10n.tts_engine_device,
    EngineId.kitten => 'Kitten',
    EngineId.piper => 'Piper',
  };

  EngineBadge? get badge => switch (this) {
    EngineId.kokoro => EngineBadge.recommended,
    EngineId.system => EngineBadge.builtIn,
    EngineId.kitten => EngineBadge.smallest,
    EngineId.piper => null,
  };
}

extension EngineBadgeLabel on EngineBadge {
  String label(AppLocalizations l10n) => switch (this) {
    EngineBadge.recommended => l10n.tts_badge_recommended,
    EngineBadge.builtIn => l10n.tts_badge_builtin,
    EngineBadge.smallest => l10n.tts_badge_smallest,
  };
}
