import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/review_prompt_providers.dart';
import 'package:localmind/core/providers/service_providers.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/app_haptics.dart';
import 'package:localmind/core/services/generated_image_files.dart';
import 'package:localmind/core/services/message_save_service.dart';
import 'package:localmind/core/storage/entities.dart';
import 'package:localmind/core/utils/text_truncation.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/personas/utils/persona_prompt_utils.dart';
import 'package:localmind/features/memory/utils/memory_prompt_builder.dart';
import 'package:localmind/features/library/providers/library_providers.dart';
import 'package:localmind/features/library/utils/library_context_builder.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/data/models/stable_diffusion_options.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/objectbox.g.dart';
import '../data/chat_service.dart';
import '../data/image_generation_service.dart';
import '../utils/tool_result_content.dart';
import '../utils/picture_tags.dart';
import '../data/models/chat_parameters.dart';
import '../data/models/live_generation.dart';
import '../data/models/message.dart' hide ToolCallData;
import '../data/models/message.dart' as msg_model show ToolCallData;
import '../data/title_generation_service.dart';
import '../data/tools/tool_definition.dart';
import '../data/tools/tool_event.dart';
import '../data/tools/tool_execution_loop.dart';
import '../data/tools/tool_grant.dart';
import '../data/tools/adapters/tool_transport_adapter.dart' show ParsedToolCall;
import '../utils/attachment_helpers.dart';
import '../utils/context_window_trimmer.dart';
import '../utils/date_context.dart';
import '../utils/image_readout_messages.dart';
import 'chat_mcp_providers.dart';
import 'chat_origin_provider.dart';
import 'chat_params_providers.dart';
import 'chat_reasoning_providers.dart';
import 'chat_service_providers.dart';
import 'generation_session.dart';
import 'picture_tag_providers.dart';
import 'image_reading_providers.dart';
import 'message_selection_provider.dart';
import 'model_selection_providers.dart';
import 'tool_grant_providers.dart';
import 'tooling_providers.dart';
import 'library_in_chat_provider.dart';
import 'turn_instruction_provider.dart';
import 'web_search_next_provider.dart';
import '../utils/message_variants.dart';
import '../../tts/providers/tts_providers.dart';
import '../../stt/providers/stt_providers.dart' as stt;
import '../../voice_mode/providers/voice_mode_provider.dart';

/// One request to run a tool, waiting for the user's answer. The dialog that
/// asks holds on to the request it opened for and answers that one, so an
/// answer can never land on a later request.
class PendingToolApproval {
  final ParsedToolCall toolCall;
  final Completer<bool> completer;

  /// The conversation whose reply asked for the tool.
  final String conversationId;

  /// False for a temporary chat, where an "always accept" choice for the
  /// conversation must not be written to disk.
  final bool persisted;

  /// What "Always accept" would grant: this tool from this provider and
  /// server. Null when no provider has the tool, so there is nothing to
  /// grant.
  final ToolGrant? grant;

  PendingToolApproval({
    required this.toolCall,
    required this.completer,
    required this.conversationId,
    this.persisted = true,
    this.grant,
  });

  /// Whether the request is still waiting. It stops waiting when it is
  /// answered, times out, or its reply is stopped.
  bool get isOpen => !completer.isCompleted;

  /// Completes when the request stops waiting.
  Future<void> get closed => completer.future;
}

bool shouldIncludeMessageInChatContext(Message message) {
  if (message.role == MessageRole.assistant &&
      message.content.trim().isEmpty &&
      (message.status == MessageStatus.error ||
          message.attachmentPaths?.any(AttachmentHelpers.isImagePath) ==
              true)) {
    return false;
  }
  return true;
}

class ChatState {
  final List<Message> messages;
  final List<Message> allMessages;
  final bool isStreaming;
  final bool isLoading;
  final String? errorMessage;
  final Message? streamingMessage;
  final PendingToolApproval? pendingToolApproval;
  final bool isTemporary;
  final LiveGeneration? liveGeneration;

  const ChatState({
    this.messages = const [],
    this.allMessages = const [],
    this.isStreaming = false,
    this.isLoading = false,
    this.errorMessage,
    this.streamingMessage,
    this.pendingToolApproval,
    this.isTemporary = false,
    this.liveGeneration,
  });

  ChatState copyWith({
    List<Message>? messages,
    List<Message>? allMessages,
    bool? isStreaming,
    bool? isLoading,
    String? errorMessage,
    Message? streamingMessage,
    PendingToolApproval? pendingToolApproval,
    bool? isTemporary,
    LiveGeneration? liveGeneration,
    bool clearError = false,
    bool clearStreaming = false,
    bool clearPendingApproval = false,
    bool clearLiveGeneration = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      allMessages: allMessages ?? this.allMessages,
      isStreaming: isStreaming ?? this.isStreaming,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      streamingMessage: clearStreaming
          ? null
          : (streamingMessage ?? this.streamingMessage),
      pendingToolApproval: clearPendingApproval
          ? null
          : (pendingToolApproval ?? this.pendingToolApproval),
      isTemporary: isTemporary ?? this.isTemporary,
      liveGeneration: clearLiveGeneration
          ? null
          : (liveGeneration ?? this.liveGeneration),
    );
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(() {
  return ChatNotifier();
});

class ChatNotifier extends Notifier<ChatState> {
  MessageSaveService? _saveService;
  PendingToolApproval? _pendingToolApproval;

  /// How long a tool call waits for the user's answer before it is
  /// rejected.
  @visibleForTesting
  Duration toolApprovalTimeout = const Duration(seconds: 60);

  final Set<String> _titleGenerationsInFlight = <String>{};
  final Map<String, Future<void>> _titleGenerationFutures =
      <String, Future<void>>{};
  bool _pendingTemporaryChat = false;
  String? _currentConversationId;
  String? _ephemeralConversationId;
  bool _attemptedResume = false;
  static const _lastActiveConversationKey = 'lastActiveConversationId';
  bool _useFreshConversationSystemPrompt = false;
  bool _isRegenerating = false;
  String? _freshConversationSystemPrompt;

  /// In-flight replies keyed by conversation id (insertion order = start
  /// order). Remote replies run concurrently, one per conversation; at most
  /// one on-device reply exists at a time.
  final Map<String, GenerationSession> _sessions = {};
  bool _backgroundServiceRunning = false;

  /// Picture tags being drawn, by message id. Drawing runs after the reply
  /// has finished, so it never holds the chat in a streaming state.
  final Map<String, _PictureTagJob> _pictureTagJobs = {};

  String? get _activeConversationId =>
      _currentConversationId ?? _ephemeralConversationId;

  bool get _isInMemoryChat => state.isTemporary;

  /// Reply generating for the open chat, if any.
  GenerationSession? get _activeSession {
    final id = _activeConversationId;
    return id == null ? null : _sessions[id];
  }

  /// Conversations other than the open chat whose reply is still generating.
  Set<String> get generatingElsewhereIds => {
    for (final id in _sessions.keys)
      if (id != _activeConversationId) id,
  };

  /// Registers the reply that is about to stream into [conversationId]. A
  /// previous session for the same chat (a tool-call follow-up) is replaced.
  GenerationSession _beginSession(
    String conversationId,
    Server server,
    ChatService chatService, {
    bool isImageGeneration = false,
    bool countsAsPrompt = false,
    String? turnInstruction,
  }) {
    final previous = _sessions[conversationId];
    final session = GenerationSession(
      conversationId: conversationId,
      server: server,
      chatService: chatService,
      persisted: previous?.persisted ?? !_isInMemoryChat,
      imageCancelToken: isImageGeneration ? CancelToken() : null,
      countsAsPrompt: countsAsPrompt,
      turnInstruction: turnInstruction,
    );
    _sessions[conversationId] = session;
    if (previous != null) unawaited(previous.detach());
    _publishGenerations();
    return session;
  }

  /// Marks [session] finished. A session that was already replaced by a newer
  /// one for the same chat is left alone.
  void _endSession(GenerationSession session) {
    session.cancelUiTimer();
    if (identical(_sessions[session.conversationId], session)) {
      _sessions.remove(session.conversationId);
    }
    _publishGenerations();
  }

  /// Moves the live status from "reading the prompt" to "generating" the first
  /// time the backend yields a token for [session].
  void _markFirstToken(GenerationSession session) {
    if (_currentConversationId != session.conversationId) return;
    final current = state.liveGeneration;
    if (current == null) return;
    state = state.copyWith(
      liveGeneration: current.copyWith(
        phase: LiveGenerationPhase.generating,
        firstTokenAt: DateTime.now(),
      ),
    );
  }

  /// Freezes the final throughput numbers on the status bar once [session]
  /// produced [finalMessage].
  void _completeLiveGeneration(
    GenerationSession session,
    Message finalMessage,
  ) {
    if (_currentConversationId != session.conversationId) return;
    final current = state.liveGeneration;
    if (current == null) return;
    final stats = session.stats;
    final genMs = session.startTime == null
        ? null
        : DateTime.now().difference(session.startTime!).inMilliseconds;
    double? tps = stats?.tokensPerSecond;
    final outTokens = stats?.totalOutputTokens ?? finalMessage.tokenCount;
    if (tps == null && outTokens != null && genMs != null && genMs > 0) {
      tps = outTokens / (genMs / 1000);
    }
    state = state.copyWith(
      liveGeneration: current.copyWith(
        phase: LiveGenerationPhase.completed,
        completedAt: DateTime.now(),
        outputTokens: outTokens,
        tokensPerSecond: tps,
        generationTimeMs: genMs,
      ),
    );
  }

  /// Counts one prompt against the conversation's usage, once per session.
  /// AI-authored turns (title generation, smart replies) pass
  /// `countsAsPrompt: false` so they do not inflate the user's count.
  Future<void> _maybeCountPrompt(
    GenerationSession session,
    String conversationId,
  ) async {
    if (!session.countsAsPrompt ||
        !session.persisted ||
        session.cancelled ||
        session.promptCounted) {
      return;
    }
    session.promptCounted = true;
    if (!ref.mounted) return;
    await ref
        .read(conv.conversationsProvider.notifier)
        .incrementPromptsProcessed(conversationId);
  }

  /// Pushes the running replies to the UI providers and keeps the Android
  /// foreground service / wakelock alive until the last reply finishes.
  void _publishGenerations() {
    if (!ref.mounted) return;
    ref.read(activeGenerationsProvider.notifier).set({
      for (final s in _sessions.values)
        s.conversationId: ActiveGeneration(
          conversationId: s.conversationId,
          isOnDevice: s.isOnDevice,
        ),
    });
    final activeId = _activeConversationId;
    ref
        .read(isStreamingProvider.notifier)
        .setStreaming(activeId != null && _sessions.containsKey(activeId));

    final shouldRun = _sessions.isNotEmpty;
    if (shouldRun != _backgroundServiceRunning) {
      _backgroundServiceRunning = shouldRun;
      final service = ref.read(chatBackgroundServiceProvider);
      unawaited(shouldRun ? service.start() : service.stop());
    }
  }

  /// Tools offered to the model this turn. Waits briefly for MCP servers that
  /// are still connecting (e.g. right after launch) so their tools are not
  /// silently missing from the first message.
  Future<List<ToolDefinition>> _toolsForTurn(bool mcpEnabled) async {
    if (!mcpEnabled) return const [];
    await ref
        .read(chatMcpConfigProvider.notifier)
        .connectionsReady
        .timeout(const Duration(seconds: 10), onTimeout: () {});
    if (!ref.mounted) return const [];
    return ref.read(toolRegistryProvider).listTools();
  }

  /// What the next chat message would be sent with, before the new message
  /// itself: the system prompt and history as a chat turn builds them, and
  /// the tools on offer.
  ///
  /// A side request that begins the same way (smart replies) continues the
  /// prompt the server already holds for this chat. One that begins
  /// differently makes the server read the whole chat again, and on a server
  /// that remembers one conversation it makes the next chat message do the
  /// same.
  ///
  /// [params] are the chat's parameters: the history is cut to fit the
  /// context the way a chat turn's is, so both keep the same messages.
  ///
  /// Null when there is no server, or while the first message of a new
  /// conversation is still being sent.
  Future<({List<Message> messages, List<ToolDefinition> tools})?>
  nextTurnPrefix({required ChatParameters params}) async {
    // The first send of a new conversation still holds its system prompt
    // for its own request; building here would use it up.
    if (_useFreshConversationSystemPrompt) return null;
    final target = ref.read(activeChatTargetProvider);
    final server = target.server;
    if (server == null) return null;

    final history = _buildMessagesForApi(target.selectedModel, params: params);
    final tools = await _toolsForTurn(ref.read(chatMcpConfigProvider).enabled);
    if (!ref.mounted) return null;
    final messages = await _readImagesIfNeeded(server, history);
    return (messages: messages, tools: tools);
  }

  /// Whether the open chat's reply may keep streaming after the user leaves
  /// it. Temporary chats aren't persisted, tool approvals need the chat on
  /// screen, and voice mode drives its own turn-taking.
  bool _canContinueInBackground() {
    if (!state.isStreaming || _isInMemoryChat) return false;
    if (_activeSession == null) return false;
    if (_activeSession!.isImageGeneration) return true;
    if (_pendingToolApproval != null) return false;
    if (ref.read(chatMcpConfigProvider).enabled) return false;
    return ref.read(voiceModeProvider).phase == VoiceModePhase.idle;
  }

  /// The on-device engine serves one reply at a time. Returns true (and
  /// explains why) when the active server is on-device and another chat's
  /// on-device reply is still running. Remote servers are never blocked.
  bool _blockIfOnDeviceBusy() {
    final server = ref.read(activeChatTargetProvider).server;
    if (server == null || !server.isOnDevice) return false;
    final busy = _sessions.values.any(
      (s) => s.isOnDevice && s.conversationId != _activeConversationId,
    );
    if (!busy) return false;
    state = state.copyWith(errorMessage: onDeviceBusyMessage);
    return true;
  }

  /// Detaches [session] and cancels its request.
  ///
  /// The request is cancelled before the detach is awaited: detaching waits
  /// for the service to let go of the stream, which one that is waiting to
  /// retry only does once its request is cancelled. [GenerationSession.detach]
  /// stops the delivery of events as soon as it is called, so the cancellation
  /// is not reported as an error.
  Future<void> _stopSession(GenerationSession session) async {
    final detached = session.detach();
    session.chatService.cancelStream();
    await detached;
  }

  /// Cancels the reply generating for [conversationId], if any. Used before
  /// deleting a conversation that may be streaming in the background.
  Future<void> cancelGenerationFor(String conversationId) async {
    if (_pendingToolApproval?.conversationId == conversationId) {
      _clearPendingApproval();
    }
    final session = _sessions[conversationId];
    if (session == null) return;
    await _stopSession(session);
    if (!ref.mounted || !identical(_sessions[conversationId], session)) return;
    session.latestMessage = null;
    _endSession(session);
    if (_activeConversationId == conversationId) {
      state = state.copyWith(
        isStreaming: false,
        clearStreaming: true,
        clearLiveGeneration: true,
      );
    }
  }

  /// Cancels every running reply (for example before wiping all chats).
  Future<void> cancelAllGenerations() async {
    _clearPendingApproval();
    for (final id in _sessions.keys.toList()) {
      await cancelGenerationFor(id);
    }
  }

  Message _finalizeStreamMessage(
    Message msg, {
    String? stopReason,
    GenerationSession? session,
    bool accumulateCost = false,
  }) {
    final effectiveStats = session?.stats;
    final effectiveStart = session?.startTime;
    final effectiveFirstToken = session?.firstTokenTime;
    final now = DateTime.now();

    int? ttftMs;
    if (effectiveFirstToken != null && effectiveStart != null) {
      ttftMs = effectiveFirstToken.difference(effectiveStart).inMilliseconds;
    } else if (effectiveStats?.timeToFirstTokenSeconds != null) {
      ttftMs = (effectiveStats!.timeToFirstTokenSeconds! * 1000).round();
    }

    int? genMs;
    if (effectiveStart != null) {
      genMs = now.difference(effectiveStart).inMilliseconds;
    }

    double? tps = effectiveStats?.tokensPerSecond;
    final outputTokens = effectiveStats?.totalOutputTokens;
    if (tps == null && outputTokens != null && genMs != null && genMs > 0) {
      tps = outputTokens / (genMs / 1000);
    }

    final double? statsCost = effectiveStats?.costUsd;
    final double? costUsd =
        accumulateCost && statsCost != null && msg.costUsd != null
        ? msg.costUsd! + statsCost
        : (statsCost ?? msg.costUsd);

    return msg.copyWith(
      tokenCount: outputTokens ?? msg.tokenCount,
      inputTokenCount: effectiveStats?.inputTokens ?? msg.inputTokenCount,
      tokensPerSecond: tps ?? msg.tokensPerSecond,
      generationTimeMs: genMs ?? msg.generationTimeMs,
      ttftMs: ttftMs ?? msg.ttftMs,
      stopReason: stopReason ?? msg.stopReason,
      costUsd: costUsd,
    );
  }

  /// Updates the conversation's total token count from the most recent
  /// assistant message's own end-of-stream stats (`inputTokenCount` +
  /// `tokenCount`, populated from the server's real usage/stats payload) —
  /// this is exactly the size of the context window the model saw on its
  /// last turn, so it doubles as an accurate "context used" figure without
  /// ever issuing an extra request just to count tokens.
  void _recomputeConversationTotal(
    String conversationId, {
    List<Message>? messages,
  }) {
    final timeline = messages ?? state.messages;
    final lastWithStats = timeline.reversed
        .where(
          (m) =>
              m.role == MessageRole.assistant &&
              (m.inputTokenCount != null || m.tokenCount != null),
        )
        .firstOrNull;
    final total = lastWithStats == null
        ? 0
        : (lastWithStats.inputTokenCount ?? 0) +
              (lastWithStats.tokenCount ?? 0);
    unawaited(
      ref
          .read(conv.conversationsProvider.notifier)
          .updateTokenCount(conversationId, total),
    );
  }

  /// Syncs the history-list preview/message-count/char-count/token-total
  /// for [conversationId] after a generation finishes. Generation runs in
  /// the background even after the user switches to a different
  /// conversation, so this must never assume `state.messages` belongs to
  /// [conversationId] — when it isn't the conversation currently on screen,
  /// the active timeline is re-read from the database instead. Without
  /// this, a background reply could overwrite the *foreground* conversation's
  /// history preview with its own content.
  Future<void> _syncConversationStatsAfterGeneration(
    String conversationId,
    Message finalMessage, {
    required bool isCurrentContext,
    String? imagePrompt,
  }) async {
    if (!ref.mounted) return;
    final timeline = isCurrentContext
        ? state.messages
        : MessageVariants.resolveActiveTimeline(
            await loadConversationMessages(conversationId),
          );

    if (!ref.mounted) return;
    final previewText = imagePrompt ?? finalMessage.content;
    final preview = truncateChars(previewText, 100);
    final totalChars = timeline.fold<int>(
      0,
      (sum, message) => sum + message.content.length,
    );

    await ref
        .read(conv.conversationsProvider.notifier)
        .syncConversationStats(
          conversationId,
          messageCount: timeline.length,
          characterCount: totalChars,
          preview: preview,
        );
    if (!ref.mounted) return;
    _recomputeConversationTotal(conversationId, messages: timeline);

    final lastUserMessage = timeline
        .where((m) => m.role == MessageRole.user)
        .firstOrNull;
    if (lastUserMessage != null && imagePrompt == null) {
      // Also covers a first reply that finished in the background (#94).
      _maybeAutoGenerateTitleAfterFirstReply(
        conversationId: conversationId,
        timeline: timeline,
      );
    }
  }

  /// Answers [request]. Does nothing when it is no longer waiting, for
  /// example because it timed out while its dialog was still on screen.
  void approveTool(PendingToolApproval request, bool approved) {
    if (request.isOpen) request.completer.complete(approved);
  }

  /// Approves [request] and stops asking for its tool: in every conversation
  /// when [everywhere] is true, otherwise in the conversation that asked.
  ///
  /// Nothing is granted when the request is no longer waiting, or when no
  /// provider has the tool.
  void approveToolAlways(
    PendingToolApproval request, {
    required bool everywhere,
  }) {
    final grant = request.grant;
    if (!request.isOpen) return;
    if (grant != null) {
      final settings = ref.read(settingsProvider.notifier);
      if (everywhere) {
        settings.setToolAutoApproved(grant, true);
      } else if (request.persisted) {
        settings.setToolAutoApprovedInConversation(
          request.conversationId,
          grant,
          true,
        );
      } else {
        ref
            .read(temporaryChatToolGrantsProvider.notifier)
            .setGranted(request.conversationId, grant, true);
      }
    }
    request.completer.complete(true);
  }

  /// Ends the temporary chat, if there is one, along with the "Always
  /// accept" choices made in it.
  void _forgetTemporaryChat() {
    final ended = _ephemeralConversationId;
    _ephemeralConversationId = null;
    if (ended != null) {
      ref.read(temporaryChatToolGrantsProvider.notifier).forget(ended);
    }
  }

  /// The id of the chat on screen, also when it is a temporary chat that is
  /// never saved.
  String? get openConversationId => _activeConversationId;

  /// Whether the user chose "Always accept" for the tool [grant] names, for
  /// every conversation or for [conversationId].
  bool _isToolAutoApproved(String conversationId, ToolGrant grant) {
    final settings = ref.read(settingsProvider);
    return settings.autoApprovedTools.contains(grant) ||
        (settings.conversationAutoApprovedTools[conversationId]?.contains(
              grant,
            ) ??
            false) ||
        (ref
                .read(temporaryChatToolGrantsProvider)[conversationId]
                ?.contains(grant) ??
            false);
  }

  void _clearPendingApproval() {
    final pending = _pendingToolApproval;
    _pendingToolApproval = null;
    if (pending != null) {
      if (!pending.completer.isCompleted) {
        pending.completer.complete(false);
      }
      if (ref.mounted) {
        state = state.copyWith(clearPendingApproval: true);
      }
    }
  }

  @override
  ChatState build() {
    final db = ref.read(databaseProvider);
    _saveService = MessageSaveService(db);
    ref.onDispose(() {
      for (final session in _sessions.values) {
        session.cancelled = true;
        session.imageCancelToken?.cancel();
        session.cancelUiTimer();
        session.subscription?.cancel();
        session.subscription = null;
      }
      _sessions.clear();
      for (final job in _pictureTagJobs.values) {
        job.cancel();
      }
      _pictureTagJobs.clear();
      _saveService?.dispose();
      final pending = _pendingToolApproval;
      _pendingToolApproval = null;
      if (pending != null && !pending.completer.isCompleted) {
        pending.completer.complete(false);
      }
    });
    if (!_attemptedResume) {
      _attemptedResume = true;
      Future.microtask(_tryResumeLastChat);
    }
    return const ChatState();
  }

  Future<void> _tryResumeLastChat() async {
    if (!ref.mounted) return;
    final settings = ref.read(settingsProvider);
    if (!settings.resumeLastChat) return;
    if (state.messages.isNotEmpty || _currentConversationId != null) return;

    final prefs = ref.read(sharedPreferencesProvider);
    final lastId = prefs.getString(_lastActiveConversationKey);
    if (lastId == null || lastId.isEmpty) return;

    try {
      final conversations = await ref.read(conv.conversationsProvider.future);
      if (!ref.mounted) return;
      Conversation? target;
      for (final conversation in conversations) {
        if (conversation.id == lastId && !conversation.isTemporary) {
          target = conversation;
          break;
        }
      }
      if (target != null) {
        await loadConversation(target);
      }
    } catch (e, st) {
      Log.error('Failed to resume last chat: $e\n$st');
    }
  }

  void _persistLastActiveConversation(String conversationId) {
    if (!ref.mounted) return;
    if (!ref.read(settingsProvider).resumeLastChat) return;
    ref
        .read(sharedPreferencesProvider)
        .setString(_lastActiveConversationKey, conversationId);
  }

  Future<void> loadConversation(Conversation conversation) async {
    if (!ref.mounted) return;
    // Leave an eligible reply streaming in the background (#94). Only the
    // open chat's own stream may be cancelled here; a reply already running
    // in the background for another chat must survive further switches.
    if (state.isStreaming && !_canContinueInBackground()) {
      await cancelStream();
    } else if (!state.isStreaming) {
      _clearPendingApproval();
    }
    if (!ref.mounted) return;
    _currentConversationId = conversation.id;
    _forgetTemporaryChat();
    _pendingTemporaryChat = false;
    ref.read(smartReplyServiceProvider).reset();
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      clearError: true,
    );

    try {
      final imageSession = _sessions[conversation.id];
      var messages = await loadConversationMessages(conversation.id);
      if (!ref.mounted || _currentConversationId != conversation.id) return;
      if (imageSession?.isImageGeneration == true &&
          !identical(_sessions[conversation.id], imageSession)) {
        // The read may have started before the image transaction committed.
        messages = await loadConversationMessages(conversation.id);
        if (!ref.mounted || _currentConversationId != conversation.id) return;
      }

      // Reattach to a reply that kept generating while this chat was closed.
      final liveMessage = _sessions[conversation.id]?.latestMessage;
      state = ChatState(
        allMessages: messages,
        messages: MessageVariants.resolveActiveTimeline(messages),
        isLoading: false,
        isTemporary: conversation.isTemporary,
        isStreaming: liveMessage != null,
        streamingMessage: liveMessage,
      );
      ref
          .read(conv.activeConversationIdProvider.notifier)
          .setActiveConversation(conversation);
      _publishGenerations();

      if (!conversation.isTemporary) {
        _persistLastActiveConversation(conversation.id);
      }

      ref
          .read(chatMcpConfigProvider.notifier)
          .setEnabled(conversation.mcpEnabled ?? false);
    } catch (e, stackTrace) {
      Log.fatal(error: e, stackTrace: stackTrace);
      if (ref.mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load conversation: $e',
        );
      }
    }
  }

