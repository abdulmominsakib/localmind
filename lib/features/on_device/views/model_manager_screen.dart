import 'dart:async';

import 'package:dio/dio.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/core/utils/safe_file_picker.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/features/on_device/data/gguf_header_inspector.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/providers/foreground_download_providers.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/on_device/components/memory_stats_panel.dart';
import 'package:localmind/features/on_device/components/model_card.dart';
import 'package:localmind/features/on_device/providers/imported_model_update_provider.dart';
import 'package:localmind/features/on_device/views/components/add_model_from_url_dialog.dart';
import 'package:localmind/features/on_device/views/components/gguf_diagnostics_button.dart';
import 'package:url_launcher/url_launcher.dart';

class OnDeviceModelManagerScreen extends ConsumerStatefulWidget {
  const OnDeviceModelManagerScreen({super.key});

  @override
  ConsumerState<OnDeviceModelManagerScreen> createState() =>
      _OnDeviceModelManagerScreenState();
}

class _OnDeviceModelManagerScreenState
    extends ConsumerState<OnDeviceModelManagerScreen> {
  bool _curatedExpanded = true;
  static const _curatedExpandedKey = 'on_device_curated_expanded';

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      // The microtask runs on the next event loop tick — by then the State
      // may already be deactivated, so we must guard the ref access.
      if (!mounted) return;
      final prefs = ref.read(sharedPreferencesProvider);
      _curatedExpanded = prefs.getBool(_curatedExpandedKey) ?? true;
      if (mounted) setState(() {});
      ref.read(importedGgufModelsProvider.notifier).pruneMissing();
      ref.read(importedLitertModelsProvider.notifier).pruneMissing();
    });
  }

  void _setCuratedExpanded(bool value) {
    _curatedExpanded = value;
    setState(() {});
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setBool(_curatedExpandedKey, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final models = ref.watch(onDeviceModelsProvider);
    final downloadedAsync = ref.watch(downloadedModelsProvider);
    final engineState = ref.watch(onDeviceEngineProvider);
    final downloadProgress = ref.watch(foregroundDownloadNotifierProvider);

    final importedModels = models.where((model) => model.isImported).toList()
      ..sort(
        (a, b) => (b.importedAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(a.importedAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
    final curatedModels = models.where((model) => !model.isImported).toList();

    return Column(
      children: [
        _ManagerHeader(
          l10n: l10n,
          theme: theme,
          onAddModels: () => context.push(AppRoutes.addOnDeviceModel),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const MemoryStatsPanel(),
              _ImportOverviewCard(
                importedModels: importedModels,
                onAddModels: () => context.push(AppRoutes.addOnDeviceModel),
              ),
              _EngineStatusCard(
                engineState: engineState,
                models: models,
                l10n: l10n,
                theme: theme,
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => _setCuratedExpanded(!_curatedExpanded),
                child: Row(
                  children: [
                    Expanded(
                      child: _SectionHeader(
                        title: l10n.curated_models_title,
                        subtitle: l10n.curated_models_count(
                          curatedModels.length,
                        ),
                      ),
                    ),
                    HugeIcon(
                      icon: _curatedExpanded
                          ? HugeIcons.strokeRoundedArrowUp01
                          : HugeIcons.strokeRoundedArrowDown01,
                      size: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              if (importedModels.isEmpty)
                _EmptyImportedModelsCard(
                  onAddModels: () => context.push(AppRoutes.addOnDeviceModel),
                )
              else ...[
                if (_curatedExpanded)
                  ...curatedModels.map(
                    (model) => ModelCard(
                      model: model,
                      downloadedAsync: downloadedAsync,
                      downloadProgress: downloadProgress[model.id],
                      engineState: engineState,
                    ),
                  ),
                if (importedModels.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _SectionHeader(
                          title: l10n.your_models_title,
                          subtitle: l10n.your_models_count(
                            importedModels.length,
                          ),
                        ),
                      ),
                      Consumer(
                        builder: (context, ref, _) {
                          final async = ref.watch(importedModelUpdateProvider);
                          return IconButton(
                            tooltip: l10n.onDeviceCheckForUpdates,
                            onPressed: async.isLoading
                                ? null
                                : () => ref
                                      .read(
                                        importedModelUpdateProvider.notifier,
                                      )
                                      .checkForUpdates(),
                            icon: async.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const HugeIcon(
                                    icon: HugeIcons.strokeRoundedRefresh,
                                    size: 20,
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ...importedModels.map(
                    (model) => ModelCard(
                      model: model,
                      downloadedAsync: downloadedAsync,
                      downloadProgress: downloadProgress[model.id],
                      engineState: engineState,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const GgufDiagnosticsButton(),
                ],
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _ManagerHeader extends StatelessWidget {
  const _ManagerHeader({
    required this.l10n,
    required this.theme,
    required this.onAddModels,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final VoidCallback onAddModels;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: topPadding + 8,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF0A0A0A)
            : const Color(0xFFFAFAFA),
        border: Border(
          bottom: BorderSide(
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF2A2A2A)
                : const Color(0xFFE5E5E5),
          ),
        ),
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedMenu01),
              onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.on_device_models_title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
              ),
            ),
          ),
          // Top header "Add models" button removed; import actions live in cards.
        ],
      ),
    );
  }
}

class _ImportOverviewCard extends ConsumerWidget {
  const _ImportOverviewCard({
    required this.importedModels,
    required this.onAddModels,
  });

  final List<OnDeviceModel> importedModels;
  final VoidCallback onAddModels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedCpu,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.gguf_overview_title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.gguf_overview_subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SummaryPill(
                icon: HugeIcons.strokeRoundedLayers01,
                label:
                    '${importedModels.length} ${l10n.gguf_imported_count_label}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: onAddModels,
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01),
                label: Text(l10n.onDeviceSearchModels),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    builder: (_) => const AddModelFromUrlDialog(),
                  );
                },
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedLink01),
                label: Text(l10n.onDeviceImportFromUrl),
              ),
              OutlinedButton.icon(
                onPressed: () => _importFromDevice(context, l10n),
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedFile01),
                label: Text(l10n.onDeviceImportFromDevice),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final List<List<dynamic>> icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(icon: icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyImportedModelsCard extends ConsumerWidget {
  const _EmptyImportedModelsCard({required this.onAddModels});

  final VoidCallback onAddModels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.gguf_no_imported_title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.gguf_no_imported_subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: onAddModels,
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01),
                label: Text(l10n.onDeviceSearchModels),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    builder: (_) => const AddModelFromUrlDialog(),
                  );
                },
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedLink01),
                label: Text(l10n.onDeviceImportFromUrl),
              ),
              OutlinedButton.icon(
                onPressed: () => _importFromDevice(context, l10n),
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedFile01),
                label: Text(l10n.onDeviceImportFromDevice),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HuggingFaceGgufImportDialog extends ConsumerStatefulWidget {
  const _HuggingFaceGgufImportDialog();

  @override
  ConsumerState<_HuggingFaceGgufImportDialog> createState() =>
      _HuggingFaceGgufImportDialogState();
}

class _HuggingFaceGgufImportDialogState
    extends ConsumerState<_HuggingFaceGgufImportDialog> {
  static final Uri _huggingFaceModelsUri = Uri.parse(
    'https://huggingface.co/models?search=gguf',
  );

  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _projectorUrlController = TextEditingController();
  CancelToken? _cancelToken;
  bool _isImporting = false;
  String? _error;
  int _receivedBytes = 0;
  int _totalBytes = 0;

  @override
  void dispose() {
    _cancelToken?.cancel();
    _urlController.dispose();
    _projectorUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hasHuggingFaceToken = ref.watch(
      settingsProvider.select(
        (settings) => settings.huggingFaceToken?.trim().isNotEmpty == true,
      ),
    );
    final input = _urlController.text.trim();
    final preview = _ImportUrlPreview.fromInput(input);
    final progress = _totalBytes > 0 ? _receivedBytes / _totalBytes : null;
    final dialogWidth = MediaQuery.of(context).size.width > 560
        ? 520.0
        : MediaQuery.of(context).size.width * 0.82;

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedCloudDownload,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.gguf_import_huggingface_dialog_title)),
        ],
      ),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.gguf_import_huggingface_dialog_subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _urlController,
                enabled: !_isImporting,
                maxLines: 2,
                minLines: 1,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  } else {
                    setState(() {});
                  }
                },
                onSubmitted: (_) {
                  if (!_isImporting) {
                    _startImport();
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.gguf_url_or_repo_path,
                  hintText:
                      'owner/repo/blob/main/model.gguf\nhttps://huggingface.co/owner/repo/resolve/main/model.gguf',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Center(
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedLink01,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isImporting ? null : _pasteFromClipboard,
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedClipboard,
                      size: 18,
                    ),
                    label: Text(l10n.paste),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isImporting || input.isEmpty
                        ? null
                        : _clearInput,
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      size: 18,
                    ),
                    label: Text(l10n.clear_huggingface_token),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isImporting
                        ? null
                        : () => _openHuggingFace(context),
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedShare01,
                      size: 18,
                    ),
                    label: Text(l10n.gguf_browse),
                  ),
                ],
              ),
              if (preview != null) ...[
                const SizedBox(height: 14),
                _ImportPreviewCard(preview: preview),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _projectorUrlController,
                enabled: !_isImporting,
                maxLines: 1,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.gguf_projector_url_label,
                  hintText: l10n.gguf_projector_url_hint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Center(
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedImage01,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HugeIcon(
                      icon: hasHuggingFaceToken
                          ? HugeIcons.strokeRoundedCheckmarkBadge01
                          : HugeIcons.strokeRoundedInformationCircle,
                      size: 18,
                      color: hasHuggingFaceToken
                          ? Colors.green
                          : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasHuggingFaceToken
                                ? l10n.gguf_huggingface_token_ready
                                : l10n.gguf_huggingface_token_optional,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasHuggingFaceToken
                                ? l10n.gguf_huggingface_token_ready_desc
                                : l10n.gguf_huggingface_token_optional_desc,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_isImporting) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              preview?.fileName ?? l10n.gguf_downloading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              progress == null
                                  ? l10n.gguf_preparing
                                  : '${(progress * 100).toStringAsFixed(1)}%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ImportProgressBar(progress: progress),
                      const SizedBox(height: 10),
                      Text(
                        progress != null
                            ? '${_formatBytes(_receivedBytes)} / ${_formatBytes(_totalBytes)}'
                            : l10n.gguf_preparing_download,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.70,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedInformationCircle,
                        color: Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isImporting
              ? () {
                  _cancelToken?.cancel();
                  Navigator.of(context).pop();
                }
              : () => Navigator.of(context).pop(),
          child: Text(_isImporting ? l10n.gguf_cancel_import : l10n.cancel),
        ),
        ElevatedButton.icon(
          onPressed: _isImporting || input.isEmpty ? null : _startImport,
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedDownload01,
            size: 18,
          ),
          label: Text(l10n.gguf_import_action),
        ),
      ],
    );
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim();
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.clipboard_empty)),
      );
      return;
    }
    setState(() {
      _urlController.text = text;
      _error = null;
    });
  }

  void _clearInput() {
    setState(() {
      _urlController.clear();
      _projectorUrlController.clear();
      _error = null;
    });
  }

  Future<void> _openHuggingFace(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final launched = await launchUrl(
        _huggingFaceModelsUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.could_not_open_huggingface,
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.could_not_open_huggingface,
            ),
          ),
        );
      }
    }
  }

  Future<void> _startImport() async {
    final sourceUrl = _urlController.text.trim();
    if (sourceUrl.isEmpty) {
      setState(() {
        _error = AppLocalizations.of(context)!.gguf_paste_url_error;
      });
      return;
    }

    setState(() {
      _isImporting = true;
      _error = null;
      _receivedBytes = 0;
      _totalBytes = 0;
    });

    _cancelToken = CancelToken();

    try {
      final huggingFaceToken = ref.read(
        settingsProvider.select((settings) => settings.huggingFaceToken),
      );
      final projectorUrl = _projectorUrlController.text.trim();
      final model = await ref
          .read(importedGgufModelsProvider.notifier)
          .importModelFromHuggingFaceUrl(
            sourceUrl,
            projectorUrl: projectorUrl.isNotEmpty ? projectorUrl : null,
            huggingFaceToken: huggingFaceToken,
            cancelToken: _cancelToken,
            onProgress: (receivedBytes, totalBytes) {
              if (!mounted) return;
              setState(() {
                _receivedBytes = receivedBytes;
                _totalBytes = totalBytes > 0 ? totalBytes : 0;
              });
            },
          );

      if (!mounted) return;
      Navigator.of(context).pop(model);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isImporting = false;
        _error = _friendlyError(e);
      });
    }
  }

  String _friendlyError(Object error) {
    final l10n = AppLocalizations.of(context)!;
    if (error is UnsupportedGgufException) return l10n.gguf_mtp_only_file;
    final message = error.toString();
    final normalized = message
        .replaceFirst('HttpException: ', '')
        .replaceFirst('FormatException: ', '')
        .replaceFirst('Exception: ', '')
        .replaceFirst('FileSystemException: ', '');
    switch (normalized) {
      case 'GGUF import canceled.':
        return l10n.gguf_import_canceled;
      case 'Enter a Hugging Face GGUF URL.':
        return l10n.gguf_enter_huggingface_url;
      case 'Only official Hugging Face GGUF URLs are supported.':
        return l10n.gguf_only_official_huggingface_urls;
      case 'Use an HTTPS Hugging Face URL for GGUF import.':
        return l10n.gguf_use_https_url;
      case 'The Hugging Face URL must point directly to a .gguf file.':
        return l10n.gguf_url_must_point_to_file;
      case 'Unable to determine the GGUF file name.':
        return l10n.gguf_unable_to_detect_file_name;
      case 'The downloaded GGUF file was empty or missing.':
        return l10n.gguf_download_empty;
      case 'Selected model file does not exist':
        return l10n.gguf_selected_file_missing;
      default:
        return normalized;
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(2)} GB';
  }
}

