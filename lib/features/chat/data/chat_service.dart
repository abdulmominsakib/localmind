import 'think_tag_decoder.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../servers/data/models/server.dart';
import 'models/message.dart';
import 'models/chat_parameters.dart';
import 'models/mcp_integration.dart';
import 'tools/tool_definition.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/enums.dart';
import '../../../core/logger/app_logger.dart';
import '../../on_device/data/on_device_gemma_service.dart';
import '../../on_device/data/on_device_chat_service.dart';
import 'tools/adapters/tool_transport_adapter.dart';
import '../utils/attachment_helpers.dart';
import '../utils/image_upload_utils.dart';
import 'tools/adapters/openai_tool_adapter.dart';
import 'tools/adapters/lm_studio_tool_adapter.dart';
import 'tools/adapters/openrouter_tool_adapter.dart';
import 'tools/adapters/ollama_tool_adapter.dart';
import 'chat_api_error.dart';
import 'chat_error_formatter.dart';
import 'chat_request_retry.dart';
import '../providers/chat_reasoning_providers.dart';

abstract class ChatService {
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  });

  void cancelStream();

  static ChatService forServer(
    ServerType type,
    Dio dio, {
    OnDeviceGemmaService? onDeviceGemma,
    bool imageCompressionEnabled = true,
    ImageCompressionLevel imageCompressionLevel = ImageCompressionLevel.medium,
  }) {
    switch (type) {
      case ServerType.lmStudio:
        return LMStudioChatService(
          dio,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        );
      case ServerType.openAICompatible:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      // Image-only: chat never routes here, image turns use
      // ImageGenerationService instead.
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return OpenAICompatibleChatService(
          dio,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        );
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        return OllamaChatService(
          dio,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        );
      case ServerType.openRouter:
        return OpenRouterChatService(
          dio,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        );
      case ServerType.onDevice:
        if (onDeviceGemma == null) {
          throw StateError(
            'OnDeviceGemmaService is required for onDevice server type',
          );
        }
        return OnDeviceChatService(
          onDeviceGemma,
          coordinator: onDeviceGemma.coordinator,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        );
    }
  }
}

class ChatResponse {
  final ChatResponseType type;
  final String? content;
  final String? reasoningContent;
  final ToolCallData? toolCall;
  final InvalidToolCallData? invalidToolCall;
  final ChatStats? stats;
  final double? progress;
  final String? stopReason;

  const ChatResponse({
    required this.type,
    this.content,
    this.reasoningContent,
    this.toolCall,
    this.invalidToolCall,
    this.stats,
    this.progress,
    this.stopReason,
  });
}

enum ChatResponseType {
  message,
  reasoning,
  toolCall,
  invalidToolCall,
  done,
  processing,

  /// An on-device engine is encoding an image, or is still finishing the image
  /// of a stopped reply, before it can produce text.
  processingImage,
  prefillProgress,
  timeoutError,
  error,
}

/// Extracts plain text from an SSE delta field that may be a [String] or a
/// list of structured content-part maps (e.g. `[{"type":"text","text":"..."}]`).
String? _extractDeltaText(dynamic value) {
  if (value is String) return value;
  if (value is List) {
    final buffer = StringBuffer();
    for (final part in value) {
      if (part is String) {
        buffer.write(part);
      } else if (part is Map) {
        final text = part['text'] ?? part['content'];
        if (text is String) buffer.write(text);
      }
    }
    return buffer.isEmpty ? null : buffer.toString();
  }
  return null;
}

String? _normalizeStopReason(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (raw == 'max_output_tokens' || raw == 'max_tokens') return 'length';
  return raw;
}

/// Turns [ThinkTagDecoder] output into chat responses.
Stream<ChatResponse> _thinkPartResponses(List<ThinkTagPart> parts) =>
    Stream.fromIterable(
      parts.map(
        (part) => ChatResponse(
          type: part.isReasoning
              ? ChatResponseType.reasoning
              : ChatResponseType.message,
          content: part.isReasoning ? null : part.text,
          reasoningContent: part.isReasoning ? part.text : null,
        ),
      ),
    );

class ToolCallData {
  final String tool;
  final Map<String, dynamic> arguments;
  final String? output;
  final ToolProviderInfo? providerInfo;

  const ToolCallData({
    required this.tool,
    required this.arguments,
    this.output,
    this.providerInfo,
  });
}

class ToolProviderInfo {
  final String type;
  final String? pluginId;
  final String? serverLabel;

  const ToolProviderInfo({required this.type, this.pluginId, this.serverLabel});
}

class InvalidToolCallData {
  final String reason;
  final String? metadataType;
  final String? toolName;
  final Map<String, dynamic>? arguments;
  final ToolProviderInfo? providerInfo;

  const InvalidToolCallData({
    required this.reason,
    this.metadataType,
    this.toolName,
    this.arguments,
    this.providerInfo,
  });
}

class ChatStats {
  final int inputTokens;
  final int totalOutputTokens;
  final int? reasoningOutputTokens;
  final double? tokensPerSecond;
  final double? timeToFirstTokenSeconds;
  final double? modelLoadTimeSeconds;
  final double? costUsd;

  const ChatStats({
    required this.inputTokens,
    required this.totalOutputTokens,
    this.reasoningOutputTokens,
    this.tokensPerSecond,
    this.timeToFirstTokenSeconds,
    this.modelLoadTimeSeconds,
    this.costUsd,
  });
}

class LMStudioChatService implements ChatService {
  final Dio _dio;
  final bool imageCompressionEnabled;
  final ImageCompressionLevel imageCompressionLevel;
  CancelToken? _cancelToken;
  OpenAICompatibleChatService? _toolService;
  final RetryDelay retryDelay;

  LMStudioChatService(
    this._dio, {
    this.retryDelay = defaultRetryDelay,
    this.imageCompressionEnabled = true,
    this.imageCompressionLevel = ImageCompressionLevel.medium,
  });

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
    final hasTools = tools != null && tools.isNotEmpty;
    final hasIntegrations = integrations != null && integrations.isNotEmpty;

    // /api/v1/chat has no `tools` field, so a request that offers the app's
    // own tools goes to LM Studio's OpenAI-compatible endpoint instead.
    if (hasTools && !hasIntegrations) {
      final toolService = _toolService = OpenAICompatibleChatService(
        _dio,
        imageCompressionEnabled: imageCompressionEnabled,
        imageCompressionLevel: imageCompressionLevel,
        endpoint: (server) => server.lmStudioOpenAiChatEndpoint,
        // A local server may take minutes to load the model.
        firstResponseTimeout: null,
        includeStreamUsage: true,
        includeSamplingParams: true,
        retryDelay: retryDelay,
      );
      yield* toolService.sendMessage(
        server: server,
        modelId: modelId,
        messages: messages,
        // `max` is not among the values this endpoint accepts.
        params: params.reasoningEffort == ReasoningEffort.max
            ? params.copyWith(reasoningEffort: ReasoningEffort.xhigh)
            : params,
        tools: tools,
        continueGeneration: continueGeneration,
      );
      return;
    }

    final cancelToken = _cancelToken = CancelToken();
    final contentDecoder = ThinkTagDecoder();
    var hasNativeReasoning = false;

    // LM Studio's native /api/v1/chat is stateless from the client's
    // perspective: it does not accept an OpenAI-style `messages` array. We
    // collapse history into a single string `input` for plain text chats,
    // or into a typed-input array for chats with image attachments. The
    // MCP integrations array carries the server-side tool definitions.
    final useTypedInput = messages.any(
      (m) =>
          m.attachmentPaths != null &&
          m.attachmentPaths!.any(AttachmentHelpers.isImagePath),
    );

