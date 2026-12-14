import 'dart:async';
import 'dart:io';

import 'package:apple_mlx/apple_mlx.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/device/device_memory_service.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/device_info_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/features/on_device/components/on_device_picker_section.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';
import 'package:localmind/features/on_device/data/on_device_mlx_service.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Server _makeOnDeviceServer() => Server(
  id: 'on-device',
  name: 'On-Device',
  type: ServerType.onDevice,
  host: '',
  port: 0,
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

void main() {
  final testModel = ImportedGgufModelMetadata(
    id: 'imported-gguf-1',
    name: 'Gemma 4 E2B Uncensored',
    filePath: '/tmp/gemma4-e2b.gguf',
    fileSizeBytes: 3 * 1024 * 1024 * 1024,
    importedAt: DateTime.utc(2026),
    source: OnDeviceImportedSource.localFile,
  ).toOnDeviceModel();

  group('loadedModelsProvider on-device status', () {
    test('does not report a loading model as loaded', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          onDeviceEngineProvider.overrideWith(
            () => _FixedEngineNotifier(
              OnDeviceEngineState(
                status: OnDeviceEngineStatus.loading,
                loadedModelId: testModel.id,
                loadedRuntime: OnDeviceModelRuntime.llamaCpp,
              ),
            ),
          ),
        ],
      );

      final onDeviceServer = _makeOnDeviceServer();

      expect(
        await container.read(loadedModelsProvider(onDeviceServer).future),
        isEmpty,
      );
    });

    test('reports loadedModelId once engine status is loaded', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          onDeviceEngineProvider.overrideWith(
            () => _FixedEngineNotifier(
              OnDeviceEngineState(
                status: OnDeviceEngineStatus.loaded,
                loadedModelId: testModel.id,
                loadedRuntime: OnDeviceModelRuntime.llamaCpp,
              ),
            ),
          ),
        ],
      );

      final onDeviceServer = _makeOnDeviceServer();

      expect(
        await container.read(loadedModelsProvider(onDeviceServer).future),
        {testModel.id},
      );
    });
  });

  group('OnDevicePickerSection loading and error states', () {
    testWidgets(
      'shows progress bar without Unload button while model is loading',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              onDeviceModelsProvider.overrideWithValue([testModel]),
              downloadedModelsProvider.overrideWith(
                (ref) async => {testModel.id},
              ),
              onDeviceEngineProvider.overrideWith(
                () => _FixedEngineNotifier(
                  OnDeviceEngineState(
                    status: OnDeviceEngineStatus.loading,
                    loadedModelId: testModel.id,
                    loadedRuntime: OnDeviceModelRuntime.llamaCpp,
                  ),
                ),
              ),
              deviceMemoryProvider.overrideWith(
                (ref) async => const DeviceMemoryInfo(
                  totalMemoryMb: 8192,
                  availableMemoryMb: 8192,
                ),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: OnDevicePickerSection(
                  selectedModelId: null,
                  isDark: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byTooltip('Unload'), findsNothing);
        expect(find.byTooltip('Load'), findsNothing);
      },
    );

    testWidgets('displays inline error banner when loading fails', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const errorMessage = 'Failed to allocate GPU buffers for model.';

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            onDeviceModelsProvider.overrideWithValue([testModel]),
            downloadedModelsProvider.overrideWith(
              (ref) async => {testModel.id},
            ),
            onDeviceEngineProvider.overrideWith(
              () => _FixedEngineNotifier(
                const OnDeviceEngineState(
                  status: OnDeviceEngineStatus.error,
                  error: errorMessage,
                ),
              ),
            ),
            deviceMemoryProvider.overrideWith(
              (ref) async => const DeviceMemoryInfo(
                totalMemoryMb: 8192,
                availableMemoryMb: 8192,
              ),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OnDevicePickerSection(selectedModelId: null, isDark: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('on_device_picker_engine_error')),
        findsOneWidget,
      );
      expect(find.text(errorMessage), findsOneWidget);
    });
  });

  group('OnDeviceEngineNotifier switching between runtimes', () {
    test('awaits MLX unload before loading a GGUF model', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tempDir = await Directory.systemTemp.createTemp('mlx_switch_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final ggufFile = File('${tempDir.path}/gemma4-e2b.gguf')
        ..writeAsBytesSync(const [0, 0, 0, 0]);
      final ggufModel = ImportedGgufModelMetadata(
        id: 'imported-gguf-switch',
        name: 'Gemma 4 E2B',
        filePath: ggufFile.path,
        fileSizeBytes: 4,
        importedAt: DateTime.utc(2026),
        source: OnDeviceImportedSource.localFile,
      ).toOnDeviceModel();
      final mlxModel = OnDeviceModel.curatedMlxModels.first;
      final events = <String>[];
      final unloadCompleter = Completer<void>();

      final mlxService = _OrderTrackingMlxService(
        events: events,
        unloadGate: unloadCompleter.future,
      );
      final llamaService = _OrderTrackingLlamaService(events: events);
      final gemmaService = _NoOpGemmaService();

      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          chatBackgroundServiceProvider.overrideWithValue(
            _NoOpBackgroundService(),
          ),
          activeServerProvider.overrideWith(
            () => _FixedActiveServerNotifier(_makeOnDeviceServer()),
          ),
          onDeviceModelsProvider.overrideWithValue([mlxModel, ggufModel]),
          onDeviceMlxServiceProvider.overrideWithValue(mlxService),
          onDeviceLlamaServiceProvider.overrideWithValue(llamaService),
          onDeviceGemmaServiceProvider.overrideWithValue(gemmaService),
        ],
      );

      final notifier = container.read(onDeviceEngineProvider.notifier);
      await notifier.loadModel(mlxModel.id, PreferredBackend.gpu);
      expect(
        container.read(onDeviceEngineProvider).status,
        OnDeviceEngineStatus.loaded,
      );
      expect(container.read(onDeviceEngineProvider).loadedModelId, mlxModel.id);

      final switchFuture = notifier.loadModel(
        ggufModel.id,
        PreferredBackend.gpu,
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(events, ['mlx:load', 'mlx:unload-start']);

      unloadCompleter.complete();
      await switchFuture;

      expect(events, [
        'mlx:load',
        'mlx:unload-start',
        'mlx:unload-done',
        'llama:load',
      ]);
      expect(
        container.read(onDeviceEngineProvider).status,
        OnDeviceEngineStatus.loaded,
      );
      expect(
        container.read(onDeviceEngineProvider).loadedModelId,
        ggufModel.id,
      );
    });
  });
}

