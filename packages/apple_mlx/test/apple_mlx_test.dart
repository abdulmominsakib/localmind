import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apple_mlx/apple_mlx.dart';

void main() {
  group('AppleMlxSpeechManager', () {
    test('initializes with default configuration', () {
      final manager = AppleMlxSpeechManager();
      expect(manager.isInitialized, isFalse);
      expect(manager.config.defaultVoice, equals('alba'));
      expect(
        manager.config.sttModelId,
        equals(AppleMlxModelIds.parakeetTdt06b),
      );
      expect(manager.config.ttsModelId, equals(AppleMlxModelIds.pocketTts));
    });

    test('supports custom model configuration', () {
      final config = AppleMlxConfig(
        sttModelId: AppleMlxModelIds.whisperSmall,
        ttsModelId: AppleMlxModelIds.pocketTts,
        defaultVoice: 'marius',
      );
      final manager = AppleMlxSpeechManager(config: config);
      expect(manager.config.defaultVoice, equals('marius'));
      expect(manager.config.sttModelId, equals(AppleMlxModelIds.whisperSmall));
    });
  });

  group('AppleMlxLlmManager', () {
    test('instantiates with uninitialized state', () {
      final llm = AppleMlxLlmManager(platform: _FakePlatform());
      expect(llm.isModelLoaded, isFalse);
    });

    test('exposes popular MLX model identifiers', () {
      expect(AppleMlxModelIds.gemma4E2b, isNotEmpty);
      expect(AppleMlxModelIds.gemma22b, isNotEmpty);
      expect(AppleMlxModelIds.llama321b, isNotEmpty);
      expect(AppleMlxModelIds.qwen2505b, isNotEmpty);
    });

    test('loadModel marks the model loaded', () async {
      final platform = _FakePlatform();
      final llm = AppleMlxLlmManager(platform: platform);
      await llm.loadModel(modelPath: '/models/test');
      expect(llm.isModelLoaded, isTrue);
      expect(platform.loadedPath, '/models/test');
    });

    test('a failed load leaves the model unloaded', () async {
      final llm = AppleMlxLlmManager(
        platform: _FakePlatform(
          loadError: PlatformException(code: 'load_failed'),
        ),
      );
      await expectLater(
        llm.loadModel(modelPath: '/models/test'),
        throwsA(isA<PlatformException>()),
      );
      expect(llm.isModelLoaded, isFalse);
    });

    test('generateStream requires a loaded model', () {
      final llm = AppleMlxLlmManager(platform: _FakePlatform());
      expect(llm.generateStream(messages: const []).toList(), throwsStateError);
    });

    test(
      'maps chunk, reasoning and done events with one terminal delta',
      () async {
        final platform = _FakePlatform(
          events: const [
            {'type': 'reasoning', 'text': 'thought'},
            {'type': 'chunk', 'text': 'answer'},
            {'type': 'done'},
          ],
        );
        final llm = AppleMlxLlmManager(platform: platform);
        await llm.loadModel(modelPath: '/models/test');

        final deltas = await llm
            .generateStream(
              messages: const [
                {'role': 'user', 'content': 'hello'},
              ],
              temperature: 0.5,
              maxTokens: 64,
              thinking: false,
            )
            .toList();

        expect(deltas, hasLength(3));
        expect(deltas[0].reasoningContent, 'thought');
        expect(deltas[1].content, 'answer');
        expect(deltas.last.isDone, isTrue);
        expect(deltas.where((d) => d.isDone), hasLength(1));
        expect(platform.lastArguments?['temperature'], 0.5);
        expect(platform.lastArguments?['maxTokens'], 64);
        expect(platform.lastArguments?['thinking'], false);
      },
    );

    test(
      'emits a terminal delta when the stream closes without done',
      () async {
        final llm = AppleMlxLlmManager(platform: _FakePlatform());
        await llm.loadModel(modelPath: '/models/test');
        final deltas = await llm.generateStream(messages: const []).toList();
        expect(deltas, hasLength(1));
        expect(deltas.single.isDone, isTrue);
      },
    );

    test('cancelling the subscription cancels the platform stream', () async {
      final platform = _FakePlatform(hold: true);
      final llm = AppleMlxLlmManager(platform: platform);
      await llm.loadModel(modelPath: '/models/test');

      final received = <AppleMlxChatDelta>[];
      final sub = llm.generateStream(messages: const []).listen(received.add);
      await Future<void>.delayed(Duration.zero);
      platform.controller!.add({'type': 'chunk', 'text': 'a'});
      await Future<void>.delayed(Duration.zero);
      expect(received, hasLength(1));
      expect(platform.cancelled, isFalse);

      await sub.cancel();
      expect(platform.cancelled, isTrue);
    });

    test('dispose unloads the native model', () async {
      final platform = _FakePlatform();
      final llm = AppleMlxLlmManager(platform: platform);
      await llm.loadModel(modelPath: '/models/test');
      await llm.dispose();
      expect(llm.isModelLoaded, isFalse);
      expect(platform.unloadCount, 1);
    });
  });

  test('native LLM inference is enabled for Apple platforms', () {
    expect(AppleMlxCapabilities.nativeLlmInferenceAvailable, isTrue);
    expect(
      AppleMlxCapabilities.nativeLlmUnavailableReason,
      contains('Apple platforms'),
    );
  });
}

class _FakePlatform implements AppleMlxLlmPlatform {
  _FakePlatform({this.loadError, this.events = const [], this.hold = false});

  final Object? loadError;
  final List<Map<Object?, Object?>> events;
  final bool hold;
  String? loadedPath;
  int unloadCount = 0;
  bool cancelled = false;
  Map<String, Object?>? lastArguments;
  StreamController<Map<Object?, Object?>>? controller;

  @override
  Future<void> load(String modelPath) async {
    if (loadError != null) throw loadError!;
    loadedPath = modelPath;
  }

  @override
  Future<void> unload() async => unloadCount++;

  @override
  Future<bool> isLoaded() async => loadedPath != null;

  @override
  Stream<Map<Object?, Object?>> generate(Map<String, Object?> arguments) {
    lastArguments = arguments;
    if (!hold) return Stream.fromIterable(events);
    controller = StreamController<Map<Object?, Object?>>(
      onCancel: () => cancelled = true,
    );
    return controller!.stream;
  }
}
