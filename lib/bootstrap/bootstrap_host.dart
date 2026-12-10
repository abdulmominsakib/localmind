import '../core/inference/local_inference.dart';
import '../features/on_device/providers/external_inference_provider.dart';
import 'dart:async';
import 'dart:convert';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app.dart';
import '../core/providers/app_providers.dart';
import '../core/providers/highlighter_provider.dart';
import '../core/providers/storage_providers.dart';
import '../core/storage/objectbox_store.dart';
import '../features/on_device/data/on_device_gemma_service.dart';
import '../features/on_device/providers/foreground_download_providers.dart';
import '../features/on_device/data/download_operation_store.dart';
import '../features/on_device/data/download_task_gateway.dart';
import '../features/on_device/providers/on_device_providers.dart';
import '../core/models/enums.dart';
import '../features/personas/providers/personas_providers.dart';
import '../features/servers/data/models/server.dart';
import '../features/servers/providers/server_providers.dart';
import '../features/cloud_sync/views/cloud_sync_lifecycle_host.dart';
import 'download_policy_host.dart';
import '../core/logger/app_logger.dart';
import '../core/utils/locale_utils.dart';
import 'bootstrap_screen.dart';
import 'components/splash_logo.dart';
import 'bootstrap_state.dart';
import 'safe_riverpod_scope_host.dart';

final _downloadStorage = LocalStorePersistentStorage();
final _backgroundDownloader = FileDownloader(
  persistentStorage: _downloadStorage,
);

class BootstrapHost extends StatefulWidget {
  const BootstrapHost({super.key});

  @override
  State<BootstrapHost> createState() => _BootstrapHostState();
}

class _BootstrapHostState extends State<BootstrapHost> {
  /// The least time the splash stays up, so a fast start still plays the
  /// logo's scrambled intro and a beat of its pulse. Startup runs meanwhile.
  static const _splashMinDuration = Duration(milliseconds: 1600);

  BootstrapState _state = const BootstrapState();
  ProviderContainer? _container;
  Locale? _savedLocale;
  Timer? _splashTimer;

  /// The splash has played long enough to hand off to the app.
  bool _splashPlayed = false;

