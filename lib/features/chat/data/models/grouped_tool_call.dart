import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';

class GroupedToolCall {
  final String baseId;
  final String toolName;
  final ToolProviderType providerType;
  final String? providerRef;
  final Map<String, dynamic>? arguments;
  final ToolEventStatus status;
  final String? result;
  final String? error;
  final int? durationMs;
  final DateTime timestamp;

  const GroupedToolCall({
    required this.baseId,
    required this.toolName,
    required this.providerType,
    this.providerRef,
    this.arguments,
    required this.status,
    this.result,
    this.error,
    this.durationMs,
    required this.timestamp,
  });

  /// One entry per tool call, in the order the calls started, with the
  /// latest status of each. An event id is the call's id plus a status
  /// suffix (`<call>.running`, `<call>.completed`).
  static List<GroupedToolCall> fromEvents(List<ToolEvent> events) {
    final groups = <String, GroupedToolCall>{};
    for (final event in events) {
      final dotIndex = event.eventId.lastIndexOf('.');
      final baseId = dotIndex != -1
          ? event.eventId.substring(0, dotIndex)
          : event.eventId;
      final existing = groups[baseId];
      groups[baseId] = GroupedToolCall(
        baseId: baseId,
        toolName: event.toolName,
        providerType: event.providerType,
        providerRef: event.providerRef,
        arguments: event.arguments ?? existing?.arguments,
        status: event.status,
        result: event.result ?? existing?.result,
        error: event.error ?? existing?.error,
        durationMs: event.durationMs ?? existing?.durationMs,
        timestamp: event.timestamp,
      );
    }
    return groups.values.toList();
  }
}