    final String systemPrompt;
    final input = useTypedInput
        ? await _buildNativeTypedInput(messages, continueGeneration)
        : await _buildNativeInputString(messages, continueGeneration);
    final basePrompt =
        _extractSystemPrompt(messages) ?? params.systemPrompt ?? '';
    // Only integrations can be sent here. Name the app's own tools as
    // unavailable so the model does not claim to have used them.
    final unavailableTools = [
      for (final tool in tools ?? const <ToolDefinition>[])
        if (tool.providerType == ToolProviderType.builtIn &&
            !tool.name.startsWith('calc.'))
          tool.name,
    ];
    systemPrompt = unavailableTools.isEmpty
        ? basePrompt
        : [
            if (basePrompt.isNotEmpty) basePrompt,
            'These app tools are unavailable in this reply, so do not claim '
                'to have used them: ${unavailableTools.join(', ')}.',
          ].join('\n\n');

    final body = <String, dynamic>{
      'model': modelId,
      'input': input,
      if (systemPrompt.isNotEmpty) 'system_prompt': systemPrompt,
      if (params.sendTemperature) 'temperature': params.temperature,
      if (params.sendTopP) 'top_p': params.topP,
      if (params.sendMaxTokens) 'max_output_tokens': params.maxTokens,
      'stream': true,
    };

    if (params.topK != null) body['top_k'] = params.topK;
    if (params.minP != null) body['min_p'] = params.minP;
    if (params.repeatPenalty != null) {
      body['repeat_penalty'] = params.repeatPenalty;
    }
    // LM Studio's native /api/v1/chat rejects the OpenAI-compat shape
    // [_applyReasoningControl] writes (object `reasoning`,
    // `reasoning_effort`, `think`, `enable_thinking`) with HTTP 400. It
    // wants `reasoning` as a string. The exact allowed values are per-model
    // (`capabilities.reasoning.allowed_options`, e.g. `["off","on"]` for
    // binary models or `["low","medium","high","xhigh"]` for
    // meta/muse-glimmer which rejects both 'on' and 'off'). We therefore
    // resolve via [resolveLmStudioReasoningValue] and omit the key when it
    // returns null (unsupported model, or disabled while `off` isn't
    // allowed — omitting falls back to the server default instead of 400).
    final reasoningValue = resolveLmStudioReasoningValue(
      enabled: params.reasoningEnabled,
      effort: params.reasoningEffort,
      allowedOptions: params.reasoningAllowedOptions,
      defaultOption: params.reasoningDefaultOption,
    );
    if (reasoningValue != null) {
      body['reasoning'] = reasoningValue;
    }
    // Optional in LM Studio: omitting it keeps the context the model was
    // loaded with instead of forcing the app's default (4096) onto it.
    final requestedContextLength = params.requestedContextLength;
    if (requestedContextLength != null) {
      body['context_length'] = requestedContextLength;
    }

    // MCP integrations are the only tool path supported by /api/v1/chat.
    // Requests with only the app's own `tools` were routed to
    // /v1/chat/completions above.
    if (hasIntegrations) {
      body['integrations'] = integrations.map((i) => i.toApiJson()).toList();
    }

