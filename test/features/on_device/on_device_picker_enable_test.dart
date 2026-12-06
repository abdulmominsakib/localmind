import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' as gemma;
import 'package:flutter_edge_ai_builtin_ai/flutter_edge_ai_builtin_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/device/device_memory_service.dart';
import 'package:localmind/core/providers/device_info_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/on_device/components/on_device_picker_section.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/on_device/data/on_device_mlx_service.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression for a Play review: "it recommended Gemini … I clicked
/// 'enable' and nothing happened". The word "Enable" was plain text beside a
/// tiny icon button, and a failed enable reset the row without any message.
void main() {
  Future<_FailingGemmaService> pumpPicker(WidgetTester tester) async {
    final gemmaService = _FailingGemmaService();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          onDeviceModelsProvider.overrideWithValue([
            OnDeviceModel.geminiNanoBuiltIn,
          ]),
          onDeviceGemmaServiceProvider.overrideWithValue(gemmaService),
          onDeviceMlxServiceProvider.overrideWithValue(
            OnDeviceMlxService(Dio(), nativeInferenceAvailable: false),
          ),
          downloadedModelsProvider.overrideWith((ref) async => <String>{}),
          builtInAiAvailabilityProvider.overrideWith(
            (ref) async => BuiltInAiAvailability.downloadable,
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
    return gemmaService;
  }

  testWidgets('tapping the Enable label starts enabling the built-in model', (
    tester,
  ) async {
    final gemmaService = await pumpPicker(tester);

    await tester.tap(find.text('Enable'));
    await tester.pumpAndSettle();

    expect(gemmaService.installAttempts, [OnDeviceModel.geminiNanoBuiltIn.id]);
  });

  testWidgets('tapping the row of a model that is not installed enables it', (
    tester,
  ) async {
    final gemmaService = await pumpPicker(tester);

    await tester.tap(find.text(OnDeviceModel.geminiNanoBuiltIn.name));
    await tester.pumpAndSettle();

    expect(gemmaService.installAttempts, [OnDeviceModel.geminiNanoBuiltIn.id]);
  });

  testWidgets('a failed enable tells the user why instead of doing nothing', (
    tester,
  ) async {
    await pumpPicker(tester);

    await tester.tap(find.text('Enable'));
    await tester.pumpAndSettle();

    // Shown on the row and in a snackbar.
    expect(
      find.text('Built-in AI is not supported on this device.'),
      findsNWidgets(2),
    );
  });
}

class _FailingGemmaService extends OnDeviceGemmaService {
  final installAttempts = <String>[];

  @override
  String? get restoredActiveModelName => null;

  @override
  Future<void> installModel(
    OnDeviceModel model, {
    void Function(int)? onProgress,
    String? token,
    gemma.CancelToken? cancelToken,
  }) async {
    installAttempts.add(model.id);
    throw BuiltInAiUnavailableException(
      BuiltInAiAvailability.unavailableOther,
      'AICore did not become ready',
    );
  }
}
