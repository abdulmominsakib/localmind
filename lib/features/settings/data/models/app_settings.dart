import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';

import '../../../../core/models/enums.dart';
import '../../../../features/chat/data/models/mcp_integration.dart';
import '../../../../features/chat/data/tools/tool_grant.dart';
import '../../../../features/chat/utils/image_upload_utils.dart';
import '../../../../features/memory/data/models/user_memory.dart';
import '../../../../features/tts/data/kitten_tts_model.dart';

enum SyntaxThemeName { light, dark }

class AppSettings {
  static const Object _unset = Object();

  final double temperature;
  final double topP;
  final int maxTokens;
  final int contextLength;

  /// True once the user has deliberately chosen [contextLength]. When false,
  /// remote servers that manage their own context (LM Studio) receive no
  /// `context_length`, so the server's configured value is kept.
  final bool contextLengthOverridden;

  /// When true, older conversation messages are dropped automatically to fit
  /// inside the active context window while preserving the system prompt.
  final bool contextSlidingEnabled;

  /// Optional hard cap on how many recent non-system messages to keep when
  /// [contextSlidingEnabled] is true. Null uses automatic token-budget sliding.
  final int? contextHistoryLimit;
  final ThemeMode themeMode;
  final double fontSize;
  final bool showSystemMessages;
  final bool hapticFeedbackEnabled;
  final bool sendOnEnter;
  final String? defaultServerId;
  final bool showDataIndicator;
  final bool autoGenerateTitle;
  final bool streamingEnabled;
  final String? defaultPersonaId;
  final String? defaultModelId;
  final String? defaultModelServerId;
  final bool hasCompletedOnboarding;
  final bool hasAskedForNotifications;
  final bool mcpEnabled;
  final bool newChatMcpEnabled;
  final SyntaxThemeName codeThemeDark;
  final SyntaxThemeName codeThemeLight;
  final PreferredBackend preferredBackend;
  final EngineId ttsEngine;
  final String? ttsVoiceId;

  /// Encoded `SystemVoiceRef` for the System TTS engine; null = device
  /// default. Separate from [ttsVoiceId] so switching engines keeps it.
  final String? systemTtsVoice;
  final double ttsSpeed;
  final KittenTtsModelVariant kittenTtsModelVariant;
  final bool autoSpeakEnabled;
  final bool conciseVoiceResponsesEnabled;
  final bool ttsProcessMarkdown;
  final int ttsSkipSeconds;
  final bool smartReplyEnabled;
  final bool aiUserResponseEnabled;
  final String? localeCode;
  final String? huggingFaceToken;
  final bool unloadModelsBeforeLoad;
  final bool tempChatKeyboardIncognito;
  final bool resumeLastChat;
  final bool imageCompressionEnabled;

  /// For on-device models without vision: read attached photos with on-device
  /// text and object recognition and send what was found as text.
  final bool readImagesOnDevice;

  /// Built-in web search. Off by default: it is the one feature that sends
  /// the user's words to a third-party service.
  final bool webSearchEnabled;

  /// A `WebSearchProviderKind` name.
  final String webSearchProvider;
  final String webSearchSearxngUrl;

  /// Draw `[picture]…[/picture]` tags in chat replies. Off by default.
  final bool pictureTagsEnabled;

  /// The image model that draws picture tags, as a server id and model id.
  /// Empty when none is chosen.
  final String pictureTagServerId;
  final String pictureTagModelId;
  final ImageCompressionLevel imageCompressionLevel;
  final bool smartRepliesUsePersona;
  final bool keepPersonaOnNewChat;
  final bool roleSwapButtonEnabled;
  final bool showSystemMessagesInChat;
  final bool calendarToolsEnabled;
  final bool locationToolsEnabled;
  final bool autoCollapseThinking;

  /// Whether tool calls and their results start collapsed in a chat.
  final bool autoCollapseToolCalls;

  /// Rounds of tool calls one reply may run, unless the user sets another
  /// number.
  static const defaultMaxToolRounds = 6;

  /// The most rounds the user can allow. Every round is another request to
  /// the model, so a mistyped number must not start thousands of them.
  static const maxToolRoundsLimit = 100;