class _ImportPreviewCard extends StatelessWidget {
  const _ImportPreviewCard({required this.preview});

  final _ImportUrlPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.35,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PreviewPill(
                icon: preview.isBlobLink
                    ? HugeIcons.strokeRoundedRefresh
                    : HugeIcons.strokeRoundedLink01,
                label: preview.isBlobLink
                    ? l10n.gguf_blob_link
                    : preview.inputStyleLabel,
              ),
              if (preview.fileName != null)
                _PreviewPill(
                  icon: HugeIcons.strokeRoundedFile01,
                  label: preview.fileName!,
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (preview.repoPath != null)
            _PreviewRow(
              label: l10n.gguf_repository_label,
              value: preview.repoPath!,
            ),
          if (preview.normalizedDisplay != null)
            _PreviewRow(
              label: l10n.gguf_detected_path_label,
              value: preview.normalizedDisplay!,
            ),
        ],
      ),
    );
  }
}

class _PreviewPill extends StatelessWidget {
  const _PreviewPill({required this.icon, required this.label});

  final List<List<dynamic>> icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(icon: icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportProgressBar extends StatelessWidget {
  const _ImportProgressBar({required this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trackColor = theme.colorScheme.primary.withValues(alpha: 0.12);
    final fillColor = theme.colorScheme.primary;
    final normalizedProgress = progress?.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 10,
        child: LinearProgressIndicator(
          value: normalizedProgress?.toDouble(),
          backgroundColor: trackColor,
          valueColor: AlwaysStoppedAnimation<Color>(fillColor),
        ),
      ),
    );
  }
}

class _ImportUrlPreview {
  const _ImportUrlPreview({
    required this.inputStyleLabel,
    required this.isBlobLink,
    this.repoPath,
    this.fileName,
    this.normalizedDisplay,
  });

