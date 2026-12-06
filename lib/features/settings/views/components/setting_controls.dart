import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/android_assistant_service.dart';
import 'package:localmind/core/services/crash_report_service.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/utils/image_upload_utils.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/settings/views/components/settings_list.dart';

class AndroidAssistantSetting extends ConsumerStatefulWidget {
  const AndroidAssistantSetting({super.key});

  @override
  ConsumerState<AndroidAssistantSetting> createState() =>
      _AndroidAssistantSettingState();
}

class _AndroidAssistantSettingState
    extends ConsumerState<AndroidAssistantSetting>
    with WidgetsBindingObserver {
  AndroidAssistantStatus? _status;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final status = await ref.read(androidAssistantServiceProvider).getStatus();
    if (mounted) setState(() => _status = status);
  }

  Future<void> _handleAction() async {
    if (_busy) return;
    setState(() => _busy = true);

    final service = ref.read(androidAssistantServiceProvider);
    try {
      if (_status == AndroidAssistantStatus.available) {
        await service.requestRole();
      } else {
        await service.openSettings();
      }
      await _refreshStatus();
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.assistant_error(e.toString()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final status = _status ?? AndroidAssistantStatus.unknown;
    final statusLabel = switch (status) {
      AndroidAssistantStatus.active => l10n.assistant_status_active,
      AndroidAssistantStatus.available => l10n.assistant_status_available,
      AndroidAssistantStatus.manual => l10n.assistant_status_manual,
      AndroidAssistantStatus.unsupported => l10n.assistant_status_unsupported,
      AndroidAssistantStatus.unknown => l10n.assistant_status_checking,
    };
    final actionLabel = status == AndroidAssistantStatus.available
        ? l10n.assistant_set_default
        : l10n.assistant_open_settings;

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.assistant_default_title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.assistant_default_description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ShadButton.outline(
            onPressed: _busy || status == AndroidAssistantStatus.unsupported
                ? null
                : _handleAction,
            width: double.infinity,
            leading: _busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const HugeIcon(
                    icon: HugeIcons.strokeRoundedSmartPhone01,
                    size: 16,
                  ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's icon, name and version, with one line on what it is.
class AboutPanel extends StatelessWidget implements SettingsSearchable {
  const AboutPanel({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [title];

  @override
  Widget build(BuildContext context) {
    return SettingPanel(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: settingsOutlineColor(context, alpha: 0.9),
              ),
            ),
            child: Image.asset('assets/images/logo.webp'),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SettingRowLabel(label: title, description: subtitle),
          ),
        ],
      ),
    );
  }
}

class LanguageSetting extends StatelessWidget implements SettingsSearchable {
  const LanguageSetting({
    super.key,
    required this.current,
    required this.onChanged,
  });

  static const localeItems = <(String, String, String, String)>[
    ('en', 'English', 'assets/images/flag_us.png', '🇺🇸'),
    ('ja', '日本語', 'assets/images/flag_jp.png', '🇯🇵'),
    ('it', 'Italiano', 'assets/images/flag_it.png', '🇮🇹'),
    ('es', 'Español', 'assets/images/flag_es.png', '🇪🇸'),
    ('zh', '简体中文', 'assets/images/flag_cn.png', '🇨🇳'),
    ('zh_TW', '繁體中文', 'assets/images/flag_tw.png', '🇹🇼'),
    ('ar', 'العربية', 'assets/images/flag_sa.png', '🇸🇦'),
    ('bn', 'বাংলা', 'assets/images/flag_bd.png', '🇧🇩'),
    ('hi', 'हिन्दी', 'assets/images/flag_in.png', '🇮🇳'),
    ('ru', 'Русский', 'assets/images/flag_ru.png', '🇷🇺'),
    ('tr', 'Türkçe', 'assets/images/flag_tr.png', '🇹🇷'),
    ('fr', 'Français', 'assets/images/flag_fr.png', '🇫🇷'),
    ('de', 'Deutsch', 'assets/images/flag_de.png', '🇩🇪'),
    ('pt', 'Português', 'assets/images/flag_br.png', '🇧🇷'),
    ('ro', 'Română', 'assets/images/flag_ro.png', '🇷🇴'),
    ('ko', '한국어', 'assets/images/flag_kr.png', '🇰🇷'),
    ('pl', 'Polski', 'assets/images/flag_pl.png', '🇵🇱'),
    ('vi', 'Tiếng Việt', 'assets/images/flag_vn.png', '🇻🇳'),
  ];

  final String? current;
  final ValueChanged<String?> onChanged;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [l10n.settings_language];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InlineDropdownSetting<String?>(
      label: l10n.settings_language,
      value: current,
      onChanged: onChanged,
      items: [
        (null, l10n.language_system_default, null),
        for (final item in localeItems)
          (
            item.$1,
            item.$2,
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Image.asset(
                item.$3,
                width: 22,
                height: 15,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Text(item.$4, style: const TextStyle(fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }
}

class ImageCompressionLevelSetting extends StatelessWidget {
  const ImageCompressionLevelSetting({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ImageCompressionLevel value;
  final ValueChanged<ImageCompressionLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    String labelFor(ImageCompressionLevel level) {
      switch (level) {
        case ImageCompressionLevel.low:
          return l10n.image_compression_level_low;
        case ImageCompressionLevel.medium:
          return l10n.image_compression_level_medium;
        case ImageCompressionLevel.high:
          return l10n.image_compression_level_high;
      }
    }

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingRowLabel(
            label: l10n.image_compression_level,
            description: l10n.image_compression_level_desc,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ImageCompressionLevel.values.map((level) {
              final selected = value == level;
              return FilterChip(
                label: Text(labelFor(level)),
                selected: selected,
                onSelected: (_) => onChanged(level),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class TtsSkipSecondsSetting extends StatelessWidget {
  const TtsSkipSecondsSetting({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  static const _options = [5, 10, 15, 30];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingRowLabel(
            label: l10n.tts_skip_seconds,
            description: l10n.tts_skip_seconds_desc,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _options.map((seconds) {
              final selected = value == seconds;
              return FilterChip(
                label: Text(l10n.tts_skip_seconds_value(seconds)),
                selected: selected,
                onSelected: (_) => onChanged(seconds),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Theme as one segmented control: System, Light, Dark, Claude.
class ThemeToggleSetting extends StatelessWidget implements SettingsSearchable {
  const ThemeToggleSetting({super.key, required this.ref});

  final WidgetRef ref;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [
    l10n.theme,
    l10n.theme_light,
    l10n.theme_dark,
    l10n.theme_claude,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(themeModeProvider);
    final options = [
      (AppThemeType.system, l10n.theme_system),
      (AppThemeType.light, l10n.theme_light),
      (AppThemeType.dark, l10n.theme_dark),
      (AppThemeType.claude, l10n.theme_claude),
    ];

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingRowLabel(label: l10n.theme),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: settingsTrackColor(context),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                for (final (type, label) in options)
                  Expanded(
                    child: _ThemeOption(
                      label: label,
                      isSelected: current == type,
                      onTap: () => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(type),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? settingsSurfaceColor(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 1),
                ),
            ],
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? theme.colorScheme.onSurface
                  : settingsMutedColor(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// The image model that draws picture tags, chosen from every server.
class PictureTagModelSetting extends ConsumerWidget
    implements SettingsSearchable {
  const PictureTagModelSetting({super.key});

  static const _separator = '\n';

  @override
  List<String> searchTerms(AppLocalizations l10n) => [
    l10n.picture_tags_model,
    l10n.picture_tags_title,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final serverNames = {
      for (final server in ref.watch(serversProvider).value ?? const [])
        server.id: server.name,
    };
    final modelsAsync = ref.watch(allImageModelsProvider);
    final models = modelsAsync.value ?? const <ModelInfo>[];
    final current = settings.pictureTagModelId.isEmpty
        ? null
        : '${settings.pictureTagServerId}$_separator${settings.pictureTagModelId}';
    final items = [
      for (final model in models)
        (
          '${model.serverId}$_separator${model.id}',
          '${model.displayName} · ${serverNames[model.serverId] ?? ''}',
        ),
    ];
    final loaded = !modelsAsync.isLoading;
    final missing =
        loaded && current != null && !items.any((item) => item.$1 == current);

    return DropdownSetting(
      label: l10n.picture_tags_model,
      description: !loaded
          ? null
          : items.isEmpty
          ? l10n.picture_tags_no_models
          : missing
          ? l10n.picture_tags_model_missing
          : current == null
          ? l10n.picture_tags_choose_model
          : null,
      currentValue: current,
      items: items,
      icon: HugeIcons.strokeRoundedImage02,
      onChanged: (value) {
        final parts = value?.split(_separator);
        ref
            .read(settingsProvider.notifier)
            .setPictureTagModel(
              serverId: parts?.first ?? '',
              modelId: parts == null ? '' : parts.skip(1).join(_separator),
            );
      },
    );
  }
}

class CodeThemeDropdown extends StatelessWidget implements SettingsSearchable {
  const CodeThemeDropdown({
    super.key,
    required this.label,
    required this.current,
    required this.onChanged,
  });

  final String label;
  final SyntaxThemeName current;
  final ValueChanged<SyntaxThemeName> onChanged;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [label];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InlineDropdownSetting<SyntaxThemeName>(
      label: label,
      value: current,
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
      items: [
        for (final codeTheme in SyntaxThemeName.values)
          (
            codeTheme,
            switch (codeTheme) {
              SyntaxThemeName.light => l10n.theme_light,
              SyntaxThemeName.dark => l10n.theme_dark,
            },
            null,
          ),
      ],
    );
  }
}

class TtsEngineDropdown extends StatelessWidget implements SettingsSearchable {
  const TtsEngineDropdown({
    super.key,
    required this.current,
    required this.onChanged,
  });

  final EngineId current;
  final ValueChanged<EngineId> onChanged;

  @override
  List<String> searchTerms(AppLocalizations l10n) => [l10n.tts_engine];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget dot(EngineId id, List<List<dynamic>> icon) => HugeIcon(
      icon: icon,
      size: 18,
      color: Color(EngineMeta.forEngine(id).accentColor),
    );
    return InlineDropdownSetting<EngineId>(
      label: l10n.tts_engine,
      value: current,
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
      items: [
        (
          EngineId.system,
          l10n.tts_engine_system,
          dot(EngineId.system, HugeIcons.strokeRoundedVoice),
        ),
        (
          EngineId.kitten,
          l10n.tts_engine_kitten,
          dot(EngineId.kitten, HugeIcons.strokeRoundedSparkles),
        ),
        (
          EngineId.piper,
          EngineMeta.piper.name,
          dot(EngineId.piper, HugeIcons.strokeRoundedCpu),
        ),
      ],
    );
  }
}

class VoiceSelector extends StatelessWidget {
  const VoiceSelector({
    super.key,
    required this.engine,
    required this.currentVoiceId,
    required this.onChanged,
  });

  final EngineId engine;
  final String? currentVoiceId;
  final ValueChanged<Voice?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final voices = voicesForEngine(engine);
    final resolvedCurrentVoiceId = voiceFromSettings(
      currentVoiceId,
      engine,
    )?.id;

    if (voices.isEmpty) {
      return const SizedBox.shrink();
    }

    final femaleVoices = voices.where((voice) => voice.gender == 'f').toList();
    final maleVoices = voices.where((voice) => voice.gender == 'm').toList();
    final otherVoices = voices
        .where((voice) => voice.gender != 'f' && voice.gender != 'm')
        .toList();

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingHeader(label: l10n.voice),
          if (femaleVoices.isNotEmpty) ...[
            const SizedBox(height: 8),
            _VoiceGroup(
              title: l10n.voice_female,
              voices: femaleVoices,
              selectedVoiceId: resolvedCurrentVoiceId,
              onChanged: onChanged,
            ),
          ],
          if (maleVoices.isNotEmpty) ...[
            const SizedBox(height: 12),
            _VoiceGroup(
              title: l10n.voice_male,
              voices: maleVoices,
              selectedVoiceId: resolvedCurrentVoiceId,
              onChanged: onChanged,
            ),
          ],
          if (otherVoices.isNotEmpty) ...[
            const SizedBox(height: 12),
            _VoiceGroup(
              title: l10n.voice_other,
              voices: otherVoices,
              selectedVoiceId: resolvedCurrentVoiceId,
              onChanged: onChanged,
            ),
          ],
        ],
      ),
    );
  }
}

class _VoiceGroup extends StatelessWidget {
  const _VoiceGroup({
    required this.title,
    required this.voices,
    required this.selectedVoiceId,
    required this.onChanged,
  });

  final String title;
  final List<Voice> voices;
  final String? selectedVoiceId;
  final ValueChanged<Voice?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: settingsMutedColor(context),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: voices
              .map(
                (voice) => _VoiceChip(
                  voice: voice,
                  selected: voice.id == selectedVoiceId,
                  onTap: () => onChanged(voice),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _VoiceChip extends StatelessWidget {
  const _VoiceChip({
    required this.voice,
    required this.selected,
    required this.onTap,
  });

  final Voice voice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? primary.withValues(alpha: 0.10)
                : theme.scaffoldBackgroundColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? primary
                  : settingsOutlineColor(context, alpha: 0.8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HugeIcon(
                icon: selected
                    ? HugeIcons.strokeRoundedCheckmarkCircle01
                    : HugeIcons.strokeRoundedCircle,
                size: 16,
                color: selected ? primary : settingsMutedColor(context),
              ),
              const SizedBox(width: 8),
              Text(
                voice.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? primary : null,
                ),
              ),
              if (voice.language != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: settingsPanelColor(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    voice.language!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: settingsMutedColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class OnDeviceEngineStatusCard extends ConsumerWidget {
  const OnDeviceEngineStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final engineState = ref.watch(onDeviceEngineProvider);

    final (
      Color accent,
      List<List<dynamic>> icon,
      String message,
    ) = switch (engineState.status) {
      OnDeviceEngineStatus.loaded => (
        Colors.green,
        HugeIcons.strokeRoundedCheckmarkCircle01,
        l10n.model_loaded(
          engineState.loadedModelId ?? 'unknown',
          engineState.backend?.name ?? 'CPU',
        ),
      ),
      OnDeviceEngineStatus.loading => (
        Colors.blue,
        HugeIcons.strokeRoundedClock01,
        l10n.loading,
      ),
      OnDeviceEngineStatus.error => (
        Colors.red,
        HugeIcons.strokeRoundedAlertCircle,
        l10n.error_with_message(engineState.error ?? l10n.unknown_error),
      ),
      OnDeviceEngineStatus.notLoaded => (
        Colors.grey,
        HugeIcons.strokeRoundedInformationCircle,
        l10n.no_model_loaded,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HugeIcon(icon: icon, size: 18, color: accent),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class HuggingFaceTokenSetting extends StatelessWidget {
  const HuggingFaceTokenSetting({
    super.key,
    required this.currentToken,
    required this.onSave,
  });

  final String? currentToken;
  final ValueChanged<String?> onSave;

  bool get _hasToken => currentToken != null && currentToken!.isNotEmpty;

  String _maskedToken(String token) {
    if (token.length <= 6) return '••••••';
    return '${token.substring(0, 4)}••••••${token.substring(token.length - 4)}';
  }

  Future<void> _editToken(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentToken ?? '');
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.edit_huggingface_token_dialog_title),
          content: TextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.huggingface_token_dialog_hint,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(''),
              child: Text(l10n.clear_huggingface_token),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (result == null) return;
    onSave(result.isEmpty ? null : result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingHeader(label: l10n.settings_huggingface_token),
          const SizedBox(height: 6),
          Text(
            l10n.settings_huggingface_token_desc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: settingsMutedColor(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SettingInputShell(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Text(
                      _hasToken ? _maskedToken(currentToken!) : '—',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: 'monospace',
                        color: _hasToken
                            ? theme.colorScheme.onSurface
                            : settingsMutedColor(context),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ShadButton.outline(
                onPressed: () => _editToken(context),
                child: Text(_hasToken ? l10n.edit : l10n.set_huggingface_token),
              ),
              if (_hasToken) ...[
                const SizedBox(width: 6),
                ShadButton.outline(
                  onPressed: () => onSave(null),
                  child: Text(l10n.clear_huggingface_token),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class DefaultSystemPromptSetting extends StatelessWidget {
  const DefaultSystemPromptSetting({
    super.key,
    required this.currentPrompt,
    required this.onSave,
  });

  final String currentPrompt;
  final ValueChanged<String> onSave;

  Future<void> _editPrompt(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentPrompt);
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.default_system_prompt),
          content: TextField(
            controller: controller,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            decoration: InputDecoration(
              hintText: l10n.default_system_prompt_hint,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (result == null) return;
    onSave(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasPrompt = currentPrompt.trim().isNotEmpty;

    return SettingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingHeader(label: l10n.default_system_prompt),
          const SizedBox(height: 6),
          Text(
            l10n.default_system_prompt_desc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: settingsMutedColor(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SettingInputShell(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Text(
                      hasPrompt ? currentPrompt : '—',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: hasPrompt
                            ? theme.colorScheme.onSurface
                            : settingsMutedColor(context),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ShadButton.outline(
                onPressed: () => _editPrompt(context),
                child: Text(l10n.edit),
              ),
              if (hasPrompt) ...[
                const SizedBox(width: 6),
                ShadButton.outline(
                  onPressed: () => onSave(''),
                  child: Text(l10n.clear),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyLink extends StatelessWidget {
  static final Uri _privacyUrl = Uri.parse(
    'https://momin.pro/privacy-policy-localmind/',
  );

  const PrivacyPolicyLink({super.key});

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    try {
      final ok = await launchUrl(
        _privacyUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && messenger != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n?.failed_to_open_url(_privacyUrl.toString()) ??
                  'Failed to open URL: $_privacyUrl',
            ),
          ),
        );
      }
    } catch (e) {
      if (messenger != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n?.failed_to_open_url(e.toString()) ??
                  'Failed to open URL: $e',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: InkWell(
        onTap: () => _openPrivacyPolicy(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedShield01,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.privacy_policy,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              HugeIcon(
                icon: HugeIcons.strokeRoundedShare01,
                size: 14,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _repositoryUrl = 'https://github.com/abdulmominsakib/localmind';

/// Opens the GitHub repository; a failed or refused launch shows a message
/// rather than throwing.
Future<void> openRepository(BuildContext context) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = AppLocalizations.of(context)!.could_not_open_github;
  var launched = false;
  try {
    launched = await launchUrl(
      Uri.parse(_repositoryUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    launched = false;
  }
  if (!launched) {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

Future<void> openFeedbackIssue(BuildContext context) async {
  final uri = CrashReportService.instance.buildFeedbackIssueUrl();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context);
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n?.could_not_open_github ??
                'Could not open GitHub. Please try again later.',
          ),
        ),
      );
    }
  } catch (e) {
    if (messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failed_to_open_url(e.toString()) ?? 'Failed to open URL: $e',
          ),
        ),
      );
    }
  }
}
