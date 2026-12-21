import '../../../../core/constants/app_constants.dart';
import '../../providers/chat_reasoning_providers.dart';

class ChatParameters {
  static const Object _unset = Object();

  final double temperature;
  final double topP;
  final int maxTokens;
  final int contextLength;

  /// Whether [contextLength] was chosen by the user (globally or per chat).
  /// When false it is only a local estimate for history truncation, and
  /// servers that manage context themselves must not receive it.
  final bool contextLengthExplicit;
  final bool contextSlidingEnabled;
  final int? contextHistoryLimit;
  final String? systemPrompt;
  final int? topK;
  final double? minP;
  final double? repeatPenalty;

  /// When false, remote chat services omit the field from the request body.
  /// Local runtimes always use the value.
  final bool sendTemperature;
  final bool sendTopP;

  /// When false, remote chat services omit the reply token limit so the server
  /// or model decides when to stop, and on-device runtimes use the full context.
  final bool sendMaxTokens;

  /// Null when the active model doesn't support reasoning (no reasoning
  /// control fields should be sent); otherwise reflects the Think toggle.
  final bool? reasoningEnabled;
  final ReasoningEffort reasoningEffort;

  /// Raw reasoning `allowed_options` for the active model (e.g. LM Studio
  /// `["low","medium","high","xhigh"]`, `["off","on"]`; Ollama binary
  /// `["off","on"]` or GPT-OSS `["low","medium","high"]`). Null when unknown
  /// (legacy servers) or for providers without per-model options. Lets
  /// [LMStudioChatService] and Ollama send exactly what the server advertises
  /// and omit the key when `off` isn't allowed instead of triggering HTTP 400.
  final List<String>? reasoningAllowedOptions;

  /// Raw reasoning default for the active model. Used as a tie-breaker when
  /// snapping efforts.
  final String? reasoningDefaultOption;

  const ChatParameters({
    required this.temperature,
    required this.topP,
    required this.maxTokens,
    required this.contextLength,
    this.contextLengthExplicit = true,
    this.contextSlidingEnabled = true,
    this.contextHistoryLimit,
    this.systemPrompt,
    this.topK,
    this.minP,
    this.repeatPenalty,
    this.sendTemperature = true,
    this.sendTopP = true,
    this.sendMaxTokens = true,
    this.reasoningEnabled,
    this.reasoningEffort = ReasoningEffort.low,
    this.reasoningAllowedOptions,
    this.reasoningDefaultOption,
  });

  factory ChatParameters.defaults() => const ChatParameters(
    temperature: AppConstants.defaultTemperature,
    topP: AppConstants.defaultTopP,
    maxTokens: AppConstants.defaultMaxTokens,
    contextLength: AppConstants.defaultContextLength,
  );

  /// The context length to send to a remote server, or null to keep the
  /// server's own configuration.
  int? get requestedContextLength =>
      contextLengthExplicit && contextLength > 0 ? contextLength : null;

  ChatParameters copyWith({
    double? temperature,
    double? topP,
    int? maxTokens,
    int? contextLength,
    bool? contextLengthExplicit,
    bool? contextSlidingEnabled,
    Object? contextHistoryLimit = _unset,
    String? systemPrompt,
    int? topK,
    double? minP,
    double? repeatPenalty,
    bool? sendTemperature,
    bool? sendTopP,
    bool? sendMaxTokens,
    bool? reasoningEnabled,
    ReasoningEffort? reasoningEffort,
    List<String>? reasoningAllowedOptions,
    String? reasoningDefaultOption,
  }) {
    return ChatParameters(
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      maxTokens: maxTokens ?? this.maxTokens,
      contextLength: contextLength ?? this.contextLength,
      contextLengthExplicit:
          contextLengthExplicit ?? this.contextLengthExplicit,
      contextSlidingEnabled:
          contextSlidingEnabled ?? this.contextSlidingEnabled,
      contextHistoryLimit: identical(contextHistoryLimit, _unset)
          ? this.contextHistoryLimit
          : contextHistoryLimit as int?,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      topK: topK ?? this.topK,
      minP: minP ?? this.minP,
      repeatPenalty: repeatPenalty ?? this.repeatPenalty,
      sendTemperature: sendTemperature ?? this.sendTemperature,
      sendTopP: sendTopP ?? this.sendTopP,
      sendMaxTokens: sendMaxTokens ?? this.sendMaxTokens,
      reasoningEnabled: reasoningEnabled ?? this.reasoningEnabled,
      reasoningEffort: reasoningEffort ?? this.reasoningEffort,
      reasoningAllowedOptions:
          reasoningAllowedOptions ?? this.reasoningAllowedOptions,
      reasoningDefaultOption:
          reasoningDefaultOption ?? this.reasoningDefaultOption,
    );
  }
}
