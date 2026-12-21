import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/core/services/generated_image_files.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/image_generation_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/providers/picture_tag_providers.dart';
import 'package:localmind/features/chat/utils/picture_tags.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/data/models/stable_diffusion_options.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _textServer = Server(
  id: 'text',
  name: 'LM Studio',
  type: ServerType.lmStudio,
  host: '127.0.0.1',
  port: 1234,
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

final _sdServer = Server(
  id: 'sd',
  name: 'Forge',
  type: ServerType.stableDiffusion,
  host: '127.0.0.1',
  port: 7860,
  createdAt: DateTime.utc(2026),
  lastConnectedAt: DateTime.utc(2026),
);

const _reply =
    'Here is a kite:\n[picture]a red kite over green hills[/picture]\n'
    'And a lighthouse:\n[picture]a lighthouse at dusk[/picture]';

class _Harness {
  _Harness._(this.container, this.images, this.chat, this.directory);

  final ProviderContainer container;
  final _ImageService images;
  final _TextService chat;
  final Directory directory;

  ChatNotifier get notifier => container.read(chatProvider.notifier);

  static Future<_Harness> create({
    bool enabled = true,
    String modelId = 'dreamshaper_8',
    _ImageService? images,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final directory = await Directory.systemTemp.createTemp(
      'localmind-picture-tags-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final imageService = images ?? _ImageService();
    final chat = _TextService(_reply);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        storageDirectoryProvider.overrideWith((_) async => directory),
        serversProvider.overrideWith(_Servers.new),
        conversationsProvider.overrideWith(_Conversations.new),
        chatProvider.overrideWith(_ChatNotifier.new),
        chatMcpConfigProvider.overrideWith(_McpConfig.new),
        chatBackgroundServiceProvider.overrideWithValue(_Background()),
        voiceModeProvider.overrideWith(_VoiceMode.new),
        imageGenerationServiceProvider.overrideWithValue(imageService),
        chatServiceFactoryProvider.overrideWithValue((_) => chat),
        chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
        activeChatTargetProvider.overrideWithValue(
          ActiveChatTarget(
            server: _textServer,
            selectedModel: ModelInfo(
              id: 'qwen',
              name: 'Qwen',
              serverType: _textServer.type,
              serverId: _textServer.id,
            ),
            effectiveModelId: 'qwen',
            modelLabel: 'Qwen',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(serversProvider.future);
    final settings = container.read(settingsProvider.notifier);
    settings.setPictureTagsEnabled(enabled);
    settings.setPictureTagModel(serverId: _sdServer.id, modelId: modelId);
    await container
        .read(stableDiffusionOptionsProvider(_sdServer.id).notifier)
        .save(const StableDiffusionOptions(steps: 20, width: 640, height: 384));
    await container
        .read(chatProvider.notifier)
        .loadConversation(
          Conversation(
            id: 'chat',
            title: 'Pictures',
            serverId: _textServer.id,
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
        );
    return _Harness._(container, imageService, chat, directory);
  }

  /// The reply once [test] holds for it.
  Future<Message> reply(bool Function(Message reply) test) {
    final done = Completer<Message>();
    void check(ChatState state) {
      final last = state.messages.lastOrNull;
      if (!state.isStreaming &&
          last?.role == MessageRole.assistant &&
          test(last!) &&
          !done.isCompleted) {
        done.complete(last);
      }
    }

    final subscription = container.listen(
      chatProvider,
      (_, state) => check(state),
    );
    check(container.read(chatProvider));
    return done.future
        .timeout(const Duration(seconds: 3))
        .whenComplete(subscription.close);
  }

  Map<int, PictureTagStatus> status(String messageId) =>
      container.read(pictureTagStatusProvider)[messageId] ?? const {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'draws each tag with the Stable Diffusion model and attaches it in order',
    () async {
      final h = await _Harness.create();
      final drawn = h.reply((m) => (m.attachmentPaths?.length ?? 0) == 2);
      await h.notifier.sendMessage('Show me a kite and a lighthouse.');
      final reply = await drawn;

      expect(reply.content, _reply);
      expect(h.images.prompts, [
        'a red kite over green hills',
        'a lighthouse at dusk',
      ]);
      expect(h.images.formats, everyElement(ImageApiFormat.automatic1111));
      expect(
        h.images.endpoints,
        everyElement(_sdServer.imageGenerationEndpoint),
      );
      expect(h.images.models, everyElement('dreamshaper_8'));
      expect(
        h.images.options,
        everyElement(
          const StableDiffusionOptions(steps: 20, width: 640, height: 384),
        ),
      );
      expect(
        reply.attachmentPaths!.map(
          (p) => GeneratedImageFiles.pictureIndexOf(p, reply.id),
        ),
        [0, 1],
      );
      for (final path in reply.attachmentPaths!) {
        expect(await File(path).readAsBytes(), [1, 2, 3]);
      }
      expect(
        (h.notifier as _ChatNotifier).saved[reply.id]!.attachmentPaths,
        reply.attachmentPaths,
      );
      expect(h.status(reply.id), isEmpty);

      // The chat model was told how to draw.
      final sent = await h.chat.messages.future;
      final system = sent.where((m) => m.role == MessageRole.system);
      expect(system.single.content, contains(pictureTagInstruction));
    },
  );

  test('a failed tag is reported on its own and can be redrawn', () async {
    final images = _ImageService(failFirst: true);
    final h = await _Harness.create(images: images);
    final partly = h.reply((m) => (m.attachmentPaths?.length ?? 0) == 1);
    await h.notifier.sendMessage('Show me.');
    final reply = await partly;

    await pumpEventQueue();
    expect(
      GeneratedImageFiles.pictureIndexOf(
        reply.attachmentPaths!.single,
        reply.id,
      ),
      1,
    );
    expect(reply.status, MessageStatus.complete);
    expect(h.status(reply.id)[0]?.state, PictureTagState.failed);
    expect(
      h.status(reply.id)[0]?.failureCode,
      ImageGenerationFailure.timeout.code,
    );

    final redrawn = h.reply((m) => (m.attachmentPaths?.length ?? 0) == 2);
    await h.notifier.redrawPictureTags(reply.id);
    final fixed = await redrawn;
    expect(
      fixed.attachmentPaths!.map(
        (p) => GeneratedImageFiles.pictureIndexOf(p, fixed.id),
      ),
      [0, 1],
    );
    // Only the missing tag was drawn again.
    expect(images.prompts, [
      'a red kite over green hills',
      'a lighthouse at dusk',
      'a red kite over green hills',
    ]);
    expect(h.status(fixed.id), isEmpty);
  });

  test(
    'without an image model, tags are marked and nothing is drawn',
    () async {
      final h = await _Harness.create(modelId: '');
      final done = h.reply((m) => m.status == MessageStatus.complete);
      await h.notifier.sendMessage('Show me.');
      final reply = await done;
      await pumpEventQueue();

      expect(h.images.prompts, isEmpty);
      expect(reply.attachmentPaths ?? const [], isEmpty);
      expect(
        h.status(reply.id).values.map((s) => s.state),
        everyElement(PictureTagState.noModel),
      );
      final sent = await h.chat.messages.future;
      expect(
        sent.any((m) => m.content.contains(pictureTagInstruction)),
        isFalse,
      );
    },
  );

  test('when picture tags are off, replies are left alone', () async {
    final h = await _Harness.create(enabled: false);
    final done = h.reply((m) => m.status == MessageStatus.complete);
    await h.notifier.sendMessage('Show me.');
    await done;
    await pumpEventQueue();
    expect(h.images.prompts, isEmpty);
    expect(h.container.read(pictureTagStatusProvider), isEmpty);
  });

  test('a reply deleted while drawing keeps no image', () async {
    final gate = Completer<void>();
    final images = _ImageService(gate: gate);
    final h = await _Harness.create(images: images);
    final done = h.reply((m) => m.status == MessageStatus.complete);
    await h.notifier.sendMessage('Show me.');
    final reply = await done;
    await pumpEventQueue();
    expect(h.status(reply.id)[0]?.state, PictureTagState.drawing);

    (h.notifier as _ChatNotifier).forget(reply.id);
    gate.complete();
    // The job writes and then discards a real file, so wait for it to end.
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (h.status(reply.id).isNotEmpty && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(h.status(reply.id), isEmpty);

    expect(images.prompts, ['a red kite over green hills']);
    expect(
      await Directory('${h.directory.path}/attachments')
          .list()
          .where((e) => e.path.contains('generated-image-'))
          .toList()
          .catchError((_) => <FileSystemEntity>[]),
      isEmpty,
    );
  });

  test('withPictureTagPath keeps tag order and replaces a tag', () {
    const id = 'abc';
    String p(int i) => '/a/attachments/generated-image-$id-p$i.png';
    expect(ChatNotifier.withPictureTagPath(null, p(1), id), [p(1)]);
    expect(ChatNotifier.withPictureTagPath([p(2)], p(0), id), [p(0), p(2)]);
    expect(
      ChatNotifier.withPictureTagPath(
        [p(0), '/a/attachments/generated-image-$id-p0.jpg'],
        p(0),
        id,
      ),
      [p(0)],
    );
  });
}

class _ChatNotifier extends ChatNotifier {
  final saved = <String, Message>{};

  @override
  ChatState build() => const ChatState();

  @override
  Future<List<Message>> loadConversationMessages(String conversationId) async =>
      saved.values.where((m) => m.conversationId == conversationId).toList();

  @override
  Future<void> persistMessage(Message message) async {
    saved[message.id] = message;
  }

  @override
  void persistImageTurn(Message message, {Message? user}) {
    if (user != null) saved[user.id] = user;
    saved[message.id] = message;
  }

  /// Stands in for a delete that lands while a picture is drawing: the
  /// saved row disappears, but the job keeps running.
  void forget(String messageId) => saved.remove(messageId);

  @override
  List<String>? persistPictureTagImage(String messageId, String path) {
    final message = saved[messageId];
    if (message == null) return null;
    final paths = ChatNotifier.withPictureTagPath(
      message.attachmentPaths,
      path,
      messageId,
    );
    saved[messageId] = message.copyWith(attachmentPaths: paths);
    return paths;
  }
}

class _ImageService extends ImageGenerationService {
  _ImageService({this.failFirst = false, this.gate}) : super(Dio());

  bool failFirst;
  final Completer<void>? gate;
  final prompts = <String>[];
  final formats = <ImageApiFormat>[];
  final endpoints = <String>[];
  final models = <String>[];
  final options = <StableDiffusionOptions>[];

  @override
  Future<GeneratedImage> generate({
    required Uri endpoint,
    required Map<String, String> authHeaders,
    required bool allowsUrlResults,
    required String modelId,
    required String prompt,
    required CancelToken cancelToken,
    ImageApiFormat format = ImageApiFormat.openAI,
    StableDiffusionOptions stableDiffusion = const StableDiffusionOptions(),
    Uri? localDreamControlEndpoint,
  }) async {
    prompts.add(prompt);
    formats.add(format);
    endpoints.add(endpoint.toString());
    models.add(modelId);
    options.add(stableDiffusion);
    if (gate != null) await gate!.future;
    if (failFirst) {
      failFirst = false;
      throw ImageGenerationFailure.timeout;
    }
    return GeneratedImage(Uint8List.fromList([1, 2, 3]), 'png');
  }
}

class _TextService implements ChatService {
  _TextService(this.reply);

  final String reply;
  final messages = Completer<List<Message>>();

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) async* {
    if (!this.messages.isCompleted) this.messages.complete(messages);
    yield ChatResponse(type: ChatResponseType.message, content: reply);
    yield const ChatResponse(type: ChatResponseType.done);
  }

  @override
  void cancelStream() {}
}

class _Servers extends ServersNotifier {
  @override
  Future<List<Server>> build() async => [_textServer, _sdServer];
}

class _Conversations extends ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => [];

  @override
  Future<void> syncConversationStats(
    String id, {
    required int messageCount,
    required int characterCount,
    String? preview,
  }) async {}

  @override
  Future<void> updateTokenCount(String id, int totalTokenCount) async {}

  @override
  Future<void> incrementPromptsProcessed(String id) async {}
}

class _McpConfig extends ChatMcpConfigNotifier {
  @override
  ChatMcpConfig build() => const ChatMcpConfig(enabled: false);
}

class _Background extends ChatBackgroundService {
  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}
}

class _VoiceMode extends VoiceModeNotifier {
  @override
  VoiceModeState build() => const VoiceModeState();
}
