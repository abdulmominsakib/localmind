import 'dart:async';
import 'dart:io';

import 'package:apple_mlx/apple_mlx.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' hide CancelToken;
import 'package:flutter_edge_ai_builtin_ai/flutter_edge_ai_builtin_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/async_operation_queue.dart';
import '../../../core/inference/local_inference.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/models/enums.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/chat_background_service_provider.dart';
import '../../../core/providers/review_prompt_providers.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/providers/storage_providers.dart';
import '../data/imported_gguf_model_repository.dart';
import '../data/imported_litert_model_repository.dart';
import '../data/download_operation_store.dart';
import '../data/download_task_gateway.dart';
import '../data/gguf_diagnostics.dart';
import '../data/models/on_device_model.dart';
import '../data/notification_permission_service.dart';
import '../data/on_device_gemma_service.dart';
import '../data/on_device_llama_service.dart';
import '../data/on_device_mlx_service.dart';
import '../utils/on_device_error_formatter.dart';
import '../../servers/providers/server_providers.dart';

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>((ref) {
      return NotificationPermissionService();
    });

final onDeviceGemmaServiceProvider = Provider<OnDeviceGemmaService>((ref) {
  final background = ref.read(chatBackgroundServiceProvider);
  final service = OnDeviceGemmaService(
    coordinator: ref.read(inferenceCoordinatorProvider),
    onNativeWorkChanged: (active) =>
        unawaited(background.setNativeWorkActive(active)),
    modelResolver: (modelId) => ref
        .read(onDeviceModelsProvider)
        .firstWhere((model) => model.id == modelId),
  );
  ref.onDispose(() => service.dispose());
  return service;
});

final ggufDiagnosticsProvider = Provider<GgufDiagnostics>(
  (ref) => ref.watch(onDeviceLlamaServiceProvider).diagnostics,
);

final onDeviceLlamaServiceProvider = Provider<OnDeviceLlamaService>((ref) {
  final background = ref.read(chatBackgroundServiceProvider);
  final service = OnDeviceLlamaService(
    coordinator: ref.read(inferenceCoordinatorProvider),
    restoreThreadPriority: background.restoreWorkerThreadPriority,
    reasoningPreference: (modelId) => ref
        .read(importedGgufModelsProvider)
        .where((model) => model.id == modelId)
        .firstOrNull
        ?.reasoningEnabled,
  );
  ref.onDispose(() => service.dispose());
  return service;
});

final onDeviceMlxServiceProvider = Provider<OnDeviceMlxService>((ref) {
  final service = OnDeviceMlxService(
    ref.read(dioProvider),
    coordinator: ref.read(inferenceCoordinatorProvider),
  );
  ref.onDispose(() => service.dispose());
  return service;
});

final importedGgufModelRepositoryProvider =
    Provider<ImportedGgufModelRepository>((ref) {
      return ImportedGgufModelRepository(
        ref.read(sharedPreferencesProvider),
        ref.read(dioProvider),
        operations: ref.read(downloadOperationStoreProvider),
        gateway: FileDownloaderGateway(),
        wifiOnly: () => ref.read(settingsProvider).downloadOverWifiOnly,
        currentToken: () => ref.read(settingsProvider).huggingFaceToken,
      );
    });

final importedLitertModelRepositoryProvider =
    Provider<ImportedLitertModelRepository>((ref) {
      return ImportedLitertModelRepository(
        ref.read(sharedPreferencesProvider),
        ref.read(dioProvider),
        operations: ref.read(downloadOperationStoreProvider),
        gateway: FileDownloaderGateway(),
        wifiOnly: () => ref.read(settingsProvider).downloadOverWifiOnly,
        currentToken: () => ref.read(settingsProvider).huggingFaceToken,
      );
    });

final importedGgufModelsProvider =
    NotifierProvider<ImportedGgufModelsNotifier, List<OnDeviceModel>>(() {
      return ImportedGgufModelsNotifier();
    });

final importedLitertModelsProvider =
    NotifierProvider<ImportedLitertModelsNotifier, List<OnDeviceModel>>(() {
      return ImportedLitertModelsNotifier();
    });

