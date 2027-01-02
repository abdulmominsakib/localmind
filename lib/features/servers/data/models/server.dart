import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/enums.dart';

bool _hasExplicitHttpScheme(String input) {
  final trimmed = input.trim().toLowerCase();
  return trimmed.startsWith('http://') || trimmed.startsWith('https://');
}

Uri? parseServerAddressInput(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  final candidate = _hasExplicitHttpScheme(trimmed)
      ? trimmed
      : 'http://$trimmed';
  final uri = Uri.tryParse(candidate);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  if (uri.hasQuery || uri.hasFragment) return null;
  return uri;
}

/// Extracts a normalized path prefix from a parsed URI.
/// Returns `''` for empty path, root `/`, or paths with trailing slashes.
/// Returns the path as-is otherwise (e.g. `/ollama`).
String extractPathPrefix(Uri uri) {
  return normalizeServerPathPrefix(uri.path.isEmpty ? '' : uri.path);
}

bool isHttpsAddressInput(String input) {
  return input.trim().toLowerCase().startsWith('https://');
}

Uri _normalizeNetworkUri(Uri uri, {int? port}) {
  return Uri(
    scheme: uri.scheme,
    userInfo: uri.userInfo,
    host: uri.host,
    port: port ?? (uri.hasPort ? uri.port : null),
  );
}

String displayServerAddress(
  String host,
  int port,
  ServerType type, [
  String? pathPrefix,
]) {
  if (type == ServerType.openRouter) {
    return 'openrouter.ai';
  }
  if (type == ServerType.requesty) {
    return 'router.requesty.ai';
  }
  if (type == ServerType.standardCompute) {
    return 'api.stdcmpt.com';
  }
  if (type == ServerType.quickSilverPro) {
    return 'api.quicksilverpro.io';
  }
  if (type == ServerType.ollamaCloud) {
    return 'ollama.com';
  }
  if (type == ServerType.onDevice) {
    return 'Local inference';
  }

  final trimmedHost = host.trim();
  final prefix = normalizeServerPathPrefix(pathPrefix);
  if (trimmedHost.isEmpty) {
    final base = port > 0 ? 'localhost:$port' : 'localhost';
    return prefix.isNotEmpty ? '$base$prefix' : base;
  }

  if (_hasExplicitHttpScheme(trimmedHost)) {
    final uri = parseServerAddressInput(trimmedHost);
    if (uri != null) {
      final base = _normalizeNetworkUri(
        uri,
        port: uri.hasPort || port <= 0 ? null : port,
      ).toString();
      return prefix.isNotEmpty ? '$base$prefix' : base;
    }
    return prefix.isNotEmpty ? '$trimmedHost$prefix' : trimmedHost;
  }

  if (trimmedHost.contains(':')) {
    return prefix.isNotEmpty ? '$trimmedHost$prefix' : trimmedHost;
  }

  final base = port > 0 ? '$trimmedHost:$port' : trimmedHost;
  return prefix.isNotEmpty ? '$base$prefix' : base;
}

/// The endpoint text to keep when the Add Server form switches from [from] to
/// [to]. Ollama Cloud fills a hidden endpoint, so it is cleared on the way out
/// and the next provider never inherits `ollama.com`.
String hostAfterServerTypeChange({
  required ServerType from,
  required ServerType to,
  required String host,
}) {
  if (from == ServerType.ollamaCloud && to != ServerType.ollamaCloud) {
    return '';
  }
  return host;
}

String buildServerBaseUrl(String host, int port, ServerType type) {
  if (type == ServerType.openRouter) {
    return 'https://openrouter.ai/api/v1';
  }
  if (type == ServerType.requesty) {
    return AppConstants.requestyBaseUrl;
  }
  if (type == ServerType.standardCompute) {
    return AppConstants.standardComputeBaseUrl;
  }
  if (type == ServerType.quickSilverPro) {
    return AppConstants.quickSilverProBaseUrl;
  }
  if (type == ServerType.ollamaCloud) {
    return AppConstants.ollamaCloudBaseUrl;
  }
  if (type == ServerType.onDevice) {
    return 'on-device';
  }

  final trimmedHost = host.trim();
  final uri = parseServerAddressInput(trimmedHost);
  if (uri != null) {
    return _normalizeNetworkUri(
      uri,
      port: uri.hasPort || port <= 0 ? null : port,
    ).toString();
  }

  if (trimmedHost.isEmpty) {
    return '';
  }

  if (port <= 0) {
    return 'http://$trimmedHost';
  }

  final protocol = (port == 443) ? 'https' : 'http';
  return '$protocol://$trimmedHost:$port';
}

