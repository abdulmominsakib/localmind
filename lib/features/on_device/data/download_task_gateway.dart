import 'package:background_downloader/background_downloader.dart';

import 'imported_model_artifact.dart';

/// Removes records created before imported downloads had a pinned identity
/// and stopped passing account credentials to native tasks.
Future<void> purgeLegacyImportedDownloads(
  FileDownloader downloader,
  PersistentStorage storage,
) async {
  final tasks = [
    ...await downloader.allTasks(allGroups: true),
    ...(await storage.retrieveAllTaskRecords()).map((entry) => entry.task),
    ...await storage.retrieveAllPausedTasks(),
    ...(await storage.retrieveAllResumeData()).map((entry) => entry.task),
  ];
  final legacyIds = tasks
      .where(
        (task) =>
            const {
              'localmind_gguf_downloads',
              'localmind_litert_downloads',
            }.contains(task.group) &&
            ImportedModelArtifact.fromTask(task) == null,
      )
      .map((task) => task.taskId)
      .toSet();
  for (final id in legacyIds) {
    await downloader.cancelTaskWithId(id);
    await storage.removePausedTask(id);
    await storage.removeResumeData(id);
    await storage.removeTaskRecord(id);
  }
}

/// Narrow facade over [FileDownloader] to enable testing repositories without
/// touching the singleton downloader.
///
/// Production default wraps the real [FileDownloader] singleton.
/// Tests may inject a fake implementation.
abstract class DownloadTaskGateway {
  Future<Task?> taskForId(String id);
  Future<List<Task>> allTasks({bool allGroups = true});
  Future<TaskRecord?> recordForId(String id);
  Future<List<TaskRecord>> allRecords({String? group});
  Future<TaskStatusUpdate> download(
    DownloadTask task, {
    void Function(double)? onProgress,
  });
  Future<bool> pause(DownloadTask task);
  Future<bool> resume(DownloadTask task);
  Future<bool> cancel(DownloadTask task);
  Future<void> cancelTaskWithId(String id);
  Future<bool> deleteRecord(String id);
  Future<void> deleteRecordsWithIds(Iterable<String> ids);
  Future<PermissionStatus> requestPermission(PermissionType type);
  Stream<TaskUpdate> get statusUpdates;
  Stream<TaskUpdate> get progressUpdates;
}

/// Production implementation wrapping the real [FileDownloader] singleton.
class FileDownloaderGateway implements DownloadTaskGateway {
  FileDownloaderGateway([FileDownloader? downloader])
    : _downloader = downloader ?? FileDownloader();

  final FileDownloader _downloader;

  @override
  Future<Task?> taskForId(String id) => _downloader.taskForId(id);

  @override
  Future<List<Task>> allTasks({bool allGroups = true}) =>
      _downloader.allTasks(allGroups: allGroups);

  @override
  Future<TaskRecord?> recordForId(String id) async {
    try {
      return await _downloader.database.recordForId(id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<TaskRecord>> allRecords({String? group}) =>
      _downloader.database.allRecords(group: group);

  @override
  Future<TaskStatusUpdate> download(
    DownloadTask task, {
    void Function(double)? onProgress,
  }) async {
    final saved = await recordForId(task.taskId);
    if (saved != null &&
        saved.task.filename == task.filename &&
        saved.task.url == task.url) {
      if (saved.status == TaskStatus.complete) {
        return TaskStatusUpdate(task, TaskStatus.complete);
      }
      final wasPaused = saved.status == TaskStatus.paused;
      final canAttach = wasPaused
          ? await _downloader.resume(task)
          : saved.status.isNotFinalState &&
                await _downloader.taskForId(task.taskId) != null;
      if (canAttach) {
        return _waitForNativeTask(task, onProgress, wasPaused: wasPaused);
      }
      if (wasPaused) await _downloader.cancelTaskWithId(task.taskId);
    }
    return _downloader.download(task, onProgress: onProgress);
  }

  Future<TaskStatusUpdate> _waitForNativeTask(
    DownloadTask task,
    void Function(double)? onProgress, {
    required bool wasPaused,
  }) async {
    final started = Stopwatch()..start();
    var waitingForResume = wasPaused;
    var missing = 0;
    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final record = await recordForId(task.taskId);
      if (record == null ||
          record.task.filename != task.filename ||
          record.task.url != task.url) {
        if (++missing == 6) {
          return TaskStatusUpdate(
            task,
            TaskStatus.failed,
            TaskException('The background download is no longer available.'),
          );
        }
        continue;
      }
      missing = 0;
      final status = record.status;
      waitingForResume =
          waitingForResume &&
          status == TaskStatus.paused &&
          started.elapsed < const Duration(seconds: 2);
      if (waitingForResume) continue;
      if (status.isFinalState || status == TaskStatus.paused) {
        return TaskStatusUpdate(task, status, record.exception);
      }
      if (record.progress >= 0) onProgress?.call(record.progress);
    }
  }

  @override
  Future<bool> pause(DownloadTask task) => _downloader.pause(task);

  @override
  Future<bool> resume(DownloadTask task) => _downloader.resume(task);

  @override
  Future<bool> cancel(DownloadTask task) => _downloader.cancel(task);

  @override
  Future<void> cancelTaskWithId(String id) => _downloader.cancelTaskWithId(id);

  @override
  Future<bool> deleteRecord(String id) async {
    try {
      await _downloader.database.deleteRecordWithId(id);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> deleteRecordsWithIds(Iterable<String> ids) async {
    try {
      await _downloader.database.deleteRecordsWithIds(ids);
    } catch (_) {}
  }

  @override
  Future<PermissionStatus> requestPermission(PermissionType type) async {
    try {
      return await _downloader.permissions.request(type);
    } catch (_) {
      return PermissionStatus.requestError;
    }
  }

  @override
  Stream<TaskUpdate> get statusUpdates => _downloader.updates;

  @override
  Stream<TaskUpdate> get progressUpdates => _downloader.updates;
}
