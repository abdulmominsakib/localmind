import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/on_device/data/gguf_header_inspector.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';
import 'package:localmind/features/on_device/utils/on_device_error_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

import 'gguf_test_file.dart';
import 'on_device_llama_reasoning_test.dart' show RecordingEngine;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('localmind_gguf_header_');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  File fileNamed(String name) => File('${tempDir.path}/$name');

  group('inspectGgufHeader', () {
    test('flags a Qwen3.5 file that holds only the MTP draft layer', () async {
      final file = await writeMtpOnlyQwen35Gguf(fileNamed('mtp.gguf'));

      final summary = await inspectGgufHeader(file);

      expect(summary, isNotNull);
      expect(summary!.architecture, 'qwen35');
      expect(summary.nextnPredictLayers, 1);
      expect(summary.hasFirstTrunkLayer, isFalse);
      expect(summary.isMtpOnly, isTrue);
      await expectLater(
        ensureGgufIsRunnable(file),
        throwsA(isA<UnsupportedGgufException>()),
      );
    });

    test('accepts a full model that also bundles MTP layers', () async {
      final file = await writeGgufHeader(
        fileNamed('full.gguf'),
        metadata: {
          'general.architecture': 'qwen35',
          'qwen35.nextn_predict_layers': 1,
        },
        tensors: ['token_embd.weight', 'blk.0.attn_norm.weight'],
      );

      final summary = await inspectGgufHeader(file);

      expect(summary!.hasFirstTrunkLayer, isTrue);
      expect(summary.isMtpOnly, isFalse);
      await ensureGgufIsRunnable(file);
    });

    test('accepts hyper-connection models probed by hc_attn_norm', () async {
      final file = await writeGgufHeader(
        fileNamed('hc.gguf'),
        metadata: {
          'general.architecture': 'qwen4exp',
          'qwen4exp.nextn_predict_layers': 1,
        },
        tensors: ['blk.0.hc_attn_norm.weight'],
      );

      expect((await inspectGgufHeader(file))!.isMtpOnly, isFalse);
    });

    test('accepts models without MTP layers', () async {
      final file = await writeGgufHeader(
        fileNamed('plain.gguf'),
        metadata: {'general.architecture': 'llama'},
        tensors: ['token_embd.weight'],
      );

      expect((await inspectGgufHeader(file))!.isMtpOnly, isFalse);
    });

    test('does not flag later shards of a split model', () async {
      final file = await writeGgufHeader(
        fileNamed('model-00002-of-00002.gguf'),
        metadata: {
          'general.architecture': 'qwen35',
          'qwen35.nextn_predict_layers': 1,
          'split.count': 2,
        },
        tensors: ['blk.30.attn_norm.weight'],
      );

      expect((await inspectGgufHeader(file))!.isMtpOnly, isFalse);
    });

    test('reads 64-bit metadata values', () async {
      final file = await writeGgufHeader(
        fileNamed('u64.gguf'),
        metadata: {
          'general.architecture': 'glm4moe',
          'glm4moe.nextn_predict_layers': const GgufUint64(1),
        },
      );

      expect((await inspectGgufHeader(file))!.isMtpOnly, isTrue);
    });

    test('lets truncated or foreign headers through', () async {
      final truncated = fileNamed('truncated.gguf');
      await truncated.writeAsBytes([0x47, 0x47, 0x55, 0x46, 3, 0]);
      final foreign = fileNamed('foreign.gguf');
      await foreign.writeAsBytes(List.filled(64, 0));

      expect(await inspectGgufHeader(truncated), isNull);
      expect(await inspectGgufHeader(foreign), isNull);
      expect(await inspectGgufHeader(fileNamed('missing.gguf')), isNull);
      await ensureGgufIsRunnable(truncated);
    });
  });

  test('importing an MTP-only GGUF fails and leaves no copy', () async {
    final source = await writeMtpOnlyQwen35Gguf(
      fileNamed('Qwen3.5-2B-MTP.gguf'),
    );
    final modelsDir = await Directory('${tempDir.path}/models').create();
    SharedPreferences.setMockInitialValues({});
    final repository = ImportedGgufModelRepository(
      await SharedPreferences.getInstance(),
      Dio(),
      modelsDirectoryProvider: () async => modelsDir,
    );

    await expectLater(
      repository.importFromPath(source.path),
      throwsA(isA<UnsupportedGgufException>()),
    );
    expect(repository.load(), isEmpty);
    expect(modelsDir.listSync(), isEmpty);
  });

  test(
    'loading an already imported MTP-only GGUF never reaches llama.cpp',
    () async {
      final file = await writeMtpOnlyQwen35Gguf(fileNamed('mtp.gguf'));
      var engines = 0;
      final service = OnDeviceLlamaService(
        engineFactory: () {
          engines++;
          return RecordingEngine();
        },
      );
      final model = ImportedGgufModelMetadata(
        id: 'mtp-only',
        name: 'MTP only',
        filePath: file.path,
        fileSizeBytes: await file.length(),
        importedAt: DateTime.utc(2026),
        source: OnDeviceImportedSource.localFile,
      ).toOnDeviceModel();

      Object? error;
      try {
        await service.loadModel(model);
      } catch (e) {
        error = e;
      }

      expect(error, isA<UnsupportedGgufException>());
      expect(engines, 0);
      expect(formatOnDeviceError(error!), mtpOnlyGgufMessage);
    },
  );
}
