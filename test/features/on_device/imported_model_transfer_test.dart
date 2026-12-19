import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/imported_model_artifact.dart';
import 'package:localmind/features/on_device/data/imported_model_transfer.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_download_task_gateway.dart';

const _revision = '0123456789abcdef0123456789abcdef01234567';
const _source = 'https://huggingface.co/org/model/resolve/main/weights.gguf';
const _pinned =
    'https://huggingface.co/org/model/resolve/$_revision/weights.gguf';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only request user-initiated transfers on Android 14 and up', () {
    expect(ImportedModelTransfer.priorityForAndroidSdk(33), 5);
    expect(ImportedModelTransfer.priorityForAndroidSdk(34), 0);
    expect(ImportedModelTransfer.priorityForAndroidSdk(36), 0);
  });

  test(
    'the model is pinned to a revision and checked before install',
    () async {
      final directory = await Directory.systemTemp.createTemp('model_artifact');
      addTearDown(() => directory.delete(recursive: true));
      final bytes = [71, 71, 85, 70, 1, 2, 3];
      final digest = sha256.convert(bytes).toString();
      final dio = Dio()
        ..httpClientAdapter = _MockAdapter((request) {
          expect(request.uri.toString(), _source);
          expect(request.followRedirects, isFalse);
          return ResponseBody.fromString(
            '',
            302,
            headers: {
              'x-repo-commit': [_revision],
              'x-linked-etag': ['"$digest"'],
            },
          );
        });

      final artifact = await ImportedModelArtifact.resolve(
        dio,
        _source,
        token: null,
      );
      expect(artifact.url.toString(), _pinned);
      final file = await File(
        '${directory.path}/weights.gguf',
      ).writeAsBytes(bytes);
      await artifact.verify(file);
      await file.writeAsBytes([...bytes, 4]);
      await expectLater(artifact.verify(file), throwsFormatException);
    },
  );

  test('preparing a new update never reuses the installed filename', () async {
    final gateway = FakeDownloadTaskGateway();
    gateway.seed(
      DownloadTask(
        taskId: 'model-update',
        url: _pinned,
        filename: 'already-installed.gguf',
        directory: 'imports',
        baseDirectory: BaseDirectory.applicationSupport,
        group: 'models',
      ),
    );
    final dio = Dio()
      ..httpClientAdapter = _MockAdapter((request) {
        return ResponseBody.fromString(
          '',
          200,
          headers: {
            'x-repo-commit': [_revision],
          },
        );
      });
    final transfer = ImportedModelTransfer(dio, gateway);
    final task = await transfer.prepare(
      id: 'model-update',
      sourceUrl: _source,
      filename: 'new-update.gguf',
      directory: 'imports',
      group: 'models',
      displayName: 'Model',
      token: 'fixture-token',
      targetRevision: _revision,
      installedPath: '/imports/already-installed.gguf',
    );

    expect(gateway.canceledTaskIds, ['model-update']);
    expect(task.filename, 'new-update.gguf');
    expect(task.headers, isEmpty);
    expect(task.url, _pinned);
  });

  test(
    'a failed second GGUF update keeps the first update installed',
    () async {
      final directory = await Directory.systemTemp.createTemp('gguf_updates');
      addTearDown(() => directory.delete(recursive: true));
      const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        pathChannel,
        (_) async => directory.path,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(pathChannel, null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final oldFile = await File(
        '${directory.path}/old.gguf',
      ).writeAsString('GGUF-old');
      const secondRevision = 'fedcba9876543210fedcba9876543210fedcba98';
      final dio = Dio()
        ..httpClientAdapter = _MockAdapter((request) {
          return ResponseBody.fromString(
            '',
            200,
            headers: {
              'x-repo-commit': [request.uri.pathSegments[3]],
            },
          );
        });
      final gateway = _StagingGateway();
      final repository = ImportedGgufModelRepository(
        prefs,
        dio,
        gateway: gateway,
      );
      await repository.saveAll([
        ImportedGgufModelMetadata(
          id: 'gguf-model',
          name: 'Model',
          source: OnDeviceImportedSource.huggingFace,
          sourceUrl: _source,
          filePath: oldFile.path,
          fileSizeBytes: await oldFile.length(),
          importedAt: DateTime.utc(2026),
          latestRevision: _revision,
        ),
      ]);
      expect(
        await repository.downloadUpdate('gguf-model'),
        TaskStatus.complete,
      );
      final installed = repository.load().single;
      expect(installed.revision, _revision);
      expect(await oldFile.exists(), isFalse);
      expect(await File(installed.filePath!).readAsString(), 'GGUF-updated');

      gateway.fail = true;
      await repository.saveAll([
        installed.copyWith(latestRevision: secondRevision),
      ]);
      await expectLater(
        repository.downloadUpdate('gguf-model'),
        throwsA(isA<HttpException>()),
      );

      final secondTask = gateway.tasks.last;
      expect(secondTask.filename, isNot(gateway.tasks.first.filename));
      expect(await File(await secondTask.filePath()).exists(), isFalse);
      expect(repository.load().single.filePath, installed.filePath);
      expect(repository.load().single.revision, _revision);
      expect(await File(installed.filePath!).readAsString(), 'GGUF-updated');
    },
  );

  test(
    'a gated download keeps its token out of the native task and CDN request',
    () async {
      final directory = await Directory.systemTemp.createTemp('gated_download');
      addTearDown(() => directory.delete(recursive: true));
      final requests = <RequestOptions>[];
      final dio = Dio()
        ..httpClientAdapter = _MockAdapter((request) {
          requests.add(request);
          if (request.method == 'HEAD') return ResponseBody.fromString('', 401);
          if (request.uri.host == 'huggingface.co') {
            return ResponseBody.fromString(
              '',
              302,
              headers: {
                'location': ['https://cdn.example/weights.gguf'],
              },
            );
          }
          return ResponseBody.fromString('model bytes', 200);
        });
      final gateway = _RecordingGateway();
      final transfer = ImportedModelTransfer(dio, gateway);
      final task = _testDownloadTask(directory);

      final result = await transfer.download(task, token: 'fixture-token');

      expect(result.status, TaskStatus.complete);
      expect(gateway.downloads, isEmpty);
      expect(task.headers, isEmpty);
      expect(await File(await task.filePath()).readAsString(), 'model bytes');
      expect(requests.map((request) => request.headers['authorization']), [
        null,
        'Bearer fixture-token',
        null,
      ]);
    },
  );

  test('replacing the token cancels a gated download in progress', () async {
    final directory = await Directory.systemTemp.createTemp('gated_cancel');
    addTearDown(() => directory.delete(recursive: true));
    late ImportedModelTransfer transfer;
    final dio = Dio()
      ..httpClientAdapter = _MockAdapter((request) {
        if (request.method == 'HEAD') return ResponseBody.fromString('', 401);
        transfer.cancelAuthenticatedTransfers();
        return ResponseBody.fromString('model bytes', 200);
      });
    transfer = ImportedModelTransfer(dio, _RecordingGateway());
    final task = _testDownloadTask(directory);

    final result = await transfer.download(task, token: 'fixture-token');

    expect(result.status, TaskStatus.canceled);
    expect(await File(await task.filePath()).exists(), isFalse);
    expect(await directory.list().isEmpty, isTrue);
  });
}

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this.respond);

  final ResponseBody Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => respond(options);

  @override
  void close({bool force = false}) {}
}

DownloadTask _testDownloadTask(Directory directory) => DownloadTask(
  url: _pinned,
  filename: 'weights.gguf',
  baseDirectory: BaseDirectory.root,
  directory: directory.path,
);

class _RecordingGateway extends FakeDownloadTaskGateway {
  final downloads = <DownloadTask>[];

  @override
  Future<TaskStatusUpdate> download(
    DownloadTask task, {
    void Function(double)? onProgress,
  }) async {
    downloads.add(task);
    return super.download(task, onProgress: onProgress);
  }
}

class _StagingGateway extends FakeDownloadTaskGateway {
  final tasks = <DownloadTask>[];
  bool fail = false;

  @override
  Future<TaskStatusUpdate> download(
    DownloadTask task, {
    void Function(double)? onProgress,
  }) async {
    tasks.add(task);
    final staged = File(await task.filePath());
    await staged.parent.create(recursive: true);
    await staged.writeAsString(fail ? 'incomplete' : 'GGUF-updated');
    return TaskStatusUpdate(
      task,
      fail ? TaskStatus.failed : TaskStatus.complete,
    );
  }
}