    Future<Response<ResponseBody>> post() => postWithRetry(
      () => _dio.post<ResponseBody>(
        server.chatEndpoint,
        data: body,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: AppConstants.chatStreamReceiveTimeout,
          headers: {
            'Content-Type': 'application/json',
            ...buildServerAuthHeaders(server),
          },
        ),
        cancelToken: cancelToken,
      ),
      cancelToken: cancelToken,
      delay: retryDelay,
    );

    try {
      Response<ResponseBody> response;
      try {
        response = await post();
      } on DioException catch (e) {
        // A context_length that differs from the loaded instance makes LM
        // Studio load a new instance. With Just-In-Time loading disabled that
        // fails ("model not found"), so retry once against the model that is
        // already loaded, keeping its context (#159).
        final status = e.response?.statusCode;
        if (!body.containsKey('context_length') ||
            (status != 400 && status != 404)) {
          rethrow;
        }
        Log.warning(
          'LM Studio rejected context_length=${body['context_length']} '
          '(HTTP $status); retrying with the loaded context.',
        );
        body.remove('context_length');
        response = await post();
      }

      final stream = response.data!.stream.cast<List<int>>().transform(
        utf8.decoder,
      );
      String buffer = '';
      String? currentEventName;
      var hasStreamedMessageContent = false;
      final lmStudioToolAdapter = LmStudioToolAdapter();

      await for (final chunk in stream) {
        buffer += chunk;
        final lines = buffer.split('\n');
        buffer = lines.removeLast();

        for (final rawLine in lines) {
          final line = rawLine.endsWith('\r')
              ? rawLine.substring(0, rawLine.length - 1)
              : rawLine;
          if (line.isEmpty) {
            // Blank line = SSE event boundary. Flush any buffered event.
            currentEventName = null;
            continue;
          }
          if (line.startsWith(':')) {
            // SSE comment / keep-alive.
            continue;
          }
          if (line.startsWith('event:')) {
            currentEventName = line.substring(6).trim();
            continue;
          }
          if (!line.startsWith('data:')) continue;
          final data = line.substring(5).trim();
          if (data.isEmpty) continue;

          Map<String, dynamic>? json;
          try {
            json = jsonDecode(data) as Map<String, dynamic>;
          } catch (e) {
            Log.error('LMStudio chat parsing error: $e');
            continue;
          }

          // Prefer the SSE `event:` line, fall back to the JSON `type` field.
          final eventType = currentEventName ?? json['type'] as String? ?? '';

          switch (eventType) {
            case 'chat.start':
              // Nothing to do — server is acknowledging the stream.
              break;
            case 'message.delta':
              final content = _extractDeltaText(json['content']);
              if (content != null && content.isNotEmpty) {
                final parts = contentDecoder.add(
                  content,
                  nativeThinking: hasNativeReasoning,
                );
                if (parts.any((part) => !part.isReasoning)) {
                  hasStreamedMessageContent = true;
                }
                yield* _thinkPartResponses(parts);
              }
              break;
            case 'message.start':
            case 'message.end':
            case 'reasoning.start':
            case 'reasoning.end':
              // Boundaries only — content arrives in `*.delta`.
              break;
            case 'reasoning.delta':
              hasNativeReasoning = true;
              final content = _extractDeltaText(json['content']);
              if (content != null && content.isNotEmpty) {
                yield ChatResponse(
                  type: ChatResponseType.reasoning,
                  reasoningContent: content,
                );
              }
              break;
            case 'tool_call.start':
            case 'tool_call.arguments':
              // Adapter aggregates; final completion is emitted below.
              lmStudioToolAdapter.consumeEvent(eventType, json);
              break;
            case 'tool_call.success':
              lmStudioToolAdapter.consumeEvent(eventType, json);
              for (final call
                  in lmStudioToolAdapter.takeServerExecutedCalls()) {
                yield ChatResponse(
                  type: ChatResponseType.toolCall,
                  toolCall: ToolCallData(
                    tool: call.name,
                    arguments: call.arguments,
                    output: call.output,
                    providerInfo: _providerInfoFromMap(call.providerInfo),
                  ),
                );
              }
              break;
            case 'tool_call.failure':
              lmStudioToolAdapter.consumeEvent(eventType, json);
              for (final call
                  in lmStudioToolAdapter.takeServerExecutedCalls()) {
                yield ChatResponse(
                  type: ChatResponseType.toolCall,
                  toolCall: ToolCallData(
                    tool: call.name,
                    arguments: call.arguments,
                    output: call.output,
                    providerInfo: _providerInfoFromMap(call.providerInfo),
                  ),
                );
              }
              break;
            case 'error':
              final error = json['error'];
              final message = error is Map
                  ? (error['message'] as String? ?? error.toString())
                  : (error?.toString() ?? 'LM Studio error');
              yield ChatResponse(
                type: ChatResponseType.error,
                content: ChatApiError(
                  message: message,
                  type: error is Map ? error['type'] as String? : null,
                ).encode(),
              );
              return;
            case 'chat.end':
              final flushed = contentDecoder.flush();
              if (flushed.any((part) => !part.isReasoning)) {
                hasStreamedMessageContent = true;
              }
              yield* _thinkPartResponses(flushed);
              final result = json['result'] as Map<String, dynamic>?;
              if (result != null) {
                final output = result['output'];
                if (!hasStreamedMessageContent && output is List) {
                  for (final item in output) {
                    if (item is! Map) continue;
                    if (item['type'] == 'message') {
                      final text = _extractDeltaText(item['content']);
                      if (text != null && text.isNotEmpty) {
                        final parts = [
                          ...contentDecoder.add(
                            text,
                            nativeThinking: hasNativeReasoning,
                          ),
                          ...contentDecoder.flush(),
                        ];
                        if (parts.any((part) => !part.isReasoning)) {
                          hasStreamedMessageContent = true;
                        }
                        yield* _thinkPartResponses(parts);
                      }
                    }
                  }
                }
                final stopReason = _normalizeStopReason(
                  (result['stop_reason'] ?? result['finish_reason']) as String?,
                );
                yield ChatResponse(
                  type: ChatResponseType.done,
                  stats: _extractStats(result),
                  stopReason: stopReason,
                );
                // Surface any tool_call / invalid_tool_call items present
                // in the final aggregated output that we may have missed
                // in the stream.
                if (output is List) {
                  for (final item in output) {
                    if (item is! Map) continue;
                    final m = Map<String, dynamic>.from(item);
                    final t = m['type'];
                    if (t == 'tool_call') {
                      yield ChatResponse(
                        type: ChatResponseType.toolCall,
                        toolCall: ToolCallData(
                          tool: m['tool'] as String? ?? '',
                          arguments:
                              (m['arguments'] as Map?)
                                  ?.cast<String, dynamic>() ??
                              {},
                          output: m['output'] as String?,
                          providerInfo: _providerInfoFromMap(
                            (m['provider_info'] as Map?)
                                ?.cast<String, dynamic>(),
                          ),
                        ),
                      );
                    } else if (t == 'invalid_tool_call') {
                      yield ChatResponse(
                        type: ChatResponseType.invalidToolCall,
                        invalidToolCall: InvalidToolCallData(
                          reason: m['reason'] as String? ?? '',
                          metadataType: (m['metadata'] is Map)
                              ? (m['metadata']['type'] as String?)
                              : null,
                          toolName: (m['metadata'] is Map)
                              ? (m['metadata']['tool_name'] as String?)
                              : null,
                          arguments: (m['arguments'] as Map?)
                              ?.cast<String, dynamic>(),
                          providerInfo: _providerInfoFromMap(
                            (m['provider_info'] as Map?)
                                ?.cast<String, dynamic>(),
                          ),
                        ),
                      );
                    }
                  }
                }
              } else {
                yield const ChatResponse(type: ChatResponseType.done);
              }
              return;
            default:
              // Model load / prompt processing events are surfaced only in
              // the debug log — they don't carry user-visible content.
              if (eventType.isNotEmpty) {
                Log.debug('LMStudio stream event: $eventType');
              }
              if (eventType.contains('prompt_processing')) {
                final progress = json['progress'];
                if (progress is num) {
                  yield ChatResponse(
                    type: ChatResponseType.prefillProgress,
                    progress: progress.toDouble().clamp(0.0, 1.0),
                  );
                }
              }
          }
        }
      }

      // Stream ended without an explicit chat.end — treat as a normal
      // completion so the UI doesn't stay stuck in "processing".
      yield* _thinkPartResponses(contentDecoder.flush());
      yield const ChatResponse(type: ChatResponseType.done);
    } catch (e) {
      Log.error('LMStudio connection error: $e');
      yield ChatResponse(
        type: ChatResponseType.error,
        content: _handleChatError(e),
      );
      return;
    }
  }

  /// Builds the native `input` field as a single string, suitable for
  /// plain-text chats. Conversation history is collapsed into a transcript
  /// because `/api/v1/chat` does not accept an OpenAI-style `messages`
  /// array; system prompt is hoisted to a top-level field by the caller.
  Future<String> _buildNativeInputString(
    List<Message> messages,
    bool continueGeneration,
  ) async {
    final visible = <Message>[];
    for (final m in messages) {
      if (m.role == MessageRole.system) continue;
      visible.add(m);
    }
    // Drop trailing empty assistant (prefill) unless we're continuing it.
    if (!continueGeneration && visible.isNotEmpty) {
      while (visible.isNotEmpty &&
          visible.last.role == MessageRole.assistant &&
          visible.last.content.isEmpty) {
        visible.removeLast();
      }
    }
    final buf = StringBuffer();
    for (final m in visible) {
      final tag = switch (m.role) {
        MessageRole.user => 'User',
        MessageRole.assistant => 'Assistant',
        MessageRole.tool => 'Tool',
        MessageRole.system => 'System',
      };
      final textContent = await _messageTextWithAttachments(m);
      buf.writeln('$tag: $textContent');
    }
    return buf.toString().trimRight();
  }

  /// Builds the native `input` field as an array of typed input items.
  /// Used when at least one image attachment is present.
  Future<List<Map<String, dynamic>>> _buildNativeTypedInput(
    List<Message> messages,
    bool continueGeneration,
  ) async {
    final items = <Map<String, dynamic>>[];
    final visible = <Message>[];
    for (final m in messages) {
      if (m.role == MessageRole.system) continue;
      visible.add(m);
    }
    if (!continueGeneration && visible.isNotEmpty) {
      while (visible.isNotEmpty &&
          visible.last.role == MessageRole.assistant &&
          visible.last.content.isEmpty) {
        visible.removeLast();
      }
    }
    for (final m in visible) {
      final textContent = await _messageTextWithAttachments(m);
      if (textContent.isNotEmpty) {
        items.add({'type': 'text', 'content': textContent});
      }
      items.addAll(await _imageItemsFor(m));
    }
    return items;
  }

  Future<List<Map<String, dynamic>>> _imageItemsFor(Message m) async {
    final paths = m.attachmentPaths ?? const <String>[];
    final items = <Map<String, dynamic>>[];
    for (final path in paths) {
      if (!AttachmentHelpers.isImagePath(path)) continue;
      try {
        final file = File(path);
        if (!await file.exists()) continue;
        final fileBytes = await ImageUploadUtils.prepareImageBytes(
          file,
          enabled: imageCompressionEnabled,
          level: imageCompressionLevel,
        );
        final base64Image = await Isolate.run(() {
          try {
            return base64Encode(fileBytes);
          } catch (_) {
            return null;
          }
        });
        if (base64Image != null) {
          items.add({
            'type': 'image',
            'data_url': 'data:image/png;base64,$base64Image',
          });
        }
      } catch (e) {
        Log.error('Failed to read attachment for LMStudio native format: $e');
      }
    }
    return items;
  }

  /// Builds the text portion of a typed input item, extracting supported
  /// document contents into the message text so the model actually receives
  /// them. Image attachments are handled separately by [_imageItemsFor].
  Future<String> _messageTextWithAttachments(Message m) async {
    var textContent = m.content;
    final paths = m.attachmentPaths ?? const <String>[];
    for (final path in paths) {
      if (!AttachmentHelpers.isDocumentPath(path)) continue;
      final text = await AttachmentHelpers.readDocumentFile(path);
      if (text == null) continue;
      final fileName = AttachmentHelpers.fileNameOf(path);
      if (fileName.isEmpty) continue;
      textContent = AttachmentHelpers.appendTextAttachment(
        textContent,
        fileName,
        text,
      );
    }
    return textContent;
  }

  String? _extractSystemPrompt(List<Message> messages) {
    for (final m in messages) {
      if (m.role == MessageRole.system) return m.content;
    }
    return null;
  }

  ChatStats? _extractStats(Map<String, dynamic> result) {
    final stats = result['stats'] as Map<String, dynamic>?;
    if (stats == null) return null;
    return ChatStats(
      inputTokens: (stats['input_tokens'] as num?)?.toInt() ?? 0,
      totalOutputTokens: (stats['total_output_tokens'] as num?)?.toInt() ?? 0,
      reasoningOutputTokens: (stats['reasoning_output_tokens'] as num?)
          ?.toInt(),
      tokensPerSecond: (stats['tokens_per_second'] as num?)?.toDouble(),
      timeToFirstTokenSeconds: (stats['time_to_first_token_seconds'] as num?)
          ?.toDouble(),
      modelLoadTimeSeconds: (stats['model_load_time_seconds'] as num?)
          ?.toDouble(),
    );
  }

  ToolProviderInfo? _providerInfoFromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return ToolProviderInfo(
      type: map['type'] as String? ?? '',
      pluginId: map['plugin_id'] as String?,
      serverLabel: map['server_label'] as String?,
    );
  }

  @override
  void cancelStream() {
    _cancelToken?.cancel('User cancelled');
    _toolService?.cancelStream();
  }
}

