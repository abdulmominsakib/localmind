import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/async_mutex.dart';
import 'download_operation_store.dart';
import 'download_task_gateway.dart';
import 'imported_model_artifact.dart';
import 'imported_model_path_repair.dart';
import 'imported_model_transfer.dart';
import 'models/download_operation.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/utils/hugging_face_url.dart';
import 'package:background_downloader/background_downloader.dart';

import 'models/on_device_model.dart';
import 'huggingface_model_search_service.dart';
import '../utils/model_quantization_parser.dart';
import '../utils/model_param_size_parser.dart';

class ImportedLitertModelMetadata {
  static const _unset = Object();

  final String id;
  final String name;
  final String? filePath;
  final String? installFileName;
  final String? sourceUrl;
  final int fileSizeBytes;
  final DateTime importedAt;
  final OnDeviceImportedSource source;
  final String? projectorPath;
  final bool? reasoningEnabled;
  // Hugging Face metadata (Phase 4)
  final String? repoId;
  final String? rfilename;
  final String? revision;
  final String? fileOid;
  final DateTime? lastModified;
  final String? latestFileOid;
  final DateTime? latestLastModified;
  final DateTime? lastCheckedAt;
  final String? pipelineTag;
  final String? libraryName;
  final String? license;
  final String? baseModel;
  final String? architecture;
  final int? contextLength;
  final String? quantization;
  final List<String> languages;
  final List<String> modalities;
  final String? parameterLabelOverride;
  final bool? updateAvailable;
  final String? latestRevision;

  const ImportedLitertModelMetadata({
    required this.id,
    required this.name,
    this.filePath,
    this.installFileName,
    this.sourceUrl,
    required this.fileSizeBytes,
    required this.importedAt,
    required this.source,
    this.projectorPath,
    this.reasoningEnabled,
    this.repoId,
    this.rfilename,
    this.revision,
    this.fileOid,
    this.lastModified,
    this.latestFileOid,
    this.latestLastModified,
    this.lastCheckedAt,
    this.pipelineTag,
    this.libraryName,
    this.license,
    this.baseModel,
    this.architecture,
    this.contextLength,
    this.quantization,
    this.languages = const <String>[],
    this.modalities = const <String>[],
    this.parameterLabelOverride,
    this.updateAvailable,
    this.latestRevision,
  });

  String get fileName {
    if (installFileName != null && installFileName!.isNotEmpty) {
      return installFileName!;
    }
    if (filePath != null && filePath!.isNotEmpty) {
      return p.basename(filePath!);
    }
    if (sourceUrl != null && sourceUrl!.isNotEmpty) {
      return Uri.parse(sourceUrl!).pathSegments.last;
    }
    return '$id.litertlm';
  }

  String? get projectorFileName =>
      projectorPath != null && projectorPath!.isNotEmpty
      ? p.basename(projectorPath!)
      : null;

  String get sourceLabel {
    switch (source) {
      case OnDeviceImportedSource.localFile:
        return 'Local file';
      case OnDeviceImportedSource.huggingFace:
        return 'Hugging Face';
    }
  }

  bool get isDownloaded => filePath != null && filePath!.isNotEmpty;

  ImportedLitertModelMetadata copyWith({
    String? id,
    String? name,
    Object? filePath = _unset,
    Object? installFileName = _unset,
    Object? sourceUrl = _unset,
    int? fileSizeBytes,
    DateTime? importedAt,
    OnDeviceImportedSource? source,
    Object? projectorPath = _unset,
    bool? reasoningEnabled,
    Object? repoId = _unset,
    Object? rfilename = _unset,
    Object? revision = _unset,
    Object? fileOid = _unset,
    Object? lastModified = _unset,
    Object? latestFileOid = _unset,
    Object? latestLastModified = _unset,
    Object? lastCheckedAt = _unset,
    Object? pipelineTag = _unset,
    Object? libraryName = _unset,
    Object? license = _unset,
    Object? baseModel = _unset,
    Object? architecture = _unset,
    Object? contextLength = _unset,
    Object? quantization = _unset,
    List<String>? languages,
    List<String>? modalities,
    Object? parameterLabelOverride = _unset,
    Object? updateAvailable = _unset,
    Object? latestRevision = _unset,
  }) {
    return ImportedLitertModelMetadata(
      id: id ?? this.id,
      name: name ?? this.name,
      filePath: identical(filePath, _unset)
          ? this.filePath
          : filePath as String?,
      installFileName: identical(installFileName, _unset)
          ? this.installFileName
          : installFileName as String?,
      sourceUrl: identical(sourceUrl, _unset)
          ? this.sourceUrl
          : sourceUrl as String?,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      importedAt: importedAt ?? this.importedAt,
      source: source ?? this.source,
      projectorPath: identical(projectorPath, _unset)
          ? this.projectorPath
          : projectorPath as String?,
      reasoningEnabled: reasoningEnabled ?? this.reasoningEnabled,
      repoId: identical(repoId, _unset) ? this.repoId : repoId as String?,
      rfilename: identical(rfilename, _unset)
          ? this.rfilename
          : rfilename as String?,
      revision: identical(revision, _unset)
          ? this.revision
          : revision as String?,
      fileOid: identical(fileOid, _unset) ? this.fileOid : fileOid as String?,
      lastModified: identical(lastModified, _unset)
          ? this.lastModified
          : lastModified as DateTime?,
      latestFileOid: identical(latestFileOid, _unset)
          ? this.latestFileOid
          : latestFileOid as String?,
      latestLastModified: identical(latestLastModified, _unset)
          ? this.latestLastModified
          : latestLastModified as DateTime?,
      lastCheckedAt: identical(lastCheckedAt, _unset)
          ? this.lastCheckedAt
          : lastCheckedAt as DateTime?,
      pipelineTag: identical(pipelineTag, _unset)
          ? this.pipelineTag
          : pipelineTag as String?,
      libraryName: identical(libraryName, _unset)
          ? this.libraryName
          : libraryName as String?,
      license: identical(license, _unset) ? this.license : license as String?,
      baseModel: identical(baseModel, _unset)
          ? this.baseModel
          : baseModel as String?,
      architecture: identical(architecture, _unset)
          ? this.architecture
          : architecture as String?,
      contextLength: identical(contextLength, _unset)
          ? this.contextLength
          : contextLength as int?,
      quantization: identical(quantization, _unset)
          ? this.quantization
          : quantization as String?,
      languages: languages ?? this.languages,
      modalities: modalities ?? this.modalities,
      parameterLabelOverride: identical(parameterLabelOverride, _unset)
          ? this.parameterLabelOverride
          : parameterLabelOverride as String?,
      updateAvailable: identical(updateAvailable, _unset)
          ? this.updateAvailable
          : updateAvailable as bool?,
      latestRevision: identical(latestRevision, _unset)
          ? this.latestRevision
          : latestRevision as String?,
    );
  }