  static List<Message> _loadMessagesInBackground(
    Store store,
    String conversationId,
  ) {
    final convBox = store.box<ConversationEntity>();
    final messageBox = store.box<MessageEntity>();

    final convQuery = convBox
        .query(ConversationEntity_.id.equals(conversationId))
        .build();
    final convEntity = convQuery.findFirst();
    convQuery.close();

    List<Message> messages = [];

    if (convEntity != null) {
      final relatedEntities = convEntity.messages;
      if (relatedEntities.isNotEmpty) {
        messages = relatedEntities.map((e) => e.toDomain()).toList();
      } else {
        final query = messageBox
            .query(MessageEntity_.conversationUid.equals(conversationId))
            .build();
        final manualEntities = query.find();
        query.close();

        if (manualEntities.isNotEmpty) {
          for (final e in manualEntities) {
            e.conversation.target = convEntity;
            messageBox.put(e);
          }
          messages = manualEntities.map((e) => e.toDomain()).toList();
        }
      }
    } else {
      final query = messageBox
          .query(MessageEntity_.conversationUid.equals(conversationId))
          .build();
      final entities = query.find();
      query.close();
      messages = entities.map((e) => e.toDomain()).toList();
    }

    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final normalized = messages.asMap().entries.map((entry) {
      final msg = entry.value;
      if (msg.variantGroupId?.isNotEmpty == true) return msg;
      return msg.copyWith(
        variantGroupId: msg.id,
        variantIndex: 0,
        threadOrder: entry.key,
        isActiveVariant: true,
      );
    }).toList();
    return MessageVariants.ensureParentLinks(normalized);
  }

  void _setAllMessages(List<Message> allMessages) {
    state = state.copyWith(
      allMessages: allMessages,
      messages: MessageVariants.resolveActiveTimeline(allMessages),
    );
  }

  Future<void> startNewConversation() async {
    if (!ref.mounted) return;
    if (state.isStreaming && !_canContinueInBackground()) {
      await _abortStreamImmediately();
    } else {
      _clearPendingApproval();
    }
    if (!ref.mounted) return;

    _currentConversationId = null;
    _forgetTemporaryChat();
    _pendingTemporaryChat = false;
    ref.read(smartReplyServiceProvider).reset();
    state = const ChatState();
    ref
        .read(conv.activeConversationIdProvider.notifier)
        .setActiveConversation(null);
    _publishGenerations();
    ref.read(chatOriginProvider.notifier).clear();
    ref.read(messageSelectionModeProvider.notifier).disable();

    final settings = ref.read(settingsProvider);
    ref
        .read(chatMcpConfigProvider.notifier)
        .setEnabled(settings.mcpEnabled && settings.newChatMcpEnabled);
  }

  /// Cancels the open chat's reply right away (before another one starts or
  /// the chat is left) and marks its in-memory message cancelled. Replies
  /// running for other chats are never touched.
  Future<void> _abortStreamImmediately() async {
    final session = _activeSession;
    _clearPendingApproval();
    if (session == null && state.streamingMessage == null) return;
    if (session != null) await _stopSession(session);
    if (!ref.mounted) return;

    if (session != null) _endSession(session);

    final convId = _currentConversationId;
    final streamingMessage = session?.latestMessage ?? state.streamingMessage;
    session?.latestMessage = null;

    if (streamingMessage != null && convId != null) {
      // Mark the in-memory copy as cancelled and inactive so it does not stay
      // visible in the active timeline while the next stream starts.
      final cancelled = streamingMessage.copyWith(
        conversationId: convId,
        status: MessageStatus.cancelled,
        isProcessing: false,
        isActiveVariant: false,
      );
      final updatedAll = state.allMessages.map((m) {
        return m.id == cancelled.id ? cancelled : m;
      }).toList();
      state = state.copyWith(
        allMessages: updatedAll,
        messages: MessageVariants.resolveActiveTimeline(updatedAll),
        clearLiveGeneration: true,
      );

      unawaited(
        _persistCancelledMessageInBackground(
          streamingMessage,
          convId,
          session: session,
        ),
      );
    }
  }

  Future<void> _persistCancelledMessageInBackground(
    Message streamingMessage,
    String conversationId, {
    GenerationSession? session,
  }) async {
    try {
      final finalMessage = _finalizeStreamMessage(
        streamingMessage.copyWith(
          conversationId: conversationId,
          status: MessageStatus.cancelled,
          isProcessing: false,
        ),
        stopReason: 'cancelled',
        session: session,
      );
      await _saveService?.flush();
      await _saveMessage(finalMessage, persist: session?.persisted);
    } catch (e) {
      Log.error('Failed to persist cancelled stream message: $e');
    }
  }

  void setTemporaryMode(bool enabled) {
    if (state.messages.isNotEmpty && enabled != state.isTemporary) return;
    _pendingTemporaryChat = enabled;
    state = state.copyWith(isTemporary: enabled);
  }