class OpenAICompatibleChatService implements ChatService {
  final Dio _dio;
  final bool imageCompressionEnabled;
  final ImageCompressionLevel imageCompressionLevel;
  CancelToken? _cancelToken;
  Timer? _timeoutTimer;

  /// Where to post, when not [Server.chatEndpoint].
  final String Function(Server server)? endpoint;

  /// How long to wait for the first text of a reply, or null for no limit.
  final Duration? firstResponseTimeout;

  /// Whether to ask for token counts at the end of the stream.
  final bool includeStreamUsage;

  /// Whether to send `top_k`, `min_p` and `repeat_penalty`, which strict
  /// servers may reject.
  final bool includeSamplingParams;

  final RetryDelay retryDelay;

  OpenAICompatibleChatService(
    this._dio, {
    this.retryDelay = defaultRetryDelay,
    this.imageCompressionEnabled = true,
    this.imageCompressionLevel = ImageCompressionLevel.medium,
    this.endpoint,
    this.firstResponseTimeout = const Duration(seconds: 45),
    this.includeStreamUsage = false,
    this.includeSamplingParams = false,
  });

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
    final cancelToken = _cancelToken = CancelToken();
    final toolAdapter = OpenAiToolAdapter();
    final contentDecoder = ThinkTagDecoder();
    var hasNativeReasoning = false;

    final apiMessages = await Future.wait(
      messages.map(
        (m) => _buildOpenAiApiMessage(
          m,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        ),
      ),
    );
    // Strip trailing empty assistant prefill (or normalise it when
    // continuing generation) to avoid "prefill incompatible with
    // enable_thinking" errors from servers running thinking models.
    _normalizeAssistantPrefill(apiMessages, continueGeneration);

    final body = <String, dynamic>{
      'model': modelId,
      'messages': apiMessages,
      if (params.sendTemperature) 'temperature': params.temperature,
      if (params.sendTopP) 'top_p': params.topP,
      if (params.sendMaxTokens) 'max_tokens': params.maxTokens,
      'stream': true,
      if (includeStreamUsage) 'stream_options': {'include_usage': true},
      if (includeSamplingParams) ...{
        'top_k': ?params.topK,
        'min_p': ?params.minP,
        'repeat_penalty': ?params.repeatPenalty,
      },
    };
    _applyOpenAICompatibleReasoningControl(body, params);

    if (integrations != null && integrations.isNotEmpty) {
      body['integrations'] = integrations.map((i) => i.toApiJson()).toList();
    }

    if (tools != null && tools.isNotEmpty) {
      final toolsPayload = toolAdapter.buildToolDefinitionPayload(tools);
      if (toolsPayload.containsKey('tools')) {
        body['tools'] = toolsPayload['tools'];
      }
    }

    final url = endpoint?.call(server) ?? server.chatEndpoint;
    Log.debug('OpenAICompatible: Sending request to $url with model: $modelId');
    String? finishReason;
    ChatStats? stats;

    try {
      final response = await postWithRetry(
        () => _dio.post<ResponseBody>(
          url,
          data: body,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: AppConstants.chatStreamReceiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              ...buildServerAuthHeaders(server),
            },
          ),
          cancelToken: cancelToken,
        ),
        cancelToken: cancelToken,
        delay: retryDelay,
      );

      final stream = response.data!.stream.cast<List<int>>().transform(
        utf8.decoder,
      );
      String buffer = '';
      DateTime? lastContentReceived;
      int emptyDeltaCount = 0;
      int logCounter = 0;
      bool timeoutTriggered = false;

      // Start timeout timer
      final timeout = firstResponseTimeout;
      if (timeout != null) {
        _timeoutTimer = Timer(timeout, () {
          timeoutTriggered = true;
        });
      }

      Log.debug('OpenAICompatible: Starting to receive stream...');

      try {
        await for (final chunk in stream) {
          // Check if timeout was triggered
          if (timeoutTriggered && lastContentReceived == null) {
            yield const ChatResponse(
              type: ChatResponseType.timeoutError,
              content:
                  'Model is taking too long to respond. This may happen with free tier models.',
            );
            return;
          }

          buffer += chunk;
          final lines = buffer.split('\n');
          buffer = lines.removeLast();

          for (final rawLine in lines) {
            final line = rawLine.endsWith('\r')
                ? rawLine.substring(0, rawLine.length - 1)
                : rawLine;
            logCounter++;
            if (logCounter % 10 == 0) {
              Log.debug('OpenAICompatible SSE line #$logCounter');
            }

            if (line.startsWith('data:')) {
              final data = line.substring(5).trim();
              if (data.isEmpty) continue;
              if (data == '[DONE]') {
                _timeoutTimer?.cancel();
                yield* _thinkPartResponses(contentDecoder.flush());
                Log.debug('OpenAICompatible: Received [DONE]');
                for (final call in toolAdapter.takeCompletedCalls()) {
                  yield ChatResponse(
                    type: ChatResponseType.toolCall,
                    toolCall: ToolCallData(
                      tool: call.name,
                      arguments: call.arguments,
                    ),
                  );
                }
                yield ChatResponse(
                  type: ChatResponseType.done,
                  stats: stats,
                  stopReason: _normalizeStopReason(finishReason),
                );
                return;
              }
              try {
                final json = jsonDecode(data) as Map<String, dynamic>;
                toolAdapter.consumeDynamicChunk(json);

                // Check for errors in the response
                if (json['error'] != null) {
                  _timeoutTimer?.cancel();
                  final errorContent = _formatApiErrorContent(json['error']);
                  Log.error('OpenAICompatible mid-stream error: $errorContent');
                  yield ChatResponse(
                    type: ChatResponseType.error,
                    content: errorContent,
                  );
                  return;
                }

                // The usage chunk comes last and has no choices.
                final usage = json['usage'];
                if (includeStreamUsage && usage is Map) {
                  stats = _extractUsageStats(usage);
                }

                final choices = json['choices'] as List<dynamic>?;
                if (choices == null || choices.isEmpty) {
                  continue;
                }

                final firstChoice = choices[0] as Map<String, dynamic>?;
                if (firstChoice == null) continue;
                final chunkFinishReason = firstChoice['finish_reason'];
                if (chunkFinishReason is String &&
                    chunkFinishReason.isNotEmpty) {
                  finishReason = chunkFinishReason;
                }

                final delta = firstChoice['delta'];
                if (delta == null || delta is! Map<String, dynamic>) continue;

                final content = _extractDeltaText(
                  delta['content'] ?? delta['text'],
                );
                final reasoning = _extractDeltaText(
                  delta['reasoning'] ??
                      delta['reasoning_content'] ??
                      delta['thinking'],
                );
                final refusal = delta['refusal'] as String?;

                // Check if content is empty/null (processing but not outputting)
                final hasContent = content != null && content.isNotEmpty;
                final hasReasoning = reasoning != null && reasoning.isNotEmpty;
                final hasRefusal = refusal != null && refusal.isNotEmpty;

                if (!hasContent && !hasReasoning && !hasRefusal) {
                  emptyDeltaCount++;
                  if (emptyDeltaCount % 10 == 0) {
                    yield const ChatResponse(type: ChatResponseType.processing);
                  }
                } else {
                  emptyDeltaCount = 0;
                  lastContentReceived = DateTime.now();

                  if (hasRefusal) {
                    yield ChatResponse(
                      type: ChatResponseType.error,
                      content: 'Refusal: $refusal',
                    );
                    return;
                  }
                  hasNativeReasoning = hasNativeReasoning || hasReasoning;
                  if (hasContent) {
                    yield* _thinkPartResponses(
                      contentDecoder.add(
                        content,
                        nativeThinking: hasNativeReasoning,
                      ),
                    );
                  }
                  if (hasReasoning) {
                    yield ChatResponse(
                      type: ChatResponseType.reasoning,
                      reasoningContent: reasoning,
                    );
                  }
                }
              } catch (e) {
                Log.error('OpenAICompatible parsing error: $e');
              }
            }
          }
        }
      } finally {
        _timeoutTimer?.cancel();
      }

      yield* _thinkPartResponses(contentDecoder.flush());

      // Flush any tool calls accumulated without a [DONE] marker (e.g.
      // connection drop or server crash before sending [DONE]).
      for (final call in toolAdapter.takeCompletedCalls()) {
        yield ChatResponse(
          type: ChatResponseType.toolCall,
          toolCall: ToolCallData(tool: call.name, arguments: call.arguments),
        );
      }
    } catch (e) {
      Log.error('OpenAICompatible connection error: $e');
      yield ChatResponse(
        type: ChatResponseType.error,
        content: _handleChatError(e),
      );
      return;
    } finally {
      _timeoutTimer?.cancel();
    }

    yield ChatResponse(
      type: ChatResponseType.done,
      stats: stats,
      stopReason: _normalizeStopReason(finishReason),
    );
    Log.debug('OpenAICompatible: Stream ended');
  }

  ChatStats? _extractUsageStats(Map<dynamic, dynamic> usage) {
    final promptTokens = (usage['prompt_tokens'] as num?)?.toInt();
    final completionTokens = (usage['completion_tokens'] as num?)?.toInt();
    if (promptTokens == null && completionTokens == null) return null;
    final details = usage['completion_tokens_details'];
    return ChatStats(
      inputTokens: promptTokens ?? 0,
      totalOutputTokens: completionTokens ?? 0,
      reasoningOutputTokens: details is Map
          ? (details['reasoning_tokens'] as num?)?.toInt()
          : null,
    );
  }

  @override
  void cancelStream() {
    _timeoutTimer?.cancel();
    _cancelToken?.cancel('User cancelled');
  }
}