/// Authorization header for [server], or an empty map when no key is set so
/// callers can spread it unconditionally into their headers map.
Map<String, String> buildServerAuthHeaders(Server server) {
  if (server.apiKey?.isNotEmpty ?? false) {
    return {'Authorization': 'Bearer ${server.apiKey}'};
  }
  return const {};
}

String normalizeServerPathPrefix(String? raw) {
  if (raw == null) return '';
  var value = raw.trim();
  if (value.isEmpty) return '';
  if (!value.startsWith('/')) value = '/$value';
  while (value.endsWith('/') && value.isNotEmpty) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

class Server {
  final String id;
  final String name;
  final ServerType type;
  final String host;
  final int port;
  final String? apiKey;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime lastConnectedAt;
  final ConnectionStatus status;
  final String? iconName;
  final String? pathPrefix;

  /// Optional system RAM in GB for model compatibility hints in the browser.
  final int? availableRamGb;

  /// Optional GPU VRAM in GB for model compatibility hints in the browser.
  final int? availableVramGb;

  Server({
    required this.id,
    required this.name,
    required this.type,
    required this.host,
    required this.port,
    this.apiKey,
    this.isDefault = false,
    required this.createdAt,
    required this.lastConnectedAt,
    this.status = ConnectionStatus.disconnected,
    this.iconName,
    this.pathPrefix,
    this.availableRamGb,
    this.availableVramGb,
  });

  String get apiPathPrefix => normalizeServerPathPrefix(pathPrefix);

  String _apiPath(String suffix) {
    if (apiPathPrefix.isEmpty) {
      return suffix;
    }
    return '$apiPathPrefix$suffix';
  }

  String get _openAiPrefix {
    if (apiPathPrefix.isEmpty) {
      return '/v1';
    }
    if (apiPathPrefix.endsWith('/v1')) {
      return apiPathPrefix;
    }
    return '$apiPathPrefix/v1';
  }

  /// LM Studio's OpenAI-compatible chat URL, for requests that carry the
  /// app's own tools, which [chatEndpoint] cannot. A prefix typed down to an
  /// API root (`/api/v1`, `/proxy/v1`) resolves to the same `/v1` routes.
  String get lmStudioOpenAiChatEndpoint {
    var prefix = apiPathPrefix;
    for (final apiRoot in const ['/api/v1', '/v1']) {
      if (prefix.endsWith(apiRoot)) {
        prefix = prefix.substring(0, prefix.length - apiRoot.length);
        break;
      }
    }
    return '$baseUrl$prefix/v1/chat/completions';
  }

  String get baseUrl {
    return buildServerBaseUrl(host, port, type);
  }

  Map<String, String> get authHeaders => buildServerAuthHeaders(this);

  String get chatEndpoint {
    switch (type) {
      case ServerType.lmStudio:
        // LM Studio's native REST endpoint. MCP integrations (both
        // ephemeral_mcp and plugin) are sent here. It takes no `tools`, so
        // requests with the app's own tools use
        // [lmStudioOpenAiChatEndpoint] instead.
        return '$baseUrl${_apiPath('/api/v1/chat')}';
      case ServerType.openAICompatible:
        return '$baseUrl$_openAiPrefix/chat/completions';
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        return '$baseUrl${_apiPath('/api/chat')}';
      case ServerType.openRouter:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
        return '$baseUrl/chat/completions';
      case ServerType.onDevice:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return '';
    }
  }

  /// Base URL for Local Dream's native generation port (`:8081`).
  /// Returns `null` for non-Local Dream servers or invalid hosts.
  String? get localDreamGenerationBaseUrl {
    if (type != ServerType.localDream) return null;
    final parsed = parseServerAddressInput(baseUrl);
    if (parsed == null || parsed.host.isEmpty) return null;
    return parsed
        .replace(port: AppConstants.localDreamGenerationDefaultPort)
        .toString();
  }

  /// Base URL for Local Dream's Host Mode control API (e.g. `:8808`).
  /// Returns `null` when configured directly against `:8081`.
  String? get localDreamControlBaseUrl {
    if (type != ServerType.localDream) return null;
    final parsed = parseServerAddressInput(baseUrl);
    if (parsed == null || parsed.host.isEmpty) return null;
    final effectivePort = parsed.hasPort ? parsed.port : port;
    if (effectivePort == AppConstants.localDreamGenerationDefaultPort) {
      return null;
    }
    return '$baseUrl$apiPathPrefix';
  }

  /// Health-check URL for Local Dream's native generation backend.
  String? get localDreamHealthEndpoint {
    final genBase = localDreamGenerationBaseUrl;
    if (genBase == null) return null;
    return '$genBase${_apiPath('/health')}';
  }

  String? get imageGenerationEndpoint => switch (type) {
    ServerType.openRouter => '$baseUrl/images',
    ServerType.openAICompatible => '$baseUrl$_openAiPrefix/images/generations',
    ServerType.stableDiffusion => '$baseUrl${_apiPath('/sdapi/v1/txt2img')}',
    ServerType.localDream =>
      localDreamGenerationBaseUrl == null
          ? null
          : '$localDreamGenerationBaseUrl${_apiPath('/generate')}',
    _ => null,
  };

  /// Whether this server can only draw images, never chat.
  bool get isImageOnly =>
      type == ServerType.stableDiffusion || type == ServerType.localDream;

  String get modelsEndpoint {
    switch (type) {
      case ServerType.lmStudio:
        return '$baseUrl${_apiPath('/api/v1/models')}';
      case ServerType.openAICompatible:
        return '$baseUrl$_openAiPrefix/models';
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        return '$baseUrl${_apiPath('/api/tags')}';
      case ServerType.openRouter:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
        return '$baseUrl/models';
      case ServerType.onDevice:
        return '';
      case ServerType.stableDiffusion:
        return '$baseUrl${_apiPath('/sdapi/v1/sd-models')}';
      case ServerType.localDream:
        final control = localDreamControlBaseUrl;
        if (control != null) return '$control/models';
        return localDreamHealthEndpoint ?? '';
    }
  }

  String get runningModelsEndpoint {
    switch (type) {
      case ServerType.lmStudio:
        return '$baseUrl${_apiPath('/api/v1/models')}';
      case ServerType.openAICompatible:
        return '$baseUrl$_openAiPrefix/models';
      case ServerType.ollama:
        return '$baseUrl${_apiPath('/api/ps')}';
      case ServerType.ollamaCloud:
      case ServerType.openRouter:
      case ServerType.onDevice:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return '';
    }
  }

  String get modelDetailsEndpoint {
    switch (type) {
      case ServerType.ollama:
      case ServerType.ollamaCloud:
        return '$baseUrl${_apiPath('/api/show')}';
      case ServerType.lmStudio:
      case ServerType.openAICompatible:
      case ServerType.openRouter:
      case ServerType.onDevice:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return '';
    }
  }

  String get loadModelEndpoint {
    switch (type) {
      case ServerType.lmStudio:
        return '$baseUrl${_apiPath('/api/v1/models/load')}';
      case ServerType.openAICompatible:
        return '$baseUrl$_openAiPrefix/models/load';
      case ServerType.ollama:
        return '$baseUrl${_apiPath('/api/generate')}';
      case ServerType.ollamaCloud:
      case ServerType.openRouter:
      case ServerType.onDevice:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return '';
    }
  }

  String get unloadModelEndpoint {
    switch (type) {
      case ServerType.lmStudio:
        return '$baseUrl${_apiPath('/api/v1/models/unload')}';
      case ServerType.openAICompatible:
        return '$baseUrl$_openAiPrefix/models/unload';
      case ServerType.ollama:
        return '$baseUrl${_apiPath('/api/generate')}';
      case ServerType.ollamaCloud:
      case ServerType.openRouter:
      case ServerType.onDevice:
      case ServerType.requesty:
      case ServerType.standardCompute:
      case ServerType.quickSilverPro:
      case ServerType.stableDiffusion:
      case ServerType.localDream:
        return '';
    }
  }

  bool get isOnDevice => type == ServerType.onDevice || id == 'on-device';
  bool get isOllamaCloud => type == ServerType.ollamaCloud;
  bool get isOllamaFamily =>
      type == ServerType.ollama || type == ServerType.ollamaCloud;

  String get displayAddress =>
      displayServerAddress(host, port, type, pathPrefix);

  Server copyWith({
    String? id,
    String? name,
    ServerType? type,
    String? host,
    int? port,
    String? apiKey,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? lastConnectedAt,
    ConnectionStatus? status,
    String? iconName,
    String? pathPrefix,
    int? availableRamGb,
    int? availableVramGb,
    bool clearPathPrefix = false,
    bool clearAvailableRamGb = false,
    bool clearAvailableVramGb = false,
  }) {
    return Server(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      host: host ?? this.host,
      port: port ?? this.port,
      apiKey: apiKey ?? this.apiKey,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
      status: status ?? this.status,
      iconName: iconName ?? this.iconName,
      pathPrefix: clearPathPrefix ? null : (pathPrefix ?? this.pathPrefix),
      availableRamGb: clearAvailableRamGb
          ? null
          : (availableRamGb ?? this.availableRamGb),
      availableVramGb: clearAvailableVramGb
          ? null
          : (availableVramGb ?? this.availableVramGb),
    );
  }
}
