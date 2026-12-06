import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/device/device_memory_service.dart';
import 'package:localmind/core/providers/device_info_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/on_device/views/model_manager_screen.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('model manager shows Import GGUF and imported model actions', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final importedModel = OnDeviceModel(
        id: 'gguf-widget',
        name: 'Widget GGUF',
        huggingFaceUrl: '',
        fileSizeBytes: 4096,
        license: 'Local file',
        description: 'Imported GGUF model for local llama.cpp inference.',
        minRamMb: 2048,
        parameterLabel: 'GGUF',
        bestFor: 'Local GGUF inference',
        languagesLabel: 'Local',
        backendNote: 'llama.cpp',
        isCpuOnly: true,
        runtime: OnDeviceModelRuntime.llamaCpp,
        format: OnDeviceModelFormat.gguf,
        localPath: '/tmp/widget.gguf',
        importedAt: DateTime.utc(2026, 6, 21),
        isImported: true,
        importedSource: OnDeviceImportedSource.localFile,
      );

      await _pumpModelManager(
        tester,
        models: [...OnDeviceModel.curatedModels, importedModel],
        downloadedModelIds: {'gguf-widget'},
      );

      expect(find.text('Search models'), findsWidgets);
      expect(find.text('On-Device Models'), findsWidgets);

      await tester.scrollUntilVisible(find.text('Widget GGUF'), 400);
      await tester.pump();
      expect(find.text('Local file'), findsWidgets);
      expect(find.text('GGUF'), findsWidgets);
      expect(find.text('llama.cpp'), findsWidgets);
      expect(find.text('Load'), findsWidgets);
      expect(find.text('Delete'), findsWidgets);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'model import shows a snackbar when the picker throws unknown_path',
    (tester) async {
      const channel = MethodChannel('miguelruivo.flutter.plugins.filepicker');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(
          code: 'unknown_path',
          message: 'Failed to retrieve path.',
        );
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await _pumpModelManager(tester, models: OnDeviceModel.curatedModels);

      final importButton = find.text('Import from device').first;
      await tester.ensureVisible(importButton);
      await tester.tap(importButton);
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(SnackBar, 'Failed to retrieve path.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'importing from device dismisses the spinner when the screen sits in a '
    'nested shell navigator (#157)',
    (tester) async {
      const channel = MethodChannel('miguelruivo.flutter.plugins.filepicker');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        return [
          {'name': 'first.gguf', 'path': '/tmp/first.gguf', 'size': 4096},
        ];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final importGate = Completer<void>();
      await _pumpModelManager(
        tester,
        models: OnDeviceModel.curatedModels,
        importedGgufNotifier: () => _FakeImportedGgufModelsNotifier(importGate),
        inShellNavigator: true,
      );

      final importButton = find.text('Import from device').last;
      await tester.ensureVisible(importButton);
      await tester.tap(importButton);
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      importGate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      // The shell page must survive: the old code popped it instead of the
      // root-navigator spinner, leaving a dark barrier over an empty shell.
      expect(find.byType(OnDeviceModelManagerScreen), findsOneWidget);
      expect(find.textContaining('first.gguf'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'importing from device still finishes when the screen is unmounted while '
    'the picker is open (#161)',
    (tester) async {
      const channel = MethodChannel('miguelruivo.flutter.plugins.filepicker');
      final pickerGate = Completer<void>();
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        await pickerGate.future;
        return [
          {'name': 'first.gguf', 'path': '/tmp/first.gguf', 'size': 4096},
        ];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final importGate = Completer<void>()..complete();
      final shellKey = GlobalKey<NavigatorState>();
      await _pumpModelManager(
        tester,
        models: OnDeviceModel.curatedModels,
        importedGgufNotifier: () => _FakeImportedGgufModelsNotifier(importGate),
        inShellNavigator: true,
        shellNavigatorKey: shellKey,
      );

      final importButton = find.text('Import from device').last;
      await tester.ensureVisible(importButton);
      await tester.tap(importButton);
      await tester.pump();

      // Android can rebuild the screen while the picker activity is in front;
      // the old code then called showDialog with the dead context.
      shellKey.currentState!.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnDeviceModelManagerScreen), findsNothing);

      pickerGate.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('first.gguf'), findsWidgets);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Future<void> _pumpModelManager(
  WidgetTester tester, {
  required List<OnDeviceModel> models,
  Set<String> downloadedModelIds = const {},
  ImportedGgufModelsNotifier Function()? importedGgufNotifier,
  bool inShellNavigator = false,
  GlobalKey<NavigatorState>? shellNavigatorKey,
}) async {
  const screen = Scaffold(body: OnDeviceModelManagerScreen());
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        onDeviceGemmaServiceProvider.overrideWithValue(
          _FakeOnDeviceGemmaService(),
        ),
        if (importedGgufNotifier != null)
          importedGgufModelsProvider.overrideWith(importedGgufNotifier),
        onDeviceModelsProvider.overrideWith(
          (ref) => importedGgufNotifier == null
              ? models
              : [...models, ...ref.watch(importedGgufModelsProvider)],
        ),
        downloadedModelsProvider.overrideWith(
          (ref) async => downloadedModelIds,
        ),
        deviceMemoryProvider.overrideWith(
          (ref) async => const DeviceMemoryInfo(
            totalMemoryMb: 8192,
            availableMemoryMb: 8192,
          ),
        ),
      ],
      child: ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The app hosts this screen in a go_router ShellRoute, which has
          // its own Navigator below the root one.
          home: inShellNavigator
              ? Navigator(
                  key: shellNavigatorKey,
                  onGenerateRoute: (_) =>
                      MaterialPageRoute<void>(builder: (_) => screen),
                )
              : screen,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

class _FakeOnDeviceGemmaService extends OnDeviceGemmaService {
  @override
  Future<List<String>> getInstalledModelIds() async {
    return [];
  }
}

class _FakeImportedGgufModelsNotifier extends ImportedGgufModelsNotifier {
  _FakeImportedGgufModelsNotifier(this._gate);

  final Completer<void> _gate;

  @override
  List<OnDeviceModel> build() => const [];

  @override
  Future<OnDeviceModel> importModel(
    String sourcePath, {
    String? projectorPath,
  }) async {
    await _gate.future;
    final model = OnDeviceModel(
      id: 'first-gguf',
      name: 'First GGUF',
      huggingFaceUrl: '',
      fileSizeBytes: 4096,
      license: 'Local file',
      description: 'Imported GGUF model.',
      minRamMb: 2048,
      parameterLabel: 'GGUF',
      bestFor: 'Local GGUF inference',
      languagesLabel: 'Local',
      backendNote: 'llama.cpp',
      isCpuOnly: true,
      runtime: OnDeviceModelRuntime.llamaCpp,
      format: OnDeviceModelFormat.gguf,
      localPath: sourcePath,
      importedAt: DateTime.utc(2026, 11, 29),
      isImported: true,
      importedSource: OnDeviceImportedSource.localFile,
    );
    state = [...state, model];
    return model;
  }
}