String _formatOllamaErrorContent(dynamic error) {
  if (error is String) {
    return ChatErrorFormatter.formatBody(jsonEncode({'error': error}));
  }
  if (error is Map) {
    return ChatErrorFormatter.formatBody(jsonEncode({'error': error}));
  }
  return ChatApiError(message: error.toString()).encode();
}

Future<String> _handleOllamaChatError(DioException e) async {
  return ChatErrorFormatter.formatDioException(
    e,
    readBody: (data) async {
      if (data is ResponseBody) {
        return data.stream.cast<List<int>>().transform(utf8.decoder).join();
      }
      if (data is String) return data;
      return '';
    },
  );
}

String? _extractOllamaErrorMessage(dynamic data) {
  if (data == null) return null;
  final raw = data is String ? data : jsonEncode(data);
  if (raw.trim().isEmpty) return null;
  return ChatErrorFormatter.formatBody(raw);
}

class OllamaChatService implements ChatService {
  final Dio _dio;
  final bool imageCompressionEnabled;
  final ImageCompressionLevel imageCompressionLevel;
  CancelToken? _cancelToken;

  final RetryDelay retryDelay;

  OllamaChatService(
    this._dio, {
    this.retryDelay = defaultRetryDelay,
    this.imageCompressionEnabled = true,
    this.imageCompressionLevel = ImageCompressionLevel.medium,
  });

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
    final cancelToken = _cancelToken = CancelToken();
    final toolAdapter = OllamaToolAdapter();
    final contentDecoder = ThinkTagDecoder();
    var hasNativeThinking = false;

    final apiMessages = <Map<String, dynamic>>[];
    for (final message in messages) {
      apiMessages.add(await _messageToOllamaMapWithImages(message));
    }
    // Strip the trailing empty assistant placeholder created for streaming.
    // Ollama's Qwen 3.5 parser treats any trailing assistant turn as an open
    // prefill; an empty one misclassifies the generated continuation as
    // `message.thinking` (see ollama/ollama#17187 and localmind#78).
    _normalizeAssistantPrefill(apiMessages, continueGeneration);

    final body = <String, dynamic>{
      'model': modelId,
      'messages': apiMessages,
      'stream': true,
      'options': {
        if (params.sendTemperature) 'temperature': params.temperature,
        if (params.sendTopP) 'top_p': params.topP,
        if (params.sendMaxTokens) 'num_predict': params.maxTokens,
      },
    };
    _applyOllamaReasoningControl(body, params);

    if (tools != null && tools.isNotEmpty) {
      final toolsPayload = toolAdapter.buildToolDefinitionPayload(tools);
      if (toolsPayload.containsKey('tools')) {
        body['tools'] = toolsPayload['tools'];
      }
    }

    final imageCount = apiMessages.fold<int>(0, (count, message) {
      final images = message['images'];
      return count + (images is List ? images.length : 0);
    });
    Log.debug(
      'Ollama request: endpoint=${server.chatEndpoint}, model=$modelId, '
      'messages=${apiMessages.length}, images=$imageCount, '
      'tools=${tools?.length ?? 0}',
    );

    try {
      final response = await postWithRetry(
        () => _dio.post<ResponseBody>(
          server.chatEndpoint,
          data: body,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: AppConstants.chatStreamReceiveTimeout,
            // Ollama returns useful JSON error bodies for 4xx responses. Keep
            // the stream available so the actual error reaches the UI.
            validateStatus: (status) => status != null,
            headers: {
              'Content-Type': 'application/json',
              ...buildServerAuthHeaders(server),
            },
          ),
          cancelToken: cancelToken,
        ),
        cancelToken: cancelToken,
        delay: retryDelay,
      );

