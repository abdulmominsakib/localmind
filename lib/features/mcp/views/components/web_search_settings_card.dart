import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/logger/app_logger.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../chat/data/tools/web/web_search_client.dart';
import '../../../chat/data/tools/web/web_search_service.dart';
import '../../../chat/providers/tooling_providers.dart';

/// Settings for the built-in web search: on/off, which provider, and the
/// address or key it needs, with a button to try a search.
class WebSearchSettingsCard extends ConsumerStatefulWidget {
  const WebSearchSettingsCard({super.key});

  @override
  ConsumerState<WebSearchSettingsCard> createState() =>
      _WebSearchSettingsCardState();
}

class _WebSearchSettingsCardState extends ConsumerState<WebSearchSettingsCard> {
  late final TextEditingController _urlController;
  final _keyController = TextEditingController();
  bool _hasSavedKey = false;
  bool _showKey = false;
  bool _busy = false;
  String? _testMessage;
  bool _testOk = false;

  static const _keyPages = {
    WebSearchProviderKind.brave: 'https://brave.com/search/api/',
    WebSearchProviderKind.tavily: 'https://app.tavily.com/home',
  };

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: ref.read(settingsProvider).webSearchSearxngUrl,
    );
    _loadKey();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  WebSearchProviderKind get _kind =>
      WebSearchProviderKind.parse(ref.read(settingsProvider).webSearchProvider);

  Future<void> _loadKey() async {
    final kind = _kind;
    if (!kind.needsApiKey) {
      if (mounted) setState(() => _hasSavedKey = false);
      return;
    }
    try {
      final key = await ref.read(webSearchKeyStoreProvider).read(kind);
      if (mounted) setState(() => _hasSavedKey = key != null);
    } catch (error, stackTrace) {
      Log.warning('Could not read web search key: $error\n$stackTrace');
      if (mounted) setState(() => _hasSavedKey = false);
    }
  }

  void _showError(Object error, StackTrace stackTrace) {
    Log.warning('Web search settings action failed: $error\n$stackTrace');
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          l10n?.error_with_message(error.toString()) ?? error.toString(),
        ),
      ),
    );
  }

  /// The service keeps the client it built, key included, so drop it
  /// whenever the key or address changes.
  void _refreshTools() {
    ref.invalidate(webSearchServiceProvider);
    ref.invalidate(webSearchReadyProvider);
    ref.invalidate(availableToolsProvider);
  }

  Future<void> _setProvider(WebSearchProviderKind kind) async {
    ref.read(settingsProvider.notifier).setWebSearchProvider(kind.name);
    _keyController.clear();
    setState(() {
      _testMessage = null;
      _showKey = false;
    });
    try {
      await _loadKey();
      _refreshTools();
    } catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  /// Typed text that has not been saved yet.
  bool get _hasPendingInput => _kind.needsApiKey
      ? _keyController.text.trim().isNotEmpty
      : _urlController.text.trim() !=
            ref.read(settingsProvider).webSearchSearxngUrl;

  /// Whether there is anything to test with, saved or typed.
  bool get _canTest => _kind.needsApiKey
      ? _hasSavedKey || _keyController.text.trim().isNotEmpty
      : _urlController.text.trim().isNotEmpty;

  void _onInputChanged(String _) => setState(() => _testMessage = null);

  void _saveUrl() {
    final url = _urlController.text.trim();
    if (url == ref.read(settingsProvider).webSearchSearxngUrl) return;
    ref.read(settingsProvider.notifier).setWebSearchSearxngUrl(url);
    _refreshTools();
  }

  Future<void> _saveKey() async {
    final value = _keyController.text.trim();
    if (value.isEmpty) return;
    await ref.read(webSearchKeyStoreProvider).write(_kind, value);
    _keyController.clear();
    _showKey = false;
    await _loadKey();
    _refreshTools();
  }

  Future<void> _removeKey() async {
    try {
      await ref.read(webSearchKeyStoreProvider).write(_kind, null);
      if (!mounted) return;
      setState(() => _testMessage = null);
      await _loadKey();
      _refreshTools();
    } catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  /// Saves whatever was typed (key or address), then runs a test search.
  Future<void> _saveAndTest() async {
    if (_busy || !_canTest) return;
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _testMessage = null;
    });
    try {
      if (_kind.needsApiKey) {
        await _saveKey();
      } else {
        _saveUrl();
      }
      final results = await ref
          .read(webSearchServiceProvider)
          .search('weather today', count: 3);
      if (!mounted) return;
      setState(() {
        _testOk = results.isNotEmpty;
        _testMessage = l10n.web_search_test_ok(results.length);
      });
    } on WebSearchException catch (e) {
      if (!mounted) return;
      setState(() {
        _testOk = false;
        _testMessage = l10n.web_search_test_failed(e.message);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testOk = false;
        _testMessage = l10n.web_search_test_failed('$e');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openKeyPage(WebSearchProviderKind kind) async {
    final url = _keyPages[kind];
    if (url == null) return;
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final kind = WebSearchProviderKind.parse(settings.webSearchProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const accent = Color(0xFF0EA5E9);

    return Container(
      key: const ValueKey('web_search_settings_card'),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border.withValues(alpha: 0.9)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedGlobalSearch,
                    color: accent,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.web_search_title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Switch.adaptive(
                key: const ValueKey('web_search_enabled_switch'),
                value: settings.webSearchEnabled,
                onChanged: (value) {
                  ref
                      .read(settingsProvider.notifier)
                      .setWebSearchEnabled(value);
                  _refreshTools();
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.web_search_enable_desc, style: muted),
          if (settings.webSearchEnabled) ...[
            const SizedBox(height: 14),
            Text(
              l10n.web_search_provider,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in WebSearchProviderKind.values)
                  ChoiceChip(
                    key: ValueKey('web_search_provider_${option.name}'),
                    label: Text(WebSearchService.providerLabel(option)),
                    selected: option == kind,
                    onSelected: (_) => _setProvider(option),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (kind == WebSearchProviderKind.searxng) ...[
              TextField(
                key: const ValueKey('web_search_searxng_url'),
                controller: _urlController,
                keyboardType: TextInputType.url,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.web_search_searxng_url,
                  hintText: l10n.web_search_searxng_hint,
                ),
                onChanged: _onInputChanged,
                onSubmitted: (_) => _saveAndTest(),
              ),
              const SizedBox(height: 6),
              Text(l10n.web_search_searxng_help, style: muted),
            ] else ...[
              if (_hasSavedKey) ...[
                WebSearchSavedKeyRow(onRemove: _removeKey),
                const SizedBox(height: 8),
              ],
              TextField(
                key: const ValueKey('web_search_api_key'),
                controller: _keyController,
                obscureText: !_showKey,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.web_search_api_key,
                  hintText: _hasSavedKey
                      ? l10n.web_search_replace_key_hint
                      : l10n.web_search_api_key_hint,
                  suffixIcon: IconButton(
                    tooltip: _showKey
                        ? l10n.web_search_hide_key
                        : l10n.web_search_show_key,
                    onPressed: () => setState(() => _showKey = !_showKey),
                    icon: HugeIcon(
                      icon: _showKey
                          ? HugeIcons.strokeRoundedViewOffSlash
                          : HugeIcons.strokeRoundedView,
                      size: 18,
                    ),
                  ),
                ),
                onChanged: _onInputChanged,
                onSubmitted: (_) => _saveAndTest(),
              ),
              if (_keyPages.containsKey(kind))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('web_search_get_key'),
                    onPressed: () => _openKeyPage(kind),
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedLinkSquare02,
                      size: 14,
                    ),
                    label: Text(
                      l10n.web_search_get_key(
                        WebSearchService.providerLabel(kind),
                      ),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('web_search_test'),
              onPressed: _busy || !_canTest ? null : _saveAndTest,
              icon: _busy
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      // The button is disabled while busy, so match its
                      // muted label rather than the usual on-primary color.
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      size: 16,
                      color: theme.colorScheme.onPrimary,
                    ),
              label: Text(
                _hasPendingInput
                    ? l10n.web_search_save_and_test
                    : l10n.web_search_test,
              ),
            ),
            if (_testMessage != null) ...[
              const SizedBox(height: 10),
              WebSearchTestResult(message: _testMessage!, ok: _testOk),
            ],
            const SizedBox(height: 12),
            Text(l10n.web_search_tools_note, style: muted),
          ],
        ],
      ),
    );
  }
}

/// "API key saved" with a way to remove it.
class WebSearchSavedKeyRow extends StatelessWidget {
  const WebSearchSavedKeyRow({super.key, required this.onRemove});

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const green = Color(0xFF16A34A);
    return Row(
      key: const ValueKey('web_search_key_saved'),
      children: [
        const HugeIcon(
          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
          size: 16,
          color: green,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n.web_search_key_saved,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          key: const ValueKey('web_search_remove_key'),
          onPressed: onRemove,
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: Text(l10n.web_search_remove_key),
        ),
      ],
    );
  }
}

/// The outcome of the test search, tinted green or red.
class WebSearchTestResult extends StatelessWidget {
  const WebSearchTestResult({
    super.key,
    required this.message,
    required this.ok,
  });

  final String message;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ok ? const Color(0xFF16A34A) : theme.colorScheme.error;
    return Container(
      key: const ValueKey('web_search_test_message'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HugeIcon(
            icon: ok
                ? HugeIcons.strokeRoundedCheckmarkCircle02
                : HugeIcons.strokeRoundedAlertCircle,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
