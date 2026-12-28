import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' as gemma;
import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart' as llama;
import 'package:localmind/core/inference/local_inference.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_chat_service.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';
import 'package:localmind/features/servers/data/models/server.dart';

class _Backend implements llama.LlamaBackend {
  int cancelCount = 0;

  @override
  void cancelGeneration() => cancelCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Engine implements llama.LlamaEngine {
  @override
  final _Backend backend = _Backend();

  final List<List<llama.LlamaChatMessage>> requests = [];
  Stream<llama.LlamaCompletionChunk> Function()? onCreate;
  Future<bool> Function()? onSupportsVision;

  @override
  Future<bool> get supportsVision =>
      onSupportsVision?.call() ?? Future.value(true);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #setModel || #dispose:
        return Future<void>.value();
      case #chatTemplate:
        return Future.value(
          const llama.LlamaChatTemplateResult(prompt: 'prompt'),
        );
      case #getTokenCount:
        return Future.value(1);
      case #create:
        requests.add(
          List.of(
            invocation.positionalArguments.first
                as List<llama.LlamaChatMessage>,
          ),
        );
        return onCreate?.call() ?? Stream.value(_reply);
      default:
        return super.noSuchMethod(invocation);
    }
  }
}

final _reply = llama.LlamaCompletionChunk.fromJson({
  'id': 'chunk',
  'object': 'chat.completion.chunk',
  'created': 0,
  'model': 'test',
  'choices': [
    {
      'index': 0,
      'delta': {'content': 'ok'},
      'finish_reason': 'stop',
    },
  ],
});

class _Gemma implements OnDeviceInferenceService {
  final _Session session = _Session();

  @override
  bool get isLoaded => true;
  @override
  bool get currentModelSupportsVision => true;
  @override
  bool get supportsChatSessionReuse => false;

  @override
  Future<OnDeviceInferenceSession> createChat({
    String? systemInstruction,
    List<gemma.Tool> tools = const [],
    bool? supportImage,
    int? maxTokens,
  }) async => session;

  @override
  Future<void> recoverAfterInferenceFailure() async {}
}

class _Session implements OnDeviceInferenceSession {
  final List<gemma.Message> messages = [];

  @override
  Future<void> addQueryChunk(gemma.Message message) async =>
      messages.add(message);
  @override
  Stream<gemma.ModelResponse> generateChatResponseAsync() =>
      Stream.value(const gemma.TextResponse('ok'));
  @override
  Future<void> stopGeneration() async {}
  @override
  Future<void> close() async {}
}

Message _user(String id, {String? image}) => Message(
  id: id,
  conversationId: 'c1',
  role: MessageRole.user,
  content: 'Look',
  createdAt: DateTime.utc(2026),
  attachmentPaths: image == null ? null : [image],
);

