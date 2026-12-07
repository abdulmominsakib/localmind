import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/system_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/tts_engine_providers.dart';
import 'components/engine_list.dart';
import 'components/now_speaking_section.dart';
import 'components/tts_header.dart';

/// The one place to choose the read-aloud engine and voice. Reached as a
/// sidebar destination (menu button) or pushed over another page (back).
class TtsModelManagerScreen extends ConsumerWidget {
  const TtsModelManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    ref.listen(ttsPreviewProvider.select((s) => s.error), (_, error) {
      if (error == null) return;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(l10n.preview_failed(error))));
    });

    return Column(
      children: [
        TtsHeader(
          title: l10n.voice,
          showBack: Navigator.of(context).canPop(),
          onBack: () => Navigator.of(context).maybePop(),
          onMenu: () => Scaffold.maybeOf(context)?.openDrawer(),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              16,
              16,
              16,
              16 + bottomSystemInset(context),
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Cue.onMount(
                    motion: .smooth(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Actor(
                          acts: [.fadeIn(), .slideY(from: 0.06)],
                          child: const NowSpeakingSection(),
                        ),
                        const EngineList(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
