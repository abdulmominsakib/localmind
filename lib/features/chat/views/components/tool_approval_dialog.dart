import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/tools/adapters/tool_transport_adapter.dart';

/// What the user answered when a model asked to run a tool.
enum ToolApprovalChoice {
  reject,

  /// Run this one call.
  once,

  /// Run it, and stop asking for this tool in this conversation.
  alwaysInConversation,

  /// Run it, and stop asking for this tool in every conversation.
  alwaysEverywhere,
}

/// Asks whether a tool call may run. "Always accept" leads to a second step
/// that asks where the choice applies. Pops with a [ToolApprovalChoice], or
/// with nothing when the request stopped waiting before the user answered.
class ToolApprovalDialog extends StatefulWidget {
  const ToolApprovalDialog({
    super.key,
    required this.toolCall,
    this.serverLabel,
    this.canAlwaysAccept = true,
    this.requestClosed,
  });

  final ParsedToolCall toolCall;

  /// The MCP server the tool comes from, shown so the user knows whose tool
  /// an "Always accept" covers. Null for a tool the app provides itself.
  final String? serverLabel;

  /// False when there is no tool an "Always accept" could cover.
  final bool canAlwaysAccept;

  /// Completes when the request this dialog asks about stops waiting, for
  /// example when it times out. The dialog then closes: left open, it would
  /// be asking about a call that is no longer pending.
  final Future<void>? requestClosed;

  @override
  State<ToolApprovalDialog> createState() => _ToolApprovalDialogState();
}

class _ToolApprovalDialogState extends State<ToolApprovalDialog> {
  bool _choosingScope = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.requestClosed?.then((_) => _closeUnanswered(), onError: (_) {});
  }

  void _answer(ToolApprovalChoice choice) {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop(choice);
  }

  void _closeUnanswered() {
    if (!mounted || _closing) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = route.navigator ?? Navigator.of(context);
    _closing = true;
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    // On the second step the system Back gesture goes back a step, like the
    // Back button. Without this it closed the dialog, which rejects the call.
    return PopScope(
      canPop: !_choosingScope,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _closing = true;
        } else if (_choosingScope) {
          setState(() => _choosingScope = false);
        }
      },
      child: _ToolApprovalDialogBody(
        toolCall: widget.toolCall,
        serverLabel: widget.serverLabel,
        canAlwaysAccept: widget.canAlwaysAccept,
        choosingScope: _choosingScope,
        onChooseScope: () => setState(() => _choosingScope = true),
        onBack: () => setState(() => _choosingScope = false),
        onAnswer: _answer,
      ),
    );
  }
}

class _ToolApprovalDialogBody extends StatelessWidget {
  const _ToolApprovalDialogBody({
    required this.toolCall,
    required this.serverLabel,
    required this.canAlwaysAccept,
    required this.choosingScope,
    required this.onChooseScope,
    required this.onBack,
    required this.onAnswer,
  });

  final ParsedToolCall toolCall;
  final String? serverLabel;
  final bool canAlwaysAccept;
  final bool choosingScope;
  final VoidCallback onChooseScope;
  final VoidCallback onBack;
  final ValueChanged<ToolApprovalChoice> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tool = toolCall.name;
    final server = serverLabel;

    if (choosingScope) {
      return ShadDialog.alert(
        title: Text(l10n.tool_always_accept_title(tool)),
        description: Text(
          server == null
              ? l10n.tool_always_accept_desc
              : '${l10n.tool_always_accept_desc} '
                    '${l10n.tool_always_accept_server_only(server)}',
        ),
        actionsAxis: Axis.vertical,
        actionsVerticalDirection: VerticalDirection.up,
        actions: [
          ShadButton.ghost(
            key: const ValueKey('tool_approval_back'),
            onPressed: onBack,
            child: Text(l10n.tool_always_accept_back),
          ),
          ShadButton.outline(
            key: const ValueKey('tool_approval_always_everywhere'),
            onPressed: () => onAnswer(ToolApprovalChoice.alwaysEverywhere),
            child: Text(l10n.tool_always_accept_all_chats),
          ),
          ShadButton(
            key: const ValueKey('tool_approval_always_conversation'),
            onPressed: () => onAnswer(ToolApprovalChoice.alwaysInConversation),
            child: Text(l10n.tool_always_accept_this_chat),
          ),
        ],
      );
    }

    return ShadDialog.alert(
      title: Text('${l10n.execute_tool_title}: $tool?'),
      description: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.execute_tool_request_desc),
          if (server != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.tool_approval_server(server),
              key: const ValueKey('tool_approval_server'),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 240),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  const JsonEncoder.withIndent(
                    '  ',
                  ).convert(toolCall.arguments),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      // Three buttons do not fit side by side, so they are stacked on every
      // screen size, with the last one on top.
      actionsAxis: Axis.vertical,
      actionsVerticalDirection: VerticalDirection.up,
      actions: [
        ShadButton.outline(
          key: const ValueKey('tool_approval_reject'),
          onPressed: () => onAnswer(ToolApprovalChoice.reject),
          child: Text(l10n.reject),
        ),
        if (canAlwaysAccept)
          ShadButton.outline(
            key: const ValueKey('tool_approval_always'),
            onPressed: onChooseScope,
            child: Text(l10n.tool_always_accept),
          ),
        ShadButton(
          key: const ValueKey('tool_approval_approve'),
          onPressed: () => onAnswer(ToolApprovalChoice.once),
          child: Text(l10n.approve),
        ),
      ],
    );
  }
}
