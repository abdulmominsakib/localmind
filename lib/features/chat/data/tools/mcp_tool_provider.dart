import 'package:localmind/features/chat/data/mcp_server_manager.dart';

import 'tool_definition.dart';
import 'tool_registry.dart';

class McpToolProvider implements TargetedToolProvider {
  final McpServerManager serverManager;

  McpToolProvider({required this.serverManager});

  @override
  Future<List<ToolDefinition>> listTools() async {
    final tools = <ToolDefinition>[];
    for (final label in serverManager.serverLabels) {
      final serverTools = serverManager.getTools(label);
      for (final tool in serverTools) {
        tools.add(
          ToolDefinition(
            name: tool.name,
            description: tool.description ?? '',
            inputSchema: tool.inputSchema,
            providerType: ToolProviderType.mcp,
            providerRef: label,
            providerUrl: serverManager.getServerUrl(label),
          ),
        );
      }
    }
    return tools;
  }

  @override
  Future<ToolExecutionResult> execute(
    String name,
    Map<String, dynamic> args,
  ) async {
    for (final label in serverManager.serverLabels) {
      final serverTools = serverManager.getTools(label);
      if (serverTools.any((t) => t.name == name)) {
        return _callServerTool(label, name, args);
      }
    }
    return const ToolExecutionResult.failure('MCP tool not found');
  }

  @override
  Future<ToolExecutionResult> executeDefinition(
    ToolDefinition tool,
    Map<String, dynamic> args,
  ) async {
    final label = tool.providerRef;
    if (tool.providerType != ToolProviderType.mcp ||
        label == null ||
        !serverManager.serverLabels.contains(label) ||
        !serverManager.getTools(label).any((t) => t.name == tool.name) ||
        serverManager.getServerUrl(label) != tool.providerUrl) {
      return const ToolExecutionResult.failure(
        'Approved MCP tool is no longer available',
      );
    }
    return _callServerTool(label, tool.name, args);
  }

  Future<ToolExecutionResult> _callServerTool(
    String serverLabel,
    String name,
    Map<String, dynamic> args,
  ) async {
    try {
      final result = await serverManager.callTool(serverLabel, name, args);
      return ToolExecutionResult.success(result);
    } catch (e) {
      return ToolExecutionResult.failure(e.toString());
    }
  }
}
