import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/tts/data/kokoro_tts_downloader.dart';
import 'package:localmind/features/tts/data/kokoro_tts_model.dart';
import 'package:localmind/features/tts/providers/tts_worker.dart';
import 'package:path/path.dart' as p;

void main() {
  group('kokoro engine id', () {
    test('engineIdFromString maps kokoro and falls back safely', () {
      expect(engineIdFromString('kokoro'), EngineId.kokoro);
      expect(engineIdFromString('piper'), EngineId.piper);
      expect(engineIdFromString('nonsense'), EngineId.system);
    });

    test('engine meta and voices resolve', () {
      expect(EngineMeta.forEngine(EngineId.kokoro), EngineMeta.kokoro);
      expect(voicesForEngine(EngineId.kokoro), kokoroVoices);
      expect(EngineMeta.kokoro.voiceCount, kokoroVoices.length);
    });
  });

  group('kokoro speaker ids', () {
    test('voices follow the v0_19 sid order', () {
      const expected = [
        'af',
        'af_bella',
        'af_nicole',
        'af_sarah',
        'af_sky',
        'am_adam',
        'am_michael',
        'bf_emma',
        'bf_isabella',
        'bm_george',
        'bm_lewis',
      ];
      expect(kokoroVoices.map((v) => v.id).toList(), expected);
      for (var i = 0; i < expected.length; i++) {
        expect(resolveTtsSpeakerId(EngineId.kokoro, expected[i]), i);
      }
    });

    test('genders follow the id prefix and unknown voices use sid 0', () {
      for (final voice in kokoroVoices) {
        expect(voice.gender, voice.id.contains('m_') ? 'm' : 'f');
      }
      expect(resolveTtsSpeakerId(EngineId.kokoro, 'missing'), 0);
    });
  });

  group('KokoroTtsDownloader.isBundleComplete', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('kokoro_test_'));
    tearDown(() => dir.deleteSync(recursive: true));

    void writeAll({String? skip}) {
      for (final name in [
        KokoroTtsModel.modelFileName,
        KokoroTtsModel.voicesFileName,
        KokoroTtsModel.tokensFileName,
      ]) {
        if (name != skip) File(p.join(dir.path, name)).writeAsBytesSync([1]);
      }
      if (KokoroTtsModel.dataDirName != skip) {
        Directory(p.join(dir.path, KokoroTtsModel.dataDirName)).createSync();
      }
    }

    test('is complete only with every file present', () async {
      expect(await KokoroTtsDownloader.isBundleComplete(dir), isFalse);
      writeAll();
      expect(await KokoroTtsDownloader.isBundleComplete(dir), isTrue);
    });

    test('is incomplete when any piece is missing', () async {
      for (final skip in [
        KokoroTtsModel.modelFileName,
        KokoroTtsModel.voicesFileName,
        KokoroTtsModel.tokensFileName,
        KokoroTtsModel.dataDirName,
      ]) {
        for (final e in dir.listSync()) {
          e.deleteSync(recursive: true);
        }
        writeAll(skip: skip);
        expect(await KokoroTtsDownloader.isBundleComplete(dir), isFalse);
      }
    });
  });

  test('validateTtsModelFiles requires voices for Kokoro', () {
    final root = Directory.systemTemp.createTempSync('kokoro_guard_');
    addTearDown(() => root.deleteSync(recursive: true));
    final model = File(p.join(root.path, 'model.int8.onnx'))
      ..writeAsBytesSync([1]);
    final tokens = File(p.join(root.path, 'tokens.txt'))
      ..writeAsStringSync('a 1');
    expect(
      () => validateTtsModelFiles(
        TtsInitRequest(
          engineId: EngineId.kokoro,
          modelPath: model.path,
          voicesPath: '',
          tokensPath: tokens.path,
          dataDir: '',
          lexicon: '',
        ),
      ),
      throwsStateError,
    );
  });
}
