import 'package:flutter_edge_ai_builtin_ai/flutter_edge_ai_builtin_ai.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:cue/cue.dart';

import '../../../core/models/enums.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/system_bars_style.dart';
import '../../../l10n/app_localizations.dart';
import '../../on_device/data/models/on_device_model.dart';
import '../../on_device/data/models/download_status.dart';
import '../../on_device/data/models/download_progress_info.dart';
import '../../on_device/providers/on_device_providers.dart';
import '../../on_device/providers/foreground_download_providers.dart';
import '../../on_device/views/components/import_model_from_device.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/device_info_providers.dart';
import '../../../core/device/device_memory_service.dart';
import '../../models/components/ram_warning_dialog.dart';
import '../components/onboarding_model_warning_dialog.dart';
import '../views/components/download_highlights_carousel.dart';
import '../views/components/download_notification_rationale_dialog.dart';
import '../views/components/model_mounting_view.dart';
import '../views/components/starter_model_card.dart';

class OnboardingModelDownloadScreen extends ConsumerStatefulWidget {
  const OnboardingModelDownloadScreen({
    super.key,
    required this.onReady,
    this.returning = false,
  });

  final Future<void> Function(String? modelId) onReady;
  final bool returning;

  @override
  ConsumerState<OnboardingModelDownloadScreen> createState() =>
      _OnboardingModelDownloadScreenState();
}