  /// [value] as a round count the app accepts: at most
  /// [maxToolRoundsLimit], or null when it is not a round count at all.
  static int? toolRoundsFrom(Object? value) => switch (value) {
    final num rounds when rounds >= 1 =>
      rounds > maxToolRoundsLimit ? maxToolRoundsLimit : rounds.toInt(),
    _ => null,
  };

  /// Rounds of tool calls one reply may run. The request that follows the
  /// last round offers no tools, so the model has to answer in text.
  final int maxToolRounds;

  /// Whether the composer shows the live "processing prompt / generating"
  /// indicator and the per-chat prompts-processed chip.
  final bool showPromptProcessingIndicator;

  /// Whether the composer shows the context usage ring from the first
  /// message. When off, the ring appears once half the context is used.
  final bool alwaysShowContextUsage;

  /// Whether `temperature` / `top_p` are sent to remote APIs. Some providers
  /// (e.g. reasoning models) reject them (#81).
  final bool sendTemperature;
  final bool sendTopP;

  /// Whether a per-reply max token limit is sent to servers / applied locally.
  /// When false, remote requests omit the limit so the server or model decides
  /// when to stop, and on-device runtimes use the full context window.
  final bool sendMaxTokens;

  /// Whether downloads may continue while the app is backgrounded.
  final bool allowBackgroundDownloads;

  /// Whether downloads are restricted to WiFi/unmetered networks.
  final bool downloadOverWifiOnly;

  /// Fallback system prompt used when a chat has neither its own prompt nor
  /// a persona.
  final String defaultSystemPrompt;

  /// Whether the profile and saved memories are added to every chat (#114).
  final bool memoryEnabled;

  /// Free-form "About you" text the user wrote.
  final String memoryProfile;
  final List<UserMemory> memories;
  final List<McpIntegration> savedMcpIntegrations;

  /// The tools that run without asking in every conversation, because the
  /// user chose "Always accept" for them.
  final List<ToolGrant> autoApprovedTools;

  /// The tools that run without asking in one conversation, by conversation
  /// id.
  final Map<String, List<ToolGrant>> conversationAutoApprovedTools;

  /// The reply limit, in tokens, the user set for single models, by
  /// [modelKey]. A model without an entry uses [maxTokens].
  final Map<String, int> modelMaxTokens;

  /// The key of a model on a server in [modelMaxTokens].
  static String modelKey(String serverId, String modelId) =>
      '$serverId::$modelId';

  /// The reply limit set for this model, or null when it uses the default.
  int? maxTokensForModel(String serverId, String modelId) =>
      modelMaxTokens[modelKey(serverId, modelId)];

  /// The largest reply limit the app accepts. No model writes this much in
  /// one reply; it keeps a mistyped number from reaching the server.
  static const maxTokensLimit = 1000000;

  /// The digits a reply limit can have, for the fields that take one.
  static const maxTokensDigits = 7;

  /// [value] as a reply limit the app accepts: at most [maxTokensLimit], or
  /// null when it is not a limit at all.
  static int? maxTokensFrom(Object? value) => switch (value) {
    final num limit when limit >= 1 =>
      limit > maxTokensLimit ? maxTokensLimit : limit.toInt(),
    _ => null,
  };

  /// [value] as a sliding-window history message limit, or null for Auto mode.
  static int? contextHistoryLimitFrom(Object? value) => switch (value) {
    final num limit when limit >= 2 => limit.toInt().clamp(2, 200),
    _ => null,
  };