  OnDeviceModel toOnDeviceModel() {
    final isHuggingFace = source == OnDeviceImportedSource.huggingFace;
    final langs = languages.isNotEmpty ? languages.join(', ') : 'Local';
    // modality from pipeline/tags heuristic: vision if projector or vision modalities
    final mod =
        modalities.contains('vision') ||
            (projectorPath != null && projectorPath!.isNotEmpty)
        ? 'vision'
        : (modalities.isNotEmpty ? modalities.first : 'text');
    return OnDeviceModel(
      id: id,
      name: name,
      huggingFaceUrl: isHuggingFace ? (sourceUrl ?? '') : '',
      fileSizeBytes: fileSizeBytes,
      license: license ?? sourceLabel,
      description: isHuggingFace
          ? 'Imported LiteRT model from Hugging Face for on-device Gemma inference.'
          : 'Imported LiteRT model from a local file for on-device Gemma inference.',
      minRamMb: 2048,
      parameterLabel: parameterLabelOverride ?? 'LiteRT',
      bestFor: 'Local LiteRT inference',
      languagesLabel: langs,
      backendNote: 'LiteRT',
      runtime: OnDeviceModelRuntime.gemma,
      format: OnDeviceModelFormat.litertlm,
      localPath: filePath,
      installFileName: installFileName,
      projectorPath: projectorPath,
      supportsVision: projectorPath != null && projectorPath!.isNotEmpty,
      modality: mod,
      quantization: quantization,
      repoId: repoId,
      updateAvailable: updateAvailable ?? false,
      importedAt: importedAt,
      isImported: true,
      importedSource: source,
      reasoningEnabled: reasoningEnabled,
      maxContextLength: contextLength,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'filePath': filePath,
      'installFileName': installFileName,
      'sourceUrl': sourceUrl,
      'fileSizeBytes': fileSizeBytes,
      'importedAt': importedAt.toIso8601String(),
      'source': source.name,
      'projectorPath': projectorPath,
      'reasoningEnabled': reasoningEnabled,
      'repoId': repoId,
      'rfilename': rfilename,
      'revision': revision,
      'fileOid': fileOid,
      'lastModified': lastModified?.toIso8601String(),
      'latestFileOid': latestFileOid,
      'latestLastModified': latestLastModified?.toIso8601String(),
      'lastCheckedAt': lastCheckedAt?.toIso8601String(),
      'pipelineTag': pipelineTag,
      'libraryName': libraryName,
      'license': license,
      'baseModel': baseModel,
      'architecture': architecture,
      'contextLength': contextLength,
      'quantization': quantization,
      'languages': languages,
      'modalities': modalities,
      'parameterLabelOverride': parameterLabelOverride,
      'updateAvailable': updateAvailable,
      'latestRevision': latestRevision,
    };
  }

  factory ImportedLitertModelMetadata.fromJson(Map<String, dynamic> json) {
    final langs = json['languages'];
    final mods = json['modalities'];
    return ImportedLitertModelMetadata(
      id: json['id'] as String,
      name: json['name'] as String,
      filePath: json['filePath'] as String?,
      installFileName: json['installFileName'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      importedAt: DateTime.parse(json['importedAt'] as String),
      source: _sourceFromJson(json['source']),
      projectorPath: json['projectorPath'] as String?,
      reasoningEnabled: json['reasoningEnabled'] as bool?,
      repoId: json['repoId'] as String?,
      rfilename: json['rfilename'] as String?,
      revision: json['revision'] as String?,
      fileOid: json['fileOid'] as String?,
      lastModified: json['lastModified'] != null
          ? DateTime.tryParse(json['lastModified'] as String)
          : null,
      latestFileOid: json['latestFileOid'] as String?,
      latestLastModified: json['latestLastModified'] != null
          ? DateTime.tryParse(json['latestLastModified'] as String)
          : null,
      lastCheckedAt: json['lastCheckedAt'] != null
          ? DateTime.tryParse(json['lastCheckedAt'] as String)
          : null,
      pipelineTag: json['pipelineTag'] as String?,
      libraryName: json['libraryName'] as String?,
      license: json['license'] as String?,
      baseModel: json['baseModel'] as String?,
      architecture: json['architecture'] as String?,
      contextLength: (json['contextLength'] as num?)?.toInt(),
      quantization: json['quantization'] as String?,
      languages: langs is List
          ? langs.map((e) => e.toString()).toList()
          : const <String>[],
      modalities: mods is List
          ? mods.map((e) => e.toString()).toList()
          : const <String>[],
      parameterLabelOverride: json['parameterLabelOverride'] as String?,
      updateAvailable: json['updateAvailable'] as bool?,
      latestRevision: json['latestRevision'] as String?,
    );
  }

  static OnDeviceImportedSource _sourceFromJson(dynamic value) {
    if (value is String) {
      return OnDeviceImportedSource.values.firstWhere(
        (source) => source.name == value,
        orElse: () => OnDeviceImportedSource.localFile,
      );
    }
    return OnDeviceImportedSource.localFile;
  }
}

class ImportedLitertModelRepository {
  static const _storageKey = 'imported_litert_models_v1';
  static const _storageDirName = 'imported_litert_models';
  static const _downloadGroup = 'localmind_litert_downloads';

