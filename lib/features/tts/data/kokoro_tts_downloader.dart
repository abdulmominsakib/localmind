import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/services/screen_awake.dart';

import 'kokoro_tts_model.dart';
import 'model_downloader.dart';
import 'sherpa_bundle_downloader.dart';

class KokoroTtsDownloader {
  final Dio _dio;
  final ModelDownloader _baseDownloader;
  CancelToken? _cancelToken;

  KokoroTtsDownloader() : _dio = Dio(), _baseDownloader = ModelDownloader();

  Future<Directory> _getEngineDir() async {
    final ttsDir = await _baseDownloader.getTtsDir();
    final dir = Directory('${ttsDir.path}/kokoro');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _getBundleDir() async {
    final engineDir = await _getEngineDir();
    return Directory('${engineDir.path}/${KokoroTtsModel.bundleDirName}');
  }

  Future<bool> isDownloaded() async {
    final dir = await _getBundleDir();
    return isBundleComplete(dir);
  }

  /// Whether [bundleDir] holds every file the Kokoro engine needs.
  static Future<bool> isBundleComplete(Directory bundleDir) async {
    final base = bundleDir.path;
    return await File('$base/${KokoroTtsModel.modelFileName}').exists() &&
        await File('$base/${KokoroTtsModel.voicesFileName}').exists() &&
        await File('$base/${KokoroTtsModel.tokensFileName}').exists() &&
        await Directory('$base/${KokoroTtsModel.dataDirName}').exists();
  }

  Stream<KokoroTtsFileProgress> downloadModel() {
    return Stream<KokoroTtsFileProgress>.multi((controller) async {
      final cancelToken = CancelToken();
      _cancelToken = cancelToken;
      final engineDir = await _getEngineDir();
      ScreenAwake.shared.acquire();

      try {
        final tempDir = await getTemporaryDirectory();
        final fileName = '${KokoroTtsModel.bundleDirName}.tar.bz2';
        final archiveFile = File('${tempDir.path}/$fileName');

        controller.add(
          KokoroTtsFileProgress(
            fileName: fileName,
            receivedBytes: 0,
            totalBytes: KokoroTtsModel.totalSizeBytes,
            isComplete: false,
          ),
        );

        await _dio.download(
          KokoroTtsModel.tarballUrl,
          archiveFile.path,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            controller.add(
              KokoroTtsFileProgress(
                fileName: fileName,
                receivedBytes: received,
                totalBytes: total > 0 ? total : KokoroTtsModel.totalSizeBytes,
                isComplete: false,
              ),
            );
          },
        );

        if (cancelToken.isCancelled) {
          return;
        }

        await extractTarBz2(
          archivePath: archiveFile.path,
          targetDir: engineDir,
        );

        if (await archiveFile.exists()) {
          await archiveFile.delete();
        }

        controller.add(
          KokoroTtsFileProgress(
            fileName: fileName,
            receivedBytes: KokoroTtsModel.totalSizeBytes,
            totalBytes: KokoroTtsModel.totalSizeBytes,
            isComplete: true,
          ),
        );
      } catch (e, st) {
        if (e is DioException && CancelToken.isCancel(e)) {
          // Ignore user cancellations.
        } else {
          controller.addError(e, st);
        }
      } finally {
        _cancelToken = null;
        ScreenAwake.shared.release();
        await controller.close();
      }
    });
  }

  void cancelDownload() {
    _cancelToken?.cancel('User cancelled');
    _cancelToken = null;
  }

  Future<void> deleteModel() async {
    await deleteDirectoryIfExists(await _getBundleDir());
  }

  Future<String?> _existingFilePath(String name) async {
    final dir = await _getBundleDir();
    final file = File('${dir.path}/$name');
    if (await file.exists()) return file.path;
    return null;
  }

  Future<String?> getModelPath() =>
      _existingFilePath(KokoroTtsModel.modelFileName);

  Future<String?> getVoicesPath() =>
      _existingFilePath(KokoroTtsModel.voicesFileName);

  Future<String?> getTokensPath() =>
      _existingFilePath(KokoroTtsModel.tokensFileName);

  Future<Directory> getDataDir() async {
    return Directory(
      '${(await _getBundleDir()).path}/${KokoroTtsModel.dataDirName}',
    );
  }
}