  AppSettings({
    this.temperature = 0.7,
    this.topP = 0.9,
    this.maxTokens = 2048,
    this.contextLength = 4096,
    this.contextLengthOverridden = false,
    this.contextSlidingEnabled = true,
    this.contextHistoryLimit,
    this.themeMode = ThemeMode.dark,
    this.fontSize = 16.0,
    this.showSystemMessages = false,
    this.hapticFeedbackEnabled = true,
    this.sendOnEnter = false,
    this.defaultServerId,
    this.showDataIndicator = true,
    this.autoGenerateTitle = true,
    this.streamingEnabled = true,
    this.defaultPersonaId,
    this.defaultModelId,
    this.defaultModelServerId,
    this.hasCompletedOnboarding = false,
    this.hasAskedForNotifications = false,
    this.mcpEnabled = false,
    this.newChatMcpEnabled = false,
    this.codeThemeDark = SyntaxThemeName.dark,
    this.codeThemeLight = SyntaxThemeName.light,
    this.preferredBackend = PreferredBackend.cpu,
    this.ttsEngine = EngineId.system,
    this.ttsVoiceId,
    this.systemTtsVoice,
    this.ttsSpeed = 1.0,
    this.kittenTtsModelVariant = KittenTtsModelVariant.nanoInt8,
    this.autoSpeakEnabled = false,
    this.conciseVoiceResponsesEnabled = true,
    this.ttsProcessMarkdown = true,
    this.ttsSkipSeconds = 10,
    this.smartReplyEnabled = true,
    this.aiUserResponseEnabled = false,
    this.localeCode,
    this.huggingFaceToken,
    this.unloadModelsBeforeLoad = false,
    this.tempChatKeyboardIncognito = true,
    this.resumeLastChat = true,
    this.imageCompressionEnabled = false,
    this.readImagesOnDevice = true,
    this.webSearchEnabled = false,
    this.webSearchProvider = 'searxng',
    this.webSearchSearxngUrl = '',
    this.pictureTagsEnabled = false,
    this.pictureTagServerId = '',
    this.pictureTagModelId = '',
    this.imageCompressionLevel = ImageCompressionLevel.medium,
    this.smartRepliesUsePersona = false,
    this.keepPersonaOnNewChat = false,
    this.roleSwapButtonEnabled = false,
    this.showSystemMessagesInChat = true,
    this.calendarToolsEnabled = false,
    this.locationToolsEnabled = false,
    // New installs start with thinking and tool calls collapsed. Settings
    // saved before that keep them open: see [AppSettings.fromMap].
    this.autoCollapseThinking = true,
    this.autoCollapseToolCalls = true,
    this.maxToolRounds = defaultMaxToolRounds,
    this.showPromptProcessingIndicator = true,
    this.alwaysShowContextUsage = false,
    this.sendTemperature = true,
    this.sendTopP = true,
    this.sendMaxTokens = true,
    this.allowBackgroundDownloads = true,
    this.downloadOverWifiOnly = true,
    this.defaultSystemPrompt = '',
    this.memoryEnabled = true,
    this.memoryProfile = '',
    this.memories = const [],
    this.savedMcpIntegrations = const [],
    this.autoApprovedTools = const [],
    this.conversationAutoApprovedTools = const {},
    this.modelMaxTokens = const {},
  });