  String generateUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    return [
          bytes.sublist(0, 4),
          bytes.sublist(4, 6),
          bytes.sublist(6, 8),
          bytes.sublist(8, 10),
          bytes.sublist(10, 16),
        ]
        .map((b) => b.map((e) => e.toRadixString(16).padLeft(2, '0')).join())
        .join('-');
  }

  /// Writes the latest snapshot of every persisted running reply to disk, so
  /// nothing is lost if the app is killed while it is in the background.
  Future<void> checkpointStreamingMessage({bool flush = false}) async {
    for (final session in _sessions.values) {
      final latest = session.latestMessage;
      if (!session.persisted || session.isImageGeneration || latest == null) {
        continue;
      }
      enqueueCheckpoint(latest);
      session.updateSavedMetrics(latest);
      session.resetCheckpointMetrics();
    }

    if (flush) {
      await _saveService?.flush();
    }
  }

  void _replaceMessageInState(Message message, {bool clearStreaming = false}) {
    _replaceMessageInAll(message, clearStreaming: clearStreaming);
  }

  /// Creates a new conversation (or ephemeral in-memory chat) if one isn't
  /// already active, mirroring the same persona/title/MCP setup [sendMessage]
  /// has always done on the first message of a chat. Shared with
  /// [insertMessageWithoutGenerating] so manually-inserted messages can also
  /// start a brand new conversation.
  Future<void> _ensureConversationExists(
    String titleSource, {
    ActiveChatTarget? sendTarget,
  }) async {
    if (_currentConversationId != null || _ephemeralConversationId != null) {
      return;
    }

    final ActiveChatTarget target =
        sendTarget ?? ref.read(activeChatTargetProvider);
    final server = target.server;
    final settings = ref.read(settingsProvider);
    if (server == null) return;

    final isTemp = state.isTemporary || _pendingTemporaryChat;
    if (isTemp) {
      _ephemeralConversationId = generateUuid();
      _pendingTemporaryChat = false;
      state = state.copyWith(isTemporary: true);
      return;
    }

    final titleService = ref.read(titleGenerationServiceProvider);
    final initialTitle = settings.autoGenerateTitle && !target.isImageGeneration
        ? 'New Chat'
        : titleService.truncateFirstMessageTitle(titleSource);
    final preselected = ref.read(selectedPersonasProvider);
    final newConversationSystemPrompt = preselected.isEmpty
        ? null
        : PersonaPromptUtils.combineSystemPrompts(preselected);
    final conversation = await ref
        .read(conv.conversationsProvider.notifier)
        .createConversation(
          title: initialTitle,
          serverId: server.id,
          modelId: target.effectiveModelId,
          personaId: preselected.isEmpty
              ? null
              : PersonaPromptUtils.joinPersonaIds(
                  preselected.map((p) => p.id).toList(),
                ),
          systemPrompt: newConversationSystemPrompt,
          mcpEnabled: settings.mcpEnabled && settings.newChatMcpEnabled,
          isTemporary: false,
          folderId: ref.read(pendingNewChatFolderIdProvider.notifier).consume(),
        );
    if (!ref.mounted) return;
    _currentConversationId = conversation.id;
    ref
        .read(conv.activeConversationIdProvider.notifier)
        .setActiveConversation(conversation);
    _persistLastActiveConversation(conversation.id);
    // A conversationsProvider refresh triggered later in this same send
    // (e.g. syncConversationStats) rebuilds activeConversationProvider
    // from the reloaded list; use this captured value for this send so
    // the persona system prompt is never missed on the very first
    // message of a brand new conversation.
    _useFreshConversationSystemPrompt = true;
    _freshConversationSystemPrompt = newConversationSystemPrompt;

    ref
        .read(chatMcpConfigProvider.notifier)
        .setEnabled(settings.mcpEnabled && settings.newChatMcpEnabled);

    if (!settings.keepPersonaOnNewChat) {
      ref.read(selectedPersonasProvider.notifier).resetToDefault();
    }
  }

  bool _canGenerateImage(String prompt, {required bool hasAttachments}) {
    return !_isInMemoryChat &&
        !_pendingTemporaryChat &&
        !hasAttachments &&
        prompt.trim().isNotEmpty;
  }

  bool _pictureTagsConfigured(AppSettings settings) =>
      settings.pictureTagsEnabled && settings.pictureTagModelId.isNotEmpty;

  /// Draws the picture tags of message [messageId] that have no image yet,
  /// such as after a failure. Does nothing while they are being drawn.
  Future<void> redrawPictureTags(String messageId) async {
    final message = state.allMessages
        .where((candidate) => candidate.id == messageId)
        .firstOrNull;
    if (message == null) return;
    await _drawPictureTags(message, persisted: !_isInMemoryChat);
  }

  /// Draws each picture tag in [message] that has no image yet, one after
  /// another, and attaches every image to the message as soon as it is
  /// saved. A failed tag is reported on its own; the reply itself is never
  /// marked failed.
  Future<void> _drawPictureTags(
    Message message, {
    required bool persisted,
  }) async {
    if (!ref.mounted || _pictureTagJobs.containsKey(message.id)) return;
    final settings = ref.read(settingsProvider);
    if (!settings.pictureTagsEnabled) return;
    final drawn = {
      for (final path in message.attachmentPaths ?? const <String>[])
        ?GeneratedImageFiles.pictureIndexOf(path, message.id),
    };
    final pending = [
      for (final tag in parsePictureTags(message.content))
        if (tag.isDrawn && !drawn.contains(tag.index)) tag,
    ];
    if (pending.isEmpty) return;

    final status = ref.read(pictureTagStatusProvider.notifier);
    final indexes = pending.map((tag) => tag.index);
    if (!persisted) {
      status.set(
        message.id,
        indexes,
        const PictureTagStatus(PictureTagState.temporary),
      );
      return;
    }
    final server = (ref.read(serversProvider).value ?? const <Server>[])
        .where((server) => server.id == settings.pictureTagServerId)
        .firstOrNull;
    final modelId = settings.pictureTagModelId;
    if (server == null || modelId.isEmpty) {
      status.set(
        message.id,
        indexes,
        const PictureTagStatus(PictureTagState.noModel),
      );
      return;
    }

    final job = _PictureTagJob();
    _pictureTagJobs[message.id] = job;
    status.set(
      message.id,
      indexes,
      const PictureTagStatus(PictureTagState.drawing),
    );
    try {
      for (final tag in pending) {
        if (job.cancelled || !ref.mounted) return;
        File? file;
        try {
          final image = await _generateImage(
            server,
            modelId,
            tag.prompt,
            job.next(),
          );
          if (job.cancelled || !ref.mounted) return;
          final directory = await ref.read(storageDirectoryProvider.future);
          file = await GeneratedImageFiles(directory).write(
            messageId: message.id,
            bytes: image.bytes,
            extension: image.extension,
            pictureIndex: tag.index,
            isCancelled: () => job.cancelled || !ref.mounted,
          );
          if (file == null) return;
          // Attach without yielding, so a delete cannot slip in between the
          // finished file and the message that owns it.
          if (!_attachPictureTagImage(message.id, file.path)) {
            await GeneratedImageFiles.discard(file);
            return;
          }
          file = null;
          status.clear(message.id, tag.index);
        } catch (error) {
          if (file != null) await GeneratedImageFiles.discard(file);
          if (job.cancelled || !ref.mounted) return;
          if (error is DioException && CancelToken.isCancel(error)) return;
          Log.warning('Could not draw picture tag ${tag.index}: $error');
          status.set(
            message.id,
            [tag.index],
            PictureTagStatus(
              PictureTagState.failed,
              failureCode: error is ImageGenerationFailure
                  ? error.code
                  : ImageGenerationFailure.failed.code,
            ),
          );
        }
      }
    } finally {
      if (identical(_pictureTagJobs[message.id], job)) {
        _pictureTagJobs.remove(message.id);
      }
      if (ref.mounted) status.finish(message.id);
    }
  }

  /// Adds a picture-tag image to the saved message [messageId], keeping the
  /// paths in tag order. Returns false when the message no longer exists.
  bool _attachPictureTagImage(String messageId, String path) {
    if (persistPictureTagImage(messageId, path) == null) return false;
    if (ref.mounted && state.allMessages.any((m) => m.id == messageId)) {
      final updatedAll = [
        for (final m in state.allMessages)
          m.id == messageId
              ? m.copyWith(
                  attachmentPaths: withPictureTagPath(
                    m.attachmentPaths,
                    path,
                    messageId,
                  ),
                )
              : m,
      ];
      state = state.copyWith(
        allMessages: updatedAll,
        messages: MessageVariants.resolveActiveTimeline(updatedAll),
      );
    }
    return true;
  }

  /// Adds [path] to the saved copy of message [messageId] in one write
  /// transaction, starting from the saved row so edits made meanwhile are
  /// kept. Returns the new paths, or null when the message is gone (it was
  /// deleted while drawing). Overridden in tests.
  @protected
  @visibleForTesting
  List<String>? persistPictureTagImage(String messageId, String path) {
    final store = ref.read(databaseProvider).store;
    return store.runInTransaction(TxMode.write, () {
      final box = store.box<MessageEntity>();
      final query = box.query(MessageEntity_.id.equals(messageId)).build();
      final entity = query.findFirst();
      query.close();
      if (entity == null) return null;
      final saved = entity.toDomain();
      final paths = withPictureTagPath(saved.attachmentPaths, path, messageId);
      _saveMessageInBackground(store, saved.copyWith(attachmentPaths: paths));
      return paths;
    });
  }

  /// [existing] with picture-tag image [path] added in tag order, replacing
  /// any earlier image for the same tag.
  @visibleForTesting
  static List<String> withPictureTagPath(
    List<String>? existing,
    String path,
    String messageId,
  ) {
    int order(String p) =>
        GeneratedImageFiles.pictureIndexOf(p, messageId) ?? -1;
    final index = order(path);
    return [
      for (final p in existing ?? const <String>[])
        if (p != path && (index < 0 || order(p) != index)) p,
      path,
    ]..sort((a, b) => order(a).compareTo(order(b)));
  }

  /// Draws one image with [server]'s image endpoint in its own wire format.
  Future<GeneratedImage> _generateImage(
    Server server,
    String modelId,
    String prompt,
    CancelToken cancelToken,
  ) {
    final endpoint = server.imageGenerationEndpoint;
    if (endpoint == null) throw ImageGenerationFailure.unavailable;
    final isStableDiffusion = server.type == ServerType.stableDiffusion;
    final isLocalDream = server.type == ServerType.localDream;
    final controlBaseUrl = server.localDreamControlBaseUrl;
    return ref
        .read(imageGenerationServiceProvider)
        .generate(
          endpoint: Uri.parse(endpoint),
          authHeaders: server.authHeaders,
          allowsUrlResults: server.type == ServerType.openAICompatible,
          modelId: modelId,
          prompt: prompt.trim(),
          cancelToken: cancelToken,
          format: isStableDiffusion
              ? ImageApiFormat.automatic1111
              : isLocalDream
              ? ImageApiFormat.localDream
              : ImageApiFormat.openAI,
          stableDiffusion: (isStableDiffusion || isLocalDream)
              ? ref.read(stableDiffusionOptionsProvider(server.id))
              : const StableDiffusionOptions(),
          localDreamControlEndpoint: controlBaseUrl != null
              ? Uri.parse(controlBaseUrl)
              : null,
        );
  }

  Future<void> _runImageGeneration(
    GenerationSession session,
    Message assistant,
    String modelId,
    String prompt, {
    Message? newUser,
  }) async {
    if (session.cancelled) return;
    session.resetStreamMetrics();
    final pending = assistant.copyWith(isProcessing: true);
    session.latestMessage = pending;
    state = state.copyWith(streamingMessage: pending);
    File? file;
    var started = false;
    var committed = false;
    var failure = ImageGenerationFailure.saveFailed;
    var finalMessage = assistant;
    try {
      persistImageTurn(assistant, user: newUser);
      started = true;
      failure = ImageGenerationFailure.failed;
      final image = await _generateImage(
        session.server,
        modelId,
        prompt,
        session.imageCancelToken!,
      );
      if (!ref.mounted || session.cancelled) return;
      failure = ImageGenerationFailure.saveFailed;
      final directory = await ref.read(storageDirectoryProvider.future);
      file = await GeneratedImageFiles(directory).write(
        messageId: assistant.id,
        bytes: image.bytes,
        extension: image.extension,
        isCancelled: () => session.cancelled || !ref.mounted,
      );
      if (file == null || !ref.mounted || session.cancelled) return;
      finalMessage = _finalizeStreamMessage(
        assistant.copyWith(
          status: MessageStatus.complete,
          attachmentPaths: [file.path],
          isProcessing: false,
        ),
        session: session,
      );
      // Commit without yielding so Stop or Delete cannot race the transition
      // between the finalized file and the message that owns it.
      persistImageTurn(finalMessage);
      committed = true;
    } catch (error) {
      if (!ref.mounted || session.cancelled) return;
      if (error is ImageGenerationFailure) failure = error;
      finalMessage = assistant.copyWith(
        status: MessageStatus.error,
        isProcessing: false,
        errorMessage: failure.code,
      );
      if (started) {
        try {
          persistImageTurn(finalMessage);
        } catch (_) {
          Log.warning('Could not persist the image generation error');
        }
      }
    } finally {
      if (ref.mounted && !session.cancelled) {
        final isCurrent =
            _activeConversationId == session.conversationId && !state.isLoading;
        if (isCurrent) {
          _replaceMessageInState(finalMessage, clearStreaming: true);
          state = state.copyWith(isStreaming: false);
        }
        session.latestMessage = null;
        _endSession(session);
      }
      if (file != null && !committed) await GeneratedImageFiles.discard(file);
    }

    if (ref.mounted && !session.cancelled) {
      try {
        await _syncConversationStatsAfterGeneration(
          session.conversationId,
          finalMessage,
          isCurrentContext:
              _activeConversationId == session.conversationId &&
              !state.isLoading,
          imagePrompt: prompt,
        );
      } catch (_) {
        Log.warning('Could not update image conversation stats');
      }
    }
  }

  /// Writes an image reply and, for a new turn, its prompt in one transaction.
  @protected
  @visibleForTesting
  void persistImageTurn(Message message, {Message? user}) {
    final store = ref.read(databaseProvider).store;
    store.runInTransaction(TxMode.write, () {
      if (user != null) _saveMessageInBackground(store, user);
      _saveMessageInBackground(store, message);
    });
  }

  Future<void> sendMessage(
    String content, {
    List<File>? attachments,
    bool countsAsPrompt = true,
  }) async {
    if (_blockIfOnDeviceBusy()) return;
    final target = ref.read(activeChatTargetProvider);
    final server = target.server;
    final selectedModel = target.selectedModel;
    final effectiveModelId = target.effectiveModelId;

    if (server == null) {
      state = state.copyWith(errorMessage: 'No server connected');
      return;
    }

    if (effectiveModelId == null) {
      state = state.copyWith(errorMessage: modelSelectionRequiredMessage);
      return;
    }

    if (content.trim().isEmpty &&
        (attachments == null || attachments.isEmpty)) {
      return;
    }

    if (target.isImageGeneration &&
        !_canGenerateImage(
          content,
          hasAttachments: attachments?.isNotEmpty == true,
        )) {
      return;
    }

    final chatService = ref.read(chatServiceFactoryProvider)(server);
    if (chatService == null) {
      state = state.copyWith(errorMessage: 'No chat service available');
      return;
    }

    // Consumed by this send whether or not it succeeds, so a failed reply
    // doesn't carry the note into an unrelated later message.
    final turnInstruction = target.isImageGeneration
        ? null
        : ref.read(turnInstructionProvider.notifier).take();
    final searchWeb =
        !target.isImageGeneration &&
        ref.read(webSearchNextProvider.notifier).take() &&
        content.trim().isNotEmpty;
    final searchLibrary =
        !target.isImageGeneration &&
        ref.read(useLibraryInChatProvider) &&
        content.trim().isNotEmpty;

    await _abortStreamImmediately();
    if (!ref.mounted) return;

    // Stop the STT listener so the mic doesn't stay red while the model
    // thinks. The chat input bar's `ref.listen` will re-start it once TTS
    // (if any) finishes.
    try {
      ref.read(stt.sttProvider.notifier).stopListening();
    } catch (_) {
      // STT may not be initialised — non-fatal.
    }

    final trimmedContent = content.trim();

    // A cold start can reach Send before the default selection or a
    // restored chat's persona has loaded. Resolve it before creating the
    // conversation or taking the request's parameter snapshot.
    final previousId = _activeConversationId;
    final needsPersona = previousId == null
        ? ref.read(settingsProvider).defaultPersonaId != null &&
              ref.read(selectedPersonasProvider).isEmpty
        : ref.read(conv.activeConversationProvider)?.personaId != null;
    if (needsPersona && ref.read(personasNotifierProvider).isLoading) {
      try {
        await ref.read(personasNotifierProvider.future);
      } catch (_) {
        // Keep the existing fallback to the chat or default prompt.
      }
      if (!ref.mounted || _activeConversationId != previousId) return;
    }

    final titleSource = trimmedContent.isNotEmpty
        ? trimmedContent
        : (attachments?.isNotEmpty == true
              ? attachments!.first.path.split(Platform.pathSeparator).last
              : 'New Chat');
    await _ensureConversationExists(titleSource, sendTarget: target);
    if (!ref.mounted) return;
    if (target.isImageGeneration && _isInMemoryChat) return;

    final convId = _activeConversationId;
    if (convId == null) return;

    final List<String> savedPaths = [];
    if (attachments != null && attachments.isNotEmpty) {
      final appDir = await ref.read(storageDirectoryProvider.future);
      final attachmentsDir = Directory('${appDir.path}/attachments');
      if (!await attachmentsDir.exists()) {
        await attachmentsDir.create(recursive: true);
      }

      for (final file in attachments) {
        final savedPath = await AttachmentHelpers.saveAttachment(
          file,
          attachmentsDir,
        );
        if (savedPath != null) savedPaths.add(savedPath);
      }
    }

    final userThreadOrder = MessageVariants.nextThreadOrder(state.messages);
    final userGroupId = generateUuid();
    final assistantThreadOrder = userThreadOrder + 1;
    final assistantGroupId = generateUuid();
    final lastInTimeline = state.messages.isNotEmpty
        ? state.messages.last
        : null;

    final userMessage = Message(
      id: generateUuid(),
      conversationId: convId,
      role: MessageRole.user,
      content: trimmedContent,
      createdAt: DateTime.now(),
      status: MessageStatus.complete,
      attachmentPaths: savedPaths.isNotEmpty ? savedPaths : null,
      variantGroupId: userGroupId,
      variantIndex: 0,
      threadOrder: userThreadOrder,
      isActiveVariant: true,
      parentMessageId: lastInTimeline?.id,
    );

    final assistantMessageId = generateUuid();
    var assistantMessage = Message(
      id: assistantMessageId,
      conversationId: convId,
      role: MessageRole.assistant,
      content: '',
      createdAt: DateTime.now(),
      status: MessageStatus.streaming,
      modelId: effectiveModelId,
      variantGroupId: assistantGroupId,
      variantIndex: 0,
      threadOrder: assistantThreadOrder,
      isActiveVariant: true,
      parentMessageId: userMessage.id,
    );

    final updatedAll = [...state.allMessages, userMessage, assistantMessage];
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
      isStreaming: true,
      streamingMessage: assistantMessage,
      clearError: true,
    );
    final session = _beginSession(
      convId,
      server,
      chatService,
      isImageGeneration: target.isImageGeneration,
      countsAsPrompt: countsAsPrompt && !target.isImageGeneration,
      turnInstruction: turnInstruction,
    );
    if (session.isImageGeneration) {
      unawaited(
        _runImageGeneration(
          session,
          assistantMessage,
          effectiveModelId,
          trimmedContent,
          newUser: userMessage,
        ),
      );
      return;
    }

    // Read after the conversation (and its persona system prompt) is
    // created above — chatParamsProvider derives systemPrompt from
    // activeConversationProvider, which doesn't have it yet if read at the
    // top of this function, causing the very first message's request to
    // go out with no persona system prompt.
    final chatParams = ref.read(chatParamsProvider);

    await _saveMessage(userMessage, persist: session.persisted);
    await _saveMessage(assistantMessage, persist: session.persisted);

    if (!ref.mounted) return;

    if (!_isInMemoryChat && _currentConversationId != null) {
      final preview = trimmedContent.isNotEmpty
          ? truncateChars(trimmedContent, 100)
          : (attachments?.isNotEmpty == true ? '[attachment]' : 'New message');
      final timeline = [...state.messages, userMessage];
      await ref
          .read(conv.conversationsProvider.notifier)
          .syncConversationStats(
            _currentConversationId!,
            messageCount: timeline.length,
            characterCount: timeline.fold<int>(
              0,
              (sum, message) => sum + message.content.length,
            ),
            preview: preview,
          );
    }

    session.resetStreamMetrics();
    session.resetCheckpointMetrics();
    session.updateSavedMetrics(assistantMessage);

    final estimatedPrefillMs = PrefillEstimator.estimatePrefillMs(
      inputChars: trimmedContent.length,
      isOnDevice: server.isOnDevice,
    );
    if (_currentConversationId == convId) {
      state = state.copyWith(
        liveGeneration: LiveGeneration(
          phase: LiveGenerationPhase.processingPrompt,
          startedAt: DateTime.now(),
          estimatedPrefillMs: estimatedPrefillMs,
        ),
      );
    }

    if (searchWeb) {
      session.webContext = await _webContextFor(trimmedContent);
      if (!ref.mounted || session.cancelled) return;
    }
    if (searchLibrary) {
      session.libraryContext = await buildLibraryContext(ref, trimmedContent);
      if (!ref.mounted || session.cancelled) return;
    }

    final messagesForApi = _buildMessagesForApi(
      selectedModel,
      turnInstruction: session.turnInstruction,
      webContext: session.webContext,
      libraryContext: session.libraryContext,
    );

    try {
      String reasoningContent = '';
      var streamingAssistantMessage = assistantMessage;
      session.latestMessage = streamingAssistantMessage;

      if (!session.cancelled) {
        final mcpConfig = ref.read(chatMcpConfigProvider);
        final activeIntegrations = mcpConfig.integrations
            .where((i) => i.enabled)
            .toList();
        final integrations = mcpConfig.enabled && activeIntegrations.isNotEmpty
            ? activeIntegrations
            : null;

        final tools = await _toolsForTurn(mcpConfig.enabled);
        final requestMessages = await _readImagesIfNeeded(
          server,
          messagesForApi,
        );
        if (!ref.mounted || session.cancelled) return;

        final collectedToolCalls = <ToolCallData>[];

        bool stateNeedsUpdate = false;
        bool streamHadError = false;

        void updateUiState() {
          if (!stateNeedsUpdate || !ref.mounted) return;
          stateNeedsUpdate = false;

          final streamConvId = assistantMessage.conversationId;
          final isCurrentContext = _currentConversationId == streamConvId;

          if (isCurrentContext) {
            state = state.copyWith(streamingMessage: streamingAssistantMessage);
          }
        }

        session.uiUpdateTimer = Timer.periodic(
          const Duration(milliseconds: 80),
          (_) {
            updateUiState();
          },
        );

        session.subscription = chatService
            .sendMessage(
              server: server,
              modelId: effectiveModelId,
              messages: requestMessages,
              params: chatParams,
              integrations: integrations,
              tools: tools,
            )
            .listen(
              (response) async {
                if (session.cancelled || !ref.mounted) {
                  return;
                }
                final streamConvId = assistantMessage.conversationId;
                final isCurrentContext = _currentConversationId == streamConvId;

                switch (response.type) {
                  case ChatResponseType.message:
                    if (response.content?.isNotEmpty ?? false) {
                      if (session.noteFirstToken()) _markFirstToken(session);
                    }
                    streamingAssistantMessage = streamingAssistantMessage
                        .copyWith(
                          content:
                              streamingAssistantMessage.content +
                              (response.content ?? ''),
                          isProcessing: false,
                        );
                    session.latestMessage = streamingAssistantMessage;

                    session.chunkCount++;

                    if (session.persisted &&
                        session.shouldCheckpointSave(
                          streamingAssistantMessage,
                        )) {
                      enqueueCheckpoint(streamingAssistantMessage);
                      session.updateSavedMetrics(streamingAssistantMessage);
                      session.resetCheckpointMetrics();
                    }

                    stateNeedsUpdate = true;
                    break;
                  case ChatResponseType.reasoning:
                    if (response.reasoningContent?.isNotEmpty ?? false) {
                      if (session.noteFirstToken()) _markFirstToken(session);
                    }
                    reasoningContent += response.reasoningContent ?? '';
                    streamingAssistantMessage = streamingAssistantMessage
                        .copyWith(
                          reasoningContent: reasoningContent,
                          isProcessing: false,
                        );
                    session.latestMessage = streamingAssistantMessage;

                    session.chunkCount++;

                    if (session.persisted &&
                        session.shouldCheckpointSave(
                          streamingAssistantMessage,
                        )) {
                      enqueueCheckpoint(streamingAssistantMessage);
                      session.updateSavedMetrics(streamingAssistantMessage);
                      session.resetCheckpointMetrics();
                    }

                    stateNeedsUpdate = true;
                    break;
                  case ChatResponseType.processing:
                    final wasProcessing =
                        streamingAssistantMessage.isProcessing;
                    streamingAssistantMessage = streamingAssistantMessage
                        .copyWith(isProcessing: true);
                    session.latestMessage = streamingAssistantMessage;
                    stateNeedsUpdate = true;
                    if (!wasProcessing) {
                      ref.read(appHapticsProvider).light();
                    }
                    break;
                  case ChatResponseType.processingImage:
                    if (isCurrentContext) {
                      final current = state.liveGeneration;
                      if (current != null) {
                        state = state.copyWith(
                          liveGeneration: current.copyWith(
                            isProcessingImage: true,
                          ),
                        );
                      }
                    }
                    break;
                  case ChatResponseType.prefillProgress:
                    if (isCurrentContext) {
                      final current = state.liveGeneration;
                      if (current != null) {
                        state = state.copyWith(
                          liveGeneration: current.copyWith(
                            realPrefillProgress: response.progress,
                          ),
                        );
                      }
                    }
                    break;
                  case ChatResponseType.timeoutError:
                  case ChatResponseType.error:
                    streamHadError = true;
                    session.cancelUiTimer();
                    streamingAssistantMessage = streamingAssistantMessage.copyWith(
                      status: MessageStatus.error,
                      errorMessage:
                          response.content ??
                          (response.type == ChatResponseType.timeoutError
                              ? 'Model is taking too long to respond. This may happen with free tier models.'
                              : 'An unknown error occurred.'),
                      isProcessing: false,
                    );
                    session.latestMessage = streamingAssistantMessage;

                    if (isCurrentContext) {
                      _replaceMessageInState(
                        streamingAssistantMessage,
                        clearStreaming: true,
                      );
                      state = state.copyWith(
                        isStreaming: false,
                        errorMessage: streamingAssistantMessage.errorMessage,
                        clearLiveGeneration: true,
                      );
                    }
                    _endSession(session);
                    session.latestMessage = null;
                    await _saveService?.flush();
                    await _saveMessage(
                      streamingAssistantMessage,
                      persist: session.persisted,
                    );
                    break;
                  case ChatResponseType.toolCall:
                    if (response.toolCall != null) {
                      collectedToolCalls.add(response.toolCall!);
                    }
                    break;
                  case ChatResponseType.invalidToolCall:
                  case ChatResponseType.done:
                    if (response.stats != null) {
                      session.stats = response.stats;
                    }
                    if (response.stopReason != null) {
                      session.stopReason = response.stopReason;
                    }
                    break;
                }
              },
              onDone: () async {
                session.cancelUiTimer();
                updateUiState();

                if (streamHadError) {
                  // The error branch already finalised the message and
                  // stopped streaming — do not overwrite the error state
                  // with success/default text.
                  if (session.persisted) {
                    await _saveService?.flush();
                  }
                  return;
                }

                if (session.persisted) {
                  await _saveService?.flush();
                }
                final streamConvId = assistantMessage.conversationId;
                final isCurrentContext = _activeConversationId == streamConvId;
                final streamingMessage = streamingAssistantMessage;
                final hasContent =
                    _hasReplyContent(streamingMessage) ||
                    (mcpConfig.enabled && collectedToolCalls.isNotEmpty);

                if (!hasContent) {
                  final errorMessage = streamingMessage.copyWith(
                    status: MessageStatus.error,
                    errorMessage:
                        'The model returned an empty reply. Try regenerating the response.',
                    isProcessing: false,
                  );
                  await _saveMessage(errorMessage, persist: session.persisted);
                  if (ref.mounted && isCurrentContext) {
                    _replaceMessageInState(errorMessage, clearStreaming: true);
                    state = state.copyWith(
                      isStreaming: false,
                      errorMessage: errorMessage.errorMessage,
                      clearLiveGeneration: true,
                    );
                  }
                  if (ref.mounted) {
                    _endSession(session);
                  }
                  session.latestMessage = null;
                } else {
                  var finalMessage = _finalizeStreamMessage(
                    streamingMessage.copyWith(
                      status: MessageStatus.complete,
                      isProcessing: false,
                    ),
                    stopReason: session.stopReason ?? 'complete',
                    session: session,
                  );

                  if (mcpConfig.enabled && collectedToolCalls.isNotEmpty) {
                    final toolReply = await _finishToolTurn(
                      session,
                      finalMessage,
                      collectedToolCalls,
                      selectedModel,
                      effectiveModelId,
                      content,
                    );
                    if (toolReply == null) return;
                    finalMessage = toolReply;
                  }

                  await _saveMessage(finalMessage, persist: session.persisted);
                  if (ref.mounted && isCurrentContext) {
                    _replaceMessageInState(finalMessage, clearStreaming: true);
                    state = state.copyWith(isStreaming: false);
                    _completeLiveGeneration(session, finalMessage);
                    _maybeAutoGenerateTitleAfterFirstReply();
                  }
                  if (ref.mounted) {
                    _endSession(session);
                    unawaited(
                      _drawPictureTags(
                        finalMessage,
                        persisted: session.persisted,
                      ),
                    );
                  }
                  session.latestMessage = null;

                  await _syncConversationStatsAfterGeneration(
                    streamConvId,
                    finalMessage,
                    isCurrentContext: isCurrentContext,
                  );
                  await _maybeCountPrompt(session, streamConvId);

                  if (ref.mounted) {
                    _maybeRequestReviewAfterSuccessfulCompletion(
                      finalMessage: finalMessage,
                      server: server,
                      selectedModel: selectedModel,
                    );
                  }

                  // Auto-speak: read the response aloud if the setting
                  // is enabled and voice mode is not already handling TTS.
                  if (ref.mounted) {
                    final autoSpeak = ref
                        .read(settingsProvider)
                        .autoSpeakEnabled;
                    final voiceActive =
                        ref.read(voiceModeProvider).phase !=
                        VoiceModePhase.idle;
                    // Don't read a background reply aloud over another
                    // chat (#94).
                    if (autoSpeak &&
                        !voiceActive &&
                        _activeConversationId == finalMessage.conversationId &&
                        finalMessage.content.trim().isNotEmpty) {
                      // TTS state already carries the error for the UI; never let a failed
                      // auto-speak escape to the zone and crash the app.
                      unawaited(
                        ref
                            .read(ttsProvider.notifier)
                            .speak(
                              stripPictureTags(finalMessage.content),
                              messageId: finalMessage.id,
                              conversationId: finalMessage.conversationId,
                            )
                            .catchError((Object e, StackTrace st) {
                              Log.warning('Auto-speak failed: $e');
                            }),
                      );
                    }
                  }
                }
              },
              onError: (error) async {
                session.cancelUiTimer();
                await _saveService?.flush();
                final errorMessage = streamingAssistantMessage.copyWith(
                  status: MessageStatus.error,
                  errorMessage: error.toString(),
                );
                await _saveMessage(errorMessage, persist: session.persisted);

                final streamConvId = assistantMessage.conversationId;
                if (ref.mounted && _currentConversationId == streamConvId) {
                  _replaceMessageInState(errorMessage, clearStreaming: true);
                  state = state.copyWith(
                    isStreaming: false,
                    errorMessage: error.toString(),
                    clearLiveGeneration: true,
                  );
                }
                if (ref.mounted) {
                  _endSession(session);
                }
                session.latestMessage = null;
              },
            );
      }
    } catch (e) {
      session.cancelUiTimer();
      final errorMsg = assistantMessage.copyWith(
        status: MessageStatus.error,
        errorMessage: e.toString(),
        isProcessing: false,
      );
      await _saveMessage(errorMsg, persist: session.persisted);

      if (!ref.mounted) return;

      state = state.copyWith(
        isStreaming: false,
        errorMessage: e.toString(),
        clearStreaming: true,
        clearLiveGeneration: true,
      );
      _endSession(session);
      session.latestMessage = null;
    }
  }

  /// Inserts [content] as a message with the given [role] without calling
  /// the chat service or starting generation. Used by the send button's
  /// long-press ("insert without generating") and the role-swap button
  /// (which lets the user manually author an assistant-role turn).
  Future<void> insertMessageWithoutGenerating(
    String content, {
    required MessageRole role,
    List<File>? attachments,
  }) async {
    final server = ref.read(activeServerProvider);
    if (server == null) {
      state = state.copyWith(errorMessage: 'No server connected');
      return;
    }

    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty &&
        (attachments == null || attachments.isEmpty)) {
      return;
    }

    final titleSource = trimmedContent.isNotEmpty
        ? trimmedContent
        : (attachments?.isNotEmpty == true
              ? attachments!.first.path.split(Platform.pathSeparator).last
              : 'New Chat');
    await _ensureConversationExists(titleSource);

    final convId = _activeConversationId;
    if (convId == null) return;

    final List<String> savedPaths = [];
    if (attachments != null && attachments.isNotEmpty) {
      final appDir = await ref.read(storageDirectoryProvider.future);
      final attachmentsDir = Directory('${appDir.path}/attachments');
      if (!await attachmentsDir.exists()) {
        await attachmentsDir.create(recursive: true);
      }

      for (final file in attachments) {
        final savedPath = await AttachmentHelpers.saveAttachment(
          file,
          attachmentsDir,
        );
        if (savedPath != null) savedPaths.add(savedPath);
      }
    }

    final threadOrder = MessageVariants.nextThreadOrder(state.messages);
    final groupId = generateUuid();
    final lastInTimeline = state.messages.isNotEmpty
        ? state.messages.last
        : null;

    final message = Message(
      id: generateUuid(),
      conversationId: convId,
      role: role,
      content: trimmedContent,
      createdAt: DateTime.now(),
      status: MessageStatus.complete,
      attachmentPaths: savedPaths.isNotEmpty ? savedPaths : null,
      variantGroupId: groupId,
      variantIndex: 0,
      threadOrder: threadOrder,
      isActiveVariant: true,
      parentMessageId: lastInTimeline?.id,
    );

    final updatedAll = [...state.allMessages, message];
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
      clearError: true,
    );

    await _saveMessage(message);

    if (!ref.mounted) return;

    if (!_isInMemoryChat && _currentConversationId != null) {
      final preview = trimmedContent.isNotEmpty
          ? truncateChars(trimmedContent, 100)
          : (attachments?.isNotEmpty == true ? '[attachment]' : 'New message');
      final timeline = state.messages;
      await ref
          .read(conv.conversationsProvider.notifier)
          .syncConversationStats(
            _currentConversationId!,
            messageCount: timeline.length,
            characterCount: timeline.fold<int>(
              0,
              (sum, message) => sum + message.content.length,
            ),
            preview: preview,
          );
    }
  }

  /// Runs the per-message web search. Never throws: a failure becomes a note
  /// telling the model the search didn't work.
  Future<String> _webContextFor(String query) async {
    try {
      return await ref.read(webSearchServiceProvider).buildContext(query);
    } catch (e) {
      Log.warning('Web search for the message failed: $e');
      return 'A web search was requested but failed. Tell the user the '
          'search did not work.';
    }
  }

  /// For an on-device model without vision, swaps attached photos for what
  /// on-device text and object recognition read from them.
  Future<List<Message>> _readImagesIfNeeded(
    Server server,
    List<Message> messages,
  ) async {
    final hasImages = messages.any(
      (m) => m.attachmentPaths?.any(AttachmentHelpers.isImagePath) ?? false,
    );
    if (!hasImages) return messages;
    try {
      if (!await needsOnDeviceImageReading(ref, server)) return messages;
      return await replaceImagesWithReadouts(
        messages,
        ref.read(imageReaderProvider),
      );
    } catch (e) {
      Log.warning('Reading images on-device failed: $e');
      return messages;
    }
  }

  List<Message> _buildMessagesForApi(
    ModelInfo? selectedModel, {
    String? turnInstruction,
    String? webContext,
    String? libraryContext,
    ChatParameters? params,
  }) {
    final settings = ref.read(settingsProvider);
    final messages = <Message>[];

    final reasoningConfig = ref.read(chatReasoningConfigProvider);
    final reasoningMandatory = selectedModel?.reasoningMandatory ?? false;
    final shouldDisableThinking =
        (selectedModel?.supportsReasoning ?? false) &&
        !reasoningMandatory &&
        !reasoningConfig.enabled;

    final personaPrompt = _getPersonaSystemPrompt();
    var systemContent =
        personaPrompt ??
        (settings.showSystemMessages
            ? 'You are LocalMind, a helpful AI assistant. Provide clear, accurate, and concise responses.'
            : null);

    // Temporary chats stay unpersonalised, like an incognito tab (#114).
    if (settings.memoryEnabled && !_isInMemoryChat) {
      systemContent = MemoryPromptBuilder.append(
        systemContent,
        MemoryPromptBuilder.build(
          profile: settings.memoryProfile,
          memories: settings.memories,
        ),
      );
    }

    systemContent = withTurnInstruction(systemContent, turnInstruction);
    if (webContext != null && webContext.trim().isNotEmpty) {
      systemContent = (systemContent == null || systemContent.trim().isEmpty)
          ? webContext
          : '$systemContent\n\n$webContext';
    }

    final isVoiceActive = ref.read(voiceModeProvider).isActive;
    if (_pictureTagsConfigured(settings) &&
        !isVoiceActive &&
        !_isInMemoryChat) {
      systemContent = (systemContent == null || systemContent.trim().isEmpty)
          ? pictureTagInstruction
          : '$systemContent\n\n$pictureTagInstruction';
    }
    if (isVoiceActive && settings.conciseVoiceResponsesEnabled) {
      const conciseInstruction =
          'Respond concisely in a single short paragraph and end with a relevant follow-up question to keep the spoken conversation engaging.';
      systemContent = (systemContent == null || systemContent.trim().isEmpty)
          ? conciseInstruction
          : '$systemContent\n$conciseInstruction';
    }

    if (ref.read(chatMcpConfigProvider).enabled) {
      // Tools such as the calendar need real dates.
      final today = dateContext(DateTime.now());
      systemContent = (systemContent == null || systemContent.trim().isEmpty)
          ? today
          : '$systemContent\n\n$today';
    }

    if (shouldDisableThinking) {
      // Hybrid reasoning models (Qwen3 and similar) key off this literal
      // token in the prompt to skip their <think> block — send it whenever
      // the model supports reasoning and the user has switched Think off,
      // alongside the request-level reasoning-disable fields.
      systemContent = (systemContent == null || systemContent.trim().isEmpty)
          ? '/no_think'
          : '$systemContent\n/no_think';
    }

    if (systemContent != null) {
      messages.add(
        Message(
          id: 'system-$_currentConversationId',
          conversationId: _currentConversationId ?? '',
          role: MessageRole.system,
          content: systemContent,
          createdAt: DateTime.now(),
          status: MessageStatus.complete,
        ),
      );
    }

    for (final message in state.messages) {
      if (!shouldIncludeMessageInChatContext(message)) {
        continue;
      }
      if (message.role != MessageRole.system || settings.showSystemMessages) {
        messages.add(message);
      }
    }

    // Library passages ride on this turn's user message (in the request
    // only, never saved) rather than the system prompt, so the prompt stays
    // the same from turn to turn and backends can reuse their prompt cache.
    if (libraryContext != null && libraryContext.trim().isNotEmpty) {
      final last = messages.lastIndexWhere((m) => m.role == MessageRole.user);
      if (last != -1) {
        messages[last] = messages[last].copyWith(
          content: LibraryContextBuilder.withMessage(
            libraryContext,
            messages[last].content,
          ),
        );
      }
    }

    final ChatParameters limits = params ?? ref.read(chatParamsProvider);
    return trimMessagesToContextWindow(
      messages: messages,
      contextLength: limits.contextLength,
      maxOutputTokens: limits.sendMaxTokens ? limits.maxTokens : null,
      maxHistoryMessages: limits.contextHistoryLimit,
      slidingWindowEnabled: limits.contextSlidingEnabled,
    );
  }

  List<Message> _buildMessagesForContinue(
    ModelInfo? selectedModel,
    Message assistantMessage,
  ) {
    final messages = _buildMessagesForApi(selectedModel);
    if (messages.isEmpty) return messages;
    if (messages.last.role != MessageRole.assistant) return messages;

    messages[messages.length - 1] = assistantMessage.copyWith(
      status: MessageStatus.complete,
      isProcessing: false,
    );
    return messages;
  }

  String? _getPersonaSystemPrompt() {
    if (_useFreshConversationSystemPrompt) {
      _useFreshConversationSystemPrompt = false;
      final override = _freshConversationSystemPrompt;
      _freshConversationSystemPrompt = null;
      if (override != null && override.trim().isNotEmpty) return override;
    }

    final conversation = ref.read(conv.activeConversationProvider);
    if (conversation?.systemPrompt != null &&
        conversation!.systemPrompt!.trim().isNotEmpty) {
      return conversation.systemPrompt;
    }

    final personaIds = conversation?.personaId;
    if (personaIds == null || personaIds.isEmpty) {
      return _defaultSystemPrompt();
    }

    try {
      final personas = ref.read(personasNotifierProvider).value ?? [];
      final selected = PersonaPromptUtils.resolvePersonas(personaIds, personas);
      if (selected.isEmpty) return _defaultSystemPrompt();
      return PersonaPromptUtils.combineSystemPrompts(selected);
    } catch (_) {}

    return _defaultSystemPrompt();
  }

  /// Settings fallback, used only when the chat has no prompt of its own and
  /// no persona (#81).
  String? _defaultSystemPrompt() {
    final prompt = ref.read(settingsProvider).defaultSystemPrompt.trim();
    return prompt.isEmpty ? null : prompt;
  }

  /// Waits for any in-flight AI title generation on [conversationId] to complete.
  /// Used by downstream post-generation tasks (like smart reply generation)
  /// so LLM inference calls execute sequentially without colliding on local models.
  Future<void> waitForTitleGeneration(String conversationId) async {
    final future = _titleGenerationFutures[conversationId];
    if (future != null) {
      try {
        await future;
      } catch (_) {
        // Title generation errors should not fail downstream consumers.
      }
    }
  }

  /// Returns true if AI title generation is currently in flight for [conversationId].
  bool isTitleGenerationInFlight(String conversationId) {
    return _titleGenerationsInFlight.contains(conversationId) ||
        _titleGenerationFutures.containsKey(conversationId);
  }

  /// Titles a chat after its first reply. Defaults to the open chat; pass
  /// [conversationId] and its [timeline] for a reply that finished in the
  /// background.
  Future<void>? _maybeAutoGenerateTitleAfterFirstReply({
    String? conversationId,
    List<Message>? timeline,
  }) {
    final convId = conversationId ?? _currentConversationId;
    if (convId == null) return null;
    final isOpenChat = convId == _currentConversationId;
    if (isOpenChat && _isInMemoryChat) return null;

    final settings = ref.read(settingsProvider);
    if (!settings.autoGenerateTitle) return null;

    final conversation = isOpenChat
        ? ref.read(conv.activeConversationProvider)
        : ref
              .read(conv.conversationsProvider)
              .value
              ?.where((c) => c.id == convId)
              .firstOrNull;
    if (conversation == null ||
        conversation.isTemporary ||
        conversation.title != 'New Chat') {
      return null;
    }

    if (!hasOneAnswer(timeline ?? state.messages)) return null;

    return _generateAndApplyTitle(convId);
  }

  /// Whether [messages] hold exactly one answer from the model, which is
  /// when a chat gets its title. A turn that called tools is a step towards
  /// an answer and is not counted: a first reply that used tools has
  /// several assistant messages and is still one answer.
  @visibleForTesting
  static bool hasOneAnswer(List<Message> messages) =>
      messages
          .where(
            (m) =>
                m.role == MessageRole.assistant &&
                (m.toolCalls?.isEmpty ?? true),
          )
          .length ==
      1;

  Future<void> _generateAndApplyTitle(String conversationId) {
    if (!_titleGenerationsInFlight.add(conversationId)) {
      return _titleGenerationFutures[conversationId] ?? Future<void>.value();
    }
    final future = () async {
      try {
        final title = await generateTitleWithAi(conversationId);
        if (!ref.mounted) return;
        if (title == null || title.isEmpty || title == 'New Chat') return;

        await ref
            .read(conv.conversationsProvider.notifier)
            .renameConversation(conversationId, title);
      } finally {
        _titleGenerationsInFlight.remove(conversationId);
        _titleGenerationFutures.remove(conversationId);
      }
    }();
    _titleGenerationFutures[conversationId] = future;
    return future;
  }

  Future<String?> generateTitleWithAi(String conversationId) async {
    final messages = await _loadMessagesForConversation(conversationId);
    if (!ref.mounted) return null;
    if (messages.isEmpty) return null;

    final timeline = MessageVariants.resolveActiveTimeline(messages);
    if (timeline.isEmpty) return null;

    final conversation = ref
        .read(conv.conversationsProvider)
        .value
        ?.where((c) => c.id == conversationId)
        .firstOrNull;

    final server = _resolveServerForTitle(conversation);
    final modelId = _resolveModelIdForTitle(conversation);
    final titleService = ref.read(titleGenerationServiceProvider);

    if (server == null || modelId == null) {
      return _fallbackTitleFromMessages(timeline, titleService);
    }

    final chatService = _resolveChatServiceForTitle(server);
    if (chatService == null) {
      return _fallbackTitleFromMessages(timeline, titleService);
    }

    final generated = await titleService.generateTitleWithLLM(
      chatService: chatService,
      server: server,
      modelId: modelId,
      messages: timeline,
      params: ref.read(chatParamsProvider),
    );

    if (!ref.mounted) return null;
    if (generated != null && generated.isNotEmpty) {
      return generated;
    }
    return _fallbackTitleFromMessages(timeline, titleService);
  }

  Future<List<Message>> _loadMessagesForConversation(
    String conversationId,
  ) async {
    if (_currentConversationId == conversationId &&
        state.allMessages.isNotEmpty) {
      return MessageVariants.resolveActiveTimeline(state.allMessages);
    }

    final db = ref.read(databaseProvider);
    final loaded = await db.store.runInTransactionAsync(
      TxMode.read,
      _loadMessagesInBackground,
      conversationId,
    );
    return MessageVariants.resolveActiveTimeline(loaded);
  }

  Server? _resolveServerForTitle(Conversation? conversation) {
    if (conversation?.serverId != null) {
      final servers = ref.read(serversProvider).value ?? [];
      for (final server in servers) {
        if (server.id == conversation!.serverId) {
          return server;
        }
      }
    }
    return ref.read(activeServerProvider);
  }

  String? _resolveModelIdForTitle(Conversation? conversation) {
    return conversation?.modelId ??
        ref.read(activeChatTargetProvider).effectiveModelId;
  }

  ChatService? _resolveChatServiceForTitle(Server server) {
    final active = ref.read(activeServerProvider);
    if (active?.id == server.id) {
      return ref.read(chatServiceProvider);
    }

    return createChatServiceForServer(
      server: server,
      dio: ref.read(dioProvider),
      onDeviceGemmaService: ref.read(onDeviceGemmaServiceProvider),
      onDeviceLlamaService: ref.read(onDeviceLlamaServiceProvider),
      onDeviceMlxService: ref.read(onDeviceMlxServiceProvider),
      loadedOnDeviceRuntime: ref.read(
        onDeviceEngineProvider.select((s) => s.loadedRuntime),
      ),
    );
  }

  String _fallbackTitleFromMessages(
    List<Message> messages,
    TitleGenerationService titleService,
  ) {
    final userMessage = messages
        .where((m) => m.role == MessageRole.user)
        .firstOrNull;
    if (userMessage == null || userMessage.content.trim().isEmpty) {
      return 'New Chat';
    }
    return titleService.truncateFirstMessageTitle(userMessage.content);
  }

  void _maybeRequestReviewAfterSuccessfulCompletion({
    required Message finalMessage,
    required Server server,
    required ModelInfo? selectedModel,
  }) {
    final modelId =
        selectedModel?.id ??
        ref.read(activeChatTargetProvider).effectiveModelId;

    unawaited(
      ref
          .read(reviewPromptServiceProvider)
          .maybeRequestReviewAfterSuccessfulChat(
            assistantContent: finalMessage.content,
            serverType: server.type,
            modelId: modelId,
            usedCustomPersona: _isUsingCustomPersona(),
          )
          .catchError((Object error, StackTrace stackTrace) {
            Log.error('Review prompt request failed: $error');
            return false;
          }),
    );
  }

  bool _isUsingCustomPersona() {
    final activeConversation = ref.read(conv.activeConversationProvider);
    final personaId = activeConversation?.personaId;
    if (personaId == null) return false;

    final personas = ref.read(personasNotifierProvider).value ?? [];
    return personas.any(
      (persona) => persona.id == personaId && !persona.isBuiltIn,
    );
  }

  Future<void> cancelStream() async {
    final session = _activeSession;
    final conversationId = _activeConversationId;
    final streamingMessage = session?.latestMessage ?? state.streamingMessage;
    _clearPendingApproval();
    if (session != null) await _stopSession(session);
    if (!ref.mounted ||
        (session != null && !identical(_sessions[conversationId], session))) {
      return;
    }

    await _saveService?.flush();
    if (!ref.mounted) return;

    Message? finalMessage;
    if (streamingMessage != null) {
      finalMessage = _finalizeStreamMessage(
        streamingMessage.copyWith(
          status: MessageStatus.cancelled,
          isProcessing: false,
        ),
        stopReason: 'cancelled',
        session: session,
      );
      await _saveMessage(finalMessage, persist: session?.persisted);
      if (!ref.mounted) return;
    }

    if (_activeConversationId == conversationId &&
        identical(_activeSession, session)) {
      if (finalMessage != null) {
        _replaceMessageInState(finalMessage, clearStreaming: true);
      }
      state = state.copyWith(
        isStreaming: false,
        clearStreaming: true,
        clearLiveGeneration: true,
      );
    }
    session?.latestMessage = null;
    if (session != null) _endSession(session);
  }

  Future<void> retryLastMessage() async {
    if (_blockIfOnDeviceBusy()) return;
    final messages = state.messages;
    if (messages.isEmpty) return;

    final lastAssistantIndex = messages.lastIndexWhere(
      (m) => m.role == MessageRole.assistant,
    );
    if (lastAssistantIndex < 0) return;

    Message? userMessage;
    for (var i = lastAssistantIndex - 1; i >= 0; i--) {
      if (messages[i].role == MessageRole.user) {
        userMessage = messages[i];
        break;
      }
    }
    if (userMessage == null) return;

    final userMessageIndex = messages.indexWhere(
      (m) => m.id == userMessage!.id,
    );
    final messagesToRemove = messages.sublist(userMessageIndex);
    final db = ref.read(databaseProvider);

    for (final msg in messagesToRemove) {
      final query = db.messageBox
          .query(MessageEntity_.id.equals(msg.id))
          .build();
      db.messageBox.removeMany(query.findIds());
      query.close();
    }

    unawaited(
      GeneratedImageFiles.prune(
        db.messageBox,
        messagesToRemove.expand((m) => m.attachmentPaths ?? const <String>[]),
      ),
    );
    final removedIds = messagesToRemove.map((m) => m.id).toSet();
    final updatedAll = state.allMessages
        .where((m) => !removedIds.contains(m.id))
        .toList();
    state = state.copyWith(
      allMessages: updatedAll,
      messages: messages.sublist(0, userMessageIndex),
      clearStreaming: true,
    );

    await sendMessage(
      userMessage.content,
      attachments: userMessage.attachmentPaths?.map((p) => File(p)).toList(),
    );
  }

  Future<void> continueFromMessage(String messageId) async {
    if (_blockIfOnDeviceBusy()) return;
    final messages = state.messages;
    if (messages.isEmpty || messages.last.id != messageId) return;
    final assistant = messages.last;
    if (assistant.role != MessageRole.assistant ||
        assistant.attachmentPaths?.any(AttachmentHelpers.isImagePath) == true ||
        ImageGenerationFailure.fromCode(assistant.errorMessage) != null) {
      return;
    }
    if (state.isStreaming) return;

    final target = ref.read(activeChatTargetProvider);
    if (target.isImageGeneration) return;
    final server = target.server;
    final effectiveModelId = target.effectiveModelId;
    if (server == null || effectiveModelId == null) return;
    final chatService = ref.read(chatServiceFactoryProvider)(server);
    if (chatService == null) return;

    final streamingAssistant = assistant.copyWith(
      status: MessageStatus.streaming,
      isProcessing: true,
    );
    final updatedAll = state.allMessages.map((m) {
      return m.id == streamingAssistant.id ? streamingAssistant : m;
    }).toList();
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
      isStreaming: true,
      streamingMessage: streamingAssistant,
      clearError: true,
    );
    final session = _beginSession(
      streamingAssistant.conversationId,
      server,
      chatService,
    );
    session.resetCheckpointMetrics();
    session.updateSavedMetrics(streamingAssistant);
    session.latestMessage = streamingAssistant;

    await _runAssistantStream(
      session,
      streamingAssistant,
      target.selectedModel,
      effectiveModelId: effectiveModelId,
      continueGeneration: true,
    );
  }

  Future<void> cycleMessageVariant(String messageId, int direction) async {
    Message? displayMsg;
    for (final m in state.messages) {
      if (m.id == messageId) {
        displayMsg = m;
        break;
      }
    }
    if (displayMsg == null) return;

    final variants = MessageVariants.variantsForMessage(
      state.allMessages,
      displayMsg,
    );
    if (variants.length <= 1) return;

    final currentIndex = MessageVariants.activeVariantIndex(variants);
    final newIndex = (currentIndex + direction).clamp(0, variants.length - 1);
    if (newIndex == currentIndex) return;

    final variantIds = variants.map((variant) => variant.id).toSet();
    final targetId = variants[newIndex].id;
    final updatedAll = state.allMessages.map((message) {
      if (!variantIds.contains(message.id)) return message;
      return message.copyWith(isActiveVariant: message.id == targetId);
    }).toList();

    for (final message in updatedAll.where((m) => variantIds.contains(m.id))) {
      await _saveMessage(message);
    }
    _setAllMessages(updatedAll);
  }

  int _nextVariantIndex(String groupId) {
    final variants = state.allMessages.where(
      (m) => MessageVariants.groupId(m) == groupId,
    );
    if (variants.isEmpty) return 0;
    return variants.map((m) => m.variantIndex).reduce((a, b) => a > b ? a : b) +
        1;
  }

  Future<void> retryMessage(String messageId) async {
    if (_blockIfOnDeviceBusy()) return;
    if (state.isStreaming || _isRegenerating) return;
    _isRegenerating = true;
    try {
      final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
      if (messageIndex == -1) return;

      final message = state.messages[messageIndex];
      if (message.role != MessageRole.assistant) return;

      final groupId = MessageVariants.groupId(message);
      final turnIndex = state.messages.indexWhere(
        (entry) =>
            entry.role == MessageRole.assistant &&
            MessageVariants.groupId(entry) == groupId,
      );
      if (turnIndex > 0 &&
          state.messages[turnIndex - 1].role == MessageRole.user) {
        final userMessage = state.messages[turnIndex - 1];
        if (ref.read(activeChatTargetProvider).isImageGeneration &&
            !_canGenerateImage(
              userMessage.content,
              hasAttachments: userMessage.attachmentPaths?.isNotEmpty == true,
            )) {
          return;
        }

        final deactivated = state.allMessages.map((m) {
          if (MessageVariants.groupId(m) != groupId) return m;
          return m.copyWith(isActiveVariant: false);
        }).toList();
        for (final m in deactivated.where(
          (x) => MessageVariants.groupId(x) == groupId,
        )) {
          await _saveMessage(m);
        }
        state = state.copyWith(allMessages: deactivated);

        await _regenerateAssistant(
          userMessage,
          variantGroupId: groupId,
          threadOrder: state.messages[turnIndex].threadOrder,
          variantIndex: _nextVariantIndex(groupId),
        );
      }
    } finally {
      _isRegenerating = false;
    }
  }

  Future<void> _regenerateAssistant(
    Message userMessage, {
    required String variantGroupId,
    required int threadOrder,
    required int variantIndex,
  }) async {
    if (_blockIfOnDeviceBusy()) return;
    final target = ref.read(activeChatTargetProvider);
    final selectedModel = target.selectedModel;
    final server = target.server;
    final effectiveModelId = target.effectiveModelId;
    if (server == null ||
        effectiveModelId == null ||
        _activeConversationId == null) {
      return;
    }

    if (target.isImageGeneration &&
        !_canGenerateImage(
          userMessage.content,
          hasAttachments: userMessage.attachmentPaths?.isNotEmpty == true,
        )) {
      return;
    }

    await _abortStreamImmediately();
    if (!ref.mounted) return;

    final assistantMessage = Message(
      id: generateUuid(),
      conversationId: _activeConversationId!,
      role: MessageRole.assistant,
      content: '',
      createdAt: DateTime.now(),
      status: MessageStatus.streaming,
      modelId: effectiveModelId,
      variantGroupId: variantGroupId,
      variantIndex: variantIndex,
      threadOrder: threadOrder,
      isActiveVariant: true,
      parentMessageId: userMessage.id,
    );

    final updatedAll = [...state.allMessages, assistantMessage];
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
      isStreaming: true,
      streamingMessage: assistantMessage,
      clearError: true,
    );
    final chatService = ref.read(chatServiceFactoryProvider)(server);
    if (chatService == null) {
      state = state.copyWith(
        isStreaming: false,
        errorMessage: 'No chat service available',
        clearStreaming: true,
      );
      return;
    }
    final session = _beginSession(
      assistantMessage.conversationId,
      server,
      chatService,
      isImageGeneration: target.isImageGeneration,
      countsAsPrompt: true,
    );
    if (session.isImageGeneration) {
      unawaited(
        _runImageGeneration(
          session,
          assistantMessage,
          effectiveModelId,
          userMessage.content,
        ),
      );
      return;
    }
    await _saveMessage(assistantMessage, persist: session.persisted);
    if (!ref.mounted) return;

    session.resetCheckpointMetrics();
    session.updateSavedMetrics(assistantMessage);

    if (ref.read(useLibraryInChatProvider) &&
        userMessage.content.trim().isNotEmpty) {
      session.libraryContext = await buildLibraryContext(
        ref,
        userMessage.content.trim(),
      );
      if (!ref.mounted || session.cancelled) return;
    }

    await _runAssistantStream(
      session,
      assistantMessage,
      selectedModel,
      effectiveModelId: effectiveModelId,
    );
  }

  /// [value] as JSON with the keys of every object in order, so two maps
  /// with the same entries give the same text.
  static String _canonicalJson(Object? value) {
    Object? ordered(Object? node) => switch (node) {
      final Map map => {
        for (final key
            in map.keys.map((key) => key.toString()).toList()..sort())
          key: ordered(map[key]),
      },
      final List list => [for (final item in list) ordered(item)],
      _ => node,
    };
    try {
      return jsonEncode(ordered(value));
    } catch (_) {
      return value.toString();
    }
  }

  Future<Message?> _finishToolTurn(
    GenerationSession session,
    Message assistant,
    List<ToolCallData> calls,
    ModelInfo? selectedModel,
    String modelId,
    String userContent,
  ) async {
    try {
      // LM Studio can report the same call more than once, including a
      // completed event with the output already attached. Those reports
      // name the same tool with the same arguments, and the last one
      // stands. Calls to one tool with different arguments are separate
      // calls, and each of them runs.
      final distinctCalls = <String, ToolCallData>{};
      for (final call in calls) {
        distinctCalls['${call.tool}\n${_canonicalJson(call.arguments)}'] = call;
      }
      final events = <ToolEvent>[];
      final clientCalls = <ParsedToolCall>[];
      final callsPerTool = <String, int>{};
      for (final call in distinctCalls.values) {
        if (call.output == null) {
          // The id tells the calls of one turn apart in their events and
          // in the results sent back to the model.
          final nth = callsPerTool.update(
            call.tool,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
          clientCalls.add(
            ParsedToolCall(
              id: nth == 1 ? call.tool : '${call.tool}_$nth',
              name: call.tool,
              arguments: call.arguments,
            ),
          );
        } else {
          events.add(
            ToolEvent(
              eventId: generateUuid(),
              timestamp: DateTime.now(),
              status: ToolEventStatus.completed,
              toolName: call.tool,
              providerType: ToolProviderType.lmStudioServer,
              arguments: call.arguments,
              result: call.output,
            ),
          );
        }
      }

      if (clientCalls.isNotEmpty && ref.mounted && !session.cancelled) {
        final loop = ToolExecutionLoop(
          adapter: createAdapterForServerType(session.server.type),
          registry: ref.read(toolRegistryProvider),
          // ChatNotifier owns the approval timeout so the dialog's completer is
          // closed at the same instant the loop times out.
          approvalTimeout: null,
          // Puts each call on the reply as it waits, runs and finishes, so
          // the chat shows the step before its result is back.
          onEvents: (running) {
            if (!ref.mounted || session.cancelled) return;
            final live = assistant.copyWith(
              toolEvents: [...events, ...running],
            );
            session.latestMessage = live;
            if (_activeConversationId == session.conversationId) {
              state = state.copyWith(streamingMessage: live);
            }
          },
          onRequestApproval: (call, tool) async {
            if (!ref.mounted || session.cancelled) return false;
            final grant = tool == null ? null : ToolGrant.forTool(tool);
            if (grant != null &&
                _isToolAutoApproved(session.conversationId, grant)) {
              return true;
            }
            // Background replies must not pop a dialog over another chat.
            if (_activeConversationId != session.conversationId) {
              return false;
            }
            final approval = PendingToolApproval(
              toolCall: call,
              completer: Completer<bool>(),
              conversationId: session.conversationId,
              persisted: session.persisted,
              grant: grant,
            );
            _pendingToolApproval = approval;
            state = state.copyWith(pendingToolApproval: approval);
            try {
              return await approval.completer.future.timeout(
                toolApprovalTimeout,
              );
            } finally {
              if (identical(_pendingToolApproval, approval)) {
                _clearPendingApproval();
              } else if (!approval.completer.isCompleted) {
                approval.completer.complete(false);
              }
            }
          },
        );
        final result = await loop.run(
          initialUserMessage: userContent,
          assistantContent: assistant.content,
          preParsedCalls: clientCalls,
        );
        events.addAll(result.events);
      }

      if (!ref.mounted || session.cancelled) return null;
      if (events.isNotEmpty) assistant = assistant.copyWith(toolEvents: events);
      if (events.any(isFinishedToolEvent) &&
          _activeConversationId == session.conversationId) {
        await _sendFollowupWithToolResults(
          session,
          previousAssistant: assistant,
          toolEvents: events,
          selectedModel: selectedModel,
          effectiveModelId: modelId,
        );
        return null;
      }
    } catch (error) {
      Log.error('Tool execution failed: $error');
      if (!ref.mounted || session.cancelled) return null;
    }
    if (_hasReplyContent(assistant)) return assistant;
    return assistant.copyWith(
      status: MessageStatus.error,
      errorMessage: 'The tool call did not produce a reply.',
      stopReason: 'error',
    );
  }

  bool _hasReplyContent(Message message) =>
      message.content.trim().isNotEmpty ||
      (message.reasoningContent?.trim().isNotEmpty ?? false);

  /// After the tool calls of a turn have ended (issue #77), builds a `tool`
  /// role message for each call that completed, failed or was rejected,
  /// persists them, and re-issues the chat completion so the model can answer
  /// or, while the reply has rounds left ([AppSettings.maxToolRounds]), call
  /// another tool (#177). A failed or rejected call is reported to the model
  /// too, so one bad call does not end the reply (#200).
  ///
  /// The assistant message that made the calls has its `toolCalls`
  /// field populated with those results, plus matching `MessageRole.tool`
  /// messages are appended right after it so the OpenAI-compatible protocol
  /// gets the `tool_call_id` ↔ `tool_calls[].id` pairing the model needs to
  /// continue the turn.
  Future<void> _sendFollowupWithToolResults(
    GenerationSession origin, {
    required Message previousAssistant,
    required List<ToolEvent> toolEvents,
    required ModelInfo? selectedModel,
    required String effectiveModelId,
  }) async {
    final finished = toolEvents.where(isFinishedToolEvent).toList();

    // Synthesize stable tool-call IDs that match between the assistant
    // message's `tool_calls[].id` and the tool role message's `tool_call_id`.
    // The streaming-side `ToolCallData` doesn't carry an OpenAI `id`, so we
    // mint one here and reuse it on both sides. An event id ends in the
    // call's status, which is left out.
    String toolCallIdFor(ToolEvent event) {
      if (event.eventId.isEmpty) {
        return 'call_${event.toolName}_${event.timestamp.microsecondsSinceEpoch}';
      }
      final suffix = '.${event.status.name}';
      final id = event.eventId.endsWith(suffix)
          ? event.eventId.substring(0, event.eventId.length - suffix.length)
          : event.eventId;
      return 'call_$id';
    }

    final toolCallEntries = finished
        .map(
          (e) => msg_model.ToolCallData(
            id: toolCallIdFor(e),
            toolName: e.toolName,
            arguments: e.arguments ?? const {},
            result: toolResultContent(e),
          ),
        )
        .toList();

    final assistantWithToolCalls = previousAssistant.copyWith(
      toolCalls: toolCallEntries,
      stopReason: 'tool_use',
    );
    await _saveMessage(assistantWithToolCalls, persist: origin.persisted);

    final toolMessages = finished.map((e) {
      final callId = toolCallIdFor(e);
      return Message(
        id: 'tool_${callId}_${e.timestamp.microsecondsSinceEpoch}',
        conversationId: previousAssistant.conversationId,
        role: MessageRole.tool,
        content: toolResultContent(e),
        createdAt: e.timestamp,
        status: MessageStatus.complete,
        toolCallId: callId,
        toolSessionId: previousAssistant.toolSessionId,
        parentMessageId: previousAssistant.id,
        threadOrder: previousAssistant.threadOrder,
        variantGroupId: previousAssistant.variantGroupId,
        variantIndex: previousAssistant.variantIndex,
      );
    }).toList();

    for (final tm in toolMessages) {
      await _saveMessage(tm, persist: origin.persisted);
    }

    if (!ref.mounted ||
        origin.cancelled ||
        _activeConversationId != origin.conversationId) {
      _endSession(origin);
      return;
    }

    final messagesWithTools = [
      for (final message in state.allMessages)
        if (message.id == assistantWithToolCalls.id)
          assistantWithToolCalls
        else
          message,
      ...toolMessages,
    ];
    final continuationThreadOrder = MessageVariants.nextThreadOrder(
      messagesWithTools,
    );
    final continuationMessage = Message(
      id: generateUuid(),
      conversationId: previousAssistant.conversationId,
      role: MessageRole.assistant,
      content: '',
      createdAt: DateTime.now(),
      status: MessageStatus.streaming,
      modelId: effectiveModelId,
      variantGroupId: previousAssistant.variantGroupId,
      variantIndex: previousAssistant.variantIndex + 1,
      threadOrder: continuationThreadOrder,
      isActiveVariant: true,
      parentMessageId: previousAssistant.id,
    );

    await _saveMessage(continuationMessage, persist: origin.persisted);
    if (!ref.mounted ||
        origin.cancelled ||
        _activeConversationId != origin.conversationId) {
      _endSession(origin);
      return;
    }

    final newAllWithAssistant = [...messagesWithTools, continuationMessage];
    state = state.copyWith(
      allMessages: newAllWithAssistant,
      messages: MessageVariants.resolveActiveTimeline(newAllWithAssistant),
      isStreaming: true,
      streamingMessage: continuationMessage,
      clearStreaming: false,
    );
    final session = _beginSession(
      continuationMessage.conversationId,
      origin.server,
      origin.chatService,
      countsAsPrompt: origin.countsAsPrompt && !origin.promptCounted,
    );
    session.libraryContext = origin.libraryContext;
    session.toolRounds = origin.toolRounds + 1;
    await _runAssistantStream(
      session,
      continuationMessage,
      selectedModel,
      effectiveModelId: effectiveModelId,
      isToolFollowup: true,
    );
  }

  /// Told to the model, in the request only, with the last tool result of a
  /// reply that has used its tool rounds.
  static const toolLimitNote =
      '[The tool call limit for this reply has been reached, so no more tools '
      'can be called. Answer now with the results so far, and say what is '
      'left undone.]';

  /// [messages] with [toolLimitNote] added to the last tool result. A tool
  /// result is the one place every chat template accepts it: some reject a
  /// system message after the first, and a user message would read as the
  /// user speaking.
  List<Message> _withToolLimitNote(List<Message> messages) {
    final index = messages.lastIndexWhere((m) => m.role == MessageRole.tool);
    if (index < 0) return messages;
    final result = messages[index];
    return [
      ...messages.take(index),
      result.copyWith(
        content: result.content.isEmpty
            ? toolLimitNote
            : '${result.content}\n\n$toolLimitNote',
      ),
      ...messages.skip(index + 1),
    ];
  }

  Future<void> _runAssistantStream(
    GenerationSession session,
    Message assistantMessage,
    ModelInfo? selectedModel, {
    required String effectiveModelId,
    bool continueGeneration = false,
    bool isToolFollowup = false,
  }) async {
    final server = session.server;
    final chatService = session.chatService;
    final chatParams = ref.read(chatParamsProvider);

    final messagesForApi = continueGeneration
        ? _buildMessagesForContinue(selectedModel, assistantMessage)
        : _buildMessagesForApi(
            selectedModel,
            turnInstruction: isToolFollowup ? session.turnInstruction : null,
            webContext: isToolFollowup ? session.webContext : null,
            libraryContext: session.libraryContext,
          );

    if (!isToolFollowup &&
        _activeConversationId == assistantMessage.conversationId) {
      state = state.copyWith(
        liveGeneration: LiveGeneration(
          phase: LiveGenerationPhase.processingPrompt,
          startedAt: DateTime.now(),
          estimatedPrefillMs: PrefillEstimator.estimatePrefillMs(
            inputChars: messagesForApi.fold<int>(
              0,
              (s, m) => s + m.content.length,
            ),
            isOnDevice: server.isOnDevice,
          ),
        ),
      );
    }

    try {
      session.resetStreamMetrics();

      String reasoningContent = '';
      var streamingAssistantMessage = assistantMessage;
      session.latestMessage = streamingAssistantMessage;
      var isFirstContinueChunk = continueGeneration;

      final mcpConfig = ref.read(chatMcpConfigProvider);
      final activeIntegrations = mcpConfig.integrations
          .where((i) => i.enabled)
          .toList();
      // A follow-up offers the tools again so the model can make another
      // call after reading a result (#177). Once the reply has used its
      // rounds, the request offers none and the model has to answer.
      final maxToolRounds =
          AppSettings.toolRoundsFrom(
            ref.read(settingsProvider).maxToolRounds,
          ) ??
          AppSettings.defaultMaxToolRounds;
      final toolsEnabled =
          mcpConfig.enabled && session.toolRounds < maxToolRounds;
      // A server that runs the integrations itself chains its calls inside
      // one request, so a follow-up never sends them again.
      final integrations =
          toolsEnabled && !isToolFollowup && activeIntegrations.isNotEmpty
          ? activeIntegrations
          : null;

      final tools = await _toolsForTurn(toolsEnabled);
      final collectedToolCalls = <ToolCallData>[];
      // Without a word about why the tools are gone, a model that still
      // wants one writes the call out as text.
      final toolLimitReached =
          isToolFollowup && mcpConfig.enabled && !toolsEnabled;

      bool stateNeedsUpdate = false;
      bool streamHadError = false;

      void updateUiState() {
        if (!stateNeedsUpdate) return;
        stateNeedsUpdate = false;
        if (_activeConversationId == assistantMessage.conversationId) {
          state = state.copyWith(streamingMessage: streamingAssistantMessage);
        }
      }

      final requestMessages = await _readImagesIfNeeded(
        server,
        toolLimitReached ? _withToolLimitNote(messagesForApi) : messagesForApi,
      );
      if (!ref.mounted || session.cancelled) return;

      session.uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 80), (
        _,
      ) {
        updateUiState();
      });

      session.subscription = chatService
          .sendMessage(
            server: server,
            modelId: effectiveModelId,
            messages: requestMessages,
            params: chatParams,
            integrations: integrations,
            tools: tools,
            continueGeneration: continueGeneration,
          )
          .listen(
            (response) async {
              if (session.cancelled || !ref.mounted) return;
              final streamConvId = assistantMessage.conversationId;
              final isCurrentContext = _activeConversationId == streamConvId;

              switch (response.type) {
                case ChatResponseType.message:
                  if (response.content?.isNotEmpty ?? false) {
                    if (session.noteFirstToken()) _markFirstToken(session);
                  }
                  var delta = response.content ?? '';
                  if (isFirstContinueChunk && delta.isNotEmpty) {
                    isFirstContinueChunk = false;
                    final existing = streamingAssistantMessage.content;
                    if (existing.isNotEmpty &&
                        !RegExp(
                          r'[\s\p{P}]$',
                          unicode: true,
                        ).hasMatch(existing) &&
                        !RegExp(r'^[\s\p{P}]', unicode: true).hasMatch(delta)) {
                      delta = ' $delta';
                    }
                  }
                  streamingAssistantMessage = streamingAssistantMessage
                      .copyWith(
                        content: streamingAssistantMessage.content + delta,
                        isProcessing: false,
                      );
                  session.latestMessage = streamingAssistantMessage;
                  session.chunkCount++;
                  if (session.persisted &&
                      session.shouldCheckpointSave(streamingAssistantMessage)) {
                    enqueueCheckpoint(streamingAssistantMessage);
                    session.updateSavedMetrics(streamingAssistantMessage);
                    session.resetCheckpointMetrics();
                  }
                  stateNeedsUpdate = true;
                  break;
                case ChatResponseType.reasoning:
                  if (response.reasoningContent?.isNotEmpty ?? false) {
                    if (session.noteFirstToken()) _markFirstToken(session);
                  }
                  reasoningContent += response.reasoningContent ?? '';
                  streamingAssistantMessage = streamingAssistantMessage
                      .copyWith(
                        reasoningContent: reasoningContent,
                        isProcessing: false,
                      );
                  session.latestMessage = streamingAssistantMessage;
                  session.chunkCount++;
                  if (session.persisted &&
                      session.shouldCheckpointSave(streamingAssistantMessage)) {
                    enqueueCheckpoint(streamingAssistantMessage);
                    session.updateSavedMetrics(streamingAssistantMessage);
                    session.resetCheckpointMetrics();
                  }
                  stateNeedsUpdate = true;
                  break;
                case ChatResponseType.processing:
                  streamingAssistantMessage = streamingAssistantMessage
                      .copyWith(isProcessing: true);
                  session.latestMessage = streamingAssistantMessage;
                  stateNeedsUpdate = true;
                  break;
                case ChatResponseType.processingImage:
                  if (isCurrentContext) {
                    final current = state.liveGeneration;
                    if (current != null) {
                      state = state.copyWith(
                        liveGeneration: current.copyWith(
                          isProcessingImage: true,
                        ),
                      );
                    }
                  }
                  break;
                case ChatResponseType.prefillProgress:
                  if (isCurrentContext) {
                    final current = state.liveGeneration;
                    if (current != null) {
                      state = state.copyWith(
                        liveGeneration: current.copyWith(
                          realPrefillProgress: response.progress,
                        ),
                      );
                    }
                  }
                  break;
                case ChatResponseType.timeoutError:
                case ChatResponseType.error:
                  streamHadError = true;
                  session.cancelUiTimer();
                  streamingAssistantMessage = _finalizeStreamMessage(
                    streamingAssistantMessage.copyWith(
                      status: MessageStatus.error,
                      errorMessage: response.content,
                      isProcessing: false,
                    ),
                    stopReason: 'error',
                    session: session,
                    accumulateCost: continueGeneration,
                  );
                  await _saveMessage(
                    streamingAssistantMessage,
                    persist: session.persisted,
                  );
                  if (ref.mounted) {
                    if (isCurrentContext) {
                      _replaceMessageInAll(
                        streamingAssistantMessage,
                        clearStreaming: true,
                      );
                      state = state.copyWith(
                        isStreaming: false,
                        clearStreaming: true,
                        clearLiveGeneration: true,
                      );
                    }
                    _endSession(session);
                  }
                  break;
                case ChatResponseType.toolCall:
                  if (response.toolCall case final call?) {
                    collectedToolCalls.add(call);
                  }
                  break;
                case ChatResponseType.done:
                  if (response.stats != null) {
                    session.stats = response.stats;
                  }
                  if (response.stopReason != null) {
                    session.stopReason = response.stopReason;
                  }
                  break;
                default:
                  break;
              }
            },
            onDone: () async {
              session.cancelUiTimer();
              if (streamHadError) {
                // The error branch already finalised the message and
                // stopped streaming — do not overwrite the error state
                // with a successful complete message.
                return;
              }
              final streamConvId = assistantMessage.conversationId;
              final isCurrentContext = _activeConversationId == streamConvId;

              final hasReply = _hasReplyContent(streamingAssistantMessage);
              final hasCalls = toolsEnabled && collectedToolCalls.isNotEmpty;
              final completed = hasReply || hasCalls;
              var finalMessage = _finalizeStreamMessage(
                streamingAssistantMessage.copyWith(
                  status: completed
                      ? MessageStatus.complete
                      : MessageStatus.error,
                  errorMessage: completed
                      ? null
                      : 'The model returned an empty reply. Try regenerating the response.',
                  isProcessing: false,
                ),
                stopReason: completed
                    ? (session.stopReason ?? 'complete')
                    : 'error',
                session: session,
                accumulateCost: continueGeneration,
              );
              if (hasCalls) {
                final lastUser = messagesForApi.reversed
                    .where((message) => message.role == MessageRole.user)
                    .firstOrNull;
                final toolReply = await _finishToolTurn(
                  session,
                  finalMessage,
                  collectedToolCalls,
                  selectedModel,
                  effectiveModelId,
                  lastUser?.content ?? '',
                );
                if (toolReply == null) return;
                finalMessage = toolReply;
              }
              await _saveMessage(finalMessage, persist: session.persisted);
              if (!ref.mounted) return;
              if (isCurrentContext) {
                _replaceMessageInAll(finalMessage, clearStreaming: true);
                state = state.copyWith(
                  isStreaming: false,
                  clearStreaming: true,
                );
                _completeLiveGeneration(session, finalMessage);
                _maybeAutoGenerateTitleAfterFirstReply();
              }
              if (ref.mounted) {
                _endSession(session);
                if (finalMessage.status != MessageStatus.error) {
                  unawaited(
                    _drawPictureTags(
                      finalMessage,
                      persisted: session.persisted,
                    ),
                  );
                }
              }
              await _syncConversationStatsAfterGeneration(
                streamConvId,
                finalMessage,
                isCurrentContext: isCurrentContext,
              );
              if (!ref.mounted || finalMessage.status == MessageStatus.error) {
                if (ref.mounted &&
                    isCurrentContext &&
                    finalMessage.status == MessageStatus.error) {
                  state = state.copyWith(clearLiveGeneration: true);
                }
                return;
              }
              await _maybeCountPrompt(session, streamConvId);
              _maybeRequestReviewAfterSuccessfulCompletion(
                finalMessage: finalMessage,
                server: server,
                selectedModel: selectedModel,
              );

              // Auto-speak: read the response aloud if the setting is
              // enabled and voice mode is not already handling TTS.
              if (ref.mounted) {
                final autoSpeak = ref.read(settingsProvider).autoSpeakEnabled;
                final voiceActive =
                    ref.read(voiceModeProvider).phase != VoiceModePhase.idle;
                // Don't read a background reply aloud over another chat.
                if (autoSpeak &&
                    !voiceActive &&
                    _activeConversationId == finalMessage.conversationId &&
                    finalMessage.content.trim().isNotEmpty) {
                  // TTS state already carries the error for the UI; never let a failed
                  // auto-speak escape to the zone and crash the app.
                  unawaited(
                    ref
                        .read(ttsProvider.notifier)
                        .speak(
                          stripPictureTags(finalMessage.content),
                          messageId: finalMessage.id,
                          conversationId: finalMessage.conversationId,
                        )
                        .catchError((Object e, StackTrace st) {
                          Log.warning('Auto-speak failed: $e');
                        }),
                  );
                }
              }
            },
            onError: (Object error, StackTrace stackTrace) async {
              Log.error('Stream error: $error');
              session.cancelUiTimer();
              final isCurrentContext =
                  _activeConversationId == assistantMessage.conversationId;
              final errorMessage = streamingAssistantMessage.copyWith(
                status: MessageStatus.error,
                errorMessage: error.toString(),
                isProcessing: false,
              );
              await _saveMessage(errorMessage, persist: session.persisted);
              if (!ref.mounted) return;
              if (isCurrentContext) {
                _replaceMessageInAll(errorMessage, clearStreaming: true);
                state = state.copyWith(
                  isStreaming: false,
                  clearStreaming: true,
                  clearLiveGeneration: true,
                  errorMessage: error.toString(),
                );
              }
              if (ref.mounted) {
                _endSession(session);
              }
            },
          );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isStreaming: false,
        errorMessage: e.toString(),
        clearStreaming: true,
        clearLiveGeneration: true,
      );
      _endSession(session);
    }
  }

  void _replaceMessageInAll(Message message, {bool clearStreaming = false}) {
    if (!ref.mounted) return;
    final updatedAll = state.allMessages.map((m) {
      return m.id == message.id ? message : m;
    }).toList();
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
      streamingMessage: clearStreaming ? null : message,
      clearStreaming: clearStreaming,
    );
  }

  Future<void> editAssistantMessage(String messageId, String newContent) async {
    final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    final message = state.messages[messageIndex];
    if (message.role != MessageRole.assistant) return;
    if (newContent.trim().isEmpty) return;
    if (newContent == message.content) return;

    final updated = message.copyWith(
      content: newContent,
      status: MessageStatus.complete,
    );
    await _saveMessage(updated);
    _replaceMessageInAll(updated);
  }

  Future<void> branchFromMessage(String messageId) async {
    final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    final activeConv = ref.read(conv.activeConversationProvider);
    if (activeConv == null) return;

    final messagesToCopy = state.messages.sublist(0, messageIndex + 1);
    final branchTitle = truncateChars(activeConv.title, 40);

    final newConversation = await ref
        .read(conv.conversationsProvider.notifier)
        .createConversation(
          title: '$branchTitle (branch)',
          personaId: activeConv.personaId,
          systemPrompt: activeConv.systemPrompt,
          serverId: activeConv.serverId,
          modelId: activeConv.modelId,
          mcpEnabled: activeConv.mcpEnabled,
        );

    if (activeConv.temperature != null ||
        activeConv.topP != null ||
        activeConv.maxTokens != null ||
        activeConv.contextLength != null) {
      await ref
          .read(conv.conversationsProvider.notifier)
          .updateChatParams(
            newConversation.id,
            temperature: activeConv.temperature,
            topP: activeConv.topP,
            maxTokens: activeConv.maxTokens,
            contextLength: activeConv.contextLength,
          );
    }

    for (final msg in messagesToCopy) {
      final copied = msg.copyWith(
        id: generateUuid(),
        conversationId: newConversation.id,
      );
      await _saveMessage(copied);
    }

    final lastMessage = messagesToCopy.last;
    final preview = truncateChars(lastMessage.content, 100);

    await ref
        .read(conv.conversationsProvider.notifier)
        .updatePreview(
          newConversation.id,
          preview,
          DateTime.now(),
          messageCount: messagesToCopy.length,
          characterCount: messagesToCopy.fold<int>(
            0,
            (sum, message) => sum + message.content.length,
          ),
        );

    final refreshedConversations = ref.read(conv.conversationsProvider).value;
    final branchedConversation = refreshedConversations?.firstWhere(
      (c) => c.id == newConversation.id,
      orElse: () => newConversation,
    );

    if (branchedConversation != null) {
      await loadConversation(branchedConversation);
    }
  }

  Future<void> deleteMessage(String messageId) async {
    _pictureTagJobs.remove(messageId)?.cancel();
    final session = _activeSession;
    if (session?.isImageGeneration == true &&
        session?.latestMessage?.id == messageId) {
      await cancelGenerationFor(session!.conversationId);
      if (!ref.mounted) return;
    }
    final db = ref.read(databaseProvider);
    final query = db.messageBox
        .query(MessageEntity_.id.equals(messageId))
        .build();
    final paths =
        query.findFirst()?.toDomain().attachmentPaths ?? const <String>[];
    db.messageBox.removeMany(query.findIds());
    query.close();
    unawaited(GeneratedImageFiles.prune(db.messageBox, paths));

    final updatedAll = state.allMessages
        .where((m) => m.id != messageId)
        .toList();
    state = state.copyWith(
      allMessages: updatedAll,
      messages: MessageVariants.resolveActiveTimeline(updatedAll),
    );

    if (_currentConversationId != null) {
      _recomputeConversationTotal(_currentConversationId!);
    }
  }

  Future<void> editMessageSaveOnly(String messageId, String newContent) async {
    final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    final message = state.messages[messageIndex];
    if (message.role != MessageRole.user) return;
    if (newContent.trim().isEmpty) return;
    if (newContent == message.content) return;

    final updated = message.copyWith(content: newContent);
    await _saveMessage(updated);
    _replaceMessageInAll(updated);
  }

  Future<void> generateResponseForLastUser() async {
    if (_blockIfOnDeviceBusy()) return;
    if (state.isStreaming || _isRegenerating) return;
    _isRegenerating = true;
    try {
      final messages = state.messages;
      if (messages.isEmpty || messages.last.role != MessageRole.user) return;

      final userMessage = messages.last;
      await _regenerateAssistant(
        userMessage,
        variantGroupId: generateUuid(),
        threadOrder: userMessage.threadOrder + 1,
        variantIndex: 0,
      );
    } finally {
      _isRegenerating = false;
    }
  }

  Future<void> generateAiUserMessage() async {
    if (_blockIfOnDeviceBusy()) return;
    if (state.isStreaming) return;
    if (state.messages.isEmpty) return;

    final target = ref.read(activeChatTargetProvider);
    if (target.isImageGeneration) return;
    final server = target.server;
    final modelId = target.effectiveModelId;
    final chatService = ref.read(chatServiceProvider);
    if (server == null || chatService == null || modelId == null) return;

    final generated = await ref
        .read(smartReplyServiceProvider)
        .generateUserMessage(
          chatService: chatService,
          server: server,
          modelId: modelId,
          messages: state.messages,
          params: ref.read(chatParamsProvider),
        );

    if (generated == null || generated.trim().isEmpty) return;
    await sendMessage(generated.trim(), countsAsPrompt: false);
  }

  Future<void> saveTemporaryChatToHistory() async {
    if (!state.isTemporary || state.messages.isEmpty) return;

    final server = ref.read(activeServerProvider);
    if (server == null) return;

    final settings = ref.read(settingsProvider);
    final firstUser = state.messages
        .where((m) => m.role == MessageRole.user)
        .map((m) => m.content.trim())
        .firstWhere((c) => c.isNotEmpty, orElse: () => '');

    final title = settings.autoGenerateTitle
        ? 'New Chat'
        : ref
              .read(titleGenerationServiceProvider)
              .truncateFirstMessageTitle(
                firstUser.isNotEmpty ? firstUser : 'New Chat',
              );

    final preselected = ref.read(selectedPersonasProvider);
    final conversation = await ref
        .read(conv.conversationsProvider.notifier)
        .createConversation(
          title: title,
          serverId: server.id,
          modelId: ref.read(selectedModelProvider)?.id,
          personaId: preselected.isEmpty
              ? null
              : PersonaPromptUtils.joinPersonaIds(
                  preselected.map((p) => p.id).toList(),
                ),
          systemPrompt: preselected.isEmpty
              ? null
              : PersonaPromptUtils.combineSystemPrompts(preselected),
          mcpEnabled: settings.mcpEnabled && settings.newChatMcpEnabled,
          isTemporary: false,
        );

    _currentConversationId = conversation.id;
    _forgetTemporaryChat();
    state = state.copyWith(isTemporary: false);
    ref
        .read(conv.activeConversationIdProvider.notifier)
        .setActiveConversation(conversation);

    final updatedAll = state.allMessages
        .map((m) => m.copyWith(conversationId: conversation.id))
        .toList();
    _setAllMessages(updatedAll);

    for (final message in updatedAll) {
      await _saveMessage(message);
    }
  }

  Future<void> editMessage(String messageId, String newContent) async {
    if (_blockIfOnDeviceBusy()) return;
    final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    final message = state.messages[messageIndex];
    if (message.role != MessageRole.user) return;
    if (newContent.trim().isEmpty) return;
    if (newContent == message.content) return;

    if (ref.read(activeChatTargetProvider).isImageGeneration &&
        !_canGenerateImage(
          newContent,
          hasAttachments: message.attachmentPaths?.isNotEmpty == true,
        )) {
      return;
    }

    final groupId = MessageVariants.groupId(message);
    final deactivated = state.allMessages.map((m) {
      if (MessageVariants.groupId(m) != groupId) return m;
      return m.copyWith(isActiveVariant: false);
    }).toList();
    for (final m in deactivated.where(
      (x) => MessageVariants.groupId(x) == groupId,
    )) {
      await _saveMessage(m);
    }
    state = state.copyWith(allMessages: deactivated);

    final newUser = message.copyWith(
      id: generateUuid(),
      content: newContent,
      createdAt: DateTime.now(),
      variantIndex: _nextVariantIndex(groupId),
      isActiveVariant: true,
      parentMessageId: message.parentMessageId,
    );
    await _saveMessage(newUser);
    final updatedAll = [...state.allMessages, newUser];
    _setAllMessages(updatedAll);

    await _regenerateAssistant(
      newUser,
      variantGroupId: generateUuid(),
      threadOrder: message.threadOrder + 1,
      variantIndex: 0,
    );
  }

  /// Saves [message] unless it belongs to an in-memory (temporary) chat.
  /// A reply's own saves pass [persist] from its [GenerationSession], because
  /// the open chat may no longer be the chat the reply belongs to.
  Future<void> _saveMessage(Message message, {bool? persist}) async {
    // Check `ref.mounted` before touching `state` (via `_isInMemoryChat`).
    // On a disposed notifier, accessing `state` throws "Cannot use the Ref of
    // NotifierProvider ... after it has been disposed" — see issue #73.
    if (!ref.mounted) return;
    if (persist == false) return;
    if (persist == null && _isInMemoryChat) return;
    // A checkpoint of this message may still be waiting in the queue. If it
    // were written after this save, the older copy would replace the newer
    // one, and a finished reply would lose its end.
    await flushCheckpoints();
    if (!ref.mounted) return;
    await persistMessage(message);
  }

  /// Queues a copy of a reply that is still being written, to be saved in
  /// the background. Overridden in tests.
  @protected
  @visibleForTesting
  void enqueueCheckpoint(Message message) => _saveService?.enqueue(message);

  /// Writes the queued checkpoints now and waits for them. Overridden in
  /// tests.
  @protected
  @visibleForTesting
  Future<void> flushCheckpoints() async => _saveService?.flush();

  /// Reads a conversation's messages from ObjectBox. Overridden in tests.
  @protected
  @visibleForTesting
  Future<List<Message>> loadConversationMessages(String conversationId) async {
    final db = ref.read(databaseProvider);
    final messages = await db.store.runInTransactionAsync(
      TxMode.read,
      _loadMessagesInBackground,
      conversationId,
    );
    bool hasGeneratedImage(Message message) =>
        message.attachmentPaths?.any(GeneratedImageFiles.isStoredPath) ?? false;

    if (!ref.mounted || !messages.any(hasGeneratedImage)) return messages;
    try {
      final files = GeneratedImageFiles(
        await ref.read(storageDirectoryProvider.future),
      );
      return [
        for (final message in messages)
          if (hasGeneratedImage(message))
            message.copyWith(
              attachmentPaths: message.attachmentPaths!
                  .map(files.resolvePath)
                  .toList(),
            )
          else
            message,
      ];
    } catch (_) {
      return messages;
    }
  }

  /// Writes a message to ObjectBox. Overridden in tests.
  @protected
  @visibleForTesting
  Future<void> persistMessage(Message message) async {
    final db = ref.read(databaseProvider);
    await db.store.runInTransactionAsync(
      TxMode.write,
      _saveMessageInBackground,
      message,
    );
  }

  /// Test-only hook that exposes [_saveMessage] so we can verify it is safe
  /// to call on a disposed notifier (issue #73).
  @visibleForTesting
  Future<void> debugSaveMessageForTest(Message message) =>
      _saveMessage(message);

  static void _saveMessageInBackground(Store store, Message message) {
    final box = store.box<MessageEntity>();
    final convBox = store.box<ConversationEntity>();

    final query = box.query(MessageEntity_.id.equals(message.id)).build();
    final existing = query.findFirst();
    query.close();

    final entity = MessageEntity.fromDomain(message);
    if (existing != null) {
      entity.internalId = existing.internalId;
    }

    final convQuery = convBox
        .query(ConversationEntity_.id.equals(message.conversationId))
        .build();
    final convEntity = convQuery.findFirst();
    convQuery.close();

    if (convEntity != null) {
      entity.conversation.target = convEntity;
      entity.conversationUid = convEntity.id;
    } else {
      entity.conversationUid = message.conversationId;
    }

    box.put(entity);
  }

  Future<void> clearConversation() async {
    _clearPendingApproval();
    if (_activeSession?.isImageGeneration == true) {
      await cancelStream();
      if (!ref.mounted) return;
    }
    await _saveService?.flush();
    if (!ref.mounted) return;
    if (_currentConversationId != null && !_isInMemoryChat) {
      final db = ref.read(databaseProvider);
      final query = db.messageBox
          .query(MessageEntity_.conversationUid.equals(_currentConversationId!))
          .build();
      final paths = query
          .find()
          .expand(
            (entity) => entity.toDomain().attachmentPaths ?? const <String>[],
          )
          .toList();
      db.messageBox.removeMany(query.findIds());
      query.close();
      unawaited(GeneratedImageFiles.prune(db.messageBox, paths));
    }
    _currentConversationId = null;
    _forgetTemporaryChat();
    _pendingTemporaryChat = false;
    state = const ChatState();
    ref
        .read(conv.activeConversationIdProvider.notifier)
        .setActiveConversation(null);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final hasActiveChatSessionProvider = Provider<bool>((ref) {
  final chat = ref.watch(chatProvider);
  final activeConv = ref.watch(conv.activeConversationProvider);
  return chat.messages.isNotEmpty || chat.isStreaming || activeConv != null;
});

/// One message's picture-tag drawing. Each image gets its own [CancelToken],
/// since the image service cancels its token when a request times out.
class _PictureTagJob {
  bool cancelled = false;
  CancelToken _token = CancelToken();

  CancelToken next() => _token = CancelToken();

  void cancel() {
    cancelled = true;
    _token.cancel();
  }
}