  final SharedPreferences _prefs;
  final Dio _dio;
  final Random _random;
  final Future<Directory> Function()? modelsDirectoryProvider;
  final DownloadOperationStore? operations;
  final DownloadTaskGateway? gateway;
  late final _gateway = gateway ?? FileDownloaderGateway();
  late final _transfer = ImportedModelTransfer(
    _dio,
    _gateway,
    wifiOnly: wifiOnly,
    currentToken: currentToken,
  );
  final bool Function()? wifiOnly;
  final String? Function()? currentToken;
  final AsyncMutex _mutex = AsyncMutex();
  Future<void>? _reconcileFuture;
  final Set<String> _registeredLocalModels = <String>{};
  final Map<String, Task> _activeLitertTasks = <String, Task>{};

  ImportedLitertModelRepository(
    this._prefs,
    this._dio, {
    Random? random,
    this.modelsDirectoryProvider,
    this.operations,
    this.gateway,
    this.wifiOnly,
    this.currentToken,
  }) : _random = random ?? Random.secure();

  List<ImportedLitertModelMetadata> load() {
    final encoded = _prefs.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) return [];

    final decoded = json.decode(encoded) as List<dynamic>;
    return decoded
        .map(
          (item) => ImportedLitertModelMetadata.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveAll(List<ImportedLitertModelMetadata> models) {
    return _mutex.run(() => _saveAllUnlocked(models));
  }

  Future<void> _saveAllUnlocked(
    List<ImportedLitertModelMetadata> models,
  ) async {
    final encoded = json.encode(models.map((m) => m.toJson()).toList());
    if (!await _prefs.setString(_storageKey, encoded)) {
      throw StateError('Could not save imported LiteRT models');
    }
  }

  void cancelAuthenticatedTransfers() =>
      _transfer.cancelAuthenticatedTransfers();

  Future<Directory> _modelsDirectory() async {
    final provided = modelsDirectoryProvider;
    if (provided != null) {
      final dir = await provided();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    final supportDir = await getApplicationSupportDirectory();
    final dir = Directory(p.join(supportDir.path, _storageDirName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String?> _currentModelsDirPath() async {
    try {
      return (await _modelsDirectory()).path;
    } catch (_) {
      return null;
    }
  }

  Future<List<ImportedLitertModelMetadata>> loadExisting() async {
    // Read the current metadata under the lock first (avoid stale snapshot),
    // then perform file I/O outside the lock.
    final firstModels = await _mutex.run(() async => load());
    final dirPath = await _currentModelsDirPath();
    // Resolved (existing) location per `id|storedPath`; null when missing.
    final resolved = <String, String?>{};
    Future<String?> resolve(String id, String? stored) async {
      if (stored == null || stored.isEmpty) return null;
      final key = '$id|$stored';
      if (resolved.containsKey(key)) return resolved[key];
      final result = dirPath == null
          ? ((await File(stored).exists()) ? stored : null)
          : await resolveStoredModelPath(
              stored,
              modelsDirPath: dirPath,
              storageDirName: _storageDirName,
            );
      return resolved[key] = result;
    }

    for (final model in firstModels) {
      await resolve(model.id, model.filePath);
    }

    return _mutex.run(() async {
      // Re-read current metadata under the lock so concurrent writes are not
      // clobbered by a stale snapshot.
      final models = load();
      final existing = <ImportedLitertModelMetadata>[];
      var hasChanges = false;

      for (final model in models) {
        // Backfill repo metadata from sourceUrl when missing (best-effort).
        var working = model;
        if (working.sourceUrl != null &&
            working.sourceUrl!.isNotEmpty &&
            (working.repoId == null ||
                working.rfilename == null ||
                working.revision == null)) {
          try {
            final parsed = parseHuggingFaceUrlMetadata(working.sourceUrl!);
            working = working.copyWith(
              repoId: working.repoId ?? parsed.repoId,
              rfilename: working.rfilename ?? parsed.rfilename,
              revision: working.revision ?? parsed.revision,
            );
            if (working.repoId != model.repoId ||
                working.rfilename != model.rfilename ||
                working.revision != model.revision) {
              hasChanges = true;
            }
          } catch (_) {
            // Best-effort; leave nulls.
          }
        }

        if (working.filePath == null || working.filePath!.isEmpty) {
          existing.add(working);
          continue;
        }
        final filePath = await resolve(working.id, working.filePath);
        if (filePath == null) {
          hasChanges = true;
          continue;
        }
        if (filePath != working.filePath) {
          working = working.copyWith(filePath: filePath);
          hasChanges = true;
        }
        existing.add(working);
      }

      if (dirPath != null) {
        final recovered = await _recoverOrphans(dirPath, existing);
        if (recovered.isNotEmpty) {
          existing.addAll(recovered);
          hasChanges = true;
        }
      }

      if (hasChanges || existing.length != models.length) {
        await _saveAllUnlocked(existing);
      }

      return existing;
    });
  }

  /// Rebuilds metadata for `.litertlm` files that sit in the models directory
  /// but are not referenced by any entry (e.g. metadata dropped by an earlier
  /// version after an iOS container change). Never moves or deletes files.
  Future<List<ImportedLitertModelMetadata>> _recoverOrphans(
    String dirPath,
    List<ImportedLitertModelMetadata> known,
  ) async {
    final referenced = <String>{
      for (final model in known)
        if (model.filePath != null && model.filePath!.isNotEmpty)
          p.normalize(model.filePath!),
    };
    final knownIds = known.map((model) => model.id).toList(growable: false);
    final recovered = <ImportedLitertModelMetadata>[];
    for (final file in await listModelFiles(Directory(dirPath))) {
      final name = p.basename(file.path);
      if (!name.toLowerCase().endsWith('.litertlm') ||
          isTransientModelFileName(name, knownIds) ||
          referenced.contains(p.normalize(file.path))) {
        continue;
      }
      try {
        final stat = await file.stat();
        if (stat.size <= 0) continue;
        recovered.add(
          ImportedLitertModelMetadata(
            id: _createId(name),
            name: _displayNameFromFileName(
              name.replaceFirst(RegExp(r'^litert-\d+-[0-9a-f]{6}-'), ''),
            ),
            filePath: file.path,
            installFileName: name,
            sourceUrl: null,
            fileSizeBytes: stat.size,
            importedAt: stat.modified,
            source: OnDeviceImportedSource.localFile,
          ),
        );
      } catch (_) {
        // Unreadable file; leave it untouched.
      }
    }
    return recovered;
  }

  Future<void> registerLocalModels() async {
    final models = load();
    for (final model in models) {
      if (model.filePath == null || model.filePath!.isEmpty) continue;
      try {
        await _ensureRegistered(model);
      } catch (_) {
        // _ensureRegistered already removed from the set on failure.
      }
    }
  }

  Future<void> reconcileCompletedDownloads() async {
    final pending = _reconcileFuture;
    if (pending != null) return pending;
    final future = _reconcileOnce();
    _reconcileFuture = future;
    try {
      await future;
    } finally {
      _reconcileFuture = null;
    }
  }

  Future<void> _reconcileOnce() async {
    final List<TaskRecord> records;
    try {
      records = await _gateway.allRecords(group: _downloadGroup);
    } catch (_) {
      return;
    }

    for (final record in records) {
      final task = record.task;
      if (task is! DownloadTask) continue;
      final isUpdate = task.taskId.endsWith('-update');
      final modelId = isUpdate
          ? task.taskId.substring(0, task.taskId.length - '-update'.length)
          : task.taskId;
      if (_activeLitertTasks.containsKey(modelId)) continue;

      if (isUpdate &&
          (record.status == TaskStatus.canceled ||
              record.status == TaskStatus.failed)) {
        await _discardUninstalledFile(task);
        await _gateway.deleteRecord(task.taskId);
        continue;
      }
      if (record.status != TaskStatus.complete) continue;

      final model = load().where((entry) => entry.id == modelId).firstOrNull;
      final operation = operations?.forModel(modelId);
      try {
        if (model == null ||
            (isUpdate &&
                (operation == null ||
                    operation.type != DownloadOperationType.update ||
                    operation.phase ==
                        DownloadOperationPhase.cancelRequested))) {
          await _discardUninstalledFile(task);
        } else if (isUpdate) {
          final artifact = ImportedModelArtifact.fromTask(task);
          if (artifact == null ||
              operation!.targetRevision != artifact.revision ||
              (model.revision != operation.baseRevision &&
                  model.revision != artifact.revision) ||
              (model.latestRevision != null &&
                  model.latestRevision != artifact.revision)) {
            throw const HttpException('The model update target changed.');
          }
          await _installDownloadedModel(model, task, isUpdate: true);
          await operations?.complete(operation.operationId);
        } else if (model.filePath == null) {
          await _installDownloadedModel(model, task, isUpdate: false);
        }
      } catch (_) {
        await _discardUninstalledFile(task);
        if (isUpdate && operation != null) {
          await operations?.fail(operation.operationId);
        }
        Log.warning('Could not recover downloaded LiteRT model $modelId.');
      } finally {
        await _gateway.deleteRecord(task.taskId);
      }
    }
  }

  Future<ImportedLitertModelMetadata> _enrichLitertMetadata(
    ImportedLitertModelMetadata metadata,
    String? token,
  ) async {
    if (metadata.repoId == null || metadata.rfilename == null) return metadata;
    try {
      final service = HuggingFaceModelSearchService(dio: _dio);
      final info = await service.fetchModelInfo(
        metadata.repoId!,
        rfilename: metadata.rfilename,
        token: token,
      );
      if (info == null) return metadata;
      return metadata.copyWith(
        revision: metadata.revision ?? info.sha,
        fileOid: info.fileOid,
        lastModified: info.lastModified,
        pipelineTag: info.pipelineTag,
        libraryName: info.libraryName,
        license: info.license,
        baseModel: info.baseModel,
        architecture: info.architecture,
        contextLength: info.contextLength,
        quantization: info.quantization ?? parseQuantization(metadata.name),
        languages: info.languages.isNotEmpty
            ? info.languages
            : metadata.languages,
        modalities: info.modalities.isNotEmpty
            ? info.modalities
            : metadata.modalities,
        parameterLabelOverride: info.totalParameters != null
            ? formatParameterSize(info.totalParameters!)
            : metadata.parameterLabelOverride,
      );
    } catch (_) {
      return metadata;
    }
  }

  Future<int> checkForUpdates({String? token}) async {
    final models = load()
        .where(
          (m) =>
              m.source == OnDeviceImportedSource.huggingFace &&
              m.repoId != null &&
              m.rfilename != null &&
              m.sourceUrl != null,
        )
        .toList();
    int updated = 0;
    for (final model in models) {
      try {
        final service = HuggingFaceModelSearchService(dio: _dio);
        final info = await service.fetchModelInfo(
          model.repoId!,
          rfilename: model.rfilename,
          revision: Uri.parse(model.sourceUrl!).pathSegments.elementAtOrNull(3),
          token: token,
        );
        if (info == null) continue;
        final changed = model.fileOid != null && info.fileOid != null
            ? model.fileOid != info.fileOid
            : model.revision != null &&
                  info.sha != null &&
                  model.revision != info.sha;
        await _mutex.run(() async {
          final fresh = load();
          final idx = fresh.indexWhere((m) => m.id == model.id);
          if (idx < 0 || fresh[idx].revision != model.revision) return;
          fresh[idx] = fresh[idx].copyWith(
            lastCheckedAt: DateTime.now(),
            updateAvailable: changed,
            latestRevision: changed ? info.sha : null,
            latestFileOid: changed ? info.fileOid : null,
            latestLastModified: changed ? info.lastModified : null,
            pipelineTag: info.pipelineTag ?? fresh[idx].pipelineTag,
            libraryName: info.libraryName ?? fresh[idx].libraryName,
            license: info.license ?? fresh[idx].license,
            baseModel: info.baseModel ?? fresh[idx].baseModel,
            architecture: info.architecture ?? fresh[idx].architecture,
            contextLength: info.contextLength ?? fresh[idx].contextLength,
            quantization: info.quantization ?? fresh[idx].quantization,
            languages: info.languages.isNotEmpty
                ? info.languages
                : fresh[idx].languages,
            modalities: info.modalities.isNotEmpty
                ? info.modalities
                : fresh[idx].modalities,
          );
          await _saveAllUnlocked(fresh);
        });
        if (changed) updated++;
      } catch (_) {}
    }
    return updated;
  }

  Future<void> _ensureRegistered(ImportedLitertModelMetadata model) async {
    // Single-flight guard: avoid concurrent registration of the same model
    // (e.g. startup microtask + import overlap).
    if (!_registeredLocalModels.add(model.id)) return;
    try {
      final installName = model.installFileName ?? model.fileName;
      final alreadyInstalled = await FlutterEdgeAi.isModelInstalled(
        installName,
      );
      if (alreadyInstalled) return;

      await FlutterEdgeAi.installModel(
        modelType: ModelType.general,
        fileType: ModelFileType.litertlm,
      ).fromFile(model.filePath!).install(activate: false);
    } catch (e) {
      _registeredLocalModels.remove(model.id);
      rethrow;
    }
  }

  Future<ImportedLitertModelMetadata> addFromPath(String sourcePath) {
    return _mutex.run(() async {
      final source = File(sourcePath);
      if (!sourcePath.toLowerCase().endsWith('.litertlm')) {
        throw const FormatException(
          'Only LiteRT (.litertlm) models are supported for this import.',
        );
      }
      if (!await source.exists()) {
        throw FileSystemException(
          'Selected model file does not exist',
          sourcePath,
        );
      }

      final originalName = p.basename(sourcePath);
      final displayName = _displayNameFromFileName(originalName);
      final existing = load().where((model) => model.name == displayName);
      if (existing.isNotEmpty) {
        final found = existing.first;
        if (found.filePath != null && found.filePath!.isNotEmpty) {
          await _ensureRegistered(found);
          _registeredLocalModels.add(found.id);
        }
        return found;
      }

      final dir = await _modelsDirectory();
      final id = _createId(originalName);
      final fileName = '$id-${_sanitizeFileName(originalName)}';
      final target = File(p.join(dir.path, fileName));

      try {
        await source.copy(target.path);
        final metadata = ImportedLitertModelMetadata(
          id: id,
          name: _displayNameFromFileName(originalName),
          filePath: target.path,
          installFileName: fileName,
          sourceUrl: null,
          fileSizeBytes: await target.length(),
          importedAt: DateTime.now(),
          source: OnDeviceImportedSource.localFile,
        );
        // Register with FlutterEdgeAi before persisting, so a failed
        // registration does not leave a misleading ready entry.
        await _ensureRegistered(metadata);
        _registeredLocalModels.add(metadata.id);
        final current = load();
        await _saveAllUnlocked([...current, metadata]);
        return metadata;
      } catch (_) {
        if (await target.exists()) {
          await target.delete();
        }
        rethrow;
      }
    });
  }

  Future<ImportedLitertModelMetadata> addFromUrl(
    String sourceUrl, {
    String? token,
  }) {
    return _mutex.run(() async {
      final normalizedUrl = _normalizeHuggingFaceLitertUrl(sourceUrl);
      final existing = load().where(
        (model) => model.sourceUrl == normalizedUrl.toString(),
      );
      if (existing.isNotEmpty) {
        return existing.first;
      }

      final originalName = _fileNameFromUri(normalizedUrl);
      final id = _createId(originalName);
      final installFileName = '$id-${_sanitizeFileName(originalName)}';

      int fileSizeBytes = 0;
      try {
        final response = await _dio.headUri(
          normalizedUrl,
          options: Options(
            headers: {
              if (token != null && token.isNotEmpty)
                HttpHeaders.authorizationHeader: 'Bearer $token',
            },
            followRedirects: true,
            validateStatus: (status) =>
                status != null && status >= 200 && status < 400,
          ),
        );
        final length = response.headers.value(HttpHeaders.contentLengthHeader);
        if (length != null) {
          fileSizeBytes = int.tryParse(length) ?? 0;
        }
      } catch (_) {
        // Size is optional for deferred entries.
      }

      final segs = normalizedUrl.pathSegments;
      final parsedRepoId = segs.length >= 2 ? '${segs[0]}/${segs[1]}' : null;
      // Use the full repository-relative path (not just the basename) so that
      // files with the same basename in different subdirectories do not collide.
      String parsedRfilename = originalName;
      final resolveIdx = segs.indexWhere((s) => s.toLowerCase() == 'resolve');
      if (resolveIdx >= 0 && resolveIdx + 2 < segs.length) {
        parsedRfilename = segs.sublist(resolveIdx + 2).join('/');
      } else if (resolveIdx >= 0 &&
          resolveIdx + 1 < segs.length &&
          segs.length > resolveIdx + 1) {
        // No explicit revision segment; treat the rest as the path.
        parsedRfilename = segs.sublist(resolveIdx + 1).join('/');
      }
      if (parsedRfilename.isEmpty) parsedRfilename = originalName;
      String? parsedRevision;
      if (segs.length >= 5 &&
          segs[2].toLowerCase() == 'resolve' &&
          segs[3].toLowerCase() != 'main') {
        parsedRevision = segs[3];
      }

      // Dedupe by (repoId, rfilename).
      if (parsedRepoId != null) {
        final existing = load()
            .where(
              (m) =>
                  m.repoId == parsedRepoId &&
                  m.rfilename == parsedRfilename &&
                  m.revision == parsedRevision,
            )
            .firstOrNull;
        if (existing != null) return existing;
      }

      var metadata = ImportedLitertModelMetadata(
        id: id,
        name: _displayNameFromFileName(originalName),
        filePath: null,
        installFileName: installFileName,
        sourceUrl: normalizedUrl.toString(),
        fileSizeBytes: fileSizeBytes,
        importedAt: DateTime.now(),
        source: OnDeviceImportedSource.huggingFace,
        repoId: parsedRepoId,
        rfilename: parsedRfilename,
        revision: parsedRevision,
      );

      // Best-effort metadata enrichment.
      metadata = await _enrichLitertMetadata(metadata, token);

      final current2 = load();
      if (metadata.repoId != null) {
        final dup = current2
            .where(
              (m) =>
                  m.repoId == metadata.repoId &&
                  m.rfilename == metadata.rfilename &&
                  m.revision == metadata.revision,
            )
            .firstOrNull;
        if (dup != null) return dup;
      }
      await _saveAllUnlocked([...current2, metadata]);
      return metadata;
    });
  }

  Future<TaskStatus> download(
    String modelId, {
    String? token,
    void Function(int receivedBytes, int totalBytes)? onProgress,
  }) async {
    final model = _modelForDownload(modelId);

    if (model.filePath != null && model.filePath!.isNotEmpty) {
      await _ensureRegistered(model);
      return TaskStatus.complete;
    }
    return _downloadModel(
      model,
      filename: model.installFileName ?? model.fileName,
      token: token,
      onProgress: onProgress,
    );
  }

  Future<TaskStatus> downloadUpdate(
    String modelId, {
    String? token,
    String? operationId,
    void Function(int receivedBytes, int totalBytes)? onProgress,
    Future<void> Function()? onFinalizing,
  }) async {
    final model = _modelForDownload(modelId);
    if (model.filePath == null) {
      throw StateError('Install the model before updating it.');
    }
    return _downloadModel(
      model,
      filename: '$modelId-update-${_createId('model')}.litertlm',
      token: token,
      isUpdate: true,
      operationId: operationId,
      onProgress: onProgress,
      onFinalizing: onFinalizing,
    );
  }

  ImportedLitertModelMetadata _modelForDownload(String modelId) {
    final model = load().where((entry) => entry.id == modelId).firstOrNull;
    if (model == null) {
      throw StateError('Imported LiteRT model no longer exists.');
    }
    return model;
  }

  Future<TaskStatus> _downloadModel(
    ImportedLitertModelMetadata model, {
    required String filename,
    required String? token,
    bool isUpdate = false,
    String? operationId,
    void Function(int receivedBytes, int totalBytes)? onProgress,
    Future<void> Function()? onFinalizing,
  }) async {
    final sourceUrl = model.sourceUrl;
    if (sourceUrl == null || sourceUrl.isEmpty) {
      throw const FormatException('Imported LiteRT model has no source URL.');
    }
    final modelId = model.id;
    final taskId = isUpdate ? '$modelId-update' : modelId;
    final task = await _transfer.prepare(
      id: taskId,
      sourceUrl: sourceUrl,
      filename: filename,
      directory: _storageDirName,
      group: _downloadGroup,
      displayName: model.name,
      token: token,
      targetRevision: isUpdate ? model.latestRevision : null,
      installedPath: model.filePath,
    );
    final artifact = ImportedModelArtifact.fromTask(task)!;
    if (operationId != null && isUpdate) {
      final now = DateTime.now();
      await operations?.begin(
        DownloadOperation(
          operationId: operationId,
          modelId: modelId,
          type: DownloadOperationType.update,
          taskId: taskId,
          baseRevision: model.revision,
          targetRevision: artifact.revision,
          phase: DownloadOperationPhase.downloading,
          startedAt: now,
          updatedAt: now,
        ),
      );
    }

    try {
      await _gateway
          .requestPermission(PermissionType.notifications)
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      // A denial should not stop a download.
    }
    _activeLitertTasks[modelId] = task;
    var paused = false;
    try {
      final total = model.fileSizeBytes > 0 ? model.fileSizeBytes : 100;
      final result = await _transfer.download(
        task,
        token: token,
        onProgress: (progress) =>
            onProgress?.call((progress.clamp(0.0, 1.0) * total).round(), total),
      );
      if (result.status == TaskStatus.paused) {
        paused = true;
        return TaskStatus.paused;
      }
      if (result.status != TaskStatus.complete) {
        throw HttpException(
          result.status == TaskStatus.canceled
              ? 'LiteRT download canceled.'
              : result.exception?.description ?? 'LiteRT download failed.',
        );
      }
      if (operationId != null && isUpdate) {
        if (operations?.forModel(modelId)?.phase ==
            DownloadOperationPhase.cancelRequested) {
          throw const HttpException('Model update canceled.');
        }
        await operations?.markPhase(
          operationId,
          DownloadOperationPhase.finalizing,
        );
      }
      await _installDownloadedModel(
        model,
        task,
        isUpdate: isUpdate,
        onFinalizing: onFinalizing,
        isCurrent: () => identical(_activeLitertTasks[modelId], task),
      );
      if (operationId != null && isUpdate) {
        await operations?.complete(operationId);
      }
      return TaskStatus.complete;
    } catch (_) {
      await _discardUninstalledFile(task);
      if (operationId != null && isUpdate) await operations?.fail(operationId);
      rethrow;
    } finally {
      _activeLitertTasks.remove(modelId);
      if (!paused) await _gateway.deleteRecord(taskId);
    }
  }

  Future<void> _installDownloadedModel(
    ImportedLitertModelMetadata original,
    DownloadTask task, {
    required bool isUpdate,
    Future<void> Function()? onFinalizing,
    bool Function()? isCurrent,
  }) async {
    final artifact = ImportedModelArtifact.fromTask(task);
    final source = original.sourceUrl;
    if (artifact == null ||
        source == null ||
        !artifact.matchesSource(source) ||
        task.group != _downloadGroup ||
        task.directory != _storageDirName ||
        task.baseDirectory != BaseDirectory.applicationSupport ||
        p.basename(task.filename) != task.filename) {
      throw const FormatException(
        'The downloaded model has an invalid artifact identity.',
      );
    }
    final path = await task.filePath();
    if (original.filePath != null && p.equals(original.filePath!, path)) {
      if (original.revision == artifact.revision) return;
      throw const FileSystemException(
        'The update would replace the installed model.',
      );
    }
    final file = File(path);
    await artifact.verify(file);

    await onFinalizing?.call();
    await _mutex.run(() async {
      final models = load();
      final index = models.indexWhere((entry) => entry.id == original.id);
      if (index < 0) {
        throw StateError('The model was removed during the download.');
      }
      final current = models[index];
      if (isCurrent?.call() == false) {
        throw const HttpException('LiteRT download canceled.');
      }
      final operation = operations?.forModel(original.id);
      if (isUpdate &&
          operation?.phase == DownloadOperationPhase.cancelRequested) {
        throw const HttpException('Model update canceled.');
      }
      if (current.sourceUrl != source ||
          current.filePath != original.filePath ||
          current.revision != original.revision ||
          (isUpdate && current.latestRevision != original.latestRevision)) {
        throw const HttpException('The model update target changed.');
      }

      try {
        await FlutterEdgeAi.installModel(
          modelType: ModelType.general,
          fileType: ModelFileType.litertlm,
        ).fromFile(path).install(activate: false);

        if (isCurrent?.call() == false ||
            (isUpdate &&
                operations?.forModel(original.id)?.phase ==
                    DownloadOperationPhase.cancelRequested)) {
          throw const HttpException('LiteRT download canceled.');
        }

        final taggedRevision = isUpdate
            ? current.latestRevision
            : current.revision;
        final taggedFileOid = isUpdate
            ? current.latestFileOid
            : current.fileOid;
        models[index] = current.copyWith(
          filePath: path,
          installFileName: task.filename,
          fileSizeBytes: await file.length(),
          revision: artifact.revision,
          fileOid:
              artifact.digest ??
              (taggedRevision == artifact.revision ? taggedFileOid : null),
          lastModified: isUpdate
              ? current.latestLastModified
              : current.lastModified,
          latestRevision: null,
          latestFileOid: null,
          latestLastModified: null,
          updateAvailable: false,
        );
        await _saveAllUnlocked(models);
      } catch (_) {
        // A canceled or failed install must leave the previous model registered.
        final oldName = original.installFileName ?? original.fileName;
        if (task.filename != oldName || original.filePath == null) {
          try {
            await FlutterEdgeAi.uninstallModel(task.filename);
          } on Exception {
            // File cleanup is also handled by the download failure path.
          }
        }
        rethrow;
      }
      _registeredLocalModels.add(original.id);

      final oldPath = original.filePath;
      if (oldPath != null) {
        try {
          final oldName = original.installFileName ?? original.fileName;
          if (oldName != task.filename) {
            await FlutterEdgeAi.uninstallModel(oldName);
          }
          final oldFile = File(oldPath);
          if (await oldFile.exists()) await oldFile.delete();
        } on Exception {
          // The new install is already recorded.
        }
      }
    });
  }

  Future<void> _discardUninstalledFile(DownloadTask task) =>
      _mutex.run(() async {
        if (task.group != _downloadGroup ||
            task.directory != _storageDirName ||
            task.baseDirectory != BaseDirectory.applicationSupport ||
            p.basename(task.filename) != task.filename) {
          return;
        }
        try {
          final path = await task.filePath();
          if (load().any(
            (entry) =>
                entry.filePath != null && p.equals(entry.filePath!, path),
          )) {
            return;
          }
          final file = File(path);
          if (await file.exists()) await file.delete();
        } on Exception {
          // Cleanup is best-effort and cannot affect the installed copy.
        }
      });

  Future<bool> pauseDownload(String modelId) async {
    if (_transfer.stop(modelId, TaskStatus.paused)) return true;
    try {
      // Pause every task sharing this id (handles duplicate WorkSpecs after
      // process death).
      final tasks = (await _gateway.allTasks(allGroups: true))
          .where((t) => t.taskId == modelId || t.taskId == '$modelId-update')
          .toList();
      if (tasks.isEmpty) {
        final t =
            _activeLitertTasks[modelId] ?? await _gateway.taskForId(modelId);
        if (t != null) tasks.add(t);
        final ut = await _gateway.taskForId('$modelId-update');
        if (ut != null) tasks.add(ut);
      }
      if (tasks.isEmpty) return false;
      bool any = false;
      for (final t in tasks) {
        if (t is! DownloadTask) continue;
        try {
          final ok = await _gateway.pause(t);
          if (ok) any = true;
        } catch (_) {}
      }
      return any;
    } catch (e) {
      Log.warning('pauseDownload failed for $modelId: $e');
      return false;
    }
  }

  Future<TaskStatus> resumeDownload(
    String modelId, {
    String? token,
    void Function(int receivedBytes, int totalBytes)? onProgress,
  }) => download(modelId, token: token, onProgress: onProgress);

  Future<void> cancelDownload(String modelId) async {
    _transfer.stop(modelId, TaskStatus.canceled);
    _activeLitertTasks.remove(modelId);
    await Future.wait([
      for (final taskId in [modelId, '$modelId-update'])
        _cancelNativeTask(taskId),
    ]);
  }

  Future<void> _cancelNativeTask(String taskId) async {
    try {
      await _gateway
          .cancelTaskWithId(taskId)
          .timeout(const Duration(seconds: 2));
    } on Exception {
      // Recovery cleans up a canceled download once the downloader reports it.
    }
  }

  Future<void> deleteFile(String modelId) async {
    await cancelDownload(modelId);

    await _mutex.run(() async {
      final models = load();
      final index = models.indexWhere((model) => model.id == modelId);
      if (index < 0) {
        throw StateError('Imported LiteRT model no longer exists');
      }

      final model = models[index];
      final shared = models.where(
        (other) => other.id != model.id && other.fileName == model.fileName,
      );
      if (shared.isEmpty) {
        try {
          await FlutterEdgeAi.uninstallModel(model.fileName);
        } catch (_) {
          // The file may already be absent; metadata cleanup still matters.
        }

        if (model.filePath != null && model.filePath!.isNotEmpty) {
          final file = File(model.filePath!);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }

      models[index] = model.copyWith(filePath: null);
      await _saveAllUnlocked(models);
    });
  }

  Future<void> removeFromList(String modelId) {
    return _mutex.run(() async {
      final current = load();
      final kept = current.where((model) => model.id != modelId).toList();
      await _saveAllUnlocked(kept);
    });
  }

  Future<void> delete(String modelId) async {
    await cancelDownload(modelId);
    await _mutex.run(() async {
      final models = load();
      final kept = <ImportedLitertModelMetadata>[];

      for (final model in models) {
        if (model.id == modelId) {
          final shared = models.where(
            (other) => other.id != model.id && other.fileName == model.fileName,
          );
          if (shared.isEmpty) {
            try {
              await FlutterEdgeAi.uninstallModel(model.fileName);
            } catch (_) {}
            if (model.filePath != null) {
              final file = File(model.filePath!);
              if (await file.exists()) {
                await file.delete();
              }
            }
          }
        } else {
          kept.add(model);
        }
      }

      await _saveAllUnlocked(kept);
    });
  }

  Future<void> updateReasoning(String modelId, bool? enabled) {
    return _mutex.run(() async {
      final models = load();
      final index = models.indexWhere((model) => model.id == modelId);
      if (index < 0) throw StateError('Imported model no longer exists');
      models[index] = models[index].copyWith(reasoningEnabled: enabled);
      await _saveAllUnlocked(models);
    });
  }

  Uri _normalizeHuggingFaceLitertUrl(String input) {
    final normalizedUri = canonicalizeHuggingFaceUrl(
      input,
      emptyMessage: 'Enter a Hugging Face LiteRT URL.',
    );
    final fileName = _fileNameFromUri(normalizedUri);
    if (!fileName.toLowerCase().endsWith('.litertlm')) {
      throw const FormatException(
        'The Hugging Face URL must point directly to a .litertlm file.',
      );
    }
    return normalizedUri;
  }

  String _fileNameFromUri(Uri uri) {
    final segments = uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (segments.isEmpty) {
      throw const FormatException('Unable to determine the LiteRT file name.');
    }
    final fileName = segments.last;
    if (!fileName.toLowerCase().endsWith('.litertlm')) {
      throw const FormatException('Unable to determine the LiteRT file name.');
    }
    return fileName;
  }

  String _createId(String fileName) {
    final micros = DateTime.now().microsecondsSinceEpoch;
    final suffix = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'litert-$micros-$suffix';
  }

  String _sanitizeFileName(String fileName) {
    final sanitized = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
    if (sanitized.toLowerCase().endsWith('.litertlm')) return sanitized;
    return '$sanitized.litertlm';
  }

  String _displayNameFromFileName(String fileName) {
    final withoutExtension = fileName.replaceFirst(
      RegExp(r'\.litertlm$', caseSensitive: false),
      '',
    );
    return withoutExtension
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
