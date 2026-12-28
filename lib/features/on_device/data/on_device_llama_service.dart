import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart' as llama;

import '../../../core/inference/local_inference.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/utils/async_operation_queue.dart';
import '../../../core/models/enums.dart';
import '../../chat/data/chat_api_error.dart';
import '../../chat/data/chat_service.dart';
import '../../chat/data/models/chat_parameters.dart';
import '../../chat/data/models/mcp_integration.dart';
import '../../chat/data/models/message.dart' hide ToolCallData;
import '../../chat/data/tools/tool_definition.dart';
import '../../chat/utils/attachment_helpers.dart';
import '../../chat/utils/image_upload_utils.dart';
import '../../servers/data/models/server.dart';
import 'gguf_diagnostics.dart';
import 'gguf_header_inspector.dart';
import 'models/on_device_model.dart';
import 'on_device_gemma_service.dart'
    show isOnDeviceContextLimitError, onDeviceGenerationDrainTimeout;

/// Whether [error] indicates the active llama.cpp engine or context is broken
/// or poisoned and must be unloaded and reloaded before the next turn.
bool isBrokenLlamaEngineError(Object error) {
  if (error is llama.LlamaContextException) return true;
  if (error is llama.LlamaStateException) return true;
  final message = error.toString().toLowerCase();
  return message.contains('is unusable after a llama.cpp exception') ||
      message.contains('context is broken') ||
      message.contains('llamaengine is disposed');
}

class OnDeviceLlamaService {
  OnDeviceLlamaService({
    this.reasoningPreference,
    this.engineFactory,
    this.coordinator,
    this.restoreThreadPriority,
    GgufDiagnostics? diagnostics,
  }) : diagnostics = diagnostics ?? GgufDiagnostics();

  /// How often a running generation re-checks thread priority.
  static const priorityCheckInterval = Duration(seconds: 2);

  final InferenceCoordinator? coordinator;

  /// Engine and generation history a user can copy when generation is slow.
  final GgufDiagnostics diagnostics;

  final llama.LlamaEngine Function()? engineFactory;

  /// Moves background-priority worker threads back to the default priority
  /// and returns how many it moved. llama.cpp creates its compute threads
  /// from the worker that runs the engine and they inherit its priority, so a
  /// background worker keeps every later GGUF generation slow (#157).
  final Future<int> Function()? restoreThreadPriority;

  Stopwatch? _sincePriorityCheck;

  /// Read at generation time so edits also apply to a model already in memory.
  final bool? Function(String modelId)? reasoningPreference;

  llama.LlamaEngine? _engine;
  llama.ChatSession? _session;
  OnDeviceModel? _currentModel;
  String? _currentModelId;
  String? _currentProjectorPath;
  int? _currentContextLength;
  bool? _currentUseGpu;
  final _lifecycle = AsyncOperationQueue();
  bool _isDisposed = false;
  Object? _retirementError;

  Future<void>? _activeGenerationFuture;

  /// Set while an image request has produced nothing yet. Native image
  /// encoding cannot be interrupted, so it stays set after Stop and the next
  /// request waits behind that encode.
  bool _imageEncodePending = false;

  String? get currentModelId => _currentModelId;
  bool get isLoaded => _engine != null && !_isDisposed;

