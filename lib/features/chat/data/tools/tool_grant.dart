import 'tool_definition.dart';

/// One tool the user chose "Always accept" for.
///
/// A grant names where the tool comes from as well as the tool: the kind of
/// provider and, for an MCP server, its label and URL. A tool of the same
/// name from another provider or server is a different tool and is not
/// covered, and neither is a server the same label later points to.
class ToolGrant {
  const ToolGrant({
    required this.providerType,
    required this.toolName,
    this.serverLabel,
    this.serverUrl,
  });

  /// The grant that covers [tool] and nothing else.
  factory ToolGrant.forTool(ToolDefinition tool) => ToolGrant(
    providerType: tool.providerType,
    toolName: tool.name,
    serverLabel: _nonEmpty(tool.providerRef),
    serverUrl: _nonEmpty(tool.providerUrl),
  );

  final ToolProviderType providerType;
  final String toolName;

  /// The MCP server's label, or null for a tool the app provides itself.
  final String? serverLabel;

  /// The MCP server's URL, or null for a tool the app provides itself.
  final String? serverUrl;

  /// Tells grants apart in widget keys.
  String get id =>
      '${providerType.name}|${serverLabel ?? ''}|${serverUrl ?? ''}|$toolName';

  Map<String, dynamic> toJson() => {
    'provider': providerType.name,
    'server': ?serverLabel,
    'url': ?serverUrl,
    'tool': toolName,
  };

  /// Null for anything that is not a saved grant, including the bare tool
  /// name an earlier build saved: that name does not say which provider or
  /// server was meant, so the app asks again.
  static ToolGrant? fromJson(Object? value) {
    if (value is! Map) return null;
    final tool = value['tool'];
    final provider = ToolProviderType.values
        .where((type) => type.name == value['provider'])
        .firstOrNull;
    if (tool is! String || tool.isEmpty || provider == null) return null;
    final server = value['server'];
    final url = value['url'];
    return ToolGrant(
      providerType: provider,
      toolName: tool,
      serverLabel: server is String ? _nonEmpty(server) : null,
      serverUrl: url is String ? _nonEmpty(url) : null,
    );
  }

  static List<ToolGrant> listFromJson(Object? value) => value is List
      ? {for (final entry in value) ?fromJson(entry)}.toList()
      : const [];

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  bool operator ==(Object other) =>
      other is ToolGrant &&
      other.providerType == providerType &&
      other.toolName == toolName &&
      other.serverLabel == serverLabel &&
      other.serverUrl == serverUrl;

  @override
  int get hashCode =>
      Object.hash(providerType, toolName, serverLabel, serverUrl);

  @override
  String toString() => 'ToolGrant($id)';
}
