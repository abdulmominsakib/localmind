# Apple MLX Support (`apple_mlx`)

Local Flutter plugin for LocalMind's Apple MLX support: on-device LLM text
generation through a native Swift bridge, plus experimental Dart wrappers around
`speech_mlx` and `mlx_audio`.

> **Development status:** LLM inference runs on iOS through
> [`mlx-swift-lm`](https://github.com/ml-explore/mlx-swift-lm) and needs a
> physical device (MLX does not run in the iOS Simulator). Building the plugin
> needs Xcode's Metal Toolchain (`xcodebuild -downloadComponent MetalToolchain`).
> The speech dependencies target macOS Apple Silicon and are not integrated into
> the LocalMind mobile app.

## Capabilities

### 1. LLM Text Generation (`AppleMlxLlmManager` & `AppleMlxPlugin`)
- **Native Swift plugin** (`ios/apple_mlx`): loads a downloaded mlx-community
  model folder (`config.json`, tokenizer files, `*.safetensors`) with
  `mlx-swift-lm` and streams the reply.
- **Channels, not FFI**: MethodChannel `apple_mlx/llm` (`load({modelPath})`,
  `unload`, `isLoaded`) and EventChannel `apple_mlx/llm/generate`. Each listen
  takes `{messages, temperature, maxTokens?, thinking}` and emits
  `{type: chunk|reasoning, text}` events, then `{type: done}`. Cancelling the
  subscription stops generation.

### 2. Speech-To-Text (`AppleMlxSpeechManager` & `speech_mlx` / `mlx_audio`)
- **macOS only**: These dependencies do not provide iOS speech inference.
- **Parakeet-TDT & Whisper**: High-accuracy local speech recognition.
- **Isolate Offloading**: Dedicated worker isolates keep audio processing and resampling off the UI isolate.

### 3. Text-To-Speech (`PocketTTS`)
- **Neural Voice Synthesis**: Real-time voice generation with incremental PCM streaming.
- **Voices**: Built-in multi-voice support (`alba`, `marius`, `javert`, `jean`).

### 4. Conversational Turn Detection (`SmartTurn`)
- **Smart Turn v3.2**: Sub-millisecond endpoint classifier to determine whether a speaker finished speaking during a voice conversation.

---

## Quickstart

### LLM Text Generation

```dart
import 'package:apple_mlx/apple_mlx.dart';

Future<void> main() async {
  final llm = AppleMlxLlmManager();

  // 1. Load a downloaded MLX model folder
  await llm.loadModel(modelPath: '/path/to/Qwen2.5-0.5B-Instruct-4bit');

  // 2. Stream generation
  final stream = llm.generateStream(
    messages: [
      {'role': 'user', 'content': 'Explain quantum computing in simple terms.'},
    ],
    temperature: 0.7,
  );

  await for (final delta in stream) {
    if (delta.reasoningContent != null) {
      print('[Thinking] ${delta.reasoningContent}');
    }
    if (delta.content != null) {
      print(delta.content);
    }
  }

  // 3. Clean up
  await llm.dispose();
}
```

### STT and TTS Audio

```dart
import 'package:apple_mlx/apple_mlx.dart';

Future<void> main() async {
  final speech = AppleMlxSpeechManager();
  await speech.initialize();

  // Transcribe audio
  final text = await speech.transcribeWavFile('input.wav');
  print('Transcript: $text');

  // Synthesize voice
  await speech.synthesizeToWav(
    text: 'Hello from Apple MLX on LocalMind!',
    outputPath: 'output.wav',
    voice: 'alba',
  );

  await speech.dispose();
}
```
