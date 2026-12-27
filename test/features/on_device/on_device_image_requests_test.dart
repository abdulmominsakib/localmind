import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' as gemma;
import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart' as llama;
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
  @override
  void cancelGeneration() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Engine implements llama.LlamaEngine {
  final List<List<llama.LlamaChatMessage>> requests = [];
  Stream<llama.LlamaCompletionChunk> Function()? onCreate;

  @override
  Future<bool> get supportsVision => Future.value(true);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #setModel || #dispose:
        return Future<void>.value();
      case #backend:
        return _Backend();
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
    final service = OnDeviceLlamaService(engineFactory: () => engine);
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

  test('GGUF announces the wait after a stopped image turn', () async {
    final engine = _Engine();
    final encoding = StreamController<llama.LlamaCompletionChunk>();
    engine.onCreate = () => encoding.stream;
    final service = await loadLlama(engine);

    final stopped = send(service, _user('u1', image: imagePath)).listen((_) {});
    while (engine.requests.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    unawaited(stopped.cancel());
    engine.onCreate = null;

    final waiting = await send(service, _user('u2')).toList();
    expect(_announcesImage(waiting), isTrue);

    // That turn produced output, so the encode is over.
    final after = await send(service, _user('u3')).toList();
    expect(_announcesImage(after), isFalse);
    await encoding.close();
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
          server: Server(
            id: 'on-device',
            name: 'On-Device',
            type: ServerType.onDevice,
            host: '',
            port: 0,
            createdAt: DateTime.utc(2026),
            lastConnectedAt: DateTime.utc(2026),
            status: ConnectionStatus.connected,
          ),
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
