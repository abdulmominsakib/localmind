import 'tool_definition.dart';

abstract class ToolProvider {
  Future<List<ToolDefinition>> listTools();
  Future<ToolExecutionResult> execute(String name, Map<String, dynamic> args);
}

/// Optional capability for providers that can execute a specific
/// [ToolDefinition] directly instead of routing by bare tool name.
abstract interface class TargetedToolProvider implements ToolProvider {
  Future<ToolExecutionResult> executeDefinition(
    ToolDefinition tool,
    Map<String, dynamic> args,
  );
}

class ToolRegistry {
  final List<ToolProvider> providers;

  ToolRegistry({required this.providers});

  Future<List<ToolDefinition>> listTools({Set<String>? allowedTools}) async {
    final all = <ToolDefinition>[];
    for (final provider in providers) {
      all.addAll(await provider.listTools());
    }
    if (allowedTools == null || allowedTools.isEmpty) return all;
    return all.where((t) => allowedTools.contains(t.name)).toList();
  }

  Future<ToolExecutionResult> execute(
    String name,
    Map<String, dynamic> args,
  ) async {
    for (final provider in providers) {
      final tools = await provider.listTools();
      if (tools.any((t) => t.name == name)) {
        return provider.execute(name, args);
      }
    }
    return const ToolExecutionResult.failure('Tool not found');
  }

  /// Executes [expected] only if a provider still exposes a matching
  /// definition, failing closed otherwise so reconnects or reorders cannot
  /// route an approved call to a different tool or server.
  Future<ToolExecutionResult> executeTool(
    ToolDefinition expected,
    Map<String, dynamic> args,
  ) async {
    for (final provider in providers) {
      final tools = await provider.listTools();
      final matches = tools.any(
        (t) =>
            t.name == expected.name &&
            t.providerType == expected.providerType &&
            t.providerRef == expected.providerRef &&
            t.providerUrl == expected.providerUrl,
      );
      if (!matches) continue;
      if (provider is TargetedToolProvider) {
        return provider.executeDefinition(expected, args);
      }
      return provider.execute(expected.name, args);
    }
    return const ToolExecutionResult.failure(
      'Approved tool is no longer available',
    );
  }
}
