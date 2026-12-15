import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/personas/utils/persona_prompt_utils.dart';
import '../data/models/chat_parameters.dart';
import 'chat_reasoning_providers.dart';
import 'model_selection_providers.dart';

final chatParamsProvider = Provider<ChatParameters>((ref) {
  final settings = ref.watch(settingsProvider);
  final activeConv = ref.watch(conv.activeConversationProvider);
  final selectedModel = ref.watch(selectedModelProvider);
  final reasoningConfig = ref.watch(chatReasoningConfigProvider);
  final modelSupportsReasoning = selectedModel?.supportsReasoning ?? false;
  // Mandatory-reasoning models can't run with thinking off, so force it on
  // regardless of the toggle state.
  final reasoningEnabled = modelSupportsReasoning
      ? (selectedModel!.reasoningMandatory ? true : reasoningConfig.enabled)
      : null;

  double temperature = settings.temperature;
  double topP = settings.topP;
  int maxTokens = settings.maxTokens;
  int contextLength = settings.contextLength;
  bool contextLengthExplicit = settings.contextLengthOverridden;

  if (activeConv?.temperature != null) {
    temperature = activeConv!.temperature!;
  }
  if (activeConv?.topP != null) {
    topP = activeConv!.topP!;
  }
  // The reply limit comes from the chat, else from the model, else from the
  // app default.
  final modelMaxTokens = selectedModel == null
      ? null
      : settings.maxTokensForModel(selectedModel.serverId, selectedModel.id);
  if (modelMaxTokens != null) maxTokens = modelMaxTokens;
  if (activeConv?.maxTokens != null) {
    maxTokens = activeConv!.maxTokens!;
  }
  if (activeConv?.contextLength != null) {
    contextLength = activeConv!.contextLength!;
    contextLengthExplicit = true;
  }
  if (!contextLengthExplicit) {
    // Server-default mode: size history truncation to the context the model
    // is actually loaded with (when the server reports it) rather than 4096.
    final loadedContext = ref.watch(activeModelContextLengthProvider).value;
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
  } else if (activeConv?.personaId != null) {
    final personasAsync = ref.read(personasNotifierProvider);
    final personas = personasAsync.value ?? [];
    final selected = PersonaPromptUtils.resolvePersonas(
      activeConv!.personaId,
      personas,
    );
    if (selected.isNotEmpty) {
      systemPrompt = PersonaPromptUtils.combineSystemPrompts(selected);
      final persona = selected.first;
      if (persona.preferredParams != null) {
        final params = persona.preferredParams as Map<String, dynamic>;
        if (params['temperature'] != null) {
          temperature = (params['temperature'] as num).toDouble();
        }
        if (params['topP'] != null) topP = (params['topP'] as num).toDouble();
        if (params['maxTokens'] != null) {
          maxTokens = (params['maxTokens'] as num).toInt();
        }
      }
    }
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
    maxTokens: maxTokens,
    contextLength: contextLength,
    contextLengthExplicit: contextLengthExplicit,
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
