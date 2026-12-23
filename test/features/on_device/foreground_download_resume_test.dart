import 'dart:async';
import 'dart:convert';

import 'package:flutter_edge_ai/flutter_edge_ai.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/on_device/data/models/download_progress_info.dart';
import 'package:localmind/features/on_device/data/models/download_status.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/on_device/data/on_device_mlx_service.dart';
import 'package:localmind/features/on_device/providers/foreground_download_providers.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _id = 'qwen3-0.6b';

class _Gemma implements OnDeviceGemmaService {
  final completer = Completer<void>();
  int installs = 0;
  void Function(int)? onProgress;

  @override
  Future<void> installModel(
    OnDeviceModel model, {
    void Function(int)? onProgress,
    String? token,
    CancelToken? cancelToken,
  }) {
    installs++;
    this.onProgress = onProgress;
    return completer.future;
  }

  @override
  Future<List<String>> getInstalledModelIds() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Mlx implements OnDeviceMlxService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ProviderContainer> _container(_Gemma gemma) async {
  SharedPreferences.setMockInitialValues({
    'model_downloads_state': jsonEncode({
      _id: const DownloadProgressInfo(
        modelId: _id,
        status: DownloadStatus.running,
        progress: 0.4,
        receivedBytes: 400,
        totalBytes: 1000,
      ).toJson(),
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      onDeviceModelsProvider.overrideWith((ref) => OnDeviceModel.curatedModels),
      onDeviceGemmaServiceProvider.overrideWithValue(gemma),
      onDeviceMlxServiceProvider.overrideWithValue(_Mlx()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resume after restart starts the curated transfer again', () async {
    final gemma = _Gemma();
    final container = await _container(gemma);
    final notifier = container.read(
      foregroundDownloadNotifierProvider.notifier,
    );
    DownloadProgressInfo info() =>
        container.read(foregroundDownloadNotifierProvider)[_id]!;
    expect(info().status, DownloadStatus.paused);

    final resumed = notifier.resumeDownload(_id);
    await pumpEventQueue();

    expect(gemma.installs, 1);
    expect(info().status, DownloadStatus.running);
    expect(info().progress, 0.4);
    expect(info().receivedBytes, 400);

    // A second resume joins the running transfer and progress keeps flowing.
    final again = notifier.resumeDownload(_id);
    gemma.onProgress!(60);
    expect(gemma.installs, 1);
    expect(info().progress, 0.6);

    gemma.completer.complete();
    await Future.wait([resumed, again]);
    expect(info().status, DownloadStatus.complete);
  });
}