final onDeviceEngineProvider =
    NotifierProvider<OnDeviceEngineNotifier, OnDeviceEngineState>(() {
      return OnDeviceEngineNotifier();
    });

List<OnDeviceModel> availableCuratedBuiltInModels({
  bool? isAndroid,
  bool? isIOS,
  bool? isMacOS,
  bool? isWeb,
}) {
  final android = isAndroid ?? (!kIsWeb && Platform.isAndroid);
  final ios = isIOS ?? (!kIsWeb && Platform.isIOS);
  final macos = isMacOS ?? (!kIsWeb && Platform.isMacOS);
  final web = isWeb ?? kIsWeb;

  if (android || web) {
    return const [OnDeviceModel.geminiNanoBuiltIn];
  }
  if (ios || macos) {
    return const [OnDeviceModel.appleFoundationModelsBuiltIn];
  }
  return const [];
}

List<OnDeviceModel> availableCuratedMlxModels({
  bool? isApplePlatform,
  bool? isIOS,
  bool? isMacOS,
}) {
  final applePlatform =
      isApplePlatform ??
      ((isIOS ?? false) ||
          (isMacOS ?? false) ||
          (!kIsWeb && (Platform.isIOS || Platform.isMacOS)));
  if (!applePlatform || !AppleMlxCapabilities.nativeLlmInferenceAvailable) {
    return const <OnDeviceModel>[];
  }
  return OnDeviceModel.curatedMlxModels;
}

final builtInAiAvailabilityProvider = FutureProvider<BuiltInAiAvailability>((
  ref,
) async {
  try {
    return await BuiltInAi.availability();
  } catch (e) {
    return BuiltInAiAvailability.unavailableOther;
  }
});

final onDeviceModelsProvider = Provider<List<OnDeviceModel>>((ref) {
  final importedGguf = ref.watch(importedGgufModelsProvider);
  final importedLitert = ref.watch(importedLitertModelsProvider);
  final mlxModels = availableCuratedMlxModels();
  final builtInModels = availableCuratedBuiltInModels();
  return [
    ...builtInModels,
    ...mlxModels,
    ...OnDeviceModel.curatedModels,
    ...importedGguf,
    ...importedLitert,
  ];
});

final downloadedModelsProvider = FutureProvider<Set<String>>((ref) async {
  final gemmaService = ref.read(onDeviceGemmaServiceProvider);
  final installed = await gemmaService.getInstalledModelIds();
  final mlxService = ref.read(onDeviceMlxServiceProvider);
  final isApple = !kIsWeb && (Platform.isIOS || Platform.isMacOS);
  final mlxInstalled = isApple
      ? await mlxService.getInstalledModelIds()
      : const <String>{};
  final importedGguf = ref.watch(importedGgufModelsProvider);
  final importedLitert = ref.watch(importedLitertModelsProvider);
  final flutterGemmaInstalled = importedLitert.isEmpty
      ? const <String>{}
      : await FlutterEdgeAi.listInstalledModels();

  final builtInIds = <String>{};
  try {
    final builtInAvailability = await ref.watch(
      builtInAiAvailabilityProvider.future,
    );
    if (builtInAvailability == BuiltInAiAvailability.available) {
      for (final model in availableCuratedBuiltInModels()) {
        builtInIds.add(model.id);
      }
    }
  } catch (_) {}

  final importedGgufDownloaded = importedGguf
      .where(
        (model) =>
            model.localPath != null &&
            model.localPath!.isNotEmpty &&
            File(model.localPath!).existsSync(),
      )
      .map((model) => model.id);

  final importedLitertDownloaded = importedLitert
      .where((model) {
        if (model.localPath != null && model.localPath!.isNotEmpty) {
          return File(model.localPath!).existsSync();
        }
        final sameNameCount = importedLitert
            .where((other) => other.fileName == model.fileName)
            .length;
        if (sameNameCount > 1) {
          return false;
        }
        return flutterGemmaInstalled.contains(model.fileName);
      })
      .map((model) => model.id);

  return {
    ...builtInIds,
    ...installed,
    ...mlxInstalled,
    ...importedGgufDownloaded,
    ...importedLitertDownloaded,
  };
});