  @override
  void initState() {
    super.initState();
    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _splashPlayed = true;
    } else {
      _splashTimer = Timer(_splashMinDuration, () {
        if (mounted) setState(() => _splashPlayed = true);
      });
    }
    // Keep the native splash up until the brain it hands off to is decoded,
    // or the first frame would flash the bare background.
    WidgetsBinding.instance.deferFirstFrame();
    _runBootstrap();
  }

  bool _splashImageRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_splashImageRequested) return;
    _splashImageRequested = true;
    precacheImage(
      SplashLogo.brain,
      context,
    ).whenComplete(WidgetsBinding.instance.allowFirstFrame);
  }

  Future<void> _runBootstrap() async {
    _updateStage(BootstrapStage.initializing, 'Initializing...');

    try {
      final results = await Future.wait([
        initializeHighlighter(),
        SharedPreferences.getInstance(),
        ObjectBoxStore.create(),
      ]);

      final prefs = results[1] as SharedPreferences;
      final database = results[2] as ObjectBoxStore;

      // Seed built-in personas once before any provider reads the database.
      PersonasNotifier.seedIfNeeded(database);

      _updateStage(BootstrapStage.preparingApp, 'Preparing app...');

      try {
        final settingsJson = prefs.getString('appSettings');
        if (settingsJson != null) {
          final settings = json.decode(settingsJson) as Map<String, dynamic>;
          final code = settings['localeCode'] as String?;
          _savedLocale = parseLocaleCode(code);
        }
      } catch (_) {}

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          downloadOperationStoreProvider.overrideWithValue(
            DownloadOperationStore(prefs),
          ),
          databaseProvider.overrideWithValue(database),
          localInferenceProvider.overrideWith(
            (ref) => ref.watch(externalInferenceProvider),
          ),
          localInferenceModelProvider.overrideWith((ref) {
            ref.watch(onDeviceEngineProvider);
            return ref.watch(localInferenceProvider)?.model;
          }),
        ],
      );

      _updateStage(
        BootstrapStage.initializingServices,
        'Initializing services...',
      );

      final hfToken = container.read(
        settingsProvider.select((s) => s.huggingFaceToken),
      );
      await purgeLegacyImportedDownloads(
        _backgroundDownloader,
        _downloadStorage,
      );
      container.read(downloadOperationStoreProvider).loadSync();
      await OnDeviceGemmaService.initialize(huggingFaceToken: hfToken);

      // Read download policy settings.
      final downloadOverWifiOnly = container.read(
        settingsProvider.select((s) => s.downloadOverWifiOnly),
      );

      // Configure app-owned LiteRT downloads (background_downloader).
      final liteRtDownloader = FileDownloader();
      // Disable automatic global reschedule (it touches FlutterEdgeAi records
      // and can create duplicate WorkSpecs). We do group-scoped recovery below.
      await liteRtDownloader.start(doRescheduleKilledTasks: false);
      await liteRtDownloader.configure(
        androidConfig: [
          (Config.runInForeground, Config.always),
          (Config.useCacheDir, Config.never),
        ],
      );
      liteRtDownloader.configureNotificationForGroup(
        'localmind_litert_downloads',
        running: const TaskNotification('Downloading model', '{filename}'),
        paused: const TaskNotification('Download paused', '{filename}'),
        complete: const TaskNotification('Download complete', '{filename}'),
        error: const TaskNotification('Download failed', '{filename}'),
        canceled: const TaskNotification('Download canceled', '{filename}'),
        progressBar: true,
      );
      // Register a group status callback so completed/paused/failed/canceled
      // tasks that finish while the Dart isolate is alive are observed.
      liteRtDownloader.registerCallbacks(
        group: 'localmind_litert_downloads',
        taskStatusCallback: (update) {
          // Defer reconcile to avoid racing inline downloadUpdate finalization.
          // Single-flight guard in reconcile prevents duplicate work.
          if (update.status == TaskStatus.complete) {
            unawaited(
              Future.delayed(const Duration(milliseconds: 500), () async {
                try {
                  await container
                      .read(importedLitertModelRepositoryProvider)
                      .reconcileCompletedDownloads();
                } catch (e) {
                  Log.warning('reconcileCompletedDownloads failed: $e');
                }
              }),
            );
          }
        },
      );
      await liteRtDownloader.trackTasksInGroup('localmind_litert_downloads');
      await liteRtDownloader.resumeFromBackground();

      // Reschedule tasks that were killed before completion, per package docs.
      // Run after reconcile to avoid racing resumeFromBackground with a second
      // WorkSpec for the same taskId (process-death duplicate bug).
      unawaited(
        Future.delayed(const Duration(seconds: 5), () async {
          try {
            await container
                .read(importedLitertModelRepositoryProvider)
                .reconcileCompletedDownloads();
          } catch (e) {
            Log.warning('reconcileCompletedDownloads failed: $e');
          }
        }),
      );

      // Reconcile any completed tasks that finished while the app was dead.
      unawaited(
        container
            .read(importedLitertModelRepositoryProvider)
            .reconcileCompletedDownloads()
            .catchError(
              (Object e) =>
                  Log.warning('reconcileCompletedDownloads failed: $e'),
            ),
      );

      // Configure app-owned GGUF downloads (background_downloader).
      final ggufDownloader = FileDownloader();
      await ggufDownloader.start(doRescheduleKilledTasks: false);
      await ggufDownloader.configure(
        androidConfig: [
          (Config.runInForeground, Config.always),
          (Config.useCacheDir, Config.never),
        ],
      );
      ggufDownloader.configureNotificationForGroup(
        'localmind_gguf_downloads',
        running: const TaskNotification('Downloading model', '{filename}'),
        paused: const TaskNotification('Download paused', '{filename}'),
        complete: const TaskNotification('Download complete', '{filename}'),
        error: const TaskNotification('Download failed', '{filename}'),
        canceled: const TaskNotification('Download canceled', '{filename}'),
        progressBar: true,
      );
      ggufDownloader.registerCallbacks(
        group: 'localmind_gguf_downloads',
        taskStatusCallback: (update) {
          if (update.status == TaskStatus.complete) {
            unawaited(
              Future.delayed(const Duration(milliseconds: 500), () async {
                try {
                  await container
                      .read(importedGgufModelRepositoryProvider)
                      .reconcileCompletedDownloads();
                } catch (e) {
                  Log.warning('reconcileCompletedDownloads failed: $e');
                }
              }),
            );
          }
        },
      );
      await ggufDownloader.trackTasksInGroup('localmind_gguf_downloads');
      await ggufDownloader.resumeFromBackground();
      await purgeLegacyImportedDownloads(
        _backgroundDownloader,
        _downloadStorage,
      );

      // Apply WiFi policy (global, covers imported + FlutterEdgeAi downloads).
      await FileDownloader().requireWiFi(
        downloadOverWifiOnly ? RequireWiFi.forAllTasks : RequireWiFi.forNoTasks,
      );

      // Await first reconcile for both groups so hydration sees final state.
      await container
          .read(importedLitertModelRepositoryProvider)
          .reconcileCompletedDownloads();
      await container
          .read(importedGgufModelRepositoryProvider)
          .reconcileCompletedDownloads();

      // Hydrate download state from background tasks.
      await container
          .read(foregroundDownloadNotifierProvider.notifier)
          .hydrateFromBackground();

      // Migrate models from old custom download location in background to prevent cold start ANR
      OnDeviceGemmaService.migrateOldModels().catchError((e) {
        Log.error('Error migrating old models: $e');
        return 0;
      });

      _updateStage(BootstrapStage.configuringServer, 'Configuring server...');
      final servers = await container.read(serversProvider.future);
      final hasOnDevice = servers.any(
        (s) => s.type == ServerType.onDevice || s.id == 'on-device',
      );
      if (!hasOnDevice) {
        final server = Server(
          id: onDeviceServerId,
          name: 'On-Device',
          type: ServerType.onDevice,
          host: '',
          port: 0,
          isDefault: false,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
          status: ConnectionStatus.connected,
          iconName: 'strokeRoundedSmartPhone01',
        );
        await container.read(serversProvider.notifier).addServer(server);
      }

      // Eagerly resolve foundational state providers so their initial state
      // is stable before UncontrolledProviderScope mounts the widget tree.
      container.read(settingsProvider);
      container.read(activeServerIdProvider);
      container.read(activeServerProvider);
      container.read(connectionStatusProvider);
      container.read(onDeviceEngineProvider);

      _container = container;
      _updateStage(BootstrapStage.done, 'Ready');
    } catch (e) {
      _state = BootstrapState(
        stage: BootstrapStage.error,
        statusMessage: 'Startup failed',
        error: e,
      );
      if (mounted) setState(() {});
    }
  }

  void _updateStage(BootstrapStage stage, String message) {
    if (!mounted) return;
    setState(() {
      _state = BootstrapState(stage: stage, statusMessage: message);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _container?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final container = _container;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: container != null && _splashPlayed
          ? UncontrolledProviderScope(
              key: const ValueKey('app'),
              container: container,
              child: SafeRiverpodScopeHost(
                container: container,
                child: DownloadPolicyHost(
                  child: const CloudSyncLifecycleHost(child: App()),
                ),
              ),
            )
          : BootstrapScreen(
              key: const ValueKey('splash'),
              state: _state,
              locale: _savedLocale,
              showStatus: _splashPlayed,
              onRetry: _state.stage == BootstrapStage.error
                  ? _runBootstrap
                  : null,
            ),
    );
  }
}
