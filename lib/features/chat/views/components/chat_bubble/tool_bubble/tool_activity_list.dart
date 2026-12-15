import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/data/models/grouped_tool_call.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/utils/message_variants.dart';
import 'package:localmind/features/chat/utils/tool_activity.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../message_variant_navigator.dart';
import '../markdown/themed_gpt_markdown.dart';

/// The working turns of a reply as a list of steps: thinking, the text the
/// model wrote between calls, and each tool call. A step shows one line;
/// tapping a thinking step or a tool call opens its details.
///
/// The turns have no bubble of their own here, so the list carries what a
/// bubble would: a long press on a step opens the actions of its turn, and
/// a turn with other versions gets the version switcher under the steps.
class ToolActivityList extends StatefulWidget {
  const ToolActivityList({
    super.key,
    required this.turns,
    this.continuation,
    this.liveMessageId,
    this.allMessages = const [],
    this.onCycleVariant,
    this.onTurnActions,
  });

  /// The assistant turns that called tools, and the tool results, in order.
  final List<Message> turns;

  /// The turn after [turns], when its thinking is their last step.
  final Message? continuation;

  /// The turn that is being written, if any.
  final String? liveMessageId;

  /// Every message of the chat, including the versions not on screen.
  final List<Message> allMessages;

  /// Switches the turn [messageId] to its next or previous version.
  final void Function(String messageId, int direction)? onCycleVariant;

  /// Opens the actions of [turn], one of [turns].
  final void Function(Message turn)? onTurnActions;

  @override
  State<ToolActivityList> createState() => _ToolActivityListState();
}

class _ToolActivityListState extends State<ToolActivityList> {
  final _openSteps = <String>{};

  void _toggle(String id) {
    setState(() {
      if (!_openSteps.remove(id)) _openSteps.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = toolActivitySteps(
      widget.turns,
      continuation: widget.continuation,
      liveMessageId: widget.liveMessageId,
    );
    if (steps.isEmpty) return const SizedBox.shrink();

    // The turn after the steps has its own bubble, with its own actions.
    VoidCallback? actionsFor(ToolActivityStep step) {
      final onTurnActions = widget.onTurnActions;
      if (onTurnActions == null ||
          identical(step.turn, widget.continuation) ||
          step.turn.id == widget.liveMessageId) {
        return null;
      }
      return () => onTurnActions(step.turn);
    }

    // Regenerating a reply makes a new version of its first turn, and that
    // turn is one of these. Only the model's turns have versions: the
    // results of two calls made in one turn share a parent and would look
    // like two versions of one message. Hide the switcher only when this
    // list itself contains the currently streaming turn.
    final onCycleVariant = widget.onCycleVariant;
    final liveId = widget.liveMessageId;
    final containsLive =
        liveId != null &&
        (widget.continuation?.id == liveId ||
            widget.turns.any((turn) => turn.id == liveId));
    final versioned = onCycleVariant == null || containsLive
        ? null
        : widget.turns
              .where(
                (turn) =>
                    turn.role == MessageRole.assistant &&
                    MessageVariants.variantsForMessage(
                          widget.allMessages,
                          turn,
                        ).length >
                        1,
              )
              .firstOrNull;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 4, 16, 4),
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 2,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final step in steps)
              switch (step) {
                ThinkingStep() => _ThinkingStepRow(
                  step: step,
                  isDark: isDark,
                  isOpen: _openSteps.contains(step.id),
                  onTap: () => _toggle(step.id),
                  onLongPress: actionsFor(step),
                ),
                TextStep() => _TextStepRow(
                  step: step,
                  isDark: isDark,
                  onLongPress: actionsFor(step),
                ),
                ToolCallStep() => _ToolCallStepRow(
                  step: step,
                  isDark: isDark,
                  isOpen: _openSteps.contains(step.id),
                  onTap: () => _toggle(step.id),
                  onLongPress: actionsFor(step),
                ),
              },
            if (versioned != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: MessageVariantNavigator(
                  key: const ValueKey('tool_activity_versions'),
                  message: versioned,
                  allMessages: widget.allMessages,
                  onCycle: (direction) =>
                      onCycleVariant!(versioned.id, direction),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color _muted(bool isDark) =>
    isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

/// The line every step shows: an icon, a label and, for a step with
/// details, an arrow.
class _StepHeader extends StatelessWidget {
  const _StepHeader({
    super.key,
    required this.icon,
    required this.label,
    required this.isDark,
    required this.isOpen,
    required this.onTap,
    this.onLongPress,
  });

  final Widget icon;
  final Widget label;
  final bool isDark;
  final bool isOpen;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            SizedBox(width: 16, height: 16, child: Center(child: icon)),
            const SizedBox(width: 8),
            Expanded(child: label),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              HugeIcon(
                icon: isOpen
                    ? HugeIcons.strokeRoundedArrowUp01
                    : HugeIcons.strokeRoundedArrowDown01,
                size: 14,
                color: _muted(isDark),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThinkingStepRow extends StatelessWidget {
  const _ThinkingStepRow({
    required this.step,
    required this.isDark,
    required this.isOpen,
    required this.onTap,
    this.onLongPress,
  });

  final ThinkingStep step;
  final bool isDark;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = _muted(isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepHeader(
          key: ValueKey('tool_activity_step_${step.id}'),
          icon: step.isActive
              ? SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: isDark
                        ? AppColors.darkAccent
                        : AppColors.lightAccent,
                  ),
                )
              : HugeIcon(
                  icon: HugeIcons.strokeRoundedBrain,
                  size: 14,
                  color: muted,
                ),
          label: Text(
            l10n.thinking,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
          isDark: isDark,
          isOpen: isOpen,
          onTap: onTap,
          onLongPress: onLongPress,
        ),
        if (isOpen)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(28, 0, 4, 8),
            child: ThemedGptMarkdown(
              content: step.text,
              isDark: isDark,
              style: TextStyle(fontSize: 13, height: 1.5, color: muted),
            ),
          ),
      ],
    );
  }
}

class _TextStepRow extends StatelessWidget {
  const _TextStepRow({
    required this.step,
    required this.isDark,
    this.onLongPress,
  });

  final TextStep step;
  final bool isDark;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('tool_activity_step_${step.id}'),
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: ThemedGptMarkdown(
          content: step.text,
          isDark: isDark,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.lightPrimaryText,
          ),
        ),
      ),
    );
  }
}

