enum ToolProviderType { builtIn, mcp, lmStudioServer }

class ToolDefinition {
  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;
  final ToolProviderType providerType;

  /// The label of the MCP server the tool comes from.
  final String? providerRef;

  /// The URL of that server. With [providerRef] it tells one server's tool
  /// from a tool of the same name on another.
  final String? providerUrl;

  const ToolDefinition({
    required this.name,
    required this.description,
    required this.inputSchema,
    required this.providerType,
    this.providerRef,
    this.providerUrl,
  });
}

class ToolExecutionResult {
  final bool success;
  final String output;
  final String? error;

  const ToolExecutionResult.success(this.output) : success = true, error = null;

  const ToolExecutionResult.failure(this.error) : success = false, output = '';
}