      final responseBody = response.data!;
      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        final rawError = await responseBody.stream
            .cast<List<int>>()
            .transform(utf8.decoder)
            .join();
        final parsedError = _extractOllamaErrorMessage(rawError);
        Log.error('Ollama HTTP $statusCode: ${parsedError ?? rawError}');
        yield ChatResponse(
          type: ChatResponseType.error,
          content:
              parsedError ??
              (rawError.trim().isNotEmpty
                  ? rawError.trim()
                  : 'Ollama request failed (HTTP $statusCode).'),
        );
        return;
      }

      final lines = responseBody.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final line in lines) {
        if (line.isNotEmpty) {
          try {
            final json = jsonDecode(line) as Map<String, dynamic>;
            toolAdapter.consumeDynamicChunk(json);

            // Ollama surfaces mid-stream errors as a top-level `error`
            // field, often alongside HTTP 200. Surface them so the UI
            // shows something more specific than the generic
            // "unknown error" fallback when — for instance — the
            // selected model doesn't actually support images.
            final errorField = json['error'];
            if (errorField != null) {
              yield ChatResponse(
                type: ChatResponseType.error,
                content: _formatOllamaErrorContent(errorField),
              );
              return;
            }

            final message = json['message'];
            if (message != null && message is Map<String, dynamic>) {
              final content = message['content'] as String?;
              final thinking = message['thinking'] as String?;
              hasNativeThinking = hasNativeThinking || thinking != null;

              if (thinking != null && thinking.isNotEmpty) {
                yield ChatResponse(
                  type: ChatResponseType.reasoning,
                  reasoningContent: thinking,
                );
              }
              if (content != null && content.isNotEmpty) {
                yield* _thinkPartResponses(
                  contentDecoder.add(
                    content,
                    nativeThinking: hasNativeThinking,
                  ),
                );
              }
            }
            if (json['done'] == true) {
              yield* _thinkPartResponses(contentDecoder.flush());

              for (final call in toolAdapter.takeCompletedCalls()) {
                yield ChatResponse(
                  type: ChatResponseType.toolCall,
                  toolCall: ToolCallData(
                    tool: call.name,
                    arguments: call.arguments,
                  ),
                );
              }
              final doneReason = _normalizeStopReason(
                json['done_reason'] as String?,
              );
              yield ChatResponse(
                type: ChatResponseType.done,
                stopReason: doneReason,
              );
              return;
            }
          } catch (e) {
            Log.error('Ollama chunk parsing error: $e');
          }
        }
      }
    } catch (e) {
      Log.error('Ollama connection error: $e');
      final content = e is DioException
          ? await _handleOllamaChatError(e)
          : _handleChatError(e);
      yield ChatResponse(type: ChatResponseType.error, content: content);
      return;
    }
    yield* _thinkPartResponses(contentDecoder.flush());
    yield const ChatResponse(type: ChatResponseType.done);
  }

  Future<Map<String, dynamic>> _messageToOllamaMapWithImages(Message m) async {
    var textContent = m.content;
    final images = <String>[];

    for (final path in m.attachmentPaths ?? const <String>[]) {
      if (AttachmentHelpers.isDocumentPath(path)) {
        final text = await AttachmentHelpers.readDocumentFile(path);
        if (text != null) {
          textContent = AttachmentHelpers.appendTextAttachment(
            textContent,
            AttachmentHelpers.fileNameOf(path),
            text,
          );
        }
        continue;
      }

      if (!AttachmentHelpers.isImagePath(path)) continue;

      try {
        final file = File(path);
        if (!await file.exists()) continue;

        final fileBytes = await ImageUploadUtils.prepareImageBytes(
          file,
          enabled: imageCompressionEnabled,
          level: imageCompressionLevel,
        );
        final base64Image = await Isolate.run(() {
          try {
            return base64Encode(fileBytes);
          } catch (_) {
            return null;
          }
        });

        if (base64Image != null) images.add(base64Image);
      } catch (e) {
        Log.error('Failed to read attachment for Ollama format: $e');
      }
    }

    final map = <String, dynamic>{
      'role': _roleToString(m.role),
      'content': textContent,
    };
    if (images.isNotEmpty) map['images'] = images;

    if (m.role == MessageRole.tool && m.toolCallId != null) {
      map['tool_call_id'] = m.toolCallId;
    }
    if (m.role == MessageRole.assistant &&
        m.toolCalls != null &&
        m.toolCalls!.isNotEmpty) {
      map['tool_calls'] = m.toolCalls!.map((tc) {
        return {
          'id': tc.id,
          'type': 'function',
          'function': {
            'name': tc.toolName,
            // Native Ollama decodes `arguments` into an object and answers
            // HTTP 400 for the JSON-encoded string OpenAI-style APIs use.
            'arguments': tc.arguments,
          },
        };
      }).toList();
    }
    return map;
  }

  @override
  void cancelStream() {
    _cancelToken?.cancel('User cancelled');
  }
}

class OpenRouterChatService implements ChatService {
  final Dio _dio;
  final bool imageCompressionEnabled;
  final ImageCompressionLevel imageCompressionLevel;
  CancelToken? _cancelToken;
  Timer? _timeoutTimer;

  final RetryDelay retryDelay;

  OpenRouterChatService(
    this._dio, {
    this.retryDelay = defaultRetryDelay,
    this.imageCompressionEnabled = true,
    this.imageCompressionLevel = ImageCompressionLevel.medium,
  });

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
    final cancelToken = _cancelToken = CancelToken();
    final toolAdapter = OpenRouterToolAdapter();
    final contentDecoder = ThinkTagDecoder();
    var hasNativeReasoning = false;
    ChatStats? latestStats;

    final apiMessages = await Future.wait(
      messages.map(
        (m) => _buildOpenAiApiMessage(
          m,
          imageCompressionEnabled: imageCompressionEnabled,
          imageCompressionLevel: imageCompressionLevel,
        ),
      ),
    );
    _normalizeAssistantPrefill(apiMessages, continueGeneration);

    final body = <String, dynamic>{
      'model': modelId,
      'messages': apiMessages,
      if (params.sendTemperature) 'temperature': params.temperature,
      if (params.sendTopP) 'top_p': params.topP,
      if (params.sendMaxTokens) 'max_tokens': params.maxTokens,
      'stream': true,
    };
    _applyOpenRouterReasoningControl(body, params);

    if (tools != null && tools.isNotEmpty) {
      final toolsPayload = toolAdapter.buildToolDefinitionPayload(tools);
      if (toolsPayload.containsKey('tools')) {
        body['tools'] = toolsPayload['tools'];
      }
    }

    Log.debug(
      'OpenRouter: Sending request to ${server.chatEndpoint} with model: $modelId',
    );
    String? finishReason;