  final String inputStyleLabel;
  final bool isBlobLink;
  final String? repoPath;
  final String? fileName;
  final String? normalizedDisplay;

  static _ImportUrlPreview? fromInput(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final hasScheme =
        trimmed.startsWith('https://') || trimmed.startsWith('http://');
    final displayUri = hasScheme ? Uri.tryParse(trimmed) : null;
    final pathSource = displayUri != null && displayUri.pathSegments.isNotEmpty
        ? displayUri.pathSegments
        : trimmed.split('/').where((part) => part.isNotEmpty).toList();

    if (pathSource.isEmpty) {
      return const _ImportUrlPreview(
        inputStyleLabel: 'Manual path',
        isBlobLink: false,
      );
    }

    final blobIndex = pathSource.indexOf('blob');
    final resolveIndex = pathSource.indexOf('resolve');
    final fileName =
        pathSource.isNotEmpty && pathSource.last.toLowerCase().endsWith('.gguf')
        ? pathSource.last
        : null;
    final repoPath = pathSource.length >= 2
        ? '${pathSource[0]}/${pathSource[1]}'
        : null;

    String? normalizedDisplay;
    if (blobIndex != -1) {
      final normalized = [...pathSource]..[blobIndex] = 'resolve';
      normalizedDisplay = normalized.join('/');
    } else if (resolveIndex != -1 || fileName != null) {
      normalizedDisplay = pathSource.join('/');
    }

    return _ImportUrlPreview(
      inputStyleLabel: hasScheme ? 'Direct URL' : 'Repo path',
      isBlobLink: blobIndex != -1,
      repoPath: repoPath,
      fileName: fileName,
      normalizedDisplay: normalizedDisplay,
    );
  }
}

class _EngineStatusCard extends StatelessWidget {
  const _EngineStatusCard({
    required this.engineState,
    required this.models,
    required this.l10n,
    required this.theme,
  });