class OnDeviceEngineState {
  static const _unset = Object();

  final OnDeviceEngineStatus status;
  final String? loadedModelId;
  final OnDeviceModelRuntime? loadedRuntime;
  final PreferredBackend? backend;
  final String? error;

  const OnDeviceEngineState({
    this.status = OnDeviceEngineStatus.notLoaded,
    this.loadedModelId,
    this.loadedRuntime,
    this.backend,
    this.error,
  });

  OnDeviceEngineState copyWith({
    OnDeviceEngineStatus? status,
    Object? loadedModelId = _unset,
    Object? loadedRuntime = _unset,
    Object? backend = _unset,
    Object? error = _unset,
  }) {
    return OnDeviceEngineState(
      status: status ?? this.status,
      loadedModelId: identical(loadedModelId, _unset)
          ? this.loadedModelId
          : loadedModelId as String?,
      loadedRuntime: identical(loadedRuntime, _unset)
          ? this.loadedRuntime
          : loadedRuntime as OnDeviceModelRuntime?,
      backend: identical(backend, _unset)
          ? this.backend
          : backend as PreferredBackend?,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }
}

class ImportedGgufModelsNotifier extends Notifier<List<OnDeviceModel>> {
  bool _hasScheduledInitialPrune = false;

  ImportedGgufModelRepository get _repository =>
      ref.read(importedGgufModelRepositoryProvider);
  ImportedGgufModelRepository get repository => _repository;

  @override
  List<OnDeviceModel> build() {
    if (!_hasScheduledInitialPrune) {
      _hasScheduledInitialPrune = true;
      Future.microtask(() async {
        if (ref.mounted) {
          await pruneMissing();
        }
      });
    }
    return _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }

  Future<OnDeviceModel> importModel(
    String sourcePath, {
    String? projectorPath,
  }) async {
    final metadata = await _repository.importFromPath(
      sourcePath,
      projectorPath: projectorPath,
    );
    final model = metadata.toOnDeviceModel();
    if (ref.mounted) {
      if (state.any((existing) => existing.id == model.id)) {
        state = state
            .map((existing) => existing.id == model.id ? model : existing)
            .toList();
      } else {
        state = [...state, model];
      }
    }
    return model;
  }

  Future<List<OnDeviceModel>> importModels(List<String> paths) async {
    final metadatas = await _repository.importFromPaths(paths);
    final models = metadatas.map((m) => m.toOnDeviceModel()).toList();
    if (ref.mounted) {
      final byId = {for (final m in state) m.id: m};
      for (final m in models) {
        byId[m.id] = m;
      }
      state = byId.values.toList();
    }
    return models;
  }

  Future<OnDeviceModel> attachProjector(
    String modelId,
    String projectorSourcePath,
  ) async {
    final metadata = await _repository.attachProjector(
      modelId,
      projectorSourcePath,
    );
    if (ref.mounted) {
      state = _repository.load().map((m) => m.toOnDeviceModel()).toList();
      await ref
          .read(onDeviceEngineProvider.notifier)
          .reloadModelIfLoaded(modelId);
    }
    return metadata.toOnDeviceModel();
  }

  Future<OnDeviceModel> removeProjector(String modelId) async {
    final metadata = await _repository.removeProjector(modelId);
    if (ref.mounted) {
      state = _repository.load().map((m) => m.toOnDeviceModel()).toList();
      await ref
          .read(onDeviceEngineProvider.notifier)
          .reloadModelIfLoaded(modelId);
    }
    return metadata.toOnDeviceModel();
  }

  Future<OnDeviceModel> addFromUrl(
    String sourceUrl, {
    String? projectorUrl,
    String? huggingFaceToken,
  }) async {
    final metadata = await _repository.addFromUrl(
      sourceUrl,
      projectorUrl: projectorUrl,
      token: huggingFaceToken,
    );
    final model = metadata.toOnDeviceModel();
    if (ref.mounted) {
      if (state.any((existing) => existing.id == model.id)) {
        state = state
            .map((existing) => existing.id == model.id ? model : existing)
            .toList();
      } else {
        state = [...state, model];
      }
    }
    return model;
  }