  AppSettings copyWith({
    double? temperature,
    double? topP,
    int? maxTokens,
    int? contextLength,
    bool? contextLengthOverridden,
    bool? contextSlidingEnabled,
    Object? contextHistoryLimit = _unset,
    ThemeMode? themeMode,
    double? fontSize,
    bool? showSystemMessages,
    bool? hapticFeedbackEnabled,
    bool? sendOnEnter,
    Object? defaultServerId = _unset,
    bool? showDataIndicator,
    bool? autoGenerateTitle,
    bool? streamingEnabled,
    Object? defaultPersonaId = _unset,
    Object? defaultModelId = _unset,
    Object? defaultModelServerId = _unset,
    bool? hasCompletedOnboarding,
    bool? hasAskedForNotifications,
    bool? mcpEnabled,
    bool? newChatMcpEnabled,
    SyntaxThemeName? codeThemeDark,
    SyntaxThemeName? codeThemeLight,
    PreferredBackend? preferredBackend,
    EngineId? ttsEngine,
    Object? ttsVoiceId = _unset,
    Object? systemTtsVoice = _unset,
    double? ttsSpeed,
    KittenTtsModelVariant? kittenTtsModelVariant,
    bool? autoSpeakEnabled,
    bool? conciseVoiceResponsesEnabled,
    bool? ttsProcessMarkdown,
    int? ttsSkipSeconds,
    bool? smartReplyEnabled,
    bool? aiUserResponseEnabled,
    Object? localeCode = _unset,
    Object? huggingFaceToken = _unset,
    bool? unloadModelsBeforeLoad,
    bool? tempChatKeyboardIncognito,
    bool? resumeLastChat,
    bool? imageCompressionEnabled,
    bool? readImagesOnDevice,
    bool? webSearchEnabled,
    String? webSearchProvider,
    String? webSearchSearxngUrl,
    bool? pictureTagsEnabled,
    String? pictureTagServerId,
    String? pictureTagModelId,
    ImageCompressionLevel? imageCompressionLevel,
    bool? smartRepliesUsePersona,
    bool? keepPersonaOnNewChat,
    bool? roleSwapButtonEnabled,
    bool? showSystemMessagesInChat,
    bool? calendarToolsEnabled,
    bool? locationToolsEnabled,
    bool? autoCollapseThinking,
    bool? autoCollapseToolCalls,
    int? maxToolRounds,
    bool? showPromptProcessingIndicator,
    bool? alwaysShowContextUsage,
    bool? sendTemperature,
    bool? sendTopP,
    bool? sendMaxTokens,
    bool? allowBackgroundDownloads,
    bool? downloadOverWifiOnly,
    String? defaultSystemPrompt,
    bool? memoryEnabled,
    String? memoryProfile,
    List<UserMemory>? memories,
    List<McpIntegration>? savedMcpIntegrations,
    List<ToolGrant>? autoApprovedTools,
    Map<String, List<ToolGrant>>? conversationAutoApprovedTools,
    Map<String, int>? modelMaxTokens,
  }) {
    return AppSettings(
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      maxTokens: maxTokens ?? this.maxTokens,
      contextLength: contextLength ?? this.contextLength,
      contextLengthOverridden:
          contextLengthOverridden ?? this.contextLengthOverridden,
      contextSlidingEnabled:
          contextSlidingEnabled ?? this.contextSlidingEnabled,
      contextHistoryLimit: identical(contextHistoryLimit, _unset)
          ? this.contextHistoryLimit
          : contextHistoryLimit as int?,
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      showSystemMessages: showSystemMessages ?? this.showSystemMessages,
      hapticFeedbackEnabled:
          hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      sendOnEnter: sendOnEnter ?? this.sendOnEnter,
      defaultServerId: identical(defaultServerId, _unset)
          ? this.defaultServerId
          : defaultServerId as String?,
      showDataIndicator: showDataIndicator ?? this.showDataIndicator,
      autoGenerateTitle: autoGenerateTitle ?? this.autoGenerateTitle,
      streamingEnabled: streamingEnabled ?? this.streamingEnabled,
      defaultPersonaId: identical(defaultPersonaId, _unset)
          ? this.defaultPersonaId
          : defaultPersonaId as String?,
      defaultModelId: identical(defaultModelId, _unset)
          ? this.defaultModelId
          : defaultModelId as String?,
      defaultModelServerId: identical(defaultModelServerId, _unset)
          ? this.defaultModelServerId
          : defaultModelServerId as String?,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      hasAskedForNotifications:
          hasAskedForNotifications ?? this.hasAskedForNotifications,
      mcpEnabled: mcpEnabled ?? this.mcpEnabled,
      newChatMcpEnabled: newChatMcpEnabled ?? this.newChatMcpEnabled,
      codeThemeDark: codeThemeDark ?? this.codeThemeDark,
      codeThemeLight: codeThemeLight ?? this.codeThemeLight,
      preferredBackend: preferredBackend ?? this.preferredBackend,
      ttsEngine: ttsEngine ?? this.ttsEngine,
      ttsVoiceId: identical(ttsVoiceId, _unset)
          ? this.ttsVoiceId
          : ttsVoiceId as String?,
      systemTtsVoice: identical(systemTtsVoice, _unset)
          ? this.systemTtsVoice
          : systemTtsVoice as String?,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      kittenTtsModelVariant:
          kittenTtsModelVariant ?? this.kittenTtsModelVariant,
      autoSpeakEnabled: autoSpeakEnabled ?? this.autoSpeakEnabled,
      conciseVoiceResponsesEnabled:
          conciseVoiceResponsesEnabled ?? this.conciseVoiceResponsesEnabled,
      ttsProcessMarkdown: ttsProcessMarkdown ?? this.ttsProcessMarkdown,
      ttsSkipSeconds: ttsSkipSeconds ?? this.ttsSkipSeconds,
      smartReplyEnabled: smartReplyEnabled ?? this.smartReplyEnabled,
      aiUserResponseEnabled:
          aiUserResponseEnabled ?? this.aiUserResponseEnabled,
      localeCode: identical(localeCode, _unset)
          ? this.localeCode
          : localeCode as String?,
      huggingFaceToken: identical(huggingFaceToken, _unset)
          ? this.huggingFaceToken
          : huggingFaceToken as String?,
      unloadModelsBeforeLoad:
          unloadModelsBeforeLoad ?? this.unloadModelsBeforeLoad,
      tempChatKeyboardIncognito:
          tempChatKeyboardIncognito ?? this.tempChatKeyboardIncognito,
      resumeLastChat: resumeLastChat ?? this.resumeLastChat,
      imageCompressionEnabled:
          imageCompressionEnabled ?? this.imageCompressionEnabled,
      readImagesOnDevice: readImagesOnDevice ?? this.readImagesOnDevice,
      webSearchEnabled: webSearchEnabled ?? this.webSearchEnabled,
      webSearchProvider: webSearchProvider ?? this.webSearchProvider,
      webSearchSearxngUrl: webSearchSearxngUrl ?? this.webSearchSearxngUrl,
      pictureTagsEnabled: pictureTagsEnabled ?? this.pictureTagsEnabled,
      pictureTagServerId: pictureTagServerId ?? this.pictureTagServerId,
      pictureTagModelId: pictureTagModelId ?? this.pictureTagModelId,
      imageCompressionLevel:
          imageCompressionLevel ?? this.imageCompressionLevel,
      smartRepliesUsePersona:
          smartRepliesUsePersona ?? this.smartRepliesUsePersona,
      keepPersonaOnNewChat: keepPersonaOnNewChat ?? this.keepPersonaOnNewChat,
      roleSwapButtonEnabled:
          roleSwapButtonEnabled ?? this.roleSwapButtonEnabled,
      showSystemMessagesInChat:
          showSystemMessagesInChat ?? this.showSystemMessagesInChat,
      calendarToolsEnabled: calendarToolsEnabled ?? this.calendarToolsEnabled,
      locationToolsEnabled: locationToolsEnabled ?? this.locationToolsEnabled,
      autoCollapseThinking: autoCollapseThinking ?? this.autoCollapseThinking,
      autoCollapseToolCalls:
          autoCollapseToolCalls ?? this.autoCollapseToolCalls,
      maxToolRounds: maxToolRounds ?? this.maxToolRounds,
      showPromptProcessingIndicator:
          showPromptProcessingIndicator ?? this.showPromptProcessingIndicator,
      alwaysShowContextUsage:
          alwaysShowContextUsage ?? this.alwaysShowContextUsage,
      sendTemperature: sendTemperature ?? this.sendTemperature,
      sendTopP: sendTopP ?? this.sendTopP,
      sendMaxTokens: sendMaxTokens ?? this.sendMaxTokens,
      allowBackgroundDownloads:
          allowBackgroundDownloads ?? this.allowBackgroundDownloads,
      downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
      defaultSystemPrompt: defaultSystemPrompt ?? this.defaultSystemPrompt,
      memoryEnabled: memoryEnabled ?? this.memoryEnabled,
      memoryProfile: memoryProfile ?? this.memoryProfile,
      memories: memories ?? this.memories,
      savedMcpIntegrations: savedMcpIntegrations ?? this.savedMcpIntegrations,
      autoApprovedTools: autoApprovedTools ?? this.autoApprovedTools,
      conversationAutoApprovedTools:
          conversationAutoApprovedTools ?? this.conversationAutoApprovedTools,
      modelMaxTokens: modelMaxTokens ?? this.modelMaxTokens,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'topP': topP,
      'maxTokens': maxTokens,
      'contextLength': contextLength,
      'contextLengthOverridden': contextLengthOverridden,
      'contextSlidingEnabled': contextSlidingEnabled,
      'contextHistoryLimit': contextHistoryLimit,
      'themeMode': themeMode.index,
      'fontSize': fontSize,
      'showSystemMessages': showSystemMessages,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
      'sendOnEnter': sendOnEnter,
      'defaultServerId': defaultServerId,
      'showDataIndicator': showDataIndicator,
      'autoGenerateTitle': autoGenerateTitle,
      'streamingEnabled': streamingEnabled,
      'defaultPersonaId': defaultPersonaId,
      'defaultModelId': defaultModelId,
      'defaultModelServerId': defaultModelServerId,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'hasAskedForNotifications': hasAskedForNotifications,
      'mcpEnabled': mcpEnabled,
      'newChatMcpEnabled': newChatMcpEnabled,
      'codeThemeDark': codeThemeDark.index,
      'codeThemeLight': codeThemeLight.index,
      'preferredBackend': preferredBackend.index,
      'ttsEngine': ttsEngine.name,
      'ttsVoiceId': ttsVoiceId,
      'systemTtsVoice': systemTtsVoice,
      'ttsSpeed': ttsSpeed,
      'kittenTtsModelVariant': kittenTtsModelVariant.name,
      'autoSpeakEnabled': autoSpeakEnabled,
      'conciseVoiceResponsesEnabled': conciseVoiceResponsesEnabled,
      'ttsProcessMarkdown': ttsProcessMarkdown,
      'ttsSkipSeconds': ttsSkipSeconds,
      'smartReplyEnabled': smartReplyEnabled,
      'aiUserResponseEnabled': aiUserResponseEnabled,
      'localeCode': localeCode,
      'huggingFaceToken': huggingFaceToken,
      'unloadModelsBeforeLoad': unloadModelsBeforeLoad,
      'tempChatKeyboardIncognito': tempChatKeyboardIncognito,
      'resumeLastChat': resumeLastChat,
      'imageCompressionEnabled': imageCompressionEnabled,
      'readImagesOnDevice': readImagesOnDevice,
      'webSearchEnabled': webSearchEnabled,
      'webSearchProvider': webSearchProvider,
      'webSearchSearxngUrl': webSearchSearxngUrl,
      'pictureTagsEnabled': pictureTagsEnabled,
      'pictureTagServerId': pictureTagServerId,
      'pictureTagModelId': pictureTagModelId,
      'imageCompressionLevel': imageCompressionLevel.name,
      'smartRepliesUsePersona': smartRepliesUsePersona,
      'keepPersonaOnNewChat': keepPersonaOnNewChat,
      'roleSwapButtonEnabled': roleSwapButtonEnabled,
      'showSystemMessagesInChat': showSystemMessagesInChat,
      'calendarToolsEnabled': calendarToolsEnabled,
      'locationToolsEnabled': locationToolsEnabled,
      'autoCollapseThinking': autoCollapseThinking,
      'autoCollapseToolCalls': autoCollapseToolCalls,
      'maxToolRounds': maxToolRounds,
      'showPromptProcessingIndicator': showPromptProcessingIndicator,
      'alwaysShowContextUsage': alwaysShowContextUsage,
      'sendTemperature': sendTemperature,
      'sendTopP': sendTopP,
      'sendMaxTokens': sendMaxTokens,
      'allowBackgroundDownloads': allowBackgroundDownloads,
      'downloadOverWifiOnly': downloadOverWifiOnly,
      'defaultSystemPrompt': defaultSystemPrompt,
      'memoryEnabled': memoryEnabled,
      'memoryProfile': memoryProfile,
      'memories': memories.map((m) => m.toJson()).toList(),
      'savedMcpIntegrations': savedMcpIntegrations
          .map((i) => i.toJson())
          .toList(),
      'autoApprovedTools': [
        for (final grant in autoApprovedTools) grant.toJson(),
      ],
      'conversationAutoApprovedTools': {
        for (final entry in conversationAutoApprovedTools.entries)
          entry.key: [for (final grant in entry.value) grant.toJson()],
      },
      'modelMaxTokens': modelMaxTokens,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      temperature: map['temperature']?.toDouble() ?? 0.7,
      topP: map['topP']?.toDouble() ?? 0.9,
      maxTokens: maxTokensFrom(map['maxTokens']) ?? 2048,
      contextLength: map['contextLength']?.toInt() ?? 4096,
      // Settings saved before this flag existed: only a non-default value
      // can be a deliberate choice, so 4096 migrates to server-default mode.
      contextLengthOverridden:
          map['contextLengthOverridden'] as bool? ??
          ((map['contextLength'] as num?)?.toInt() ?? 4096) != 4096,
      contextSlidingEnabled: map['contextSlidingEnabled'] as bool? ?? true,
      contextHistoryLimit: contextHistoryLimitFrom(map['contextHistoryLimit']),
      themeMode: ThemeMode.values[map['themeMode'] ?? 2],
      fontSize: map['fontSize']?.toDouble() ?? 16.0,
      showSystemMessages: map['showSystemMessages'] ?? false,
      hapticFeedbackEnabled: map['hapticFeedbackEnabled'] ?? true,
      sendOnEnter: map['sendOnEnter'] ?? false,
      defaultServerId: map['defaultServerId'],
      showDataIndicator: map['showDataIndicator'] ?? true,
      autoGenerateTitle: map['autoGenerateTitle'] ?? true,
      streamingEnabled: map['streamingEnabled'] ?? true,
      defaultPersonaId: map['defaultPersonaId'],
      defaultModelId: map['defaultModelId'] as String?,
      defaultModelServerId: map['defaultModelServerId'] as String?,
      hasCompletedOnboarding: map['hasCompletedOnboarding'] ?? false,
      hasAskedForNotifications: map['hasAskedForNotifications'] ?? false,
      mcpEnabled: map['mcpEnabled'] ?? false,
      newChatMcpEnabled: map['newChatMcpEnabled'] ?? false,
      codeThemeDark: SyntaxThemeName.values[map['codeThemeDark'] ?? 0],
      codeThemeLight: SyntaxThemeName.values[map['codeThemeLight'] ?? 1],
      preferredBackend: _parsePreferredBackend(map['preferredBackend']),
      ttsEngine: _parseEngine(map['ttsEngine']),
      ttsVoiceId: map['ttsVoiceId'],
      systemTtsVoice: map['systemTtsVoice'] is String
          ? map['systemTtsVoice'] as String
          : null,
      ttsSpeed: map['ttsSpeed']?.toDouble() ?? 1.0,
      kittenTtsModelVariant: _parseKittenVariant(map['kittenTtsModelVariant']),
      autoSpeakEnabled: map['autoSpeakEnabled'] ?? false,
      conciseVoiceResponsesEnabled: map['conciseVoiceResponsesEnabled'] ?? true,
      ttsProcessMarkdown: map['ttsProcessMarkdown'] ?? true,
      ttsSkipSeconds: _parseTtsSkipSeconds(map['ttsSkipSeconds']),
      smartReplyEnabled: map['smartReplyEnabled'] ?? true,
      aiUserResponseEnabled: map['aiUserResponseEnabled'] ?? false,
      localeCode: map['localeCode'] as String?,
      huggingFaceToken: map['huggingFaceToken'] as String?,
      unloadModelsBeforeLoad: map['unloadModelsBeforeLoad'] ?? false,
      tempChatKeyboardIncognito: map['tempChatKeyboardIncognito'] ?? true,
      resumeLastChat: map['resumeLastChat'] ?? true,
      imageCompressionEnabled: map['imageCompressionEnabled'] ?? false,
      readImagesOnDevice: map['readImagesOnDevice'] as bool? ?? true,
      webSearchEnabled: map['webSearchEnabled'] as bool? ?? false,
      webSearchProvider: map['webSearchProvider'] as String? ?? 'searxng',
      webSearchSearxngUrl: map['webSearchSearxngUrl'] as String? ?? '',
      pictureTagsEnabled: map['pictureTagsEnabled'] as bool? ?? false,
      pictureTagServerId: map['pictureTagServerId'] as String? ?? '',
      pictureTagModelId: map['pictureTagModelId'] as String? ?? '',
      imageCompressionLevel: _parseImageCompressionLevel(
        map['imageCompressionLevel'],
      ),
      smartRepliesUsePersona: map['smartRepliesUsePersona'] ?? false,
      keepPersonaOnNewChat: map['keepPersonaOnNewChat'] ?? false,
      roleSwapButtonEnabled: map['roleSwapButtonEnabled'] ?? false,
      showSystemMessagesInChat: map['showSystemMessagesInChat'] ?? true,
      calendarToolsEnabled: map['calendarToolsEnabled'] ?? false,
      locationToolsEnabled: map['locationToolsEnabled'] ?? false,
      autoCollapseThinking: map['autoCollapseThinking'] ?? false,
      autoCollapseToolCalls: map['autoCollapseToolCalls'] ?? false,
      maxToolRounds:
          toolRoundsFrom(map['maxToolRounds']) ?? defaultMaxToolRounds,
      showPromptProcessingIndicator:
          map['showPromptProcessingIndicator'] ?? true,
      alwaysShowContextUsage: map['alwaysShowContextUsage'] == true,
      sendTemperature: map['sendTemperature'] ?? true,
      sendTopP: map['sendTopP'] ?? true,
      sendMaxTokens: map['sendMaxTokens'] is bool
          ? map['sendMaxTokens'] as bool
          : true,
      allowBackgroundDownloads: map['allowBackgroundDownloads'] ?? true,
      downloadOverWifiOnly: map['downloadOverWifiOnly'] ?? true,
      defaultSystemPrompt: map['defaultSystemPrompt'] as String? ?? '',
      memoryEnabled: map['memoryEnabled'] as bool? ?? true,
      memoryProfile: map['memoryProfile'] as String? ?? '',
      memories: UserMemory.listFromJson(map['memories']),
      savedMcpIntegrations: _parseSavedMcpIntegrations(
        map['savedMcpIntegrations'],
      ),
      autoApprovedTools: ToolGrant.listFromJson(map['autoApprovedTools']),
      conversationAutoApprovedTools:
          switch (map['conversationAutoApprovedTools']) {
            final Map byConversation => {
              for (final entry in byConversation.entries)
                if (ToolGrant.listFromJson(entry.value) case final grants
                    when grants.isNotEmpty)
                  entry.key.toString(): grants,
            },
            _ => const {},
          },
      modelMaxTokens: switch (map['modelMaxTokens']) {
        final Map byModel => {
          for (final entry in byModel.entries)
            entry.key.toString(): ?maxTokensFrom(entry.value),
        },
        _ => const {},
      },
    );
  }