class _ToolCallStepRow extends StatelessWidget {
  const _ToolCallStepRow({
    required this.step,
    required this.isDark,
    required this.isOpen,
    required this.onTap,
    this.onLongPress,
  });

  final ToolCallStep step;
  final bool isDark;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const _done = Color(0xFF22C55E);
  static const _failed = Color(0xFFEF4444);
  static const _waiting = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final call = step.call;
    final muted = _muted(isDark);
    final preview = toolArgumentsPreview(call.arguments);
    final hasDetails =
        (call.arguments?.isNotEmpty ?? false) ||
        (call.result?.isNotEmpty ?? false) ||
        (call.error?.isNotEmpty ?? false);

    final icon = switch (call.status) {
      ToolEventStatus.running => SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          color: isDark ? AppColors.darkAccent : AppColors.lightAccent,
        ),
      ),
      ToolEventStatus.completed => const HugeIcon(
        icon: HugeIcons.strokeRoundedCheckmarkCircle01,
        size: 14,
        color: _done,
      ),
      ToolEventStatus.failed => const HugeIcon(
        icon: HugeIcons.strokeRoundedAlertCircle,
        size: 14,
        color: _failed,
      ),
      ToolEventStatus.rejected => const HugeIcon(
        icon: HugeIcons.strokeRoundedUnavailable,
        size: 14,
        color: _failed,
      ),
      ToolEventStatus.requested || ToolEventStatus.approved => const HugeIcon(
        icon: HugeIcons.strokeRoundedClock01,
        size: 14,
        color: _waiting,
      ),
    };

    // A finished call needs no word next to it; the others say where they
    // are.
    final statusLabel = switch (call.status) {
      ToolEventStatus.completed => null,
      ToolEventStatus.requested => l10n.tool_status_requested,
      ToolEventStatus.approved => l10n.tool_status_approved,
      ToolEventStatus.rejected => l10n.tool_status_rejected,
      ToolEventStatus.running => l10n.tool_status_running,
      ToolEventStatus.failed => l10n.tool_status_failed,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepHeader(
          key: ValueKey('tool_activity_step_${step.id}'),
          icon: icon,
          label: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: call.toolName,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.lightPrimaryText,
                  ),
                ),
                if (statusLabel != null) TextSpan(text: '  $statusLabel'),
                if (preview.isNotEmpty) TextSpan(text: '  $preview'),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: muted),
          ),
          isDark: isDark,
          isOpen: isOpen,
          onTap: hasDetails ? onTap : null,
          onLongPress: onLongPress,
        ),
        if (hasDetails && isOpen) _ToolCallDetails(call: call, isDark: isDark),
      ],
    );
  }
}

/// What a call was given and what came back.
class _ToolCallDetails extends StatelessWidget {
  const _ToolCallDetails({required this.call, required this.isDark});

  final GroupedToolCall call;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final arguments = call.arguments;
    final result = call.result;
    final error = call.error;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(28, 0, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (arguments != null && arguments.isNotEmpty)
            _DetailBox(
              text: const JsonEncoder.withIndent('  ').convert(arguments),
              isDark: isDark,
            ),
          if (result != null && result.isNotEmpty)
            _DetailBox(text: result, isDark: isDark),
          if (error != null && error.isNotEmpty)
            _DetailBox(text: error, isDark: isDark, isError: true),
        ],
      ),
    );
  }
}

/// A block of monospace text that scrolls when it is long, so one fetched
/// page does not take over the chat.
class _DetailBox extends StatelessWidget {
  const _DetailBox({
    required this.text,
    required this.isDark,
    this.isError = false,
  });

  final String text;
  final bool isDark;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceInput : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: SingleChildScrollView(
        child: SelectableText(
          text,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.4,
            color: isError
                ? const Color(0xFFEF4444)
                : (isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.lightPrimaryText),
          ),
        ),
      ),
    );
  }
}
