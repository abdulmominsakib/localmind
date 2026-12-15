import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tools/tool_grant.dart';

/// "Always accept" choices made for one conversation in a temporary chat,
/// by conversation id. They live only in memory, like the chat, so they are
/// kept here and not in the saved settings.
class TemporaryChatToolGrantsNotifier
    extends Notifier<Map<String, Set<ToolGrant>>> {
  @override
  Map<String, Set<ToolGrant>> build() => const {};

  /// Whether the tool [tool] names runs without asking in the temporary
  /// chat [conversationId].
  void setGranted(String conversationId, ToolGrant tool, bool granted) {
    final tools = {...?state[conversationId]};
    if (granted ? !tools.add(tool) : !tools.remove(tool)) return;
    state = {
      for (final entry in state.entries)
        if (entry.key != conversationId) entry.key: entry.value,
      if (tools.isNotEmpty) conversationId: tools,
    };
  }

  /// Drops the choices of a temporary chat that is gone.
  void forget(String conversationId) {
    if (!state.containsKey(conversationId)) return;
    state = {
      for (final entry in state.entries)
        if (entry.key != conversationId) entry.key: entry.value,
    };
  }
}

final temporaryChatToolGrantsProvider =
    NotifierProvider<
      TemporaryChatToolGrantsNotifier,
      Map<String, Set<ToolGrant>>
    >(TemporaryChatToolGrantsNotifier.new);