  static List<McpIntegration> _parseSavedMcpIntegrations(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map((m) => McpIntegration.fromJson(m))
          .toList();
    }
    return const [];
  }

  static ImageCompressionLevel _parseImageCompressionLevel(dynamic value) {
    if (value is String) {
      try {
        return ImageCompressionLevel.values.byName(value);
      } catch (_) {}
    }
    return ImageCompressionLevel.medium;
  }

  static PreferredBackend _parsePreferredBackend(dynamic value) {
    if (value is int && value < PreferredBackend.values.length) {
      return PreferredBackend.values[value];
    }
    // Handle migration from old LiteLmBackendType (had cpu=0, gpu=1, npu=2)
    // Map npu (2) to gpu since flutter_edge_ai only has cpu/gpu
    if (value is int && value == 2) return PreferredBackend.gpu;
    return PreferredBackend.cpu;
  }

  static EngineId _parseEngine(dynamic value) {
    if (value is String) {
      return engineIdFromString(value);
    }
    if (value is int && value >= 0 && value < EngineId.values.length) {
      return EngineId.values[value];
    }
    return EngineId.system;
  }

  static KittenTtsModelVariant _parseKittenVariant(dynamic value) {
    if (value is String) {
      try {
        return KittenTtsModelVariant.values.byName(value);
      } catch (_) {}
    }
    return KittenTtsModelVariant.nanoInt8;
  }

  static int _parseTtsSkipSeconds(dynamic value) {
    const allowed = {5, 10, 15, 30};
    if (value is int && allowed.contains(value)) return value;
    return 10;
  }

  String toJson() => json.encode(toMap());

  factory AppSettings.fromJson(String source) =>
      AppSettings.fromMap(json.decode(source));
}
