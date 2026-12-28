import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../features/chat/data/models/mcp_integration.dart';
import '../../features/chat/data/tools/tool_grant.dart';
import '../../features/chat/utils/image_upload_utils.dart';
import '../../features/memory/data/models/user_memory.dart';
import '../../features/settings/data/models/app_settings.dart';
import '../logger/app_logger.dart';
import '../models/enums.dart';
import '../../features/tts/data/kitten_tts_model.dart';
import 'storage_providers.dart';
import '../theme/app_theme.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, AppThemeType>(() {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends Notifier<AppThemeType> {
  @override
  AppThemeType build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedMode = prefs.getInt('themeMode');
    if (savedMode != null &&
        savedMode >= 0 &&
        savedMode < AppThemeType.values.length) {
      return AppThemeType.values[savedMode];
    }
    return AppThemeType.system;
  }

  void setThemeMode(AppThemeType mode) {
    final prefs = ref.read(sharedPreferencesProvider);
    state = mode;
    prefs.setInt('themeMode', mode.index);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(() {
  return SettingsNotifier();
});

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedJson = prefs.getString('appSettings');
    if (savedJson != null) {
      try {
        return _lastState = AppSettings.fromJson(savedJson);
      } catch (_) {}
    }
    return _lastState = AppSettings();
  }

  /// The last settings this notifier held, for calls that arrive after its
  /// container is gone.
  AppSettings _lastState = AppSettings();

  // Settings writes can arrive after the container is disposed: an OS
  // permission prompt answered after the crash screen replaced the app, for
  // example (#154). There is nothing left to update then, so reads return the
  // last value and writes are dropped instead of throwing.
  @override
  AppSettings get state => ref.mounted ? super.state : _lastState;

  @override
  set state(AppSettings value) {
    if (!ref.mounted) return;
    super.state = value;
    _lastState = value;
  }

  Future<void> updateSettings(AppSettings appSettings) async {
    if (!ref.mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    state = appSettings;
    await prefs.setString('appSettings', appSettings.toJson());
  }

  void setTemperature(double value) =>
      _update(state.copyWith(temperature: value));
  void setTopP(double value) => _update(state.copyWith(topP: value));

  /// Sets the default reply limit. A number that is not a limit is ignored,
  /// and one above [AppSettings.maxTokensLimit] saves as that limit.
  void setMaxTokens(int value) {
    final maxTokens = AppSettings.maxTokensFrom(value);
    if (maxTokens == null || maxTokens == state.maxTokens) return;
    _update(state.copyWith(maxTokens: maxTokens));
  }

  /// Sets the reply limit of one model, or removes it when [maxTokens] is
  /// null so the model uses the default again.
  void setModelMaxTokens(String serverId, String modelId, int? maxTokens) {
    final key = AppSettings.modelKey(serverId, modelId);
    final byModel = {...state.modelMaxTokens};
    final limit = AppSettings.maxTokensFrom(maxTokens);
    if (limit == null) {
      if (byModel.remove(key) == null) return;
    } else {
      if (byModel[key] == limit) return;
      byModel[key] = limit;
    }
    _update(state.copyWith(modelMaxTokens: byModel));
  }

  /// Removes all per-model reply limits for [serverId] (e.g. when the server
  /// is deleted).
  void forgetServerModelMaxTokens(String serverId) {
    final prefix = AppSettings.modelKey(serverId, '');
    final byModel = state.modelMaxTokens;
    if (!byModel.keys.any((key) => key.startsWith(prefix))) return;
    _update(
      state.copyWith(
        modelMaxTokens: {
          for (final entry in byModel.entries)
            if (!entry.key.startsWith(prefix)) entry.key: entry.value,
        },
      ),
    );
  }

  /// Sets the reply limit a chat without one of its own gets with this
  /// model: the model's limit when the model has one, otherwise the default.
  ///
  /// A chat that does not exist yet shows that limit as its own. Changing
  /// the default there would do nothing for a model with a limit, because
  /// the model's limit comes first.
  void setMaxTokensInEffect(int value, {String? serverId, String? modelId}) {
    final maxTokens = AppSettings.maxTokensFrom(value);
    // Not a limit: leave things alone. Passed on, it would take the
    // model's limit away.
    if (maxTokens == null) return;
    if (serverId != null &&
        modelId != null &&
        state.maxTokensForModel(serverId, modelId) != null) {
      setModelMaxTokens(serverId, modelId, maxTokens);
    } else {
      setMaxTokens(maxTokens);
    }
  }

  void setContextLength(int value) => _update(
    state.copyWith(contextLength: value, contextLengthOverridden: true),
  );

  /// Returns to server-default context mode: the stored length still drives
  /// on-device runtimes and history truncation, but LM Studio keeps its own.
  void useServerDefaultContextLength() => _update(
    state.copyWith(
      contextLength: AppSettings().contextLength,
      contextLengthOverridden: false,
    ),
  );
  void setContextSlidingEnabled(bool value) =>
      _update(state.copyWith(contextSlidingEnabled: value));
  void setContextHistoryLimit(int? value) => _update(
    state.copyWith(
      contextHistoryLimit: AppSettings.contextHistoryLimitFrom(value),
    ),
  );
  void setFontSize(double value) => _update(state.copyWith(fontSize: value));
  void setShowSystemMessages(bool value) =>
      _update(state.copyWith(showSystemMessages: value));
  void setHapticFeedback(bool value) =>
      _update(state.copyWith(hapticFeedbackEnabled: value));
  void setSendOnEnter(bool value) =>
      _update(state.copyWith(sendOnEnter: value));
  void setDefaultServer(String? id) =>
      _update(state.copyWith(defaultServerId: id));
  void setShowDataIndicator(bool value) =>
      _update(state.copyWith(showDataIndicator: value));
  void setAutoGenerateTitle(bool value) =>
      _update(state.copyWith(autoGenerateTitle: value));
  void setStreamingEnabled(bool value) =>
      _update(state.copyWith(streamingEnabled: value));
  void setDefaultPersona(String? id) =>
      _update(state.copyWith(defaultPersonaId: id));
  void setDefaultModel({String? serverId, String? modelId}) => _update(
    state.copyWith(defaultModelServerId: serverId, defaultModelId: modelId),
  );
  void clearDefaultModel() =>
      _update(state.copyWith(defaultModelServerId: null, defaultModelId: null));
  void setHasCompletedOnboarding(bool value) =>
      _update(state.copyWith(hasCompletedOnboarding: value));
  void setMcpEnabled(bool value) => _update(state.copyWith(mcpEnabled: value));
  void setNewChatMcpEnabled(bool value) =>
      _update(state.copyWith(newChatMcpEnabled: value));
  void setCodeThemeDark(SyntaxThemeName value) =>
      _update(state.copyWith(codeThemeDark: value));
  void setCodeThemeLight(SyntaxThemeName value) =>
      _update(state.copyWith(codeThemeLight: value));
  void setPreferredBackend(PreferredBackend value) =>
      _update(state.copyWith(preferredBackend: value));
  void setTtsEngine(EngineId value) =>
      _update(state.copyWith(ttsEngine: value, ttsVoiceId: null));
  void setTtsVoiceId(String? value) =>
      _update(state.copyWith(ttsVoiceId: value));
  void setSystemTtsVoice(String? value) =>
      _update(state.copyWith(systemTtsVoice: value));
  void setTtsSpeed(double value) => _update(state.copyWith(ttsSpeed: value));
  void setKittenTtsModelVariant(KittenTtsModelVariant value) =>
      _update(state.copyWith(kittenTtsModelVariant: value));
  void setAutoSpeakEnabled(bool value) =>
      _update(state.copyWith(autoSpeakEnabled: value));
  void setConciseVoiceResponsesEnabled(bool value) =>
      _update(state.copyWith(conciseVoiceResponsesEnabled: value));
  void setTtsProcessMarkdown(bool value) =>
      _update(state.copyWith(ttsProcessMarkdown: value));
  void setTtsSkipSeconds(int value) =>
      _update(state.copyWith(ttsSkipSeconds: value));
  void setSmartReplyEnabled(bool value) =>
      _update(state.copyWith(smartReplyEnabled: value));
  void setAiUserResponseEnabled(bool value) =>
      _update(state.copyWith(aiUserResponseEnabled: value));
  void setLocaleCode(String? value) =>
      _update(state.copyWith(localeCode: value));
  void setHuggingFaceToken(String? value) =>
      _update(state.copyWith(huggingFaceToken: value));
  void setUnloadModelsBeforeLoad(bool value) =>
      _update(state.copyWith(unloadModelsBeforeLoad: value));
  void setTempChatKeyboardIncognito(bool value) =>
      _update(state.copyWith(tempChatKeyboardIncognito: value));
  void setResumeLastChat(bool value) =>
      _update(state.copyWith(resumeLastChat: value));
  void setImageCompressionEnabled(bool value) =>
      _update(state.copyWith(imageCompressionEnabled: value));
  void setReadImagesOnDevice(bool value) =>
      _update(state.copyWith(readImagesOnDevice: value));
  void setWebSearchEnabled(bool value) =>
      _update(state.copyWith(webSearchEnabled: value));
  void setWebSearchProvider(String value) =>
      _update(state.copyWith(webSearchProvider: value));
  void setWebSearchSearxngUrl(String value) =>
      _update(state.copyWith(webSearchSearxngUrl: value.trim()));
  void setPictureTagsEnabled(bool value) =>
      _update(state.copyWith(pictureTagsEnabled: value));
  void setPictureTagModel({
    required String serverId,
    required String modelId,
  }) => _update(
    state.copyWith(pictureTagServerId: serverId, pictureTagModelId: modelId),
  );
  void setImageCompressionLevel(ImageCompressionLevel value) =>
      _update(state.copyWith(imageCompressionLevel: value));
  void setSmartRepliesUsePersona(bool value) =>
      _update(state.copyWith(smartRepliesUsePersona: value));
  void setKeepPersonaOnNewChat(bool value) =>
      _update(state.copyWith(keepPersonaOnNewChat: value));
  void setRoleSwapButtonEnabled(bool value) =>
      _update(state.copyWith(roleSwapButtonEnabled: value));
  void setShowPromptProcessingIndicator(bool value) =>
      _update(state.copyWith(showPromptProcessingIndicator: value));
  void setAlwaysShowContextUsage(bool value) =>
      _update(state.copyWith(alwaysShowContextUsage: value));
  void setShowSystemMessagesInChat(bool value) =>
      _update(state.copyWith(showSystemMessagesInChat: value));
  void setCalendarToolsEnabled(bool value) =>
      _update(state.copyWith(calendarToolsEnabled: value));
  void setLocationToolsEnabled(bool value) =>
      _update(state.copyWith(locationToolsEnabled: value));
  void setAutoCollapseThinking(bool value) =>
      _update(state.copyWith(autoCollapseThinking: value));
  void setAutoCollapseToolCalls(bool value) =>
      _update(state.copyWith(autoCollapseToolCalls: value));

  /// Whether the tool [tool] names runs without asking in every
  /// conversation.
  void setToolAutoApproved(ToolGrant tool, bool approved) {
    final tools = {...state.autoApprovedTools};
    if (approved ? !tools.add(tool) : !tools.remove(tool)) return;
    _update(state.copyWith(autoApprovedTools: tools.toList()));
  }

  /// Whether the tool [tool] names runs without asking in the conversation
  /// [conversationId].
  void setToolAutoApprovedInConversation(
    String conversationId,
    ToolGrant tool,
    bool approved,
  ) {
    final byConversation = {...state.conversationAutoApprovedTools};
    final tools = {...?byConversation[conversationId]};
    if (approved ? !tools.add(tool) : !tools.remove(tool)) return;
    if (tools.isEmpty) {
      byConversation.remove(conversationId);
    } else {
      byConversation[conversationId] = tools.toList();
    }
    _update(state.copyWith(conversationAutoApprovedTools: byConversation));
  }

  /// Drops the tools that ran without asking in conversations that no
  /// longer exist: [conversationId], or every conversation when it is null.
  void forgetConversationToolApprovals([String? conversationId]) {
    final byConversation = state.conversationAutoApprovedTools;
    if (conversationId == null
        ? byConversation.isEmpty
        : !byConversation.containsKey(conversationId)) {
      return;
    }
    _update(
      state.copyWith(
        conversationAutoApprovedTools: conversationId == null
            ? const {}
            : ({...byConversation}..remove(conversationId)),
      ),
    );
  }

  /// A reply needs at least one round, so smaller numbers are ignored.
  /// Larger numbers than [AppSettings.maxToolRoundsLimit] save as that limit.
  void setMaxToolRounds(int value) {
    final rounds = AppSettings.toolRoundsFrom(value);
    if (rounds == null) return;
    _update(state.copyWith(maxToolRounds: rounds));
  }

  void setSendTemperature(bool value) =>
      _update(state.copyWith(sendTemperature: value));
  void setSendTopP(bool value) => _update(state.copyWith(sendTopP: value));
  void setSendMaxTokens(bool value) =>
      _update(state.copyWith(sendMaxTokens: value));
  void setAllowBackgroundDownloads(bool value) =>
      _update(state.copyWith(allowBackgroundDownloads: value));
  void setDownloadOverWifiOnly(bool value) =>
      _update(state.copyWith(downloadOverWifiOnly: value));
  void setDefaultSystemPrompt(String value) =>
      _update(state.copyWith(defaultSystemPrompt: value.trim()));

  // -- Memory (#114) --
  void setMemoryEnabled(bool value) =>
      _update(state.copyWith(memoryEnabled: value));
  void setMemoryProfile(String value) =>
      _update(state.copyWith(memoryProfile: value.trim()));

  void addMemory(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    final memory = UserMemory(
      id: 'mem-${now.microsecondsSinceEpoch}',
      text: trimmed,
      createdAt: now,
    );
    _update(state.copyWith(memories: [...state.memories, memory]));
  }

  void updateMemory(String id, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return removeMemory(id);
    _update(
      state.copyWith(
        memories: [
          for (final m in state.memories)
            m.id == id ? m.copyWith(text: trimmed) : m,
        ],
      ),
    );
  }

  void removeMemory(String id) => _update(
    state.copyWith(memories: state.memories.where((m) => m.id != id).toList()),
  );

  void clearMemory() =>
      _update(state.copyWith(memoryProfile: '', memories: const []));

  void addSavedMcpIntegration(McpIntegration integration) {
    final current = List<McpIntegration>.from(state.savedMcpIntegrations);
    final exists = current.any(
      (i) =>
          (integration.pluginId != null &&
              i.pluginId == integration.pluginId) ||
          (integration.serverUrl != null &&
              i.serverUrl == integration.serverUrl),
    );
    if (!exists) {
      current.add(integration);
      _update(state.copyWith(savedMcpIntegrations: current));
    }
  }

  void removeSavedMcpIntegration(int index) {
    if (index >= 0 && index < state.savedMcpIntegrations.length) {
      final current = List<McpIntegration>.from(state.savedMcpIntegrations)
        ..removeAt(index);
      _update(state.copyWith(savedMcpIntegrations: current));
    }
  }

  void toggleSavedMcpIntegration(int index, bool enabled) {
    if (index >= 0 && index < state.savedMcpIntegrations.length) {
      final current = List<McpIntegration>.from(state.savedMcpIntegrations);
      current[index] = current[index].copyWith(enabled: enabled);
      _update(state.copyWith(savedMcpIntegrations: current));
    }
  }

  Future<void> _update(AppSettings updated) async {
    if (!ref.mounted) return;
    state = updated;
    final prefs = ref.read(sharedPreferencesProvider);
    // Fire-and-forget persistence: in-memory state is updated synchronously
    // above so the UI reflects the new value immediately. The async write to
    // SharedPreferences is not awaited by setter callers (which are sync
    // UI handlers), so a hard app kill between the state mutation and the
    // write completing can lose the most recent setting change. Settings
    // are flushed on every state change and on app pause via
    // [flushPendingSettings] in the root widget.
    // Since nothing awaits this, a failed write must not escape to the zone
    // (it would replace the app with the crash screen).
    try {
      await prefs.setString('appSettings', updated.toJson());
    } catch (error) {
      Log.warning('Could not persist settings: $error');
    }
  }

  Future<void> resetToDefaults() async {
    if (!ref.mounted) return;
    state = AppSettings();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('appSettings', state.toJson());
  }
}

final packageInfoProvider = FutureProvider<PackageInfo>((ref) async {
  return PackageInfo.fromPlatform();
});