class _FixedActiveServerNotifier extends ActiveServerNotifier {
  _FixedActiveServerNotifier(this._server);

  final Server _server;

  @override
  Server? build() => _server;
}

class _FixedEngineNotifier extends OnDeviceEngineNotifier {
  _FixedEngineNotifier(this._initial);

  final OnDeviceEngineState _initial;

  @override
  OnDeviceEngineState build() => _initial;
}

class _NoOpBackgroundService extends ChatBackgroundService {
  _NoOpBackgroundService() : super(supportedPlatform: false);

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}

class _NoOpGemmaService extends OnDeviceGemmaService {
  @override
  String? get restoredActiveModelName => null;

  @override
  Future<void> unloadModel() async {}
}

class _OrderTrackingMlxService extends OnDeviceMlxService {
  _OrderTrackingMlxService({required this.events, required this.unloadGate})
    : super(
        Dio(),
        nativeInferenceAvailable: true,
        isApplePlatform: true,
        llmManagerFactory: () => AppleMlxLlmManager(),
      );

  final List<String> events;
  final Future<void> unloadGate;
  bool _loaded = false;

  @override
  Future<bool> isModelInstalled(String modelId) async => true;

  @override
  Future<void> loadModel(OnDeviceModel model) async {
    _loaded = true;
    events.add('mlx:load');
  }

  @override
  Future<void> unloadModel() async {
    if (!_loaded) return;
    _loaded = false;
    events.add('mlx:unload-start');
    await unloadGate;
    events.add('mlx:unload-done');
  }
}

class _OrderTrackingLlamaService extends OnDeviceLlamaService {
  _OrderTrackingLlamaService({required this.events});

  final List<String> events;

  @override
  Future<void> loadModel(
    OnDeviceModel model, {
    int contextLength = 4096,
    bool useGpu = false,
  }) async {
    events.add('llama:load');
  }

  @override
  Future<void> unloadModel() async {}
}