  final OnDeviceEngineState engineState;
  final List<OnDeviceModel> models;
  final AppLocalizations l10n;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    if (engineState.status == OnDeviceEngineStatus.loaded) {
      final loadedId = engineState.loadedModelId;
      final loadedName = loadedId == null
          ? 'Unknown'
          : models.where((m) => m.id == loadedId).map((m) => m.name).followedBy(
              [loadedId],
            ).first;

      return Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green),
        ),
        child: Row(
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedCpu,
              color: Colors.green,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.model_loaded(
                  loadedName,
                  engineState.backend?.name ?? 'CPU',
                ),
                style: const TextStyle(color: Colors.green),
              ),
            ),
          ],
        ),
      );
    }

    if (engineState.status == OnDeviceEngineStatus.loading) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: LinearProgressIndicator(),
      );
    }

    if (engineState.status == OnDeviceEngineStatus.error) {
      return Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red),
        ),
        child: Text(
          engineState.error ?? l10n.unknown_error,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

Future<void> _importFromDevice(
  BuildContext context,
  AppLocalizations l10n,
) async {
  // The button that started this import can be unmounted while the system
  // picker is open or while the import runs: Android may rebuild the screen
  // when the picker activity returns (#161), and importing the first model
  // swaps the empty-state card for the model list (#157). Capture everything
  // that needs this context before the first await, so neither a stale
  // context nor a leftover non-dismissible barrier can follow.
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);

  final result = await SafeFilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['gguf', 'litertlm'],
    context: context,
  );
  if (result == null || result.files.isEmpty) return;
  final path = result.files.single.path;
  final name = result.files.single.name;
  if (path == null) return;

  DialogRoute<void>? spinner;
  if (navigator.mounted) {
    spinner = DialogRoute<void>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    unawaited(navigator.push(spinner));
  }

  String message;
  try {
    if (name.toLowerCase().endsWith('.gguf')) {
      await container
          .read(importedGgufModelsProvider.notifier)
          .importModel(path);
    } else {
      await container
          .read(importedLitertModelsProvider.notifier)
          .addFromPath(path);
    }
    message = l10n.add_model_file_added(name);
  } catch (e) {
    message = e is UnsupportedGgufException
        ? l10n.gguf_mtp_only_file
        : 'Import failed. Please check the file and try again.';
  } finally {
    if (spinner != null && navigator.mounted && spinner.isActive) {
      navigator.removeRoute(spinner);
    }
  }
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
