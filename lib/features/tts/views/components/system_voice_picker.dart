import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/system_voice.dart';
import '../../data/system_voice_catalog.dart';
import '../../providers/system_voice_providers.dart';
import '../../providers/tts_engine_providers.dart';
import 'better_voices_guide.dart';
import 'system_voice_tile.dart';

/// Device voice section for the System TTS engine. Loads voices lazily
/// (only while shown) and reloads when the app returns from system settings.
class SystemVoicePicker extends ConsumerStatefulWidget {
  const SystemVoicePicker({super.key});

  @override
  ConsumerState<SystemVoicePicker> createState() => _SystemVoicePickerState();
}

class _SystemVoicePickerState extends ConsumerState<SystemVoicePicker>
    with WidgetsBindingObserver {
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(systemVoicesProvider);
    }
  }

  void _select(SystemVoiceRef? voice) {
    ref.read(settingsProvider.notifier).setSystemTtsVoice(voice?.encode());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final voices = ref.watch(systemVoicesProvider);
    final saved = ref.watch(selectedSystemVoiceProvider);
    final previewKey = ref.watch(ttsPreviewProvider.select((s) => s.key));
    final all = voices.value ?? const <SystemVoice>[];
    final appLanguage = Localizations.localeOf(context).languageCode;
    final deviceLanguage = PlatformDispatcher.instance.locale.languageCode;
    final forLanguage = SystemVoiceCatalog.forLanguage(
      all,
      appLanguage: appLanguage,
      deviceLanguage: deviceLanguage,
    );
    // Novelty voices wait behind the expander with the other languages.
    final primary = forLanguage.where((v) => !v.isNovelty).toList();
    final more = SystemVoiceCatalog.remaining(all, primary);
    final selectedKey = SystemVoiceCatalog.resolve(all, saved)?.key;

    final showHint =
        voices.hasValue && SystemVoiceCatalog.needsBetterVoices(primary);

    SystemVoiceTile tile(SystemVoice voice) {
      final ref0 = voice.toRef();
      return SystemVoiceTile(
        key: ValueKey('systemVoice:${voice.key}'),
        title: voice.displayName,
        subtitle: voice.locale.isEmpty ? null : voice.locale,
        voice: voice,
        selected: voice.key == selectedKey,
        previewing: previewKey == TtsPreviewNotifier.systemVoiceKey(ref0),
        onTap: () => _select(ref0),
        onPreview: () =>
            ref.read(ttsPreviewProvider.notifier).previewSystemVoice(ref0),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.sys_voice_title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('systemVoiceRefresh'),
              tooltip: l10n.sys_voice_refresh,
              onPressed: () => ref.invalidate(systemVoicesProvider),
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedRefresh,
                size: 18,
                color: muted,
              ),
            ),
          ],
        ),
        if (showHint)
          BetterVoicesHintCard(onPressed: () => showBetterVoicesGuide(context)),
        SystemVoiceTile(
          key: const ValueKey('systemVoice:default'),
          title: l10n.sys_voice_default,
          subtitle: l10n.sys_voice_default_desc,
          selected: selectedKey == null,
          onTap: () => _select(null),
        ),
        if (voices.isLoading && !voices.hasValue)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (voices.hasValue && all.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.sys_voice_empty,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        for (final voice in primary) tile(voice),
        if (_showAll) ...[for (final voice in more) tile(voice)],
        if (more.isNotEmpty)
          TextButton(
            key: const ValueKey('systemVoiceShowAll'),
            onPressed: () => setState(() => _showAll = !_showAll),
            child: Text(
              _showAll ? l10n.sys_voice_show_less : l10n.sys_voice_show_all,
            ),
          ),
        if (!showHint)
          TextButton(
            key: const ValueKey('systemVoiceGetBetter'),
            onPressed: () => showBetterVoicesGuide(context),
            child: Text(l10n.sys_voice_get_better),
          ),
      ],
    );
  }
}
