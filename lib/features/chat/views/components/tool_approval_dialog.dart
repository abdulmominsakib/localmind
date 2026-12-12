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
/// that asks where the choice applies. Pops with a [ToolApprovalChoice].
class ToolApprovalDialog extends StatefulWidget {
  const ToolApprovalDialog({super.key, required this.toolCall});

  final ParsedToolCall toolCall;

  @override
  State<ToolApprovalDialog> createState() => _ToolApprovalDialogState();
}

class _ToolApprovalDialogState extends State<ToolApprovalDialog> {
  bool _choosingScope = false;

  void _answer(ToolApprovalChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tool = widget.toolCall.name;

    if (_choosingScope) {
      return ShadDialog.alert(
        title: Text(l10n.tool_always_accept_title(tool)),
        description: Text(l10n.tool_always_accept_desc),
        actionsAxis: Axis.vertical,
        actionsVerticalDirection: VerticalDirection.up,
        actions: [
          ShadButton.ghost(
            key: const ValueKey('tool_approval_back'),
            child: Text(l10n.tool_always_accept_back),
            onPressed: () => setState(() => _choosingScope = false),
          ),
          ShadButton.outline(
            key: const ValueKey('tool_approval_always_everywhere'),
            child: Text(l10n.tool_always_accept_all_chats),
            onPressed: () => _answer(ToolApprovalChoice.alwaysEverywhere),
          ),
          ShadButton(
            key: const ValueKey('tool_approval_always_conversation'),
            child: Text(l10n.tool_always_accept_this_chat),
            onPressed: () => _answer(ToolApprovalChoice.alwaysInConversation),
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
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                const JsonEncoder.withIndent(
                  '  ',
                ).convert(widget.toolCall.arguments),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
          child: Text(l10n.reject),
          onPressed: () => _answer(ToolApprovalChoice.reject),
        ),
        ShadButton.outline(
          key: const ValueKey('tool_approval_always'),
          child: Text(l10n.tool_always_accept),
          onPressed: () => setState(() => _choosingScope = true),
        ),
        ShadButton(
          key: const ValueKey('tool_approval_approve'),
          child: Text(l10n.approve),
          onPressed: () => _answer(ToolApprovalChoice.once),
        ),
      ],
    );
  }
}