    try {
      final response = await postWithRetry(
        () => _dio.post<ResponseBody>(
          server.chatEndpoint,
          data: body,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: AppConstants.chatStreamReceiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              ...buildServerAuthHeaders(server),
              'HTTP-Referer': 'https://localmind.app',
              'X-Title': 'LocalMind',
            },
          ),
          cancelToken: cancelToken,
        ),
        cancelToken: cancelToken,
        delay: retryDelay,
      );

      final stream = response.data!.stream.cast<List<int>>().transform(
        utf8.decoder,
      );
      String buffer = '';
      DateTime? lastContentReceived;
      int emptyDeltaCount = 0;
      int logCounter = 0;
      bool timeoutTriggered = false;

      // Start timeout timer
      _timeoutTimer = Timer(const Duration(seconds: 45), () {
        timeoutTriggered = true;
      });

      Log.debug('OpenRouter: Starting to receive stream...');

      try {
        await for (final chunk in stream) {
          // Check if timeout was triggered
          if (timeoutTriggered && lastContentReceived == null) {
            yield const ChatResponse(
              type: ChatResponseType.timeoutError,
              content:
                  'Model is taking too long to respond. This may happen with free tier models.',
            );
            return;
          }

          buffer += chunk;
          final lines = buffer.split('\n');
          buffer = lines.removeLast();

          for (final rawLine in lines) {
            final line = rawLine.endsWith('\r')
                ? rawLine.substring(0, rawLine.length - 1)
                : rawLine;
            logCounter++;
            if (logCounter % 10 == 0) {
              Log.debug('OpenRouter SSE line #$logCounter: $line');
            }

            if (line.startsWith('data:')) {
              final data = line.substring(5).trim();
              if (data.isEmpty) continue;
              if (data == '[DONE]') {
                _timeoutTimer?.cancel();
                yield* _thinkPartResponses(contentDecoder.flush());
                Log.debug('OpenRouter: Received [DONE]');
                for (final call in toolAdapter.takeCompletedCalls()) {
                  yield ChatResponse(
                    type: ChatResponseType.toolCall,
                    toolCall: ToolCallData(
                      tool: call.name,
                      arguments: call.arguments,
                    ),
                  );
                }
                yield ChatResponse(
                  type: ChatResponseType.done,
                  stats: latestStats,
                  stopReason: _normalizeStopReason(finishReason),
                );
                return;
              }
              try {
                final json = jsonDecode(data) as Map<String, dynamic>;
                toolAdapter.consumeDynamicChunk(json);

                // Check for errors in the response
                if (json['error'] != null) {
                  _timeoutTimer?.cancel();
                  final errorContent = _formatApiErrorContent(json['error']);
                  Log.error('OpenRouter mid-stream error: $errorContent');
                  yield ChatResponse(
                    type: ChatResponseType.error,
                    content: errorContent,
                  );
                  return;
                }

                // OpenRouter sends usage (token counts + exact USD cost) in the
                // terminal SSE chunk, sometimes with an empty choices list.
                final usage = json['usage'];
                if (usage is Map) {
                  final parsed = _extractOpenRouterUsageStats(
                    Map<String, dynamic>.from(usage),
                  );
                  if (parsed != null) {
                    latestStats = parsed;
                  }
                }

                final choices = json['choices'] as List<dynamic>?;
                if (choices == null || choices.isEmpty) {
                  continue;
                }

                final firstChoice = choices[0] as Map<String, dynamic>?;
                if (firstChoice == null) continue;
                final chunkFinishReason = firstChoice['finish_reason'];
                if (chunkFinishReason is String &&
                    chunkFinishReason.isNotEmpty) {
                  finishReason = chunkFinishReason;
                }

                final delta = firstChoice['delta'];
                if (delta == null || delta is! Map<String, dynamic>) continue;

                final content = _extractDeltaText(
                  delta['content'] ?? delta['text'],
                );
                final reasoning = _extractDeltaText(
                  delta['reasoning'] ??
                      delta['reasoning_content'] ??
                      delta['thinking'],
                );
                final refusal = delta['refusal'] as String?;

                // Check if content is empty/null (processing but not outputting)
                final hasContent = content != null && content.isNotEmpty;
                final hasReasoning = reasoning != null && reasoning.isNotEmpty;
                final hasRefusal = refusal != null && refusal.isNotEmpty;

                if (!hasContent && !hasReasoning && !hasRefusal) {
                  emptyDeltaCount++;
                  if (emptyDeltaCount % 10 == 0) {
                    yield const ChatResponse(type: ChatResponseType.processing);
                  }
                } else {
                  emptyDeltaCount = 0;
                  lastContentReceived = DateTime.now();

                  if (hasRefusal) {
                    yield ChatResponse(
                      type: ChatResponseType.error,
                      content: 'Refusal: $refusal',
                    );
                    return;
                  }
                  hasNativeReasoning = hasNativeReasoning || hasReasoning;
                  if (hasContent) {
                    yield* _thinkPartResponses(
                      contentDecoder.add(
                        content,
                        nativeThinking: hasNativeReasoning,
                      ),
                    );
                  }
                  if (hasReasoning) {
                    yield ChatResponse(
                      type: ChatResponseType.reasoning,
                      reasoningContent: reasoning,
                    );
                  }
                }
              } catch (e) {
                Log.error('OpenRouter parsing error: $e');
              }
            } else if (line.startsWith(': ')) {
              // SSE comment (keep-alive)
              if (logCounter % 50 == 0) {
                Log.debug('OpenRouter SSE comment: $line');
              }
            }
          }
        }
      } finally {
        _timeoutTimer?.cancel();
      }

      yield* _thinkPartResponses(contentDecoder.flush());

      // Flush any tool calls accumulated without a [DONE] marker (e.g.
      // connection drop or server crash before sending [DONE]).
      for (final call in toolAdapter.takeCompletedCalls()) {
        yield ChatResponse(
          type: ChatResponseType.toolCall,
          toolCall: ToolCallData(tool: call.name, arguments: call.arguments),
        );
      }
    } catch (e) {
      Log.error('OpenRouter connection error: $e');
      yield ChatResponse(
        type: ChatResponseType.error,
        content: _handleChatError(e),
      );
      return;
    } finally {
      _timeoutTimer?.cancel();
    }

    yield ChatResponse(
      type: ChatResponseType.done,
      stats: latestStats,
      stopReason: _normalizeStopReason(finishReason),
    );
    Log.debug('OpenRouter: Stream ended');
  }

  /// Extracts token counts and USD cost from OpenRouter's `usage` payload.
  ///
  /// For BYOK requests (`is_byok == true`), OpenRouter's `cost` only tracks
  /// platform fees, while `cost_details.upstream_inference_cost` carries the
  /// underlying provider charge. For non-BYOK requests, `cost` already includes
  /// upstream inference so `upstream_inference_cost` must not be added.
  ChatStats? _extractOpenRouterUsageStats(Map<String, dynamic> usage) {
    final promptTokens = (usage['prompt_tokens'] as num?)?.toInt();
    final completionTokens = (usage['completion_tokens'] as num?)?.toInt();
    final details = usage['completion_tokens_details'];
    final reasoningTokens = details is Map
        ? (details['reasoning_tokens'] as num?)?.toInt()
        : null;

    final rawCost = (usage['cost'] as num?)?.toDouble();
    final isByok = usage['is_byok'] == true;
    final costDetails = usage['cost_details'];
    final upstreamCost = costDetails is Map
        ? (costDetails['upstream_inference_cost'] as num?)?.toDouble()
        : null;

    double? resolvedCost;
    if (isByok && upstreamCost != null) {
      resolvedCost = (rawCost ?? 0.0) + upstreamCost;
    } else {
      resolvedCost = rawCost;
    }
    if (resolvedCost != null && (!resolvedCost.isFinite || resolvedCost < 0)) {
      resolvedCost = null;
    }

    if (promptTokens == null &&
        completionTokens == null &&
        resolvedCost == null) {
      return null;
    }

    return ChatStats(
      inputTokens: promptTokens ?? 0,
      totalOutputTokens: completionTokens ?? 0,
      reasoningOutputTokens: reasoningTokens,
      costUsd: resolvedCost,
    );
  }

  @override
  void cancelStream() {
    _timeoutTimer?.cancel();
    _cancelToken?.cancel('User cancelled');
  }
}

/// Applies the standard OpenAI-compatible `reasoning_effort` field. Avoid
/// broadcasting provider-specific aliases because strict compatible servers
/// reject unknown request keys.
void _applyOpenAICompatibleReasoningControl(
  Map<String, dynamic> body,
  ChatParameters params,
) {
  if (params.reasoningEnabled == false) {
    body['reasoning_effort'] = 'none';
  } else if (params.reasoningEnabled == true) {
    body['reasoning_effort'] = params.reasoningEffort.apiValue;
  }
}

/// OpenRouter defines a `reasoning` object. Use that object alone instead of
/// mixing it with the shorthand `reasoning_effort` or unrelated local-server
/// flags.
void _applyOpenRouterReasoningControl(
  Map<String, dynamic> body,
  ChatParameters params,
) {
  if (params.reasoningEnabled == false) {
    body['reasoning'] = {'enabled': false};
  } else if (params.reasoningEnabled == true) {
    body['reasoning'] = {'effort': params.reasoningEffort.apiValue};
  }
}

/// Applies the Think toggle using only Ollama's native `/api/chat` `think`
/// field (`true`/`false` or `"low"`/`"medium"`/`"high"`/`"max"`). Omits the
/// key when the model doesn't support reasoning or can't run with thinking
/// off, so strict servers and proxies never see unrelated `reasoning`,
/// `reasoning_effort`, or `enable_thinking` keys.
void _applyOllamaReasoningControl(
  Map<String, dynamic> body,
  ChatParameters params,
) {
  final think = resolveOllamaThinkValue(
    enabled: params.reasoningEnabled,
    effort: params.reasoningEffort,
    allowedOptions: params.reasoningAllowedOptions,
    defaultOption: params.reasoningDefaultOption,
  );
  if (think != null) body['think'] = think;
}

