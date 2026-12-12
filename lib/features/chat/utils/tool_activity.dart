import 'package:localmind/core/models/enums.dart';

import '../data/models/grouped_tool_call.dart';
import '../data/models/message.dart';
import '../data/tools/tool_definition.dart';
import '../data/tools/tool_event.dart';

/// One row of a chat: a single message, or the working turns of a reply
/// (thinking, tool calls and their results) shown together as a list of
/// steps.
class ChatListItem {
  const ChatListItem.message(
    Message this.message, {
    this.reasoningInSteps = false,
  }) : steps = null,
       continuation = null;
  const ChatListItem.steps(List<Message> this.steps, {this.continuation})
    : message = null,
      reasoningInSteps = false;

  final Message? message;
  final List<Message>? steps;

  /// For a list of steps: the turn that follows them, when its thinking is
  /// shown as their last step.
  final Message? continuation;

  /// For a message: whether its thinking is shown in the steps above it, so
  /// its bubble leaves the thinking out.
  final bool reasoningInSteps;
}

/// Groups the working turns of each reply in [messages].
///
/// A working turn is an assistant message that called tools, or a tool
/// result. The message that is still generating ([liveMessageId]) counts
/// once it has tool events, so a call shows as a step while it runs. A run
/// of working turns becomes one item only when the reply goes on after it:
/// the model's next turn follows it, or the reply is still generating. A
/// reply that ended on a tool call keeps its normal bubble, with its error
/// and actions, also once the user has written something after it.
///
/// The thinking of the turn that follows the steps joins them as a last
/// step, once that turn has an answer or while it is being written. A
/// finished turn with thinking and no answer keeps it in its bubble, where
/// it shows open.
List<ChatListItem> groupToolActivity(
  List<Message> messages, {
  String? liveMessageId,
}) {
  bool isWorkingTurn(Message message) {
    if (message.role == MessageRole.tool) return true;
    if (message.role != MessageRole.assistant) return false;
    if (message.toolCalls?.isNotEmpty ?? false) return true;
    return message.id == liveMessageId &&
        (message.toolEvents?.isNotEmpty ?? false);
  }

  bool thinkingJoinsSteps(Message next) =>
      next.role == MessageRole.assistant &&
      (next.reasoningContent?.trim().isNotEmpty ?? false) &&
      (next.content.trim().isNotEmpty || next.id == liveMessageId);

  final items = <ChatListItem>[];
  String? reasoningInStepsId;
  var index = 0;
  while (index < messages.length) {
    var end = index;
    while (end < messages.length && isWorkingTurn(messages[end])) {
      end++;
    }
    final goesOn = end < messages.length
        ? messages[end].role == MessageRole.assistant
        : liveMessageId != null;
    if (end > index && goesOn) {
      final next = end < messages.length ? messages[end] : null;
      final continuation = next != null && thinkingJoinsSteps(next)
          ? next
          : null;
      reasoningInStepsId = continuation?.id;
      items.add(
        ChatListItem.steps(
          messages.sublist(index, end),
          continuation: continuation,
        ),
      );
      index = end;
    } else {
      final message = messages[index];
      items.add(
        ChatListItem.message(
          message,
          reasoningInSteps: message.id == reasoningInStepsId,
        ),
      );
      index++;
    }
  }
  return items;
}

/// A step of a reply's working turns.
sealed class ToolActivityStep {
  const ToolActivityStep(this.id, this.turn);

  /// Stable across rebuilds, so an opened step stays open.
  final String id;

  /// The message the step is part of. Its actions (copy, regenerate,
  /// delete and the rest) are the step's actions.
  final Message turn;
}

/// The model's reasoning before it wrote or called anything.
class ThinkingStep extends ToolActivityStep {
  const ThinkingStep(super.id, super.turn, this.text, {this.isActive = false});

  final String text;

  /// Whether the model is thinking right now.
  final bool isActive;
}

/// Text the model wrote between its tool calls.
class TextStep extends ToolActivityStep {
  const TextStep(super.id, super.turn, this.text);

  final String text;
}

/// One tool call, with its result once it has one.
class ToolCallStep extends ToolActivityStep {
  const ToolCallStep(super.id, super.turn, this.call);

  final GroupedToolCall call;
}

/// The steps of [turns], in the order they happened, then the thinking of
/// [continuation], the turn that follows them. [liveMessageId] is the turn
/// that is being written.
List<ToolActivityStep> toolActivitySteps(
  List<Message> turns, {
  Message? continuation,
  String? liveMessageId,
}) {
  final steps = <ToolActivityStep>[];
  final shownResults = <String>{};

  for (final turn in turns) {
    if (turn.role != MessageRole.assistant) continue;

    final reasoning = turn.reasoningContent?.trim() ?? '';
    if (reasoning.isNotEmpty) {
      steps.add(ThinkingStep('${turn.id}:thinking', turn, reasoning));
    }
    final text = turn.content.trim();
    if (text.isNotEmpty) steps.add(TextStep('${turn.id}:text', turn, text));

    final toolCalls = turn.toolCalls ?? const <ToolCallData>[];
    shownResults.addAll(toolCalls.map((call) => call.id));
    final events = turn.toolEvents ?? const <ToolEvent>[];
    if (events.isNotEmpty) {
      for (final call in GroupedToolCall.fromEvents(events)) {
        steps.add(ToolCallStep('${turn.id}:${call.baseId}', turn, call));
      }
    } else {
      // A reply saved without its events still has the finished calls.
      for (final call in toolCalls) {
        steps.add(
          ToolCallStep(
            '${turn.id}:${call.id}',
            turn,
            GroupedToolCall(
              baseId: call.id,
              toolName: call.toolName,
              providerType: ToolProviderType.builtIn,
              arguments: call.arguments,
              status: ToolEventStatus.completed,
              result: call.result,
              timestamp: turn.createdAt,
            ),
          ),
        );
      }
    }
  }

  // A result whose call is not among the turns is still worth showing.
  for (final turn in turns) {
    if (turn.role != MessageRole.tool ||
        shownResults.contains(turn.toolCallId)) {
      continue;
    }
    steps.add(
      ToolCallStep(
        turn.id,
        turn,
        GroupedToolCall(
          baseId: turn.id,
          toolName: turn.toolCallId ?? '',
          providerType: ToolProviderType.builtIn,
          status: ToolEventStatus.completed,
          result: turn.content,
          timestamp: turn.createdAt,
        ),
      ),
    );
  }

  final lastThinking = continuation?.reasoningContent?.trim() ?? '';
  if (continuation != null && lastThinking.isNotEmpty) {
    steps.add(
      ThinkingStep(
        '${continuation.id}:thinking',
        continuation,
        lastThinking,
        isActive:
            continuation.id == liveMessageId &&
            continuation.content.trim().isEmpty,
      ),
    );
  }
  return steps;
}

/// A short, one-line hint of what a call was asked to do: its argument
/// values, such as the search words or the page address.
String toolArgumentsPreview(Map<String, dynamic>? arguments) {
  if (arguments == null || arguments.isEmpty) return '';
  return arguments.values
      .where((value) => value != null)
      .map((value) => value.toString().replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((value) => value.isNotEmpty)
      .join(', ');
}