class _OnboardingModelDownloadScreenState
    extends ConsumerState<OnboardingModelDownloadScreen> {
  bool _showAll = false;
  Object? _pending;
  bool _starting = false;

  /// Finishing setup without a model.
  bool _skipping = false;

  /// Where the mounting stage is, or null while choosing a model.
  MountPhase? _mount;
  OnDeviceModel? _mountModel;

  bool get _busy => _skipping || _mount != null;

  /// The model whose download tour the user was last watching. Cleared when
  /// they cancel or move on, so only that download may open chat by itself.
  OnDeviceModel? _tourModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final models = ref.watch(onDeviceModelsProvider);
    final downloads = ref.watch(downloadedModelsProvider);
    final installed = downloads.value ?? const <String>{};
    final states = ref.watch(foregroundDownloadNotifierProvider);
    final memory = ref.watch(deviceMemoryProvider);
    final suggested = OnDeviceModel.starter(
      models,
      installed,
      memory.value?.totalMemoryMb,
    );
    final info = states[suggested?.id];
    final loading =
        !_showAll &&
        ((downloads.isLoading && !downloads.hasValue) ||
            (memory.isLoading && !memory.hasValue));
    final all = _showAll || suggested == null;
    final active = states.values.any(
      (d) =>
          d.status == DownloadStatus.running ||
          d.status == DownloadStatus.pending,
    );
    final running =
        info?.status == DownloadStatus.running ||
        info?.status == DownloadStatus.pending;
    final starterDownloading = !all && (running || _pending != null);
    final touring = !loading && !_busy && starterDownloading;
    final mounting = _mount != null;
    final immersive = touring || mounting;
    // Back leaves the mounting stage only while it waits for a choice.
    final blocked = _busy && _mount != MountPhase.ready;
    if (touring) _tourModel = suggested;
    // Covers a download that outlives the _start call that began it, e.g.
    // after leaving this screen and coming back to the tour.
    ref.listen(downloadedModelsProvider, (previous, next) {
      final id = _tourModel?.id;
      final before = previous?.value;
      final after = next.value;
      if (id == null || before == null || after == null) return;
      if (!before.contains(id) && after.contains(id)) _openFinishedTour(after);
    });
    final isDark = theme.brightness == Brightness.dark;
    final canReturnToSuggestion = _showAll && suggested != null;
    final catalog = [
      ...models.where((m) => installed.contains(m.id)),
      ...models.where((m) => !installed.contains(m.id)),
    ];
    return PopScope(
      canPop: !_busy && !canReturnToSuggestion,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (_mount == MountPhase.ready) {
          setState(() => _mount = null);
        } else if (!_busy && canReturnToSuggestion) {
          setState(() => _showAll = false);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: immersive,
        appBar: AppBar(
          backgroundColor: immersive ? Colors.transparent : null,
          // A transparent bar reads as black, which would pick white icons.
          systemOverlayStyle: systemBarsStyleFor(theme.brightness),
          surfaceTintColor: immersive ? Colors.transparent : null,
          scrolledUnderElevation: immersive ? 0 : null,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: RotatedBox(
              quarterTurns: Directionality.of(context) == TextDirection.rtl
                  ? 2
                  : 0,
              child: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01),
            ),
            onPressed: blocked ? null : () => Navigator.maybePop(context),
          ),
          title: Text(
            all && !mounting ? l10n.download_model_title : l10n.setup_phone,
          ),
          actions: [
            if (!widget.returning && !mounting)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: isDark ? 0.16 : 0.10,
                    ),
                    foregroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onPressed: _skipping
                      ? null
                      : installed.isEmpty && (active || all)
                      ? _confirmSkip
                      : () => _activate(null),
                  child: Text(l10n.skip),
                ),
              ),
          ],
        ),
        body: mounting
            ? ModelMountingView(
                modelName: _mountModel!.name,
                phase: _mount!,
                onTryChatting: _tryChatting,
                onUnload: _unload,
              )
            : loading || _skipping
            ? const SafeArea(child: Center(child: CircularProgressIndicator()))
            : starterDownloading
            ? Column(
                children: [
                  const Expanded(child: DownloadHighlightsCarousel()),
                  StarterDownloadDock(
                    name: suggested.name,
                    size: suggested.fileSizeFormatted,
                    progress: (info?.progress ?? 0).clamp(0.0, 1.0),
                    speedLabel:
                        info?.bytesPerSecond != null &&
                            info!.bytesPerSecond! > 0
                        ? info.speedFormatted
                        : null,
                    etaLabel: info?.etaSeconds != null
                        ? l10n.eta_label(info!.etaFormatted)
                        : null,
                    onBrowseAll: () => setState(() {
                      _leaveTour();
                      _showAll = true;
                    }),
                    onCancel: () {
                      setState(_leaveTour);
                      ref
                          .read(foregroundDownloadNotifierProvider.notifier)
                          .cancelDownload(suggested.id);
                    },
                  ),
                ],
              )
            : SafeArea(
                child: Align(
                  alignment: all ? Alignment.topCenter : Alignment.center,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: all ? 600 : 480),
                    child: Cue.onMount(
                      key: ValueKey(all),
                      motion: .smooth(),
                      child: ListView(
                        shrinkWrap: !all,
                        padding: const .fromLTRB(20, 20, 20, 28),
                        children: [
                          if (!all) ...[
                            Actor(
                              acts: [.fadeIn(), .slideY(from: 0.08)],
                              child: StarterModelCard(
                                name: suggested.name,
                                size: installed.contains(suggested.id)
                                    ? null
                                    : suggested.fileSizeFormatted,
                                tags: [
                                  if (suggested.parameterLabel.isNotEmpty)
                                    suggested.parameterLabel,
                                  suggested.languagesLabel,
                                  if (suggested.supportsFunctionCalling)
                                    'Tools',
                                  if (suggested.supportsThinking) 'Thinking',
                                  if (suggested.supportsVision) 'Vision',
                                ],
                                paused: info?.status == DownloadStatus.paused,
                                error: info?.status == DownloadStatus.failed
                                    ? info?.error ?? l10n.download_failed
                                    : null,
                                onStart: () => _start(suggested),
                                onCancel: () {
                                  setState(_leaveTour);
                                  ref
                                      .read(
                                        foregroundDownloadNotifierProvider
                                            .notifier,
                                      )
                                      .cancelDownload(suggested.id);
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            Actor(
                              delay: 70.ms,
                              acts: [.fadeIn(), .slideY(from: 0.08)],
                              child: ShadButton.outline(
                                onPressed: () => setState(() {
                                  _leaveTour();
                                  _showAll = true;
                                }),
                                expands: true,
                                height: 0,
                                padding: const .symmetric(
                                  vertical: 13,
                                  horizontal: 14,
                                ),
                                child: Text(
                                  l10n.setup_browse,
                                  textAlign: .center,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                          ] else ...[
                            Text(
                              l10n.download_model_desc,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            _MemoryInfo(memory: memory),
                          ],
                          TextButton.icon(
                            onPressed: () async {
                              setState(() {
                                _leaveTour();
                                _showAll = true;
                              });
                              await importModelFromDevice(context, l10n);
                            },
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedFile01,
                              size: 18,
                            ),
                            label: Text(
                              l10n.onDeviceImportFromDevice,
                              textAlign: .center,
                            ),
                          ),
                          if (all) ...[
                            if (installed.isEmpty && !active)
                              Padding(
                                padding: const .symmetric(vertical: 10),
                                child: Text(
                                  l10n.download_model_required_hint,
                                  textAlign: .center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            const SizedBox(height: 16),
                            for (final model in catalog)
                              Padding(
                                padding: const .only(bottom: 12),
                                child: _ModelCard(
                                  key: ValueKey(model.id),
                                  model: model,
                                  isDownloaded: installed.contains(model.id),
                                  progressInfo: states[model.id],
                                  theme: theme,
                                  deviceMemory: memory.value,
                                  onUse: () => _activate(model),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _leaveTour() {
    _pending = null;
    _tourModel = null;
  }

  /// Opens chat once the tour's model is installed, unless another flow owns
  /// activation or the user is looking at something else.
  void _openFinishedTour(Set<String> installed) {
    final model = _tourModel;
    if (model == null || !installed.contains(model.id)) return;
    if (_showAll || _pending != null || _busy) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _activate(model);
  }

  Future<void> _explainNotificationsIfNeeded() async {
    if (!Platform.isAndroid || !mounted) return;
    final settings = ref.read(settingsProvider);
    if (settings.hasAskedForNotifications) return;
    final notificationService = ref.read(notificationPermissionServiceProvider);
    bool granted = false;
    try {
      granted = await notificationService.isPermissionGranted();
    } catch (_) {}
    if (granted || !mounted) return;
    final proceed = await DownloadNotificationRationaleDialog.show(context);
    if (!mounted) return;
    await ref
        .read(settingsProvider.notifier)
        .updateSettings(
          ref.read(settingsProvider).copyWith(hasAskedForNotifications: true),
        );
    if (proceed && mounted) {
      try {
        await notificationService.requestPermission();
      } catch (_) {}
    }
  }

  Future<void> _start(OnDeviceModel model) async {
    if (_busy || _pending != null || _starting) return;
    if (ref.read(downloadedModelsProvider).value?.contains(model.id) == true) {
      return _activate(model);
    }
    _starting = true;
    try {
      await _explainNotificationsIfNeeded();
    } finally {
      _starting = false;
    }
    if (!mounted || _busy || _pending != null) return;
    final attempt = Object();
    setState(() => _pending = attempt);
    try {
      final notifier = ref.read(foregroundDownloadNotifierProvider.notifier);
      final currentStatus = ref
          .read(foregroundDownloadNotifierProvider)[model.id]
          ?.status;
      if (currentStatus == DownloadStatus.paused) {
        await notifier.resumeDownload(model.id);
      } else {
        if (currentStatus == DownloadStatus.failed) {
          await notifier.cancelDownload(model.id);
          if (!mounted || _pending != attempt) return;
        }
        final failure = await notifier.startDownload(model.id);
        if (failure != null) throw StateError(failure);
      }
      // A canceled or paused transfer can also resolve successfully.
      if (!mounted || _pending != attempt) return;
      final status = ref
          .read(foregroundDownloadNotifierProvider)[model.id]
          ?.status;
      if (status != null && status != DownloadStatus.complete) return;
      final installed = await ref.read(downloadedModelsProvider.future);
      if (!mounted ||
          _pending != attempt ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (installed.contains(model.id)) {
        await _activate(model);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.download_failed),
          ),
        );
      }
    } catch (error) {
      if (mounted && _pending == attempt) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.download_failed),
          ),
        );
      }
    } finally {
      if (mounted && _pending == attempt) setState(() => _pending = null);
    }
  }

  /// Mounts `model` and waits for the user's choice, or finishes setup right
  /// away without one.
  Future<void> _activate(OnDeviceModel? model) async {
    if (_busy) return;
    if (model == null) return _skipSetup();
    setState(() {
      _leaveTour();
      _mountModel = model;
      _mount = MountPhase.mounting;
    });
    try {
      bool isLoaded() {
        final engine = ref.read(onDeviceEngineProvider);
        return engine.status == OnDeviceEngineStatus.loaded &&
            engine.loadedModelId == model.id;
      }

      if (!isLoaded()) {
        await ref
            .read(onDeviceEngineProvider.notifier)
            .loadModel(model.id, ref.read(settingsProvider).preferredBackend);
        if (!mounted) return;
        if (!isLoaded()) {
          throw StateError(ref.read(onDeviceEngineProvider).error ?? model.id);
        }
      }
      setState(() => _mount = MountPhase.ready);
    } catch (error) {
      if (!mounted) return;
      setState(() => _mount = null);
      _showError(error);
    }
  }

  Future<void> _tryChatting() async {
    if (_mount != MountPhase.ready) return;
    setState(() => _mount = MountPhase.opening);
    try {
      // Reloads the model if something else unloaded it in the meantime.
      await widget.onReady(_mountModel!.id);
      if (mounted) context.go(AppRoutes.home);
    } catch (error) {
      if (!mounted) return;
      setState(() => _mount = MountPhase.ready);
      _showError(error);
    }
  }

  Future<void> _unload() async {
    if (_mount != MountPhase.ready) return;
    setState(() => _mount = MountPhase.unloading);
    try {
      await ref.read(onDeviceEngineProvider.notifier).unloadModel();
      if (!mounted) return;
      final engine = ref.read(onDeviceEngineProvider);
      // Unload failures are reported through the state, not thrown.
      if (engine.status == OnDeviceEngineStatus.error) {
        throw StateError(engine.error ?? _mountModel!.id);
      }
      setState(() {
        _mount = null;
        _showAll = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _mount = MountPhase.ready);
      _showError(error);
    }
  }

  Future<void> _skipSetup() async {
    setState(() {
      _leaveTour();
      _skipping = true;
    });
    try {
      await widget.onReady(null);
      if (mounted) context.go(AppRoutes.home);
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _skipping = false);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.error_with_message(error.toString()),
        ),
      ),
    );
  }

  Future<void> _confirmSkip() async {
    if (_busy) return;
    final downloadStates = ref.read(foregroundDownloadNotifierProvider);
    final hasActiveDownload = downloadStates.values.any(
      (info) =>
          info.status == DownloadStatus.running ||
          info.status == DownloadStatus.pending,
    );

    if (hasActiveDownload) {
      if (!mounted) return;
      final action = await OnboardingModelWarningDialog.showDownloadInProgress(
        context,
      );
      if (!mounted) return;
      if (action == OnboardingWarningAction.continueAnyway) {
        await _activate(null);
      } else {
        // The download may have finished while the dialog covered the tour.
        _openFinishedTour(
          ref.read(downloadedModelsProvider).value ?? const <String>{},
        );
      }
      return;
    }

    if (!mounted) return;
    final action = await OnboardingModelWarningDialog.showNoModelDownloaded(
      context,
    );
    if (action == OnboardingWarningAction.skipForNow && mounted) {
      await _activate(null);
    }
  }
}

class _MemoryInfo extends StatelessWidget {
  const _MemoryInfo({required this.memory});
  final AsyncValue<DeviceMemoryInfo> memory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return memory.when(
      data: (info) {
        if (info.totalMemoryMb == 0) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.3,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
          ),
          child: Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              _MemoryStat(
                label: l10n.total_ram,
                value: info.totalMemoryFormatted,
                icon: HugeIcons.strokeRoundedCpu,
              ),
              _MemoryStat(
                label: l10n.available,
                value: info.availableMemoryFormatted,
                icon: HugeIcons.strokeRoundedCalendarCheckIn01,
                color: info.availableMemoryMb < 1024 ? Colors.orange : null,
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _MemoryStat extends StatelessWidget {
  final String label;
  final String value;
  final List<List<dynamic>> icon;
  final Color? color;

  const _MemoryStat({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: .min,
      children: [
        HugeIcon(
          icon: icon,
          size: 16,
          color: color ?? theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ModelCard extends ConsumerWidget {
  final OnDeviceModel model;
  final bool isDownloaded;
  final DownloadProgressInfo? progressInfo;
  final ThemeData theme;
  final DeviceMemoryInfo? deviceMemory;

  final VoidCallback onUse;
  const _ModelCard({
    super.key,
    required this.onUse,
    required this.model,
    required this.isDownloaded,
    this.progressInfo,
    required this.theme,
    this.deviceMemory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDownloading =
        progressInfo?.status == DownloadStatus.running ||
        progressInfo?.status == DownloadStatus.pending;
    final isPaused = progressInfo?.status == DownloadStatus.paused;
    final builtInAvailability = model.isBuiltIn
        ? ref.watch(builtInAiAvailabilityProvider).value
        : null;
    final isBuiltInUnsupported =
        model.isBuiltIn &&
        (builtInAvailability ==
                BuiltInAiAvailability.unavailableDeviceUnsupported ||
            builtInAvailability == BuiltInAiAvailability.unavailableOther);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDownloaded
              ? Colors.green.withValues(alpha: 0.5)
              : theme.colorScheme.outline.withValues(alpha: 0.3),
          width: isDownloaded ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                model.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (model.isRecommended)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n.recommended,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (model.isBuiltIn)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    Platform.isIOS || Platform.isMacOS
                        ? ' Apple Intelligence'
                        : '⚡ Built-in AI',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          if (!Platform.isIOS &&
              deviceMemory != null &&
              deviceMemory!.totalMemoryMb > 0 &&
              deviceMemory!.isOversized(model.minRamMb))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedAlertCircle,
                    color: Colors.orange,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.may_be_large,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            model.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          _buildCapabilityChips(context),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(model.fileSizeFormatted, style: theme.textTheme.labelMedium),
              Text(model.license, style: theme.textTheme.labelMedium),
              Text(
                l10n.ram_min_required('${(model.minRamMb / 1024).ceil()}'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (isDownloaded)
            ShadButton(
              onPressed: () async {
                if (!Platform.isIOS &&
                    deviceMemory != null &&
                    deviceMemory!.totalMemoryMb > 0 &&
                    deviceMemory!.isOversized(model.minRamMb)) {
                  if (!await _showRamWarning(context) || !context.mounted) {
                    return;
                  }
                }
                onUse();
              },
              expands: true,
              height: 0,
              padding: const .symmetric(vertical: 12, horizontal: 12),
              child: Text(l10n.setup_chat, textAlign: .center),
            )
          else if (isDownloading)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progressInfo?.progress ?? 0.0,
                          minHeight: 6,
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.1,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.download_progress(
                              ((progressInfo?.progress ?? 0) * 100)
                                  .toStringAsFixed(0),
                              progressInfo?.speedFormatted ?? '—',
                            ),
                            style: theme.textTheme.labelSmall,
                          ),
                          Text(
                            l10n.eta_label(
                              progressInfo?.etaFormatted ?? l10n.calculating,
                            ),
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: () => ref
                      .read(foregroundDownloadNotifierProvider.notifier)
                      .cancelDownload(model.id),
                  child: Text(l10n.cancel),
                ),
              ],
            )
          else if (progressInfo?.status == DownloadStatus.failed)
            Row(
              children: [
                HugeIcon(
                  icon: isBuiltInUnsupported
                      ? HugeIcons.strokeRoundedUnavailable
                      : HugeIcons.strokeRoundedAlertCircle,
                  color: Colors.red[400]!,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isBuiltInUnsupported
                        ? l10n.builtin_ai_not_supported
                        : (progressInfo?.error ?? l10n.download_failed),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red[400],
                    ),
                  ),
                ),
                if (!isBuiltInUnsupported) ...[
                  const SizedBox(width: 8),
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () => ref
                        .read(foregroundDownloadNotifierProvider.notifier)
                        .retryDownload(model.id),
                    child: Text(l10n.retry),
                  ),
                ],
              ],
            )
          else if (isPaused)
            Row(
              children: [
                Text(
                  l10n.paused_progress(
                    '${((progressInfo?.progress ?? 0) * 100).toStringAsFixed(0)}%',
                  ),
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: () => ref
                      .read(foregroundDownloadNotifierProvider.notifier)
                      .resumeDownload(model.id),
                  child: Text(l10n.resume),
                ),
              ],
            )
          else if (isBuiltInUnsupported)
            Row(
              children: [
                HugeIcon(
                  icon: HugeIcons.strokeRoundedUnavailable,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.builtin_ai_not_supported,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            )
          else
            ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: () => _startDownload(context, ref),
              child: Text(
                model.isBuiltIn ? l10n.builtin_ai_enable : l10n.download,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCapabilityChips(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chips = <String>[
      if (model.isBuiltIn) '⚡ Built-in',
      if (model.supportsFunctionCalling) 'Tools',
      if (model.supportsThinking) 'Thinking',
      if (model.supportsVision) 'Vision',
      model.languagesLabel,
      if (model.backendNote != null) model.backendNote!,
      if (model.requiresHuggingFaceToken) l10n.model_requires_huggingface_token,
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: chips.map(_buildCapabilityChip).toList(),
    );
  }

  Widget _buildCapabilityChip(String label) {
    final isBackendNote = label == model.backendNote;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isBackendNote ? Colors.orange : theme.colorScheme.primary)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (isBackendNote ? Colors.orange : theme.colorScheme.primary)
              .withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: isBackendNote ? Colors.orange : theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _startDownload(BuildContext context, WidgetRef ref) async {
    if (!Platform.isIOS &&
        deviceMemory != null &&
        deviceMemory!.totalMemoryMb > 0) {
      if (deviceMemory!.isOversized(model.minRamMb)) {
        final proceed = await _showRamWarning(context);
        if (!proceed) return;
      }
    }

    final result = await ref
        .read(foregroundDownloadNotifierProvider.notifier)
        .startDownload(model.id);

    if (result == 'missing_huggingface_token' && context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.model_missing_huggingface_token,
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  Future<bool> _showRamWarning(BuildContext context) async {
    final availableRam = deviceMemory?.totalMemoryFormatted;
    final requiredRam = '${(model.minRamMb / 1024).ceil()} GB';

    return RamWarningDialog.show(
      context: context,
      availableRam: availableRam,
      requiredRam: requiredRam,
    );
  }
}
