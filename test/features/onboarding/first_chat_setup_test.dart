import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' show PreferredBackend;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localmind/bootstrap/first_chat_setup.dart';
import 'package:localmind/core/device/device_memory_service.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/device_info_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/on_device/data/models/download_progress_info.dart';
import 'package:localmind/features/on_device/data/models/download_status.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/providers/foreground_download_providers.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/onboarding/screens/onboarding_model_download_screen.dart';
import 'package:localmind/features/onboarding/screens/onboarding_server_type_screen.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _id = 'qwen3-0.6b';

class _Downloads extends ForegroundDownloadNotifier {
  Completer<void> completer = Completer<void>();
  final installed = <String>{};
  int starts = 0;
  int cancels = 0;
  bool fail = false;

  @override
  Map<String, DownloadProgressInfo> build() => {};

  @override
  Future<String?> startDownload(String modelId) async {
    starts++;
    state = {
      modelId: DownloadProgressInfo(
        modelId: modelId,
        status: DownloadStatus.running,
        progress: 0.4,
      ),
    };
    await completer.future;
    if (!fail) {
      installed.add(modelId);
      ref.invalidate(downloadedModelsProvider);
    }
    state = {
      modelId: DownloadProgressInfo(
        modelId: modelId,
        status: fail ? DownloadStatus.failed : DownloadStatus.complete,
      ),
    };
    return null;
  }

  @override
  Future<void> cancelDownload(String modelId) async {
    cancels++;
    state = {};
  }
}

class _Engine extends OnDeviceEngineNotifier {
  bool fail = false;
  Completer<void>? gate;
  int loads = 0;
  int unloads = 0;

  @override
  OnDeviceEngineState build() => const OnDeviceEngineState();

  @override
  Future<void> loadModel(String modelId, PreferredBackend backend) async {
    loads++;
    await gate?.future;
    state = fail
        ? const OnDeviceEngineState(
            status: OnDeviceEngineStatus.error,
            error: 'Load failed',
          )
        : OnDeviceEngineState(
            status: OnDeviceEngineStatus.loaded,
            loadedModelId: modelId,
          );
  }

  @override
  Future<void> unloadModel() async {
    unloads++;
    state = const OnDeviceEngineState();
  }
}

class _Servers extends ServersNotifier {
  @override
  Future<List<Server>> build() async => [
    Server(
      id: onDeviceServerId,
      name: 'On-Device',
      type: ServerType.onDevice,
      host: '',
      port: 0,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
      status: ConnectionStatus.connected,
    ),
  ];

  @override
  Future<void> setDefault(String? serverId) async {
    expect(serverId, onDeviceServerId);
  }
}

