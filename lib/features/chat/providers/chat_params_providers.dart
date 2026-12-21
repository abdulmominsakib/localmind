import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/personas/data/models/persona.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/personas/utils/persona_prompt_utils.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import '../data/models/chat_parameters.dart';
import 'chat_reasoning_providers.dart';
import 'model_selection_providers.dart';

final chatParamsProvider = Provider<ChatParameters>((ref) {
  final settings = ref.watch(settingsProvider);
  final activeConv = ref.watch(conv.activeConversationProvider);
  final selected = ref.watch(selectedModelProvider);
  Server? activeServer;
  var hasActiveServerProvider = true;
  try {
    activeServer = ref.watch(activeServerProvider);
  } on ProviderException catch (e) {
    if (!_isUnimplementedProviderError(e)) rethrow;
    // Minimal ProviderContainer tests that omit sharedPreferencesProvider
    // surface UnimplementedError wrapped in nested ProviderExceptions.
    hasActiveServerProvider = false;
  } on UnimplementedError {
    hasActiveServerProvider = false;
  }
  // Ignore a stale selectedModel left behind when switching servers (mirroring
  // activeChatTargetProvider).
  final ModelInfo? selectedModel = !hasActiveServerProvider
      ? selected
      : (selected != null && selected.serverId == activeServer?.id
            ? selected
            : null);

  final reasoningConfig = ref.watch(chatReasoningConfigProvider);
  final modelSupportsReasoning = selectedModel?.supportsReasoning ?? false;
  // Mandatory-reasoning models can't run with thinking off, so force it on
  // regardless of the toggle state.
  final reasoningEnabled = modelSupportsReasoning
      ? (selectedModel!.reasoningMandatory ? true : reasoningConfig.enabled)
      : null;

  int contextLength = settings.contextLength;
  bool contextLengthExplicit = settings.contextLengthOverridden;
  if (activeConv?.contextLength != null) {
    contextLength = activeConv!.contextLength!;
    contextLengthExplicit = true;
  }
  int? loadedContext;
  if (!contextLengthExplicit) {
    // Server-default mode: size history truncation to the context the model
    // is actually loaded with (when the server reports it) rather than 4096.
    loadedContext = ref.watch(activeModelContextLengthProvider).value;
    if (loadedContext != null && loadedContext > 0) {
      contextLength = loadedContext;
    }
  }
  final onDeviceCap = selectedModel?.serverType == ServerType.onDevice
      ? selectedModel?.contextLength
      : null;
  if (onDeviceCap != null && onDeviceCap > 0 && contextLength > onDeviceCap) {
    contextLength = onDeviceCap;
  }

  String? systemPrompt;
  if (activeConv?.systemPrompt != null &&
      activeConv!.systemPrompt!.trim().isNotEmpty) {
    systemPrompt = activeConv.systemPrompt;
  }
  Persona? persona;
  if (activeConv?.personaId != null) {
    final personasAsync = ref.watch(personasNotifierProvider);
    final personas = personasAsync.value ?? [];
    final selectedPersonas = PersonaPromptUtils.resolvePersonas(
      activeConv!.personaId,
      personas,
    );
    if (selectedPersonas.isNotEmpty) {
      persona = selectedPersonas.first;
      systemPrompt ??= PersonaPromptUtils.combineSystemPrompts(
        selectedPersonas,
      );
    }
  }

  double temperature = settings.temperature;
  double topP = settings.topP;
  // Precedence for maxTokens: per-chat > persona > per-model > global default.
  int maxTokens = settings.maxTokens;

  final modelMaxTokens = selectedModel == null
      ? null
      : settings.maxTokensForModel(selectedModel.serverId, selectedModel.id);
  if (modelMaxTokens != null) maxTokens = modelMaxTokens;

  final personaParams = persona?.preferredParams;
  if (personaParams != null) {
    final personaTemp = personaParams['temperature'];
    if (personaTemp is num && personaTemp.isFinite) {
      temperature = personaTemp.toDouble();
    }
    final personaTopP = personaParams['topP'];
    if (personaTopP is num && personaTopP.isFinite) {
      topP = personaTopP.toDouble();
    }
    final personaMaxTokens = AppSettings.maxTokensFrom(
      personaParams['maxTokens'],
    );
    if (personaMaxTokens != null) {
      maxTokens = personaMaxTokens;
    }
  }

  if (activeConv?.temperature != null) {
    temperature = activeConv!.temperature!;
  }
  if (activeConv?.topP != null) {
    topP = activeConv!.topP!;
  }
  final chatMaxTokens = AppSettings.maxTokensFrom(activeConv?.maxTokens);
  if (chatMaxTokens != null) {
    maxTokens = chatMaxTokens;
  }

  // Clamp maxTokens to the known context window so requests never ask for
  // more output tokens than the model/configuration supports.
  final modelContext =
      selectedModel?.contextLength != null && selectedModel!.contextLength! > 0
      ? selectedModel.contextLength!
      : null;
  final knownContext = contextLengthExplicit
      ? (modelContext != null
            ? min(contextLength, modelContext)
            : contextLength)
      : (loadedContext != null && loadedContext > 0
            ? contextLength
            : modelContext);
  if (knownContext != null && knownContext > 0) {
    maxTokens = min(maxTokens, knownContext);
  }

  // Fallback-only: never stacks with a chat prompt or persona (#81).
  final defaultSystemPrompt = settings.defaultSystemPrompt.trim();
  if (systemPrompt == null && defaultSystemPrompt.isNotEmpty) {
    systemPrompt = defaultSystemPrompt;
  }

  return ChatParameters(
    temperature: temperature,
    topP: topP,
    sendTemperature: settings.sendTemperature,
    sendTopP: settings.sendTopP,
    sendMaxTokens: settings.sendMaxTokens,
    maxTokens: maxTokens,
    contextLength: contextLength,
    contextLengthExplicit: contextLengthExplicit,
    contextSlidingEnabled: settings.contextSlidingEnabled,
    contextHistoryLimit: settings.contextHistoryLimit,
    systemPrompt: systemPrompt,
    reasoningEnabled: reasoningEnabled,
    reasoningEffort: resolveEffortForModel(
      selectedModel,
      reasoningConfig.effort,
    ),
    reasoningAllowedOptions: selectedModel?.supportedReasoningEfforts,
    reasoningDefaultOption: selectedModel?.defaultReasoningEffort,
  );
});

bool _isUnimplementedProviderError(Object error) {
  Object? current = error;
  while (current is ProviderException) {
    current = current.exception;
  }
  return current is UnimplementedError;
}
