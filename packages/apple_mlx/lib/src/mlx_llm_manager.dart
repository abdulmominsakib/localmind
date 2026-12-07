import 'dart:async';

import 'package:flutter/services.dart';

import 'mlx_capabilities.dart';

/// Represents streaming chunk delta from an MLX LLM generation.
class AppleMlxChatDelta {
  /// Regular content delta chunk.
  final String? content;

  /// Reasoning / thinking delta chunk (if model supports thinking).
  final String? reasoningContent;

  /// Whether generation is finished.
  final bool isDone;

  /// Raw chunk data if available.
  final Map<String, Object?>? rawData;

  const AppleMlxChatDelta({
    this.content,
    this.reasoningContent,
    this.isDone = false,
    this.rawData,
  });
}

/// Native bridge used by [AppleMlxLlmManager].
///
/// The default implementation talks to the iOS plugin over platform channels.
/// Tests can provide a fake.
abstract interface class AppleMlxLlmPlatform {
  /// Loads the model stored in [modelPath] (the directory holding config.json
  /// and the weights). Throws a [PlatformException] on failure.
  Future<void> load(String modelPath);

  Future<void> unload();

  Future<bool> isLoaded();

  /// Starts one generation. Each event is a map with `type` of `chunk`,
  /// `reasoning` or `done` and an optional `text`. Cancelling the
  /// subscription stops native generation.
  Stream<Map<Object?, Object?>> generate(Map<String, Object?> arguments);
}

/// [AppleMlxLlmPlatform] backed by the `apple_mlx/llm` platform channels.
class AppleMlxChannelPlatform implements AppleMlxLlmPlatform {
  AppleMlxChannelPlatform({MethodChannel? methodChannel, EventChannel? events})
    : _methods = methodChannel ?? const MethodChannel('apple_mlx/llm'),
      _events = events ?? const EventChannel('apple_mlx/llm/generate');

  final MethodChannel _methods;
  final EventChannel _events;

  @override
  Future<void> load(String modelPath) =>
      _methods.invokeMethod<void>('load', {'modelPath': modelPath});

  @override
  Future<void> unload() => _methods.invokeMethod<void>('unload');

  @override
  Future<bool> isLoaded() async =>
      await _methods.invokeMethod<bool>('isLoaded') ?? false;

  @override
  Stream<Map<Object?, Object?>> generate(Map<String, Object?> arguments) {
    return _events
        .receiveBroadcastStream(arguments)
        .map((event) => event is Map ? event : const <Object?, Object?>{});
  }
}

/// High-level client for native on-device MLX text generation.
///
/// Check [AppleMlxCapabilities.nativeLlmInferenceAvailable] before exposing
/// this manager as an inference backend.
class AppleMlxLlmManager {
  AppleMlxLlmManager({AppleMlxLlmPlatform? platform})
    : _platform = platform ?? AppleMlxChannelPlatform();

  final AppleMlxLlmPlatform _platform;
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  /// Loads the MLX model in [modelPath] (directory containing config.json,
  /// tokenizer files and *.safetensors). Replaces any previously loaded model.
  Future<void> loadModel({required String modelPath}) async {
    _isModelLoaded = false;
    await _platform.load(modelPath);
    _isModelLoaded = true;
  }

  /// Streams generated deltas. Always ends with exactly one `isDone` delta
  /// unless the native side reports an error, which is forwarded as an error.
  ///
  /// Cancelling the returned subscription immediately cancels the native
  /// generation. (A plain `async*` would defer cancellation until the next
  /// event arrives, so a controller is used instead.)
  Stream<AppleMlxChatDelta> generateStream({
    required List<Map<String, String>> messages,
    double temperature = 0.7,
    int? maxTokens,
    bool thinking = true,
  }) {
    if (!_isModelLoaded) {
      return Stream.error(
        StateError(
          'AppleMlxLlmManager: Model is not loaded. Call loadModel() first.',
        ),
      );
    }

    late final StreamController<AppleMlxChatDelta> controller;
    StreamSubscription<Map<Object?, Object?>>? subscription;

    controller = StreamController<AppleMlxChatDelta>(
      onListen: () {
        final events = _platform.generate({
          'messages': messages,
          'temperature': temperature,
          'maxTokens': maxTokens,
          'thinking': thinking,
        });
        subscription = events.listen(
          (event) {
            final type = event['type'];
            if (type == 'done') {
              unawaited(subscription?.cancel());
              controller.add(const AppleMlxChatDelta(isDone: true));
              controller.close();
              return;
            }
            final text = event['text'];
            if (text is! String || text.isEmpty) return;
            final raw = event.map((k, v) => MapEntry(k.toString(), v));
            if (type == 'chunk') {
              controller.add(AppleMlxChatDelta(content: text, rawData: raw));
            } else if (type == 'reasoning') {
              controller.add(
                AppleMlxChatDelta(reasoningContent: text, rawData: raw),
              );
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
            controller.close();
          },
          onDone: () {
            // The native stream closed without an explicit done event.
            if (!controller.isClosed) {
              controller.add(const AppleMlxChatDelta(isDone: true));
              controller.close();
            }
          },
          cancelOnError: true,
        );
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  /// Unloads the model and releases native memory.
  Future<void> dispose() async {
    _isModelLoaded = false;
    try {
      await _platform.unload();
    } catch (_) {}
  }
}