bool _announcesImage(List<ChatResponse> events) =>
    events.any((e) => e.type == ChatResponseType.processingImage);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late String imagePath;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('img_request_');
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const ui.Color(0xFF336699), ui.BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(2048, 1024);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    imagePath = '${dir.path}/large.png';
    await File(imagePath).writeAsBytes(data!.buffer.asUint8List());
  });

  tearDown(() async => dir.delete(recursive: true));

  Future<void> expectCapped(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    expect((image.width, image.height), (1024, 512));
    image.dispose();
    codec.dispose();
  }

  Future<OnDeviceLlamaService> loadLlama(_Engine engine) async {
    final modelPath = '${dir.path}/model.gguf';
    final service = OnDeviceLlamaService(
      engineFactory: () => engine,
      coordinator: InferenceCoordinator(),
    );
    await service.loadModel(
      ImportedGgufModelMetadata(
        id: 'gguf-test',
        name: 'GGUF Test',
        filePath: modelPath,
        fileSizeBytes: 4,
        importedAt: DateTime.utc(2026),
        source: OnDeviceImportedSource.localFile,
      ).toOnDeviceModel(),
    );
    return service;
  }

  Stream<ChatResponse> send(OnDeviceLlamaService service, Message message) =>
      service.sendMessage(
        modelId: 'gguf-test',
        messages: [message],
        params: ChatParameters.defaults(),
      );

  test('GGUF announces image processing and sends capped bytes', () async {
    final engine = _Engine();
    final service = await loadLlama(engine);

    final events = await send(service, _user('u1', image: imagePath)).toList();

    expect(events.first.type, ChatResponseType.processingImage);
    final part = engine.requests.single.last.parts
        .whereType<llama.LlamaImageContent>()
        .single;
    expect(part.path, isNull);
    await expectCapped(part.bytes!);

    // A completed image turn leaves nothing for the next one to wait behind.
    final next = await send(service, _user('u2')).toList();
    expect(_announcesImage(next), isFalse);
  });

  final server = Server(
    id: 'on-device',
    name: 'On-Device',
    type: ServerType.onDevice,
    host: '',
    port: 0,
    createdAt: DateTime.utc(2026),
    lastConnectedAt: DateTime.utc(2026),
    status: ConnectionStatus.connected,
  );

  Stream<ChatResponse> sendChat(ChatService chat, Message message) =>
      chat.sendMessage(
        server: server,
        modelId: 'gguf-test',
        messages: [message],
        params: ChatParameters.defaults(),
      );

  test('GGUF Stop detaches before the image encoder returns', () async {
    final engine = _Engine();
    final started = Completer<void>();
    final encoding = StreamController<llama.LlamaCompletionChunk>(
      onListen: started.complete,
    );
    addTearDown(encoding.close);
    engine.onCreate = () => encoding.stream;
    final chat = OnDeviceLlamaChatService(await loadLlama(engine));
    final seen = <ChatResponse>[];
    final stopped = sendChat(
      chat,
      _user('u1', image: imagePath),
    ).listen(seen.add);
    await started.future.timeout(const Duration(seconds: 2));
    expect(_announcesImage(seen), isTrue);

    // ChatNotifier awaits subscription cancellation before calling cancelStream.
    await stopped.cancel().timeout(const Duration(seconds: 1));
    expect(engine.backend.cancelCount, 1);
    chat.cancelStream();
    expect(engine.backend.cancelCount, 1);
    engine.onCreate = null;

    final waiting = await sendChat(chat, _user('u2')).toList();
    expect(_announcesImage(waiting), isTrue);
    expect(waiting.last.type, ChatResponseType.done);
    expect(waiting.any((event) => event.content == 'ok'), isTrue);
    encoding.add(_reply);
    await encoding.close();
    expect(seen.map((event) => event.type), [ChatResponseType.processingImage]);

    // That turn produced output, so the encode is over.
    final after = await sendChat(chat, _user('u3')).toList();
    expect(_announcesImage(after), isFalse);
  });

  test('GGUF cancelStream releases a paused chat before resume', () async {
    final engine = _Engine();
    final started = Completer<void>();
    final encoding = StreamController<llama.LlamaCompletionChunk>(
      onListen: started.complete,
    );
    addTearDown(encoding.close);
    engine.onCreate = () => encoding.stream;
    final service = await loadLlama(engine);
    final chat = OnDeviceLlamaChatService(service);
    final subscription = sendChat(
      chat,
      _user('u1', image: imagePath),
    ).listen((_) {});
    addTearDown(subscription.cancel);
    await started.future.timeout(const Duration(seconds: 2));
    subscription.pause();
    chat.cancelStream();

    final lease = await service.coordinator!.acquireOrWait(
      timeout: const Duration(seconds: 1),
    );
    expect(lease, isNotNull);
    lease!.release();
    expect(engine.backend.cancelCount, 1);
    final done = subscription.asFuture<void>();
    subscription.resume();
    await done.timeout(const Duration(seconds: 1));
  });

  test('GGUF Stop can cancel an image waiting for a vision check', () async {
    final engine = _Engine();
    final chat = OnDeviceLlamaChatService(await loadLlama(engine));
    final checking = Completer<void>();
    final supported = Completer<bool>();
    engine.onSupportsVision = () {
      checking.complete();
      return supported.future;
    };
    final stopped = sendChat(
      chat,
      _user('u1', image: imagePath),
    ).listen((_) {});
    await checking.future.timeout(const Duration(seconds: 2));
    try {
      await stopped.cancel().timeout(const Duration(seconds: 1));
      chat.cancelStream();
      expect(engine.backend.cancelCount, 0);
      final next = await sendChat(chat, _user('u2')).toList();
      expect(next.last.type, ChatResponseType.done);
    } finally {
      supported.complete(true);
    }
    expect(engine.requests, hasLength(1));
  });

  test('LiteRT announces image processing and sends capped bytes', () async {
    final inference = _Gemma();
    final service = OnDeviceChatService(
      inference,
      imageCompressionEnabled: false,
    );
    addTearDown(service.dispose);

    final events = await service
        .sendMessage(
          server: server,
          modelId: 'gemma4-e2b-instruct',
          messages: [_user('u1', image: imagePath)],
          params: ChatParameters.defaults(),
        )
        .toList();

    expect(events.first.type, ChatResponseType.processingImage);
    await expectCapped(inference.session.messages.single.imageBytes!);
  });

  group('LiteRT vision backend', () {
    gemma.PreferredBackend? choose({
      gemma.PreferredBackend backend = gemma.PreferredBackend.gpu,
      bool supportsVision = true,
      bool isBuiltIn = false,
      TargetPlatform platform = TargetPlatform.android,
    }) => preferredVisionBackendFor(
      backend: backend,
      supportsVision: supportsVision,
      isBuiltIn: isBuiltIn,
      platform: platform,
    );

    test('asks for the GPU only for Android GPU vision models', () {
      expect(choose(), gemma.PreferredBackend.gpu);
      expect(choose(backend: gemma.PreferredBackend.cpu), isNull);
      expect(choose(backend: gemma.PreferredBackend.npu), isNull);
      expect(choose(supportsVision: false), isNull);
      expect(choose(isBuiltIn: true), isNull);
      expect(choose(platform: TargetPlatform.iOS), isNull);
    });

    test('retries once without the vision backend', () async {
      final attempts = <gemma.PreferredBackend?>[];
      final result = await loadWithVisionFallback<String>(
        visionBackend: gemma.PreferredBackend.gpu,
        load: (vision) async {
          attempts.add(vision);
          if (vision != null) throw Exception('unsupported');
          return 'model';
        },
      );
      expect(result, 'model');
      expect(attempts, [gemma.PreferredBackend.gpu, null]);

      attempts.clear();
      await expectLater(
        loadWithVisionFallback<String>(
          visionBackend: gemma.PreferredBackend.gpu,
          load: (vision) async {
            attempts.add(vision);
            throw Exception('broken model');
          },
        ),
        throwsException,
      );
      expect(attempts, hasLength(2));
    });

    test('discards a model that lost its GPU and reloads', () async {
      final discarded = <String>[];
      final result = await loadWithVisionFallback<String>(
        visionBackend: gemma.PreferredBackend.gpu,
        load: (vision) async => vision == null ? 'gpu text' : 'cpu text',
        isUsable: (model) => model != 'cpu text',
        discard: (model) async => discarded.add(model),
      );
      expect(result, 'gpu text');
      expect(discarded, ['cpu text']);
    });
  });
}
