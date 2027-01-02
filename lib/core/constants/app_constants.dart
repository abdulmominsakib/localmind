class AppConstants {
  static const String appName = 'LocalMind';
  static const String appTagline = 'Your AI. Your Device. Your Rules.';
  static const String version =
      '1.0.0'; // Fallback; prefer PackageInfo.version at runtime

  static const double defaultTemperature = 0.7;
  static const double defaultTopP = 0.9;
  static const int defaultMaxTokens = 2048;
  static const int defaultContextLength = 4096;

  static const int connectionTimeoutMs = 5000;
  static const int receiveTimeoutMs = 60000;

  /// How long a streamed chat request may wait for the server's first bytes.
  /// Ollama and similar servers send no headers until prompt processing ends,
  /// which can take minutes on CPU-only hosts with long chats or large tool
  /// results, so the general [receiveTimeoutMs] is far too short (#189).
  static const Duration chatStreamReceiveTimeout = Duration(minutes: 10);

  static const String serversBox = 'servers';
  static const String messagesBox = 'messages';
  static const String conversationsBox = 'conversations';
  static const String personasBox = 'personas';
  static const String settingsBox = 'settings';

  static const int lmStudioDefaultPort = 1234;
  static const int openAICompatibleDefaultPort = 8080;
  static const int ollamaDefaultPort = 11434;

  /// Automatic1111, Forge and SD.Next listen here by default.
  static const int stableDiffusionDefaultPort = 7860;

  /// Local Dream Host Mode control API port (`/info`, `/models`, `/select`,
  /// `/status`, `/stop`).
  static const int localDreamControlDefaultPort = 8808;

  /// Local Dream native generation backend port (`/health`, `/generate`).
  static const int localDreamGenerationDefaultPort = 8081;

  /// Synthetic model id used when connecting directly to Local Dream's native
  /// `:8081` generation port without Host Mode (`:8808`).
  static const String localDreamActiveModelId = 'localdream-active';

  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  static const String requestyBaseUrl = 'https://router.requesty.ai/v1';
  static const String standardComputeBaseUrl = 'https://api.stdcmpt.com/v1';
  static const String quickSilverProBaseUrl =
      'https://api.quicksilverpro.io/v1';
  static const String standardComputeRoutedModelId = 'StandardCompute';
  static const String ollamaCloudBaseUrl = 'https://ollama.com';
  static const int ollamaCloudDefaultPort = 443;

  static const String lmStudioLogoAsset = 'assets/images/lmstudio.webp';
  static const String ollamaLogoAsset = 'assets/images/ollama.webp';
  static const String openRouterLogoAsset = 'assets/images/openrouter.webp';
  static const String requestyLogoAsset = 'assets/images/requesty.webp';
}