  Future<bool> get supportsVision async {
    final engine = _engine;
    if (engine == null) return false;
    try {
      return await engine.supportsVision;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadModel(
    OnDeviceModel model, {
    int contextLength = 4096,
    bool useGpu = false,
  }) => _lifecycle.run(
    () => _loadModel(model, contextLength: contextLength, useGpu: useGpu),
  );

  Future<void> _loadModel(
    OnDeviceModel model, {
    int contextLength = 4096,
    bool useGpu = false,
  }) async {
    if (_isDisposed) {
      throw StateError('OnDeviceLlamaService has been disposed');
    }
    if (_retirementError != null) {
      throw StateError(
        'Previous GGUF engine could not shut down: $_retirementError',
      );
    }
    if (model.localPath == null || model.localPath!.isEmpty) {
      throw StateError('Imported GGUF model is missing a local file path');
    }

    final effectiveContextLength = model.clampContextLength(contextLength);
    final gpuLayers = useGpu ? llama.ModelParams.maxGpuLayers : 0;
    final alreadyLoaded = _engine != null && _currentModelId == model.id;
    final contextChanged = _currentContextLength != effectiveContextLength;
    final projectorChanged = _currentProjectorPath != model.projectorPath;

    if (alreadyLoaded &&
        !contextChanged &&
        !projectorChanged &&
        _currentUseGpu == useGpu) {
      return;
    }

    // Models imported before this check existed can still be MTP-only files
    // that would crash llama.cpp natively; fail them in Dart instead.
    await ensureGgufIsRunnable(File(model.localPath!));

    await _unloadModel();

    Log.info(
      'Loading GGUF model ${model.id} from ${model.localPath} '
      '(context=$effectiveContextLength, gpuLayers=$gpuLayers)',
    );
    final loadStartedAt = diagnostics.loadStarted(
      model.id,
      contextLength: effectiveContextLength,
      gpuLayers: gpuLayers,
    );
    await _restoreThreadPriority();
    final engine =
        engineFactory?.call() ?? llama.LlamaEngine(llama.LlamaBackend());
    diagnostics.engineCreated();
    try {
      final projectorPath = model.projectorPath;
      final hasProjector = projectorPath != null && projectorPath.isNotEmpty;
      if (hasProjector && !await File(projectorPath).exists()) {
        throw FileSystemException(
          'Configured multimodal projector file was not found',
          projectorPath,
        );
      }
      if (hasProjector) {
        Log.info('Loading multimodal projector from $projectorPath');
      }
      await engine.setModel(
        llama.LlamaModel(
          llama.ModelSource.path(model.localPath!),
          projector: hasProjector
              ? llama.ModelSource.path(projectorPath)
              : null,
        ),
        params: llama.ModelParams(
          contextSize: effectiveContextLength,
          gpuLayers: gpuLayers,
        ),
      );

      if (hasProjector) {
        final hasVision = await engine.supportsVision;
        if (!hasVision) {
          throw StateError(
            'Failed to load multimodal projector: the selected projector did '
            'not enable vision support.',
          );
        }
        Log.info('Multimodal projector loaded (supportsVision=$hasVision)');
      }
    } catch (loadError) {
      diagnostics.loadFinished(model.id, loadStartedAt, error: loadError);
      try {
        await engine.dispose();
        diagnostics.engineDisposed();
      } catch (error) {
        _retirementError = error;
        diagnostics.engineDisposed(error: error);
      }
      rethrow;
    }

    _engine = engine;
    _currentModel = model;
    _currentModelId = model.id;
    _currentUseGpu = useGpu;
    _currentProjectorPath = model.projectorPath;
    _currentContextLength = effectiveContextLength;
    _session = null;
    diagnostics.loadFinished(model.id, loadStartedAt);
    Log.info('GGUF model ${model.id} loaded successfully');
  }

  /// Resets the chat session so the next [sendMessage] starts from an empty
  /// history. Useful when the caller knows the upstream message list has been
  /// edited or regenerated outside of this service.
  void resetSession() {
    _session = null;
  }

  Stream<ChatResponse> sendMessage({
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
  }) {
    final controller = StreamController<ChatResponse>();
    final cancelSignal = Completer<void>();
    final runDone = Completer<void>();
    var cancelled = false;
    var cancelledByListener = false;
    var generationStarted = false;

    void cancelRun() {
      if (cancelled) return;
      cancelled = true;
      if (!cancelSignal.isCompleted) cancelSignal.complete();
      if (generationStarted) cancelGeneration();
    }

    controller.onCancel = () {
      cancelledByListener = true;
      cancelRun();
      return runDone.future;
    };

    final userMessages = messages
        .where((m) => m.role == MessageRole.user)
        .toList(growable: false);
    final isAuxiliary =
        userMessages.isNotEmpty &&
        auxiliaryOnDeviceMessageIds.contains(userMessages.last.id);

    InferenceLease? initialLease;
    if (isAuxiliary) {
      initialLease = coordinator?.tryAcquire(
        preemptible: true,
        onPreempt: cancelRun,
      );
      if (coordinator != null && initialLease == null) {
        if (!runDone.isCompleted) runDone.complete();
        scheduleMicrotask(() async {
          if (!controller.isClosed) {
            controller.add(
              const ChatResponse(
                type: ChatResponseType.error,
                content: 'The on-device model is busy.',
              ),
            );
            controller.add(const ChatResponse(type: ChatResponseType.done));
            await controller.close();
          }
        });
        return controller.stream;
      }
    }

    unawaited(
      _runSendMessage(
        controller: controller,
        initialLease: initialLease,
        isAuxiliary: isAuxiliary,
        modelId: modelId,
        messages: messages,
        params: params,
        isCancelled: () => cancelled,
        isCancelledByListener: () => cancelledByListener,
        cancelSignal: cancelSignal.future,
        runDone: runDone,
        onGenerationStartedChanged: (started) => generationStarted = started,
      ),
    );
    return controller.stream;
  }

  Future<void> _runSendMessage({
    required StreamController<ChatResponse> controller,
    required InferenceLease? initialLease,
    required bool isAuxiliary,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    required bool Function() isCancelled,
    required bool Function() isCancelledByListener,
    required Future<void> cancelSignal,
    required Completer<void> runDone,
    required void Function(bool started) onGenerationStartedChanged,
  }) async {
    void emit(ChatResponse response) {
      if (!isCancelled() && !controller.isClosed) {
        controller.add(response);
      }
    }

    void emitErrorAndDone(String content) {
      emit(ChatResponse(type: ChatResponseType.error, content: content));
      emit(const ChatResponse(type: ChatResponseType.done));
    }

    var lease = initialLease;
    if (!isAuxiliary && coordinator != null && lease == null) {
      lease = await coordinator!.acquireOrWait(
        timeout: onDeviceGenerationDrainTimeout + const Duration(seconds: 1),
        preemptAuxiliary: true,
        isCancelled: isCancelled,
        cancelSignal: cancelSignal,
      );
      if (isCancelled()) {
        lease?.release();
        if (!runDone.isCompleted) runDone.complete();
        if (!isCancelledByListener() && !controller.isClosed) {
          await controller.close();
        }
        return;
      }
      if (lease == null) {
        emitErrorAndDone('The on-device model is busy.');
        if (!runDone.isCompleted) runDone.complete();
        if (!isCancelledByListener() && !controller.isClosed) {
          await controller.close();
        }
        return;
      }
    }

    GgufGenerationTrace? trace;
    final prev = _activeGenerationFuture;
    final generationCompleter = Completer<void>();
    _activeGenerationFuture = generationCompleter.future;

    if (prev != null) {
      diagnostics.record('chat generation waiting for the previous one');
      try {
        await Future.any([prev, cancelSignal]);
      } catch (_) {}
      if (isCancelled()) {
        lease?.release();
        if (!generationCompleter.isCompleted) generationCompleter.complete();
        if (identical(_activeGenerationFuture, generationCompleter.future)) {
          _activeGenerationFuture = null;
        }
        if (!runDone.isCompleted) runDone.complete();
        if (!isCancelledByListener() && !controller.isClosed) {
          await controller.close();
        }
        return;
      }
    }

    try {
      if (_isDisposed) {
        emitErrorAndDone('GGUF engine disposed');
        return;
      }

      final effectiveContextLength =
          _currentModel?.clampContextLength(params.contextLength) ??
          params.contextLength;
      if (_engine != null &&
          _currentModelId == modelId &&
          _currentModel != null &&
          _currentContextLength != effectiveContextLength) {
        await _lifecycle.run(
          () => _loadModel(
            _currentModel!,
            contextLength: effectiveContextLength,
            useGpu: _currentUseGpu ?? false,
          ),
        );
      }

      if (isCancelled()) return;

      final engine = _engine;
      if (engine == null || _currentModelId != modelId) {
        emitErrorAndDone('GGUF model not loaded');
        return;
      }

      final userMessages = messages
          .where((m) => m.role == MessageRole.user)
          .toList(growable: false);
      if (userMessages.isEmpty) {
        emitErrorAndDone('GGUF chat requires a user message.');
        return;
      }

      final latestUserMessage = userMessages.last;
      if (_session == null || _currentContextLength != effectiveContextLength) {
        _session = llama.ChatSession(
          engine,
          maxContextTokens: effectiveContextLength,
        );
        _currentContextLength = effectiveContextLength;
      }

      // The caller's messages are the source of truth for the conversation:
      // they already reflect edits, regenerations, chat switches and context
      // truncation. Rebuild the session from them on every turn instead of
      // trusting what the session kept from an earlier call.
      final session = _session!;
      session.systemPrompt = systemPromptFor(messages, params);
      session.reset(keepSystemPrompt: true);
      final latestIndex = messages.lastIndexOf(latestUserMessage);
      for (final message in messages.take(latestIndex)) {
        final role = switch (message.role) {
          MessageRole.user => llama.LlamaChatRole.user,
          MessageRole.assistant => llama.LlamaChatRole.assistant,
          _ => null,
        };
        if (role == null) continue;
        final text = role == llama.LlamaChatRole.user
            ? await _withDocuments(message.content, message.attachmentPaths)
            : message.content.trim();
        if (text.isEmpty) continue;
        session.addMessage(
          llama.LlamaChatMessage.fromText(role: role, text: text),
        );
      }

      final text = await _withDocuments(
        latestUserMessage.content,
        latestUserMessage.attachmentPaths,
      );
      final imagePaths = [
        for (final path
            in latestUserMessage.attachmentPaths ?? const <String>[])
          if (AttachmentHelpers.isImagePath(path)) path,
      ];

      if (imagePaths.isNotEmpty) {
        // The worker may still be encoding a previously stopped image.
        final supportsVision = await Future.any([
          engine.supportsVision,
          cancelSignal.then((_) => false),
        ]);
        if (isCancelled()) return;
        if (!supportsVision) {
          emitErrorAndDone(
            const ChatApiError(
              message:
                  'The active model does not support image attachments. '
                  'Please attach a vision projector (mmproj) to this model or select a vision-supported model.',
              code: ChatApiError.onDeviceVisionNotSupportedCode,
            ).encode(),
          );
          return;
        }
      }

      if (text.isEmpty && imagePaths.isEmpty) {
        emitErrorAndDone(
          'GGUF chat requires a text prompt or image attachment.',
        );
        return;
      }

      if (isCancelled()) return;

      if (!isAuxiliary && (imagePaths.isNotEmpty || _imageEncodePending)) {
        emit(const ChatResponse(type: ChatResponseType.processingImage));
      }

      final contentParts = <llama.LlamaContentPart>[];
      if (text.isNotEmpty) {
        contentParts.add(llama.LlamaTextContent(text));
      } else {
        contentParts.add(const llama.LlamaTextContent('Describe this image.'));
      }
      for (final imagePath in imagePaths) {
        contentParts.add(await _imageContent(imagePath));
      }
      if (isCancelled()) return;

      final enableThinking = isAuxiliary
          ? false
          : (reasoningPreference?.call(modelId) ??
                params.reasoningEnabled ??
                true);

      trace = diagnostics.startGeneration(
        'chat',
        modelId: modelId,
        promptChars: text.length,
        historyMessages: latestIndex,
      );
      await _restoreThreadPriority();
      if (isCancelled()) {
        trace.finish('cancelled');
        return;
      }
      onGenerationStartedChanged(true);
      if (imagePaths.isNotEmpty) _imageEncodePending = true;
      String? lastFinishReason;
      final cancelFuture = cancelSignal.then((_) => false);
      final iterator = StreamIterator(
        _session!.create(
          contentParts,
          enableThinking: enableThinking,
          params: llama.GenerationParams(
            maxTokens: (isAuxiliary || params.sendMaxTokens)
                ? params.maxTokens
                : effectiveContextLength,
            temp: params.temperature,
            topP: params.topP,
            topK: params.topK ?? 40,
            minP: params.minP ?? 0.0,
            penalty: params.repeatPenalty ?? 1.1,
          ),
        ),
      );
      try {
        while (!isCancelled() &&
            await Future.any<bool>([iterator.moveNext(), cancelFuture])) {
          if (isCancelled()) break;
          _imageEncodePending = false;
          final chunk = iterator.current;
          if (chunk.choices.isEmpty) continue;
          trace.chunk();
          _restoreThreadPriorityIfDue();
          final choice = chunk.choices.first;
          if (choice.finishReason != null && choice.finishReason!.isNotEmpty) {
            lastFinishReason = choice.finishReason;
          }
          final delta = choice.delta;
          final reasoning = delta.thinking;
          if (reasoning != null && reasoning.isNotEmpty) {
            emit(
              ChatResponse(
                type: ChatResponseType.reasoning,
                reasoningContent: reasoning,
              ),
            );
          }
          final content = delta.content;
          if (content != null && content.isNotEmpty) {
            emit(
              ChatResponse(type: ChatResponseType.message, content: content),
            );
          }
        }
        if (isCancelled()) {
          trace.finish('cancelled');
        } else {
          _imageEncodePending = false;
          trace.finish('done');
          emit(
            ChatResponse(
              type: ChatResponseType.done,
              stopReason: lastFinishReason,
            ),
          );
        }
      } catch (e) {
        if (isCancelled()) {
          trace.finish('cancelled');
          return;
        }
        _imageEncodePending = false;
        trace.finish('error');
        Log.error('GGUF inference error: $e');
        if (isOnDeviceContextLimitError(e)) {
          resetSession();
          emitErrorAndDone(
            ChatApiError(
              message: 'GGUF inference error: $e',
              code: ChatApiError.onDeviceContextLimitExceededCode,
            ).encode(),
          );
        } else if (!_isDisposed && isBrokenLlamaEngineError(e)) {
          final modelToReload = _currentModel;
          final contextToReload = _currentContextLength;
          final useGpuToReload = _currentUseGpu ?? false;
          _session = null;
          emitErrorAndDone(
            ChatApiError(
              message: 'GGUF inference error: $e',
              code: ChatApiError.onDeviceEngineFailedCode,
            ).encode(),
          );
          if (modelToReload != null && _retirementError == null) {
            try {
              await _lifecycle.run(() async {
                await _unloadModel();
                await _loadModel(
                  modelToReload,
                  contextLength: contextToReload ?? params.contextLength,
                  useGpu: useGpuToReload,
                );
              });
            } catch (recoveryError) {
              Log.error('GGUF model recovery failed: $recoveryError');
            }
          }
        } else {
          emitErrorAndDone('GGUF inference error: $e');
        }
      } finally {
        onGenerationStartedChanged(false);
        if (isCancelled()) {
          unawaited(iterator.cancel().catchError((Object _) {}));
        } else {
          await iterator.cancel().catchError((Object _) {});
        }
      }
    } finally {
      // A listener that stops early (Stop, chat switch) lands here.
      trace?.finish('cancelled');
      lease?.release();
      if (!generationCompleter.isCompleted) {
        generationCompleter.complete();
      }
      if (identical(_activeGenerationFuture, generationCompleter.future)) {
        _activeGenerationFuture = null;
      }
      if (!runDone.isCompleted) runDone.complete();
      if (!isCancelledByListener() && !controller.isClosed) {
        await controller.close();
      }
    }
  }

  static Future<llama.LlamaImageContent> _imageContent(String path) async {
    try {
      return llama.LlamaImageContent(
        bytes: await ImageUploadUtils.prepareOnDeviceImageBytes(File(path)),
      );
    } catch (e) {
      Log.warning('Could not downscale image $path: $e');
      return llama.LlamaImageContent(path: path);
    }
  }

  /// The system prompt for a chat turn: the system message the chat built
  /// (which carries memory, web results and one-reply instructions on top of
  /// the chat's own prompt), or the chat's saved prompt when there is none.
  @visibleForTesting
  static String? systemPromptFor(
    List<Message> messages,
    ChatParameters params,
  ) {
    final fromChat = [
      for (final m in messages)
        if (m.role == MessageRole.system && m.content.trim().isNotEmpty)
          m.content.trim(),
    ].join('\n\n');
    if (fromChat.isNotEmpty) return fromChat;
    final saved = params.systemPrompt?.trim();
    return (saved == null || saved.isEmpty) ? null : saved;
  }

  /// [content] with the text of any attached documents appended.
  static Future<String> _withDocuments(
    String content,
    List<String>? paths,
  ) async {
    var text = content;
    for (final path in paths ?? const <String>[]) {
      if (!AttachmentHelpers.isDocumentPath(path)) continue;
      final docText = await AttachmentHelpers.readDocumentFile(path);
      if (docText != null && docText.trim().isNotEmpty) {
        text = AttachmentHelpers.appendTextAttachment(
          text,
          AttachmentHelpers.fileNameOf(path),
          docText,
        );
      }
    }
    return text.trim();
  }

  /// Uses the model without touching the retained in-app ChatSession.
  /// The caller holds the shared inference lease.
  Stream<InferenceEvent> generateExternal(
    InferenceRequest request,
    InferenceCancellation cancellation, {
    required double defaultTemperature,
    required double defaultTopP,
    required int defaultMaxTokens,
  }) async* {
    final engine = _engine;
    if (engine == null || !isLoaded || currentModelId != request.model) {
      throw StateError('GGUF model is unavailable.');
    }
    final messages = [
      for (final message in request.messages)
        llama.LlamaChatMessage.fromText(
          role: llama.LlamaChatRole.values.byName(message.role.name),
          text: message.text,
        ),
    ];
    final trace = diagnostics.startGeneration(
      'external',
      modelId: request.model,
      historyMessages: messages.length,
    );
    await _restoreThreadPriority();
    final iterator = StreamIterator(
      engine.create(
        messages,
        enableThinking: false,
        params: llama.GenerationParams(
          temp: request.temperature ?? defaultTemperature,
          topP: request.topP ?? defaultTopP,
          maxTokens: request.maxTokens ?? defaultMaxTokens,
        ),
      ),
    );
    try {
      while (await cancellation.moveNext(iterator)) {
        _imageEncodePending = false;
        trace.chunk();
        _restoreThreadPriorityIfDue();
        for (final choice in iterator.current.choices) {
          final text = choice.delta.content;
          if (text != null && text.isNotEmpty) yield InferenceText(text);
          if (choice.finishReason != null) {
            yield InferenceFinished(length: choice.finishReason == 'length');
          }
        }
      }
      trace.finish('done');
    } catch (_) {
      trace.finish('error');
      rethrow;
    } finally {
      trace.finish('cancelled');
      if (cancellation.isCancelled) engine.cancelGeneration();
      await iterator.cancel();
    }
  }

  Future<void> _restoreThreadPriority() async {
    final restore = restoreThreadPriority;
    if (restore == null) return;
    _sincePriorityCheck = Stopwatch()..start();
    try {
      final restored = await restore();
      if (restored > 0) {
        diagnostics.record(
          'restored $restored background worker thread(s) to default priority',
        );
      }
    } catch (e) {
      Log.warning('Could not restore worker thread priority: $e');
    }
  }

  /// A Dart worker made from a background thread can appear mid-generation,
  /// so a long generation keeps checking.
  void _restoreThreadPriorityIfDue() {
    final since = _sincePriorityCheck;
    if (since != null && since.elapsed < priorityCheckInterval) return;
    unawaited(_restoreThreadPriority());
  }

  /// Cancels the currently running inference, if any. Safe to call when no
  /// generation is in progress.
  void cancelGeneration() {
    final engine = _engine;
    if (engine == null) return;
    diagnostics.record(
      'cancel requested (active=${diagnostics.activeGenerations})',
    );
    try {
      engine.backend.cancelGeneration();
    } catch (e) {
      Log.error('Failed to cancel GGUF generation: $e');
    }
  }

  Future<void> unloadModel() => _lifecycle.run(_unloadModel);

  Future<void> _unloadModel() async {
    cancelGeneration();
    final engine = _engine;
    _engine = null;
    _session = null;
    _currentModel = null;
    _currentModelId = null;
    _currentUseGpu = null;
    _currentProjectorPath = null;
    _currentContextLength = null;
    _imageEncodePending = false;
    if (engine != null) {
      try {
        await engine.dispose();
        diagnostics.engineDisposed();
      } catch (e) {
        _retirementError = e;
        diagnostics.engineDisposed(error: e);
        Log.error('Error disposing GGUF engine: $e');
        rethrow;
      }
    }
  }

  void dispose() {
    _isDisposed = true;
    unawaited(
      unloadModel().catchError((Object error) {
        Log.warning('GGUF disposal did not complete: $error');
      }),
    );
  }
}

class OnDeviceLlamaChatService implements ChatService {
  OnDeviceLlamaChatService(this._llamaService);

  final OnDeviceLlamaService _llamaService;
  VoidCallback? _cancelActive;

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) {
    // An async* loop cannot forward Stop while awaiting the next token.
    // Cancel the run's own subscription even when the encoder is silent.
    final controller = StreamController<ChatResponse>();
    controller.onListen = () {
      final subscription = _llamaService
          .sendMessage(modelId: modelId, messages: messages, params: params)
          .listen(
            (response) {
              if (controller.isClosed) return;
              controller.add(response);
              if (response.type == ChatResponseType.done ||
                  response.type == ChatResponseType.error) {
                unawaited(controller.close());
              }
            },
            onError: controller.addError,
            onDone: controller.close,
          );
      // Closing a paused controller alone waits for the listener to resume.
      void stop() {
        unawaited(subscription.cancel());
        unawaited(controller.close());
      }

      _cancelActive = stop;
      controller.onPause = subscription.pause;
      controller.onResume = subscription.resume;
      controller.onCancel = () {
        if (identical(_cancelActive, stop)) _cancelActive = null;
        return subscription.cancel();
      };
    };
    return controller.stream;
  }

  @override
  void cancelStream() {
    _cancelActive?.call();
  }
}