Future<ProviderContainer> _launch(
  WidgetTester tester,
  _Downloads downloads, {
  bool failLoad = false,
  _Engine? engine,
}) async {
  // The download slideshow animates forever; keep pumpAndSettle usable.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      serversProvider.overrideWith(_Servers.new),
      onDeviceModelsProvider.overrideWith((ref) => OnDeviceModel.curatedModels),
      onDeviceEngineProvider.overrideWith(
        () => (engine ?? _Engine())..fail = failLoad,
      ),
      availableModelsProvider(onDeviceServerId).overrideWith(
        (ref) async => [
          ModelInfo(
            id: _id,
            name: 'Qwen',
            serverId: onDeviceServerId,
            serverType: ServerType.onDevice,
          ),
        ],
      ),
      downloadedModelsProvider.overrideWith(
        (ref) async => {...downloads.installed},
      ),
      foregroundDownloadNotifierProvider.overrideWith(() => downloads),
      deviceMemoryProvider.overrideWith(
        (ref) async => const DeviceMemoryInfo(
          totalMemoryMb: 4096,
          availableMemoryMb: 2600,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingServerTypeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingModelDownload,
        builder: (_, _) => OnboardingModelDownloadScreen(
          onReady: container.read(firstChatSetupProvider).activate,
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const Scaffold(body: Text('Chat home')),
      ),
      GoRoute(
        path: AppRoutes.onboardingSetup,
        builder: (_, state) => Scaffold(body: Text('Provider ${state.extra}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Accepts the loaded model, which is what completes setup.
Future<void> _tryChatting(
  WidgetTester tester,
  ProviderContainer container,
) async {
  expect(find.text('Qwen 3 0.6B is ready'), findsOneWidget);
  expect(container.read(settingsProvider).hasCompletedOnboarding, isFalse);
  expect(find.text('Chat home'), findsNothing);
  await _tap(tester, 'Try Chatting');
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  test('background downloads default on and progress themes have contrast', () {
    expect(AppSettings().allowBackgroundDownloads, isTrue);
    expect(AppSettings.fromMap(const {}).allowBackgroundDownloads, isTrue);
    expect(
      AppTheme.lightTheme.progressIndicatorTheme.linearTrackColor,
      isNotNull,
    );
    expect(
      AppTheme.lightTheme.progressIndicatorTheme.linearTrackColor,
      isNot(AppTheme.lightTheme.progressIndicatorTheme.color),
    );
    expect(
      AppTheme.darkTheme.progressIndicatorTheme.linearTrackColor,
      isNotNull,
    );
    expect(
      AppTheme.darkTheme.progressIndicatorTheme.linearTrackColor,
      isNot(AppTheme.darkTheme.progressIndicatorTheme.color),
    );
    expect(
      AppTheme.claudeTheme.progressIndicatorTheme.linearTrackColor,
      isNotNull,
    );
    expect(
      AppTheme.claudeTheme.progressIndicatorTheme.linearTrackColor,
      isNot(AppTheme.claudeTheme.progressIndicatorTheme.color),
    );
  });

  test('recommendations use installed models, support and RAM limits', () {
    final models = [
      OnDeviceModel.geminiNanoBuiltIn,
      ...OnDeviceModel.curatedModels,
    ];
    expect(OnDeviceModel.starter(models, {}, 4096)?.id, _id);
    expect(
      OnDeviceModel.starter(models, {'gemini-nano'}, 4096)?.isBuiltIn,
      isTrue,
    );
    expect(
      OnDeviceModel.starter(models, {'gemma3-270m-it'}, 4096)?.id,
      'gemma3-270m-it',
    );
    expect(
      OnDeviceModel.starter(models, {}, 1024)?.minRamMb,
      lessThanOrEqualTo(1024),
    );
    expect(OnDeviceModel.starter(models, {}, 128), isNull);
    expect(
      OnDeviceModel.starter(
        models.where((m) => m.requiresHuggingFaceToken || m.isBuiltIn).toList(),
        {},
        16384,
      ),
      isNull,
    );
  });

  testWidgets('browse keeps import available and Back returns to the starter', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester, _Downloads());
    await _tap(tester, 'On this device');
    await _tap(tester, 'Browse all models');
    expect(find.text('Import from device'), findsOneWidget);
    expect(find.text('Total RAM'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Download & chat'), findsOneWidget);
  });

  testWidgets('one download selects a loaded model and goes directly to chat', (
    tester,
  ) async {
    final downloads = _Downloads();
    final container = await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    expect(find.text('Qwen 3 0.6B'), findsOneWidget);
    expect(find.text('586 MB'), findsOneWidget);
    expect(find.text('Private & offline'), findsNothing);
    await _tap(tester, 'Download & chat');
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Private & offline'), findsOneWidget);
    expect(
      tester
          .widgetList<Scaffold>(find.byType(Scaffold))
          .any((s) => s.extendBodyBehindAppBar),
      isTrue,
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(0.4, 0.001));
    expect(bar.backgroundColor, isNotNull);
    expect(
      bar.backgroundColor,
      isNot((bar.valueColor as AlwaysStoppedAnimation<Color>?)?.value),
    );
    await tester.fling(find.byType(PageView), const Offset(-450, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Desktop or cloud anytime'), findsOneWidget);
    downloads.completer.complete();
    await tester.pumpAndSettle();
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
    expect(container.read(settingsProvider).hasCompletedOnboarding, isTrue);
    expect(container.read(settingsProvider).hasAskedForNotifications, isFalse);
    expect(container.read(activeChatTargetProvider).effectiveModelId, _id);
    expect(container.read(selectedModelProvider)?.id, _id);
    expect(downloads.starts, 1);
  });

  testWidgets('installed model can be started without a download', (
    tester,
  ) async {
    final downloads = _Downloads()..installed.add(_id);
    final container = await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Start chatting');
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
    expect(downloads.starts, 0);
  });

  for (final action in ['Cancel', 'Browse all models', 'failure']) {
    testWidgets('a late download after $action cannot open chat', (
      tester,
    ) async {
      final downloads = _Downloads()..fail = action == 'failure';
      final container = await _launch(tester, downloads);
      await _tap(tester, 'On this device');
      await _tap(tester, 'Download & chat');
      if (!downloads.fail) await _tap(tester, action);
      downloads.completer.complete();
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).hasCompletedOnboarding, isFalse);
      expect(find.text('Chat home'), findsNothing);
      if (downloads.fail) expect(find.text('Retry'), findsOneWidget);
    });
  }

  testWidgets('a double tap starts only one download', (tester) async {
    final downloads = _Downloads();
    await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    await tester.tap(find.text('Download & chat'));
    await tester.tap(find.text('Download & chat'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(downloads.starts, 1);
  });

  for (final detour in ['Back', 'Browse all models']) {
    testWidgets('returning to the tour after $detour still opens chat', (
      tester,
    ) async {
      final downloads = _Downloads();
      final container = await _launch(tester, downloads);
      await _tap(tester, 'On this device');
      await _tap(tester, 'Download & chat');
      if (detour == 'Back') {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await _tap(tester, 'On this device');
      } else {
        await _tap(tester, detour);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
      downloads.completer.complete();
      await tester.pumpAndSettle();
      await _tryChatting(tester, container);
      expect(find.text('Chat home'), findsOneWidget);
      expect(container.read(selectedModelProvider)?.id, _id);
      expect(downloads.starts, 1);
    });
  }

  testWidgets('waiting out a download that already finished opens chat', (
    tester,
  ) async {
    final downloads = _Downloads();
    final container = await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Download & chat');
    await _tap(tester, 'Skip');
    downloads.completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Chat home'), findsNothing);
    await _tap(tester, 'Wait');
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
  });

  testWidgets('waiting on an unfinished download keeps the tour', (
    tester,
  ) async {
    final downloads = _Downloads();
    final container = await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Download & chat');
    await _tap(tester, 'Skip');
    await _tap(tester, 'Wait');
    expect(find.text('Chat home'), findsNothing);
    downloads.completer.complete();
    await tester.pumpAndSettle();
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
  });

  testWidgets('retry clears failed transfer before starting again', (
    tester,
  ) async {
    final downloads = _Downloads()..fail = true;
    final container = await _launch(tester, downloads);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Download & chat');
    downloads.completer.complete();
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(downloads.cancels, 0);

    downloads
      ..fail = false
      ..completer = Completer<void>();
    await _tap(tester, 'Retry');
    expect(downloads.cancels, 1);
    expect(downloads.starts, 2);

    downloads.completer.complete();
    await tester.pumpAndSettle();
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
    expect(container.read(settingsProvider).hasCompletedOnboarding, isTrue);
    expect(container.read(selectedModelProvider)?.id, _id);
  });

  testWidgets('engine failure leaves model choice available', (tester) async {
    final downloads = _Downloads()..installed.add(_id);
    final container = await _launch(tester, downloads, failLoad: true);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Start chatting');
    expect(find.textContaining('Load failed'), findsOneWidget);
    expect(find.text('Try Chatting'), findsNothing);
    // Back on the view the model was picked from.
    expect(find.text('Start chatting'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(container.read(settingsProvider).hasCompletedOnboarding, isFalse);
    expect(container.read(selectedModelProvider), isNull);
  });

  testWidgets('mounting warns about slow devices and cannot be left', (
    tester,
  ) async {
    final downloads = _Downloads()..installed.add(_id);
    final engine = _Engine()..gate = Completer<void>();
    final container = await _launch(tester, downloads, engine: engine);
    await _tap(tester, 'On this device');
    await tester.tap(find.text('Start chatting'));
    await tester.tap(find.text('Start chatting'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Mounting Qwen 3 0.6B'), findsOneWidget);
    expect(find.textContaining('Loading the model into memory'), findsOne);
    expect(find.textContaining('low-end devices'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    ShadButton primary() =>
        tester.widget(find.widgetWithText(ShadButton, 'Try Chatting'));
    TextButton unload() =>
        tester.widget(find.widgetWithText(TextButton, 'Unload'));
    expect(primary().enabled, isFalse);
    expect(unload().onPressed, isNull);
    final back = find.ancestor(
      of: find.byTooltip('Back'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(back).onPressed, isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Mounting Qwen 3 0.6B'), findsOneWidget);
    expect(engine.loads, 1);

    engine.gate!.complete();
    await tester.pumpAndSettle();
    expect(primary().enabled, isTrue);
    expect(unload().onPressed, isNotNull);
    expect(find.textContaining('low-end devices'), findsOneWidget);
    await _tryChatting(tester, container);
    expect(find.text('Chat home'), findsOneWidget);
    expect(engine.loads, 1);
  });

  testWidgets('unload frees the model and offers the whole catalog', (
    tester,
  ) async {
    final downloads = _Downloads()..installed.add(_id);
    final engine = _Engine();
    final container = await _launch(tester, downloads, engine: engine);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Start chatting');
    await _tap(tester, 'Unload');

    expect(engine.unloads, 1);
    expect(find.text('Import from device'), findsOneWidget);
    expect(find.text('Total RAM'), findsOneWidget);
    expect(container.read(settingsProvider).hasCompletedOnboarding, isFalse);
    expect(container.read(selectedModelProvider), isNull);
  });

  testWidgets('Back from a ready model keeps it loaded', (tester) async {
    final downloads = _Downloads()..installed.add(_id);
    final engine = _Engine();
    final container = await _launch(tester, downloads, engine: engine);
    await _tap(tester, 'On this device');
    await _tap(tester, 'Start chatting');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Start chatting'), findsOneWidget);
    expect(engine.unloads, 0);
    expect(container.read(settingsProvider).hasCompletedOnboarding, isFalse);
    await _tap(tester, 'Start chatting');
    await _tryChatting(tester, container);
    expect(engine.loads, 1);
  });

  testWidgets(
    'cloud choices still include every provider and custom endpoints',
    (tester) async {
      await _launch(tester, _Downloads());
      await _tap(tester, 'With a cloud provider');
      for (final label in [
        'OpenRouter',
        'Requesty',
        'Ollama Cloud',
        'Standard Compute',
        'QuickSilver Pro',
        'OpenAI Compatible',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await _tap(tester, 'Requesty');
      expect(find.text('Provider ServerType.requesty'), findsOneWidget);
    },
  );

  testWidgets('explore works without an active model on a small phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = await _launch(tester, _Downloads());
    await _tap(tester, 'Explore first');
    expect(container.read(settingsProvider).hasCompletedOnboarding, isTrue);
    expect(container.read(selectedModelProvider), isNull);
    expect(find.text('Chat home'), findsOneWidget);
  });
}