  Future<OnDeviceModel> importModelFromHuggingFaceUrl(
    String sourceUrl, {
    String? projectorUrl,
    String? huggingFaceToken,
    void Function(int receivedBytes, int totalBytes)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final metadata = await _repository.importFromHuggingFaceUrl(
      sourceUrl,
      projectorUrl: projectorUrl,
      token: huggingFaceToken,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    final model = metadata.toOnDeviceModel();
    if (ref.mounted) {
      if (state.any((existing) => existing.id == model.id)) {
        state = state
            .map((existing) => existing.id == model.id ? model : existing)
            .toList();
      } else {
        state = [...state, model];
      }
    }
    return model;
  }

  Future<void> updateReasoning(String modelId, bool? enabled) async {
    await _repository.updateReasoning(modelId, enabled);
    if (!ref.mounted) return;
    state = _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }

  Future<void> deleteModel(String modelId) async {
    await _repository.delete(modelId);
    if (!ref.mounted) return;
    state = state.where((model) => model.id != modelId).toList();
  }

  Future<void> removeFromList(String modelId) async {
    await _repository.removeFromList(modelId);
    if (!ref.mounted) return;
    state = state.where((model) => model.id != modelId).toList();
  }

  Future<void> deleteFile(String modelId) async {
    await _repository.deleteFile(modelId);
    if (!ref.mounted) return;
    state = _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }

  /// Removes a single missing model from the list. Used when we try to load
  /// a specific imported GGUF and discover its file is gone, so other valid
  /// imports are not collateral damage.
  Future<void> removeMissingModel(String modelId) async {
    final hadModel = state.any((m) => m.id == modelId);
    if (!hadModel) return;
    await _repository.delete(modelId);
    if (!ref.mounted) return;
    state = state.where((model) => model.id != modelId).toList();
  }

  /// Prunes any imported models whose backing files have disappeared from
  /// disk. Intended to be called explicitly (e.g. when entering the model
  /// manager screen) rather than from `build()` so it never runs against a
  /// disposed provider container.
  Future<void> pruneMissing() async {
    final List<ImportedGgufModelMetadata> existing;
    try {
      existing = await _repository.loadExisting();
    } catch (e) {
      Log.warning('pruneMissing failed: $e');
      return;
    }
    if (!ref.mounted) return;

    final next = existing.map((m) => m.toOnDeviceModel()).toList();
    String signature(List<OnDeviceModel> models) => models
        .map(
          (m) =>
              '${m.id}|${m.localPath}|${m.reasoningEnabled}|${m.installFileName}|${m.projectorPath}|${m.fileSizeBytes}',
        )
        .join(',');
    if (signature(state) != signature(next)) {
      state = next;
    }
  }
}

class ImportedLitertModelsNotifier extends Notifier<List<OnDeviceModel>> {
  bool _hasScheduledInitialPrune = false;

  ImportedLitertModelRepository get _repository =>
      ref.read(importedLitertModelRepositoryProvider);
  ImportedLitertModelRepository get repository => _repository;

  @override
  List<OnDeviceModel> build() {
    if (!_hasScheduledInitialPrune) {
      _hasScheduledInitialPrune = true;
      Future.microtask(() async {
        if (!ref.mounted) return;
        await pruneMissing();
        if (!ref.mounted) return;
        await _repository.registerLocalModels();
      });
    }
    return _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }

  Future<OnDeviceModel> addFromPath(String sourcePath) async {
    final metadata = await _repository.addFromPath(sourcePath);
    final model = metadata.toOnDeviceModel();
    if (ref.mounted) {
      if (state.any((existing) => existing.id == model.id)) {
        state = state
            .map((existing) => existing.id == model.id ? model : existing)
            .toList();
      } else {
        state = [...state, model];
      }
    }
    return model;
  }

  Future<OnDeviceModel> addFromUrl(String sourceUrl, {String? token}) async {
    final metadata = await _repository.addFromUrl(sourceUrl, token: token);
    final model = metadata.toOnDeviceModel();
    if (ref.mounted) {
      if (state.any((existing) => existing.id == model.id)) {
        state = state
            .map((existing) => existing.id == model.id ? model : existing)
            .toList();
      } else {
        state = [...state, model];
      }
    }
    return model;
  }

  Future<void> deleteModel(String modelId) async {
    await _repository.delete(modelId);
    if (!ref.mounted) return;
    state = state.where((model) => model.id != modelId).toList();
  }

  Future<void> removeFromList(String modelId) async {
    await _repository.removeFromList(modelId);
    if (!ref.mounted) return;
    state = state.where((model) => model.id != modelId).toList();
  }

  Future<void> deleteFile(String modelId) async {
    await _repository.deleteFile(modelId);
    if (!ref.mounted) return;
    state = _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }

  Future<void> pruneMissing() async {
    final List<ImportedLitertModelMetadata> existing;
    try {
      existing = await _repository.loadExisting();
    } catch (e) {
      Log.warning('pruneMissing failed: $e');
      return;
    }
    if (!ref.mounted) return;
    final next = existing.map((m) => m.toOnDeviceModel()).toList();
    String signature(List<OnDeviceModel> models) => models
        .map(
          (m) =>
              '${m.id}|${m.localPath}|${m.reasoningEnabled}|${m.installFileName}|${m.projectorPath}|${m.fileSizeBytes}',
        )
        .join(',');
    if (signature(state) != signature(next)) {
      state = next;
    }
  }

  Future<void> updateReasoning(String modelId, bool? enabled) async {
    await _repository.updateReasoning(modelId, enabled);
    if (!ref.mounted) return;
    state = _repository.load().map((model) => model.toOnDeviceModel()).toList();
  }
}

class OnDeviceEngineNotifier extends Notifier<OnDeviceEngineState> {
  bool _hasScheduledRestore = false;

  @override
  OnDeviceEngineState build() {
    if (!_hasScheduledRestore) {
      _hasScheduledRestore = true;
      Future.microtask(() => _restoreActiveModel());
    }
    return const OnDeviceEngineState();
  }

  /// After an app restart, the native model manager restores the last active
  /// inference model spec (logged as "[ModelManager] restored active inference
  /// model: ..."). The spec alone does NOT mean the model is loaded in memory,
  /// so we only sync the service's tracking (enabling lazy-load on first chat)
  /// without flipping the engine state to `loaded`. This keeps the model
  /// manager and model picker from showing a not-yet-loaded model as active.
  Future<void> _restoreActiveModel() async {
    if (!ref.mounted) return;

    final specName = _gemmaService.restoredActiveModelName;
    if (specName == null) return;

    final models = ref.read(onDeviceModelsProvider);
    OnDeviceModel? model = models
        .where((m) => m.fileName == specName)
        .firstOrNull;
    if (model == null) {
      final specBase = specName.contains('.')
          ? specName.substring(0, specName.lastIndexOf('.'))
          : specName;
      final candidates = models.where((m) {
        final name = m.fileName;
        final base = name.contains('.')
            ? name.substring(0, name.lastIndexOf('.'))
            : name;
        return base == specBase;
      }).toList();
      if (candidates.length == 1) {
        model = candidates.first;
      }
    }
    if (model == null) return;

    final settings = ref.read(settingsProvider);
    final backend = model.isCpuOnly
        ? PreferredBackend.cpu
        : settings.preferredBackend;

    // Sync the service so createChat can lazy-load on first use.
    _gemmaService.syncFromRestoredSpec(
      backend,
      maxTokens: model.clampContextLength(settings.contextLength),
      model: model,
    );

    Log.info(
      'Restored active inference model spec: ${model.id} (${model.fileName})',
    );
  }

  OnDeviceGemmaService get _gemmaService =>
      ref.read(onDeviceGemmaServiceProvider);
  OnDeviceLlamaService get _llamaService =>
      ref.read(onDeviceLlamaServiceProvider);
  OnDeviceMlxService get _mlxService => ref.read(onDeviceMlxServiceProvider);

  Future<void> reloadModelIfLoaded(String modelId) async {
    if (!ref.mounted) return;
    final current = state;
    if (current.status != OnDeviceEngineStatus.loaded ||
        current.loadedModelId != modelId ||
        current.loadedRuntime != OnDeviceModelRuntime.llamaCpp) {
      return;
    }
    await loadModel(modelId, current.backend ?? PreferredBackend.cpu);
  }

  final _lifecycle = AsyncOperationQueue();

  Future<void> loadModel(String modelId, PreferredBackend backend) =>
      _lifecycle.run(
        () => ref
            .read(inferenceCoordinatorProvider)
            .transition(() => _loadModel(modelId, backend)),
      );

  Future<void> _loadModel(String modelId, PreferredBackend backend) async {
    if (!ref.mounted) return;
    final models = ref.read(onDeviceModelsProvider);
    final model = models.firstWhere(
      (m) => m.id == modelId,
      orElse: () => throw Exception('Model not found: $modelId'),
    );

    state = state.copyWith(
      status: OnDeviceEngineStatus.loading,
      loadedModelId: modelId,
      loadedRuntime: model.runtime,
      error: null,
    );

    // Protect the heavy native model-load from Android CPU throttling
    final bgService = ref.read(chatBackgroundServiceProvider);
    await bgService.start();

    try {
      if (!ref.mounted) return;
      final effectiveBackend = effectiveOnDeviceBackend(model, backend);

      // Yield control to the event loop so the UI has time to draw the loading indicator
      // and stabilize before the native platform thread begins heavy model loading.
      await Future.delayed(const Duration(milliseconds: 100));
      if (!ref.mounted) return;

      if (model.runtime == OnDeviceModelRuntime.llamaCpp) {
        final file = File(model.localPath ?? '');
        if (!await file.exists()) {
          if (!ref.mounted) return;
          await ref
              .read(importedGgufModelsProvider.notifier)
              .removeMissingModel(modelId);
          if (!ref.mounted) return;
          state = state.copyWith(
            status: OnDeviceEngineStatus.error,
            loadedModelId: null,
            loadedRuntime: null,
            error: 'Imported GGUF file is missing. Please re-import it.',
          );
          return;
        }

        final settings = ref.read(settingsProvider);
        await _gemmaService.unloadModel();
        await _mlxService.unloadModel();
        if (!ref.mounted) return;
        await _llamaService.loadModel(
          model,
          contextLength: model.clampContextLength(settings.contextLength),
          useGpu: !model.isCpuOnly && effectiveBackend == PreferredBackend.gpu,
        );
        if (!ref.mounted) return;
      } else if (model.runtime == OnDeviceModelRuntime.mlx) {
        final isInstalled = await _mlxService.isModelInstalled(modelId);
        if (!ref.mounted) return;
        if (!isInstalled) {
          state = state.copyWith(
            status: OnDeviceEngineStatus.error,
            loadedModelId: null,
            loadedRuntime: null,
            error: 'MLX Model not found. Please download it first.',
          );
          return;
        }

        await _gemmaService.unloadModel();
        await _llamaService.unloadModel();
        if (!ref.mounted) return;
        await _mlxService.loadModel(model);
        if (!ref.mounted) return;
      } else {
        final isInstalled = await _gemmaService.isModelInstalled(modelId);
        if (!ref.mounted) return;
        if (!isInstalled) {
          state = state.copyWith(
            status: OnDeviceEngineStatus.error,
            loadedModelId: null,
            loadedRuntime: null,
            error: 'Model not found. Please download it first.',
          );
          return;
        }

        final settings = ref.read(settingsProvider);
        await _llamaService.unloadModel();
        await _mlxService.unloadModel();
        if (!ref.mounted) return;
        // Size the LiteRT KV cache from the user's context setting; the
        // package default (2048) overflows after a few turns (#84).
        await _gemmaService.loadModel(
          modelId,
          effectiveBackend,
          maxTokens: model.clampContextLength(settings.contextLength),
        );
        if (!ref.mounted) return;
      }

      state = state.copyWith(
        status: OnDeviceEngineStatus.loaded,
        loadedModelId: modelId,
        loadedRuntime: model.runtime,
        backend: effectiveBackend,
      );

      final activeServer = ref.read(activeServerProvider);
      if (activeServer?.isOnDevice != true) {
        final servers = await ref.read(serversProvider.future);
        if (!ref.mounted) return;
        final onDeviceServer = servers.where((s) => s.isOnDevice).firstOrNull;
        if (onDeviceServer != null && ref.mounted) {
          Future.microtask(() {
            if (ref.mounted) {
              ref
                  .read(activeServerIdProvider.notifier)
                  .setActiveServer(onDeviceServer);
            }
          });
        }
      }

      Log.info(
        'Model $modelId loaded successfully with ${effectiveBackend.name}',
      );

      try {
        if (ref.mounted) {
          await ref
              .read(reviewPromptServiceProvider)
              .markOnDeviceModelLoaded(modelId);
        }
      } catch (e) {
        Log.error('Failed to record model load review signal: $e');
      }
    } catch (e) {
      if (!ref.mounted) return;
      Log.error('Failed to load model $modelId: $e');
      final formattedError = formatOnDeviceError(e, isBuiltIn: model.isBuiltIn);
      state = state.copyWith(
        status: OnDeviceEngineStatus.error,
        loadedModelId: null,
        loadedRuntime: null,
        error: formattedError,
      );
    } finally {
      await bgService.stop();
    }
  }

  Future<void> unloadModel() => _lifecycle.run(
    () => ref.read(inferenceCoordinatorProvider).transition(_unloadModel),
  );

  Future<void> deleteModel(OnDeviceModel model) => _lifecycle.run(
    () => ref.read(inferenceCoordinatorProvider).transition(() async {
      if (!ref.mounted) return;
      try {
        if (state.loadedModelId == model.id) {
          await _unloadModel();
          if (!ref.mounted) return;
          if (state.status == OnDeviceEngineStatus.error) {
            throw StateError(state.error ?? 'Failed to unload model');
          }
        }

        if (model.isImported) {
          if (model.runtime == OnDeviceModelRuntime.llamaCpp) {
            await ref
                .read(importedGgufModelsProvider.notifier)
                .deleteModel(model.id);
          } else {
            await ref
                .read(importedLitertModelsProvider.notifier)
                .deleteModel(model.id);
          }
        } else if (model.runtime == OnDeviceModelRuntime.mlx) {
          await _mlxService.deleteModel(model.id);
        } else {
          await _gemmaService.deleteModel(model.id);
        }
      } finally {
        if (ref.mounted) ref.invalidate(downloadedModelsProvider);
      }
    }),
  );

  Future<void> _unloadModel() async {
    Object? failure;
    final gemma = ref.mounted ? _gemmaService : null;
    final llama = ref.mounted ? _llamaService : null;
    final mlx = ref.mounted ? _mlxService : null;
    if (gemma != null) {
      try {
        await gemma.unloadModel();
      } catch (e) {
        failure ??= e;
        Log.error('Failed to unload gemma model: $e');
      }
    }
    if (llama != null) {
      try {
        await llama.unloadModel();
      } catch (e) {
        failure ??= e;
        Log.error('Failed to unload llama.cpp model: $e');
      }
    }
    if (mlx != null) {
      try {
        await mlx.unloadModel();
      } catch (e) {
        failure ??= e;
        Log.error('Failed to unload MLX model: $e');
      }
    }
    if (ref.mounted) {
      state = failure == null
          ? const OnDeviceEngineState()
          : state.copyWith(
              status: OnDeviceEngineStatus.error,
              error: formatOnDeviceError(failure),
            );
    }
  }

  Future<void> disposeService() async {
    _gemmaService.dispose();
    _llamaService.dispose();
    _mlxService.dispose();
    state = const OnDeviceEngineState();
  }
}

final isOnDevicePlatformSupportedProvider = Provider<bool>((ref) {
  if (kIsWeb) return true;
  return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
});

/// The backend [model] actually runs on. MLX always uses the Metal GPU, so the
/// user's backend preference only applies to the LiteRT and llama.cpp runtimes.
PreferredBackend effectiveOnDeviceBackend(
  OnDeviceModel model,
  PreferredBackend preferred,
) {
  if (model.isMlx) return PreferredBackend.gpu;
  if (model.isCpuOnly) return PreferredBackend.cpu;
  return preferred;
}
