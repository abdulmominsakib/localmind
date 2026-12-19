import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/utils/hugging_face_url.dart';
import 'download_task_gateway.dart';
import 'imported_model_artifact.dart';

/// Keeps Hugging Face account credentials out of native download tasks.
class ImportedModelTransfer {
  ImportedModelTransfer(
    Dio dio,
    this._gateway, {
    this.wifiOnly,
    this.currentToken,
  }) : _dio = dio.clone(interceptors: Interceptors());

  final Dio _dio;
  final DownloadTaskGateway _gateway;
  final bool Function()? wifiOnly;
  final String? Function()? currentToken;
  final _requests = <String, CancelToken>{};

  // With a running notification, priority zero selects JobScheduler's
  // user-initiated transfer on Android 14+. Avoid expedited WorkManager
  // jobs (short timeout) on older phones.
  static int priorityForAndroidSdk(int sdk) => sdk >= 34 ? 0 : 5;

  static Future<int> _downloadPriority() async {
    if (!Platform.isAndroid) return 5;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return priorityForAndroidSdk(info.version.sdkInt);
    } catch (_) {
      return 5;
    }
  }

  Future<DownloadTask> prepare({
    required String id,
    required String sourceUrl,
    required String filename,
    required String directory,
    required String group,
    required String displayName,
    required String? token,
    String? targetRevision,
    String? installedPath,
  }) async {
    final existing = await _gateway.taskForId(id);
    if (existing is DownloadTask) {
      final artifact = ImportedModelArtifact.fromTask(existing);
      if (artifact != null &&
          artifact.matchesSource(sourceUrl) &&
          (targetRevision == null || artifact.revision == targetRevision) &&
          existing.filename !=
              (installedPath == null ? null : p.basename(installedPath)) &&
          existing.directory == directory &&
          existing.baseDirectory == BaseDirectory.applicationSupport &&
          existing.group == group) {
        return existing;
      }
      await _gateway.cancelTaskWithId(id);
      await _gateway.deleteRecord(id);
    }

    _checkToken(token);
    final artifact = await ImportedModelArtifact.resolve(
      _dio,
      sourceUrl,
      token: token,
      targetRevision: targetRevision,
    );
    return DownloadTask(
      taskId: id,
      url: artifact.url.toString(),
      filename: filename,
      directory: directory,
      baseDirectory: BaseDirectory.applicationSupport,
      metaData: artifact.digest ?? '',
      priority: await _downloadPriority(),
      allowPause: true,
      retries: 3,
      updates: Updates.statusAndProgress,
      group: group,
      displayName: displayName,
    );
  }

  void _checkToken(String? token) {
    if (token != null &&
        token.isNotEmpty &&
        currentToken != null &&
        currentToken!() != token) {
      throw const HttpException(
        'Hugging Face download canceled because its token changed.',
      );
    }
  }

  void cancelAuthenticatedTransfers() {
    for (final request in _requests.values) {
      request.cancel(TaskStatus.canceled);
    }
  }

  bool stop(String modelId, TaskStatus status) {
    var stopped = false;
    for (final id in [modelId, '$modelId-update']) {
      final request = _requests[id];
      if (request == null || request.isCancelled) continue;
      request.cancel(status);
      stopped = true;
    }
    return stopped;
  }

  Future<TaskStatusUpdate> download(
    DownloadTask task, {
    required String? token,
    void Function(double)? onProgress,
  }) async {
    if (token == null || token.isEmpty) {
      return _gateway.download(task, onProgress: onProgress);
    }

    _checkToken(token);
    final cancel = CancelToken();
    _requests[task.taskId] = cancel;
    StreamSubscription<List<ConnectivityResult>>? networkChanges;
    File? partial;
    try {
      final url = canonicalizeHuggingFaceUrl(task.url);
      final public = await _dio.headUri<void>(
        url,
        options: Options(followRedirects: false, validateStatus: (_) => true),
        cancelToken: cancel,
      );
      final publicStatus = public.statusCode ?? 0;
      if (cancel.isCancelled) throw cancel.cancelError!;
      if (publicStatus >= 200 && publicStatus < 400) {
        _requests.remove(task.taskId);
        return _gateway.download(task, onProgress: onProgress);
      }

      bool canDownload(List<ConnectivityResult> connections) =>
          wifiOnly?.call() != true ||
          connections.contains(ConnectivityResult.wifi) ||
          connections.contains(ConnectivityResult.ethernet);

      final connectivity = Connectivity();
      List<ConnectivityResult> connections = const [];
      if (wifiOnly != null) {
        connections = await connectivity.checkConnectivity();
        if (!canDownload(connections)) {
          return TaskStatusUpdate(
            task,
            TaskStatus.failed,
            TaskException('Connect to Wi-Fi to download this model.'),
          );
        }
        networkChanges = connectivity.onConnectivityChanged.listen((results) {
          connections = results;
          if (!canDownload(results)) cancel.cancel(TaskStatus.failed);
        });
      }

      final destination = File(await task.filePath());
      await destination.parent.create(recursive: true);
      partial = File('${destination.path}.authenticated-part');
      final response = await _open(url, token, cancel);
      final length = int.tryParse(
        response.headers.value(HttpHeaders.contentLengthHeader) ?? '',
      );
      var received = 0;
      var percentReported = 0;
      final sink = partial.openWrite();
      try {
        await sink.addStream(
          response.data!.stream.map((chunk) {
            if (!canDownload(connections)) cancel.cancel(TaskStatus.failed);
            if (cancel.isCancelled) throw cancel.cancelError!;
            received += chunk.length;
            if (length != null && length > 0) {
              final percent = received * 100 ~/ length;
              if (percent > percentReported) {
                percentReported = percent;
                onProgress?.call(received / length);
              }
            }
            return chunk;
          }),
        );
      } finally {
        await sink.close();
      }
      if (cancel.isCancelled) throw cancel.cancelError!;
      await partial.rename(destination.path);
      return TaskStatusUpdate(task, TaskStatus.complete);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final reason = cancel.cancelError?.error;
      if (reason is TaskStatus) {
        return TaskStatusUpdate(
          task,
          reason,
          reason == TaskStatus.failed
              ? TaskException('Wi-Fi disconnected during the model download.')
              : null,
        );
      }
      return TaskStatusUpdate(
        task,
        TaskStatus.failed,
        status == null
            ? TaskException('Hugging Face download failed.')
            : TaskHttpException(
                'Hugging Face download failed (HTTP $status).',
                status,
              ),
      );
    } on HttpException catch (error) {
      return TaskStatusUpdate(
        task,
        TaskStatus.failed,
        TaskException(error.message),
      );
    } finally {
      if (identical(_requests[task.taskId], cancel)) {
        _requests.remove(task.taskId);
      }
      await networkChanges?.cancel();
      if (partial != null) {
        try {
          if (await partial.exists()) await partial.delete();
        } on FileSystemException {
          // The next attempt will replace the staging file.
        }
      }
    }
  }

  Future<Response<ResponseBody>> _open(
    Uri source,
    String token,
    CancelToken cancel,
  ) async {
    var url = source;
    var sendToken = true;
    for (var hop = 0; hop < 6; hop++) {
      final response = await _dio.getUri<ResponseBody>(
        url,
        options: Options(
          responseType: ResponseType.stream,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 400,
          headers: {
            if (sendToken) HttpHeaders.authorizationHeader: 'Bearer $token',
          },
        ),
        cancelToken: cancel,
      );
      if (response.statusCode! < 300) return response;

      await response.data?.stream.listen(null).cancel();
      final location = response.headers.value(HttpHeaders.locationHeader);
      final redirect = location == null ? null : url.resolve(location);
      if (redirect == null ||
          redirect.scheme != 'https' ||
          redirect.host.isEmpty ||
          redirect.userInfo.isNotEmpty) {
        throw const HttpException('Hugging Face returned an invalid redirect.');
      }
      sendToken = sendToken && redirect.origin == source.origin;
      url = redirect;
    }
    throw const HttpException('Hugging Face returned too many redirects.');
  }
}
