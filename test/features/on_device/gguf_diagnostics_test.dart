import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/on_device/data/gguf_diagnostics.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';

import 'on_device_llama_reasoning_test.dart' show RecordingEngine;

OnDeviceModel _model() => ImportedGgufModelMetadata(
  id: 'diag',
  name: 'Diag',
  filePath: '/tmp/diag.gguf',
  fileSizeBytes: 4,
  importedAt: DateTime.utc(2026),
  source: OnDeviceImportedSource.localFile,
).toOnDeviceModel();

final _messages = [
  Message(
    id: 'u',
    conversationId: 'c',
    role: MessageRole.user,
    content: 'Hello',
    createdAt: DateTime.utc(2026),
  ),
];

void main() {
  group('GgufDiagnostics', () {
    test('a generation trace reports prefill, decode rate, CPU and faults', () {
      var now = DateTime.utc(2026, 1, 1, 12);
      var snapshot = const ProcessSnapshot(cpuTicks: 0, majorFaults: 10);
      final diagnostics = GgufDiagnostics(
        clock: () => now,
        snapshot: () => snapshot,
      );

      final trace = diagnostics.startGeneration('chat', modelId: 'm');
      expect(diagnostics.activeGenerations, 1);
      now = now.add(const Duration(seconds: 6));
      trace.chunk();
      now = now.add(const Duration(seconds: 20));
      trace.chunk();
      snapshot = const ProcessSnapshot(cpuTicks: 2600, majorFaults: 5010);
      trace.finish('done');
      trace.finish('cancelled');

      expect(diagnostics.activeGenerations, 0);
      expect(diagnostics.peakConcurrentGenerations, 1);
      final last = diagnostics.events.last;
      expect(last, contains('gen #1 done (chat)'));
      expect(last, contains('total=26000ms chunks=2'));
      expect(last, contains('firstChunk=6000ms'));
      expect(last, contains('decode=0.05chunks/s'));
      expect(last, contains('avgBusyCores=1.00'));
      expect(last, contains('majfltDelta=5000'));
      expect(diagnostics.events.where((e) => e.contains('cancelled')), isEmpty);
    });

    test('keeps only the newest events', () {
      final diagnostics = GgufDiagnostics(
        snapshot: () => const ProcessSnapshot(),
        maxEvents: 3,
      );
      for (var i = 0; i < 5; i++) {
        diagnostics.record('event $i');
      }
      expect(diagnostics.events, hasLength(3));
      expect(diagnostics.events.first, endsWith('event 2'));
      expect(diagnostics.report(), contains('event 4'));
    });
  });

  group('OnDeviceLlamaService diagnostics', () {
    GgufDiagnostics newDiagnostics() =>
        GgufDiagnostics(snapshot: () => const ProcessSnapshot());

    test('counts engines across load, reload and failed disposal', () async {
      final engines = <RecordingEngine>[];
      final diagnostics = newDiagnostics();
      final service = OnDeviceLlamaService(
        diagnostics: diagnostics,
        engineFactory: () {
          final engine = RecordingEngine();
          engines.add(engine);
          return engine;
        },
      );

      await service.loadModel(_model());
      await service.loadModel(_model(), useGpu: true);
      expect(diagnostics.enginesCreated, 2);
      expect(diagnostics.liveEngines, 1);

      engines.last.failDisposal = true;
      await expectLater(service.unloadModel(), throwsStateError);
      expect(diagnostics.failedDisposals, 1);
      expect(diagnostics.report(), contains('engine dispose FAILED'));
    });

    test('a finished chat generation is recorded as done', () async {
      final diagnostics = newDiagnostics();
      final service = OnDeviceLlamaService(
        diagnostics: diagnostics,
        engineFactory: RecordingEngine.new,
      );
      await service.loadModel(_model());

      await service
          .sendMessage(
            modelId: 'diag',
            messages: _messages,
            params: ChatParameters.defaults(),
          )
          .drain<void>();

      expect(diagnostics.generations, 1);
      expect(diagnostics.activeGenerations, 0);
      expect(diagnostics.report(), contains('gen #1 done (chat)'));
      expect(diagnostics.report(), isNot(contains('Hello')));
      await service.unloadModel();
    });

    test('a listener that stops early ends the trace as cancelled', () async {
      final diagnostics = newDiagnostics();
      final service = OnDeviceLlamaService(
        diagnostics: diagnostics,
        engineFactory: RecordingEngine.new,
      );
      await service.loadModel(_model());

      await service
          .sendMessage(
            modelId: 'diag',
            messages: _messages,
            params: ChatParameters.defaults(),
          )
          .first;

      expect(diagnostics.activeGenerations, 0);
      expect(diagnostics.report(), contains('gen #1 cancelled (chat)'));
      await service.unloadModel();
    });
  });

  group('thread priority (#157)', () {
    test('restores worker priority before loading and generating', () async {
      final diagnostics = GgufDiagnostics();
      var calls = 0;
      final service = OnDeviceLlamaService(
        diagnostics: diagnostics,
        engineFactory: RecordingEngine.new,
        restoreThreadPriority: () async {
          calls++;
          return calls == 1 ? 2 : 0;
        },
      );

      await service.loadModel(_model());
      expect(calls, 1);
      expect(
        diagnostics.report(),
        contains('restored 2 background worker thread(s) to default priority'),
      );

      await service
          .sendMessage(
            modelId: 'diag',
            messages: _messages,
            params: ChatParameters.defaults(),
          )
          .toList();
      expect(calls, greaterThanOrEqualTo(2));
      await service.unloadModel();
    });

    test('a failing restore does not stop the model loading', () async {
      final service = OnDeviceLlamaService(
        engineFactory: RecordingEngine.new,
        restoreThreadPriority: () async => throw StateError('no channel'),
      );

      await service.loadModel(_model());

      expect(service.isLoaded, isTrue);
      await service.unloadModel();
    });

    test('counts only Dart workers with a nice value above 0', () {
      String stat(String name, int nice) =>
          '123 ($name) S 1 1 0 0 -1 0 0 0 0 0 0 0 0 0 20 $nice 1 0';

      expect(
        ProcessSnapshot.isBackgroundWorker(stat('DartWorker', 10)),
        isTrue,
      );
      expect(
        ProcessSnapshot.isBackgroundWorker(stat('DartWorker', 0)),
        isFalse,
      );
      expect(
        ProcessSnapshot.isBackgroundWorker(stat('DartWorker', -10)),
        isFalse,
      );
      expect(
        ProcessSnapshot.isBackgroundWorker(stat('AsyncTask #1', 10)),
        isFalse,
      );
      expect(ProcessSnapshot.isBackgroundWorker('garbage'), isFalse);
    });
  });

  test('reads at least the resident set size on this platform', () {
    expect(ProcessSnapshot.read().rssKb, greaterThan(0));
  });
}