String _formatApiErrorContent(dynamic error) {
  if (error is Map) {
    final map = Map<String, dynamic>.from(error);
    final parsed = ChatApiError.fromErrorMap(map);
    if (parsed != null) {
      // Use the unified formatter so the bubble benefits from humanising
      // and structured metadata even when the body is already shaped like
      // an OpenAI error.
      try {
        return ChatErrorFormatter.formatBody(jsonEncode(map));
      } catch (_) {
        return parsed.encode();
      }
    }
  }
  return ChatApiError(message: error.toString()).encode();
}

String _handleChatError(dynamic e) {
  if (e is DioException) {
    if (e.response != null) {
      final status = e.response!.statusCode;
      final data = e.response!.data;
      if (data is String && data.trim().isNotEmpty) {
        return ChatErrorFormatter.formatBody(data, statusCode: status);
      }
      final parsed = ChatApiError.fromResponseBody(data);
      if (parsed != null) {
        return parsed.copyWithCodeIfMissing(status?.toString()).encode();
      }
      // Let the unified formatter map known HTTP status codes.
      return ChatErrorFormatter.formatBody('', statusCode: status);
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ChatApiError(
          message: 'The model took too long to respond.',
          type: 'timeout',
        ).encode();
      case DioExceptionType.connectionError:
        return const ChatApiError(
          message:
              'Could not reach the AI server. Confirm it is running and the address in Settings is correct.',
          type: 'connection_error',
        ).encode();
      case DioExceptionType.cancel:
        return const ChatApiError(
          message: 'Request cancelled.',
          type: 'cancelled',
        ).encode();
      default:
        return ChatApiError(
          message: e.message ?? 'Connection error.',
          type: e.type.name,
        ).encode();
    }
  }
  // Streamed bodies are read straight from dart:io, so a socket dropped
  // mid-reply surfaces as a raw HttpException/SocketException, not a
  // DioException. Long thinking phases make this likelier: the phone may
  // sleep or switch networks before the reply finishes.
  if (e is HttpException || e is SocketException) {
    return const ChatApiError(
      message:
          'The connection to the AI server was lost before the reply finished. '
          'Check that the server is still running and the device stayed on the '
          'same network, then try again.',
      type: 'connection_lost',
    ).encode();
  }
  return ChatApiError(message: e.toString()).encode();
}

String _roleToString(MessageRole role) {
  switch (role) {
    case MessageRole.user:
      return 'user';
    case MessageRole.assistant:
      return 'assistant';
    case MessageRole.system:
      return 'system';
    case MessageRole.tool:
      return 'tool';
  }
}

/// Normalises the trailing assistant message in a chat `messages` array.
/// When NOT continuing generation, drops trailing empty assistant prefill
/// messages. Besides triggering "prefill incompatible with enable_thinking"
/// errors on OpenAI-style thinking models, an empty trailing assistant turn
/// makes Ollama's Qwen 3.5 parser misclassify the generated continuation as
/// `message.thinking`. When continuing generation, keeps the trailing
/// assistant prefill but ensures its `content` is a plain string (image
/// content-part arrays are only valid on user messages, and
/// [_buildOpenAiApiMessage] never produces them for assistants anyway).
void _normalizeAssistantPrefill(
  List<Map<String, dynamic>> apiMessages,
  bool continueGeneration,
) {
  if (!continueGeneration) {
    while (apiMessages.isNotEmpty &&
        apiMessages.last['role'] == 'assistant' &&
        (apiMessages.last['content'] == null ||
            (apiMessages.last['content'] is String &&
                (apiMessages.last['content'] as String).isEmpty))) {
      apiMessages.removeLast();
    }
  } else if (apiMessages.isNotEmpty &&
      apiMessages.last['role'] == 'assistant') {
    final last = apiMessages.last;
    last['content'] = (last['content'] as String?) ?? '';
  }
}

/// Builds the OpenAI-style request payload for a single [Message], including
/// attachments. Supported documents are read and inlined into the text content
/// (mirroring the Ollama path), and image attachments are emitted as OpenAI
/// multimodal `image_url` content parts carrying base64 data URLs.
///
/// Image parts are only emitted for user messages — OpenAI rejects content
/// part arrays on other roles — so non-user messages keep a plain string
/// `content` (which still receives inlined text attachments).
Future<Map<String, dynamic>> _buildOpenAiApiMessage(
  Message m, {
  required bool imageCompressionEnabled,
  required ImageCompressionLevel imageCompressionLevel,
}) async {
  final map = <String, dynamic>{
    'role': _roleToString(m.role),
    'content': m.content,
  };

  var textContent = m.content;
  final imageParts = <Map<String, dynamic>>[];

  for (final path in m.attachmentPaths ?? const <String>[]) {
    if (AttachmentHelpers.isDocumentPath(path)) {
      final text = await AttachmentHelpers.readDocumentFile(path);
      if (text != null) {
        textContent = AttachmentHelpers.appendTextAttachment(
          textContent,
          AttachmentHelpers.fileNameOf(path),
          text,
        );
      }
      continue;
    }

    if (!AttachmentHelpers.isImagePath(path)) continue;

    try {
      final file = File(path);
      if (!await file.exists()) continue;

      final fileBytes = await ImageUploadUtils.prepareImageBytes(
        file,
        enabled: imageCompressionEnabled,
        level: imageCompressionLevel,
      );
      final base64Image = await Isolate.run(() {
        try {
          return base64Encode(fileBytes);
        } catch (_) {
          return null;
        }
      });

      if (base64Image != null) {
        // Compression re-encodes resized images to PNG; detect that so the
        // data URL advertises the bytes actually being sent.
        final mimeType = _looksLikePng(fileBytes)
            ? 'image/png'
            : AttachmentHelpers.mimeTypeForImage(path);
        imageParts.add({
          'type': 'image_url',
          'image_url': {'url': 'data:$mimeType;base64,$base64Image'},
        });
      }
    } catch (e) {
      Log.error('Failed to read attachment for OpenAI format: $e');
    }
  }

  if (imageParts.isNotEmpty && m.role == MessageRole.user) {
    map['content'] = [
      if (textContent.isNotEmpty) {'type': 'text', 'text': textContent},
      ...imageParts,
    ];
  } else if (textContent != m.content) {
    map['content'] = textContent;
  }

  if (m.role == MessageRole.tool && m.toolCallId != null) {
    map['tool_call_id'] = m.toolCallId;
  }
  if (m.role == MessageRole.assistant &&
      m.toolCalls != null &&
      m.toolCalls!.isNotEmpty) {
    map['tool_calls'] = m.toolCalls!.map((tc) {
      return {
        'id': tc.id,
        'type': 'function',
        'function': {
          'name': tc.toolName,
          'arguments': jsonEncode(tc.arguments),
        },
      };
    }).toList();
  }
  return map;
}

bool _looksLikePng(Uint8List bytes) {
  return bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47;
}

/// Returns the streaming-parsing adapter for a server type.
///
/// OpenAI-compatible and Ollama servers use adapter-based tool call parsing
/// from streaming chunks. LM Studio and on-device servers collect tool calls
/// directly from [ChatResponseType.toolCall] events emitted during streaming
/// and feed them to the loop via [ToolExecutionLoop.run]'s [preParsedCalls].
ToolTransportAdapter createAdapterForServerType(ServerType type) =>
    switch (type) {
      ServerType.openAICompatible => OpenAiToolAdapter(),
      ServerType.openRouter => OpenRouterToolAdapter(),
      ServerType.requesty => OpenAiToolAdapter(),
      ServerType.standardCompute => OpenAiToolAdapter(),
      ServerType.quickSilverPro => OpenAiToolAdapter(),
      ServerType.lmStudio => OpenAiToolAdapter(),
      ServerType.onDevice => OpenAiToolAdapter(),
      ServerType.ollama => OllamaToolAdapter(),
      ServerType.ollamaCloud => OllamaToolAdapter(),
      ServerType.stableDiffusion => OpenAiToolAdapter(),
      ServerType.localDream => OpenAiToolAdapter(),
    };
