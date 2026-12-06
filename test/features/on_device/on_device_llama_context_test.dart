import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart' as llama;
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/on_device/data/imported_gguf_model_repository.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_llama_service.dart';

/// Records the exact messages each generation hands to llama.cpp.
class _PromptEngine implements llama.LlamaEngine {
  final prompts = <List<String>>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #setModel:
        return Future<void>.value();
      case #backend:
        return _Backend();
      case #dispose:
        return Future<void>.value();
      case #supportsVision:
        return Future.value(false);
      case #chatTemplate:
        return Future.value(
          const llama.LlamaChatTemplateResult(prompt: 'test'),
        );
      case #getTokenCount:
        return Future.value(1);
      case #create:
        final messages =
            invocation.positionalArguments[0] as List<llama.LlamaChatMessage>;
        prompts.add([for (final m in messages) '${m.role.name}: ${m.content}']);
        return Stream.value(
          llama.LlamaCompletionChunk.fromJson({
            'id': 'chunk',
            'object': 'chat.completion.chunk',
            'created': 0,
            'model': 'test',
            'choices': [
              {
                'index': 0,
                'delta': {'content': 'Reply'},
              },
            ],
          }),
        );
      default:
        return super.noSuchMethod(invocation);
    }
  }
}

class _Backend implements llama.LlamaBackend {
  @override
  void cancelGeneration() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Message _msg(
  String id,
  MessageRole role,
  String content, {
  String chat = 'c',
}) => Message(
  id: id,
  conversationId: chat,
  role: role,
  content: content,
  createdAt: DateTime.utc(2026),
);

void main() {
  late _PromptEngine engine;
  late OnDeviceLlamaService service;

  setUp(() async {
    engine = _PromptEngine();
    service = OnDeviceLlamaService(
      engineFactory: () => engine,
      reasoningPreference: (_) => false,
    );
    await service.loadModel(
      ImportedGgufModelMetadata(
        id: 'test',
        name: 'Test',
        filePath: '/tmp/test.gguf',
        fileSizeBytes: 4,
        importedAt: DateTime.utc(2026),
        source: OnDeviceImportedSource.localFile,
      ).toOnDeviceModel(),
    );
  });

  tearDown(() => service.unloadModel());

  Future<List<String>> send(
    List<Message> messages, {
    String? savedPrompt = 'You are a chef.',
  }) async {
    await service
        .sendMessage(
          modelId: 'test',
          messages: messages,
          params: ChatParameters.defaults().copyWith(systemPrompt: savedPrompt),
        )
        .toList();
    return engine.prompts.last;
  }

  test('the chat\'s system message reaches the model, not just the saved '
      'prompt', () async {
    final prompt = await send([
      _msg('s', MessageRole.system, 'You are a chef.\n\nAbout the user: Sam.'),
      _msg('u1', MessageRole.user, 'Dinner?'),
    ]);
    expect(prompt, [
      'system: You are a chef.\n\nAbout the user: Sam.',
      'user: Dinner?',
    ]);
  });

  test('falls back to the saved prompt without a system message', () async {
    final prompt = await send([_msg('u1', MessageRole.user, 'Dinner?')]);
    expect(prompt, ['system: You are a chef.', 'user: Dinner?']);
  });

  test('earlier turns are kept on the next message', () async {
    final system = _msg('s', MessageRole.system, 'Be brief.');
    await send([system, _msg('u1', MessageRole.user, 'My name is Sam.')]);
    final prompt = await send([
      system,
      _msg('u1', MessageRole.user, 'My name is Sam.'),
      _msg('a1', MessageRole.assistant, 'Hi Sam.'),
      _msg('u2', MessageRole.user, 'What is my name?'),
    ]);
    expect(prompt, [
      'system: Be brief.',
      'user: My name is Sam.',
      'assistant: Hi Sam.',
      'user: What is my name?',
    ]);
  });

  test('a system message that changes per turn keeps the history', () async {
    await send([
      _msg('s', MessageRole.system, 'Web results: A'),
      _msg('u1', MessageRole.user, 'First'),
    ]);
    final prompt = await send([
      _msg('s', MessageRole.system, 'Web results: B'),
      _msg('u1', MessageRole.user, 'First'),
      _msg('a1', MessageRole.assistant, 'One'),
      _msg('u2', MessageRole.user, 'Second'),
    ]);
    expect(prompt, [
      'system: Web results: B',
      'user: First',
      'assistant: One',
      'user: Second',
    ]);
  });

  test('regenerating a reply does not repeat the turn', () async {
    final turn = [
      _msg('u1', MessageRole.user, 'First'),
      _msg('a1', MessageRole.assistant, 'One'),
      _msg('u2', MessageRole.user, 'Second'),
    ];
    await send(turn);
    final prompt = await send([...turn, _msg('a2', MessageRole.assistant, '')]);
    expect(prompt, [
      'system: You are a chef.',
      'user: First',
      'assistant: One',
      'user: Second',
    ]);
  });

  test('switching chats does not leak the other chat\'s history', () async {
    await send([
      _msg('u1', MessageRole.user, 'Secret A', chat: 'a'),
      _msg('a1', MessageRole.assistant, 'Noted', chat: 'a'),
      _msg('u2', MessageRole.user, 'More A', chat: 'a'),
    ]);
    final prompt = await send([_msg('b1', MessageRole.user, 'Hi', chat: 'b')]);
    expect(prompt, ['system: You are a chef.', 'user: Hi']);
  });
}
