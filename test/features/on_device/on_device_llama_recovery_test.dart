import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart' as llama;
import 'package:localmind/core/inference/local_inference.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_api_error.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';

class _FakeBackend implements llama.LlamaBackend {
  int cancelCount = 0;

  @override
  void cancelGeneration() => cancelCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubEngine implements llama.LlamaEngine {
  _StubEngine({this.onCreate});

  final Stream<llama.LlamaCompletionChunk> Function(bool enableThinking)?
  onCreate;
  final _FakeBackend backendInstance = _FakeBackend();
  final List<bool> thinkingCalls = [];
  final List<int> maxTokensCalls = [];
  bool disposed = false;

  @override
  Future<bool> get supportsVision => Future.value(false);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #setModel:
        return Future<void>.value();
      case #backend:
        return backendInstance;
      case #dispose:
        disposed = true;
        return Future<void>.value();
      case #chatTemplate:
        return Future.value(
          const llama.LlamaChatTemplateResult(prompt: 'prompt'),
        );
      case #getTokenCount:
        return Future.value(1);
      case #create:
        final thinking = invocation.namedArguments[#enableThinking] as bool;
        thinkingCalls.add(thinking);
        final genParams =
            invocation.namedArguments[#params] as llama.GenerationParams?;
        if (genParams != null) maxTokensCalls.add(genParams.maxTokens);
        if (onCreate != null) return onCreate!(thinking);
        return Stream.value(_chunk(content: 'ok', finishReason: 'stop'));
      default:
        return super.noSuchMethod(invocation);
    }
  }
}

llama.LlamaCompletionChunk _chunk({
  String? content,
  String? thinking,
  String? finishReason,
}) {
  return llama.LlamaCompletionChunk.fromJson({
    'id': 'chunk',
    'object': 'chat.completion.chunk',
    'created': 0,
    'model': 'test',
    'choices': [
      {
        'index': 0,
        'delta': {'content': ?content, 'thinking': ?thinking},
        'finish_reason': ?finishReason,
      },
    ],
  });
}

OnDeviceModel _testModel() => ImportedGgufModelMetadata(
  id: 'gguf-test',
  name: 'GGUF Test',
  filePath: '/tmp/gguf-test.gguf',
  fileSizeBytes: 4,
  importedAt: DateTime.utc(2026),
  source: OnDeviceImportedSource.localFile,
).toOnDeviceModel();

Message _user(String id, String text) => Message(
  id: id,
  conversationId: 'c1',
  role: MessageRole.user,
  content: text,
  createdAt: DateTime.utc(2026),
);

void main() {
  test(
    'auxiliary turn disables thinking and is preempted by user turn',
    () async {
      final coordinator = InferenceCoordinator();
      final auxGate = StreamController<llama.LlamaCompletionChunk>();
      var callIndex = 0;
      final engine = _StubEngine(
        onCreate: (thinking) {
          callIndex++;
          if (callIndex == 1) {
            return auxGate.stream;
          }
          return Stream.value(
            _chunk(content: 'User reply', finishReason: 'stop'),
          );
        },
      );
      final service = OnDeviceLlamaService(
        engineFactory: () => engine,
        coordinator: coordinator,
      );
      await service.loadModel(_testModel());

      final auxEvents = <ChatResponse>[];
      final auxSub = service
          .sendMessage(
            modelId: 'gguf-test',
            messages: [_user('title-generation-prompt', 'Name this chat')],
            params: ChatParameters.defaults().copyWith(reasoningEnabled: true),
          )
          .listen(auxEvents.add);

      // Wait until the auxiliary generation has actually started.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(engine.thinkingCalls, [false]);

      final userEvents = await service
          .sendMessage(
            modelId: 'gguf-test',
            messages: [_user('u-1', 'Hello')],
            params: ChatParameters.defaults().copyWith(reasoningEnabled: true),
          )
          .toList();

      await auxSub.cancel();
      await auxGate.close();

      expect(engine.backendInstance.cancelCount, greaterThanOrEqualTo(1));
      expect(
        userEvents.where((e) => e.type == ChatResponseType.error),
        isEmpty,
      );
      expect(
        userEvents
            .where((e) => e.type == ChatResponseType.message)
            .map((e) => e.content)
            .join(),
        'User reply',
      );
    },
  );

  test(
    'cancelling a stream calls cancelGeneration and releases lease',
    () async {
      final coordinator = InferenceCoordinator();
      final controller = StreamController<llama.LlamaCompletionChunk>();
      final engine = _StubEngine(onCreate: (_) => controller.stream);
      final service = OnDeviceLlamaService(
        engineFactory: () => engine,
        coordinator: coordinator,
      );
      await service.loadModel(_testModel());

      final sub = service
          .sendMessage(
            modelId: 'gguf-test',
            messages: [_user('u-1', 'Hold open')],
            params: ChatParameters.defaults(),
          )
          .listen((_) {});

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await sub.cancel();
      await controller.close();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(engine.backendInstance.cancelCount, greaterThanOrEqualTo(1));
      final nextLease = coordinator.tryAcquire();
      expect(nextLease, isNotNull);
      nextLease!.release();
    },
  );

  test('broken context error triggers reload so next turn succeeds', () async {
    final engines = <_StubEngine>[];
    final service = OnDeviceLlamaService(
      engineFactory: () {
        final index = engines.length;
        final engine = _StubEngine(
          onCreate: (_) {
            if (index == 0) {
              return Stream.error(
                llama.LlamaStateException(
                  'This context is unusable after a llama.cpp exception in llama_decode. '
                  'Unload the model and load it again.',
                ),
              );
            }
            return Stream.value(
              _chunk(content: 'Recovered', finishReason: 'stop'),
            );
          },
        );
        engines.add(engine);
        return engine;
      },
    );
    await service.loadModel(_testModel());

    final firstEvents = await service
        .sendMessage(
          modelId: 'gguf-test',
          messages: [_user('u-1', 'First')],
          params: ChatParameters.defaults(),
        )
        .toList();
    final firstError = firstEvents.firstWhere(
      (e) => e.type == ChatResponseType.error,
    );
    final parsed = ChatApiError.tryParse(firstError.content);
    expect(parsed?.code, ChatApiError.onDeviceEngineFailedCode);
    expect(engines, hasLength(2));
    expect(engines.first.disposed, isTrue);

    final secondEvents = await service
        .sendMessage(
          modelId: 'gguf-test',
          messages: [_user('u-2', 'Second')],
          params: ChatParameters.defaults(),
        )
        .toList();
    expect(
      secondEvents
          .where((e) => e.type == ChatResponseType.message)
          .map((e) => e.content)
          .join(),
      'Recovered',
    );
  });

  test('context limit error maps to onDeviceContextLimitExceededCode', () async {
    final engines = <_StubEngine>[];
    final service = OnDeviceLlamaService(
      engineFactory: () {
        final engine = _StubEngine(
          onCreate: (_) => Stream.error(
            Exception(
              'ContextLimitException: exceeding the maximum number of tokens allowed',
            ),
          ),
        );
        engines.add(engine);
        return engine;
      },
    );
    await service.loadModel(_testModel());

    final events = await service
        .sendMessage(
          modelId: 'gguf-test',
          messages: [_user('u-1', 'Too long')],
          params: ChatParameters.defaults(),
        )
        .toList();
    final error = events.firstWhere((e) => e.type == ChatResponseType.error);
    expect(
      ChatApiError.tryParse(error.content)?.code,
      ChatApiError.onDeviceContextLimitExceededCode,
    );
    expect(engines, hasLength(1));
  });

  test('propagates finishReason length on done response', () async {
    final engine = _StubEngine(
      onCreate: (_) => Stream.fromIterable([
        _chunk(thinking: 'Long reasoning'),
        _chunk(finishReason: 'length'),
      ]),
    );
    final service = OnDeviceLlamaService(engineFactory: () => engine);
    await service.loadModel(_testModel());

    final events = await service
        .sendMessage(
          modelId: 'gguf-test',
          messages: [_user('u-1', 'Think hard')],
          params: ChatParameters.defaults(),
        )
        .toList();
    final done = events.firstWhere((e) => e.type == ChatResponseType.done);
    expect(done.stopReason, 'length');
  });

  test(
    'uses effectiveContextLength when sendMaxTokens is false, but caps auxiliary turns',
    () async {
      final engine = _StubEngine();
      final service = OnDeviceLlamaService(engineFactory: () => engine);
      await service.loadModel(_testModel(), contextLength: 8192);

      await service
          .sendMessage(
            modelId: 'gguf-test',
            messages: [_user('u-1', 'Full reply')],
            params: ChatParameters.defaults().copyWith(
              contextLength: 8192,
              maxTokens: 1024,
              sendMaxTokens: false,
            ),
          )
          .toList();

      await service
          .sendMessage(
            modelId: 'gguf-test',
            messages: [_user('title-generation-prompt', 'Name chat')],
            params: ChatParameters.defaults().copyWith(
              contextLength: 8192,
              maxTokens: 32,
              sendMaxTokens: false,
            ),
          )
          .toList();

      expect(engine.maxTokensCalls, [8192, 32]);
    },
  );
}
