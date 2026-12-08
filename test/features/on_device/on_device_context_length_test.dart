import 'dart:async';

import 'package:flutter_edge_ai/flutter_edge_ai.dart' as gemma;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/crash_report_service.dart';
import 'package:localmind/features/chat/data/chat_api_error.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/providers/chat_params_providers.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/data/on_device_chat_service.dart';
import 'package:localmind/features/on_device/data/on_device_gemma_service.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OnDeviceModel.parseLitertKvCacheLimit', () {
    test('parses ekv token limits from LiteRT filenames', () {
      expect(
        OnDeviceModel.parseLitertKvCacheLimit(
          'Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.litertlm',
        ),
        4096,
      );
      expect(
        OnDeviceModel.parseLitertKvCacheLimit(
          'mobile_actions_q8_ekv1024.litertlm',
        ),
        1024,
      );
    });

    test('returns null when no ekv token limit is present', () {
      expect(
        OnDeviceModel.parseLitertKvCacheLimit('gemma-4-E2B-it.litertlm'),
        isNull,
      );
      expect(
        OnDeviceModel.parseLitertKvCacheLimit('Qwen3-0.6B.litertlm'),
        isNull,
      );
    });
  });

  group('OnDeviceModel.effectiveMaxContextLength and clampContextLength', () {
    test(
      'curated qwen2.5-1.5b-instruct caps effectiveMaxContextLength at 4096',
      () {
        final model = OnDeviceModel.allCuratedModels.firstWhere(
          (m) => m.id == 'qwen2.5-1.5b-instruct',
        );

        expect(model.effectiveMaxContextLength, 4096);
        expect(model.clampContextLength(16384), 4096);
        expect(model.clampContextLength(2048), 2048);
      },
    );

    test(
      'imported LiteRT model prefers ekv4096 cap over larger maxContextLength',
      () {
        const model = OnDeviceModel(
          id: 'imported-litert-qwen',
          name: 'Imported LiteRT Qwen',
          huggingFaceUrl:
              'https://huggingface.co/example/model_q8_ekv4096.litertlm',
          fileSizeBytes: 1024,
          license: 'Apache-2.0',
          description: 'Imported LiteRT test model',
          minRamMb: 2048,
          parameterLabel: '1.5B',
          bestFor: 'Testing',
          languagesLabel: 'English',
          runtime: OnDeviceModelRuntime.gemma,
          format: OnDeviceModelFormat.litertlm,
          installFileName: 'custom_multi-prefill-seq_q8_ekv4096.litertlm',
          isImported: true,
          maxContextLength: 32768,
        );

        expect(model.effectiveMaxContextLength, 4096);
        expect(model.clampContextLength(16384), 4096);
      },
    );

    test(
      'imported GGUF model uses maxContextLength 32768 and clamps larger values',
      () {
        const model = OnDeviceModel(
          id: 'imported-gguf-model',
          name: 'Imported GGUF Model',
          huggingFaceUrl: 'https://huggingface.co/example/model.gguf',
          fileSizeBytes: 2048,
          license: 'MIT',
          description: 'Imported GGUF test model',
          minRamMb: 4096,
          parameterLabel: '3B',
          bestFor: 'Testing',
          languagesLabel: 'English',
          runtime: OnDeviceModelRuntime.llamaCpp,
          format: OnDeviceModelFormat.gguf,
          installFileName: 'model-q4_k_m.gguf',
          isImported: true,
          maxContextLength: 32768,
        );

        expect(model.effectiveMaxContextLength, 32768);
        expect(model.clampContextLength(65536), 32768);
        expect(model.clampContextLength(16384), 16384);
      },
    );

    test(
      'curated gemma4-e2b-instruct without ekv cap leaves 16384 unclamped',
      () {
        final model = OnDeviceModel.allCuratedModels.firstWhere(
          (m) => m.id == 'gemma4-e2b-instruct',
        );

        expect(model.effectiveMaxContextLength, isNull);
        expect(model.clampContextLength(16384), 16384);
      },
    );
  });

  group('isOnDeviceContextLimitError', () {
    test('returns true for exact issue #171 ContextLimitException error', () {
      const errorText =
          'ContextLimitException: The input token count does not fit the '
          'context window space left; the session was restored to before this '
          'turn. Send a shorter message, or close the session and open a new '
          'one. Native token counts: Exception: Stream error: '
          'RESOURCE_EXHAUSTED: Input token ids are too long. Exceeding the '
          'maximum number of tokens allowed: 4294 >= 4096';

      expect(isOnDeviceContextLimitError(errorText), isTrue);
      expect(isOnDeviceContextLimitError(Exception(errorText)), isTrue);
    });

    test('returns false for unrelated errors', () {
      expect(isOnDeviceContextLimitError('Network timeout'), isFalse);
      expect(isOnDeviceContextLimitError('FAILED_PRECONDITION'), isFalse);
      expect(
        isOnDeviceContextLimitError(Exception('Network timeout')),
        isFalse,
      );
      expect(
        isOnDeviceContextLimitError(Exception('FAILED_PRECONDITION')),
        isFalse,
      );
    });
  });

  group('OnDeviceChatService context length & overflow handling', () {
    late _FakeInferenceService inferenceService;
    late OnDeviceChatService chatService;

    setUp(() {
      CrashReportService.instance.resetForTesting();
      inferenceService = _FakeInferenceService();
      chatService = OnDeviceChatService(inferenceService);
    });

    tearDown(() {
      chatService.dispose();
      CrashReportService.instance.resetForTesting();
    });

    test('passes params.contextLength as maxTokens to createChat', () async {
      final done = chatService
          .sendMessage(
            server: _server(),
            modelId: 'qwen2.5-1.5b-instruct',
            messages: [
              _message('hello', id: 'user-1'),
              _message('', id: 'assistant-1', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 4096),
          )
          .drain<void>();

      await _waitFor(
        () =>
            inferenceService.sessions.length == 1 &&
            inferenceService.sessions.single.didGenerate,
      );
      final session = inferenceService.sessions.single;
      session.responses.add(const gemma.TextResponse('hi'));
      await session.responses.close();
      await done;

      expect(inferenceService.maxTokensHistory, [4096]);
    });

    test('changing params.contextLength invalidates retained session and opens '
        'a new chat with the new maxTokens', () async {
      final firstDone = chatService
          .sendMessage(
            server: _server(),
            modelId: 'gemma4-e2b-instruct',
            messages: [
              _message('first', id: 'user-1'),
              _message('', id: 'assistant-1', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 4096),
          )
          .drain<void>();

      await _waitFor(
        () =>
            inferenceService.sessions.length == 1 &&
            inferenceService.sessions.single.didGenerate,
      );
      final firstSession = inferenceService.sessions.single;
      firstSession.responses.add(const gemma.TextResponse('first answer'));
      await firstSession.responses.close();
      await firstDone;
      expect(firstSession.closeCount, 0);

      final secondDone = chatService
          .sendMessage(
            server: _server(),
            modelId: 'gemma4-e2b-instruct',
            messages: [
              _message('first', id: 'user-1'),
              _message(
                'first answer',
                id: 'assistant-1',
                role: MessageRole.assistant,
              ),
              _message('second', id: 'user-2'),
              _message('', id: 'assistant-2', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 8192),
          )
          .drain<void>();

      await _waitFor(
        () =>
            inferenceService.sessions.length == 2 &&
            inferenceService.sessions.last.didGenerate,
      );
      final secondSession = inferenceService.sessions.last;
      secondSession.responses.add(const gemma.TextResponse('second answer'));
      await secondSession.responses.close();
      await secondDone;

      expect(inferenceService.createCount, 2);
      expect(inferenceService.maxTokensHistory, [4096, 8192]);
      expect(firstSession.closeCount, 1);
    });

    test('ContextLimitException emits onDeviceContextLimitExceededCode and '
        'does not reuse the overflowed session on the next turn', () async {
      final firstDone = chatService
          .sendMessage(
            server: _server(),
            modelId: 'qwen2.5-1.5b-instruct',
            messages: [
              _message('first', id: 'user-1'),
              _message('', id: 'assistant-1', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 4096),
          )
          .drain<void>();

      await _waitFor(
        () =>
            inferenceService.sessions.length == 1 &&
            inferenceService.sessions.single.didGenerate,
      );
      final retained = inferenceService.sessions.single;
      retained.responses.add(const gemma.TextResponse('hello'));
      await retained.responses.close();
      await firstDone;
      expect(retained.closeCount, 0);

      final responses = <ChatResponse>[];
      final secondDone = chatService
          .sendMessage(
            server: _server(),
            modelId: 'qwen2.5-1.5b-instruct',
            messages: [
              _message('first', id: 'user-1'),
              _message('hello', id: 'assistant-1', role: MessageRole.assistant),
              _message('very long turn', id: 'user-2'),
              _message('', id: 'assistant-2', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 4096),
          )
          .listen(responses.add)
          .asFuture<void>();

      await _waitFor(() => retained.generationCount == 2);
      retained.responses.addError(
        Exception(
          'ContextLimitException: The input token count does not fit the '
          'context window space left; the session was restored to before '
          'this turn. Send a shorter message, or close the session and open '
          'a new one. Native token counts: Exception: Stream error: '
          'RESOURCE_EXHAUSTED: Input token ids are too long. Exceeding the '
          'maximum number of tokens allowed: 4294 >= 4096',
        ),
      );
      await secondDone;

      final errorResponse = responses.firstWhere(
        (response) => response.type == ChatResponseType.error,
      );
      expect(
        ChatApiError.tryParse(errorResponse.content!)?.code,
        ChatApiError.onDeviceContextLimitExceededCode,
      );
      expect(retained.closeCount, 1);
      expect(inferenceService.recoverCount, 0);

      // Next turn must open a fresh session rather than reusing the
      // overflowed one.
      final thirdDone = chatService
          .sendMessage(
            server: _server(),
            modelId: 'qwen2.5-1.5b-instruct',
            messages: [
              _message('fresh message', id: 'user-3'),
              _message('', id: 'assistant-3', role: MessageRole.assistant),
            ],
            params: ChatParameters.defaults().copyWith(contextLength: 4096),
          )
          .drain<void>();

      await _waitFor(
        () =>
            inferenceService.sessions.length == 2 &&
            inferenceService.sessions.last.didGenerate,
      );
      final fresh = inferenceService.sessions.last;
      fresh.responses.add(const gemma.TextResponse('ok'));
      await fresh.responses.close();
      await thirdDone;

      expect(inferenceService.createCount, 2);
    });
  });

  group('chatParamsProvider on-device context length clamping', () {
    test(
      'clamps contextLength to selectedModel.contextLength for on-device models',
      () {
        final container = ProviderContainer(
          overrides: [
            settingsProvider.overrideWith(
              () => _FakeSettingsNotifier(
                AppSettings(
                  contextLength: 16384,
                  contextLengthOverridden: true,
                ),
              ),
            ),
            selectedModelProvider.overrideWith(
              () => _FakeSelectedModelNotifier(
                ModelInfo(
                  id: 'qwen2.5-1.5b-instruct',
                  name: 'Qwen 2.5 1.5B Instruct',
                  contextLength: 4096,
                  serverType: ServerType.onDevice,
                  serverId: 'on-device',
                ),
              ),
            ),
            activeConversationProvider.overrideWith(
              () => _FakeActiveConversationNotifier(null),
            ),
            activeModelContextLengthProvider.overrideWith((ref) => null),
          ],
        );
        addTearDown(container.dispose);

        final params = container.read(chatParamsProvider);
        expect(params.contextLength, 4096);
      },
    );

    test(
      'does not clamp contextLength when selectedModel is not on-device',
      () {
        final container = ProviderContainer(
          overrides: [
            settingsProvider.overrideWith(
              () => _FakeSettingsNotifier(
                AppSettings(
                  contextLength: 16384,
                  contextLengthOverridden: true,
                ),
              ),
            ),
            selectedModelProvider.overrideWith(
              () => _FakeSelectedModelNotifier(
                ModelInfo(
                  id: 'llama3.2:3b',
                  name: 'Llama 3.2 3B',
                  contextLength: 4096,
                  serverType: ServerType.ollama,
                  serverId: 'ollama-local',
                ),
              ),
            ),
            activeConversationProvider.overrideWith(
              () => _FakeActiveConversationNotifier(null),
            ),
            activeModelContextLengthProvider.overrideWith((ref) => null),
          ],
        );
        addTearDown(container.dispose);

        final params = container.read(chatParamsProvider);
        expect(params.contextLength, 16384);
      },
    );
  });
}

class _FakeSettingsNotifier extends SettingsNotifier {
  _FakeSettingsNotifier(this._initial);

  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _FakeSelectedModelNotifier extends SelectedModelNotifier {
  _FakeSelectedModelNotifier(this._initial);

  final ModelInfo? _initial;

  @override
  ModelInfo? build() => _initial;
}

class _FakeActiveConversationNotifier extends ActiveConversationNotifier {
  _FakeActiveConversationNotifier(this._initial);

  final Conversation? _initial;

  @override
  Conversation? build() => _initial;
}

class _FakeInferenceService implements OnDeviceInferenceService {
  final List<_FakeInferenceSession> sessions = [];
  final List<int?> maxTokensHistory = [];
  int createCount = 0;
  int recoverCount = 0;

  @override
  bool get isLoaded => true;

  @override
  bool get supportsChatSessionReuse => true;

  @override
  bool currentModelSupportsVision = false;

  @override
  Future<OnDeviceInferenceSession> createChat({
    String? systemInstruction,
    List<gemma.Tool> tools = const [],
    bool? supportImage,
    int? maxTokens,
  }) async {
    createCount++;
    maxTokensHistory.add(maxTokens);
    final session = _FakeInferenceSession();
    sessions.add(session);
    return session;
  }

  @override
  Future<void> recoverAfterInferenceFailure() async {
    recoverCount++;
  }
}

class _FakeInferenceSession implements OnDeviceInferenceSession {
  final List<StreamController<gemma.ModelResponse>> _responseStreams = [];
  final List<gemma.Message> messages = [];
  int stopCount = 0;
  int closeCount = 0;
  bool didGenerate = false;

  int get generationCount => _responseStreams.length;
  StreamController<gemma.ModelResponse> get responses => _responseStreams.last;

  @override
  Future<void> addQueryChunk(gemma.Message message) async {
    messages.add(message);
  }

  @override
  Stream<gemma.ModelResponse> generateChatResponseAsync() {
    didGenerate = true;
    final responses = StreamController<gemma.ModelResponse>();
    _responseStreams.add(responses);
    return responses.stream;
  }

  @override
  Future<void> stopGeneration() async {
    stopCount++;
  }

  @override
  Future<void> close() async {
    closeCount++;
  }
}

Future<void> _waitFor(bool Function() condition) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  fail('Condition was not met');
}

Message _message(
  String content, {
  String? id,
  MessageRole role = MessageRole.user,
}) => Message(
  id: id ?? content,
  conversationId: 'conversation',
  role: role,
  content: content,
  createdAt: DateTime.utc(2026, 8, 9),
);

Server _server() => Server(
  id: 'on-device',
  name: 'On-Device',
  type: ServerType.onDevice,
  host: '',
  port: 0,
  createdAt: DateTime.utc(2026, 8, 9),
  lastConnectedAt: DateTime.utc(2026, 8, 9),
  status: ConnectionStatus.connected,
);
