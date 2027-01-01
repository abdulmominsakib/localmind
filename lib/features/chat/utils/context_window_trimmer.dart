import 'dart:convert';
import 'dart:math';

import '../../../core/models/enums.dart';
import '../data/models/message.dart';
import 'attachment_helpers.dart';

const _charsPerTokenEstimate = 3;
const _framingTokensPerMessage = 12;
const _tokensPerImageAttachment = 256;

/// Estimates token usage for a single [Message] conservatively enough for
/// non-English text, code, punctuation, tool calls, and template framing.
int estimateMessageTokens(Message message) {
  var chars = message.content.length;
  final toolCalls = message.toolCalls;
  if (toolCalls != null) {
    for (final call in toolCalls) {
      chars += call.toolName.length + jsonEncode(call.arguments).length;
    }
  }
  chars += message.toolCallId?.length ?? 0;

  var tokens =
      (chars / _charsPerTokenEstimate).ceil() + _framingTokensPerMessage;
  final attachments = message.attachmentPaths;
  if (attachments != null) {
    for (final path in attachments) {
      if (AttachmentHelpers.isImagePath(path)) {
        tokens += _tokensPerImageAttachment;
      }
    }
  }
  return tokens;
}

/// Trims [messages] to fit inside [contextLength] while preserving leading
/// system instructions and reserving headroom for the assistant's reply.
///
/// History is cut by turns (a user message and everything up to the next one),
/// so tool traffic never pushes out the question it answers. The latest turn is
/// always sent; only its older tool rounds are dropped, and only to fit the
/// token budget. [maxHistoryMessages] limits how many older turns go with it,
/// counting user messages and replies but not tool traffic.
List<Message> trimMessagesToContextWindow({
  required List<Message> messages,
  required int contextLength,
  int? maxOutputTokens,
  int? maxHistoryMessages,
  bool slidingWindowEnabled = true,
}) {
  if (messages.isEmpty) return const [];
  if (!slidingWindowEnabled || contextLength <= 0) {
    return List<Message>.from(messages);
  }

  final leadingSystem = <Message>[];
  var firstConversationIndex = 0;
  while (firstConversationIndex < messages.length &&
      messages[firstConversationIndex].role == MessageRole.system) {
    leadingSystem.add(messages[firstConversationIndex]);
    firstConversationIndex++;
  }

  final conversation = messages.sublist(firstConversationIndex);
  // The empty reply being generated must survive (on-device Gemma matches its
  // id, and Continue overwrites the last assistant), but it is not history.
  final placeholder =
      conversation.isNotEmpty && _isReplyPlaceholder(conversation.last)
      ? conversation.removeLast()
      : null;
  if (conversation.isEmpty) return [...leadingSystem, ?placeholder];

  final systemTokens = _estimateTokens(leadingSystem);
  final replyReserve = _computeReplyReserve(contextLength, maxOutputTokens);
  final historyBudget = max(0, contextLength - systemTokens - replyReserve);

  final turns = _splitIntoTurns(conversation);
  final currentTurn = _fitCurrentTurn(turns.last, historyBudget);
  final kept = [...currentTurn];

  // Once the latest turn has lost rounds, older turns would leave a gap.
  if (currentTurn.length == turns.last.length) {
    var usedTokens = _estimateTokens(currentTurn);
    var usedSlots = _countTowardsCap(currentTurn);
    for (final turn in turns.reversed.skip(1)) {
      usedTokens += _estimateTokens(turn);
      usedSlots += _countTowardsCap(turn);
      final overCap =
          maxHistoryMessages != null &&
          maxHistoryMessages > 0 &&
          usedSlots > maxHistoryMessages;
      if (overCap || usedTokens > historyBudget) break;
      kept.insertAll(0, turn);
    }
  }

  final callIds = {
    for (final message in kept)
      for (final call in message.toolCalls ?? const <ToolCallData>[]) call.id,
  };
  final cleaned = kept.where(
    (message) =>
        message.role != MessageRole.tool ||
        callIds.contains(message.toolCallId),
  );

  return [...leadingSystem, ...cleaned, ?placeholder];
}

bool _isReplyPlaceholder(Message message) =>
    message.role == MessageRole.assistant &&
    message.status == MessageStatus.streaming &&
    message.content.trim().isEmpty &&
    (message.toolCalls?.isEmpty ?? true);

int _estimateTokens(Iterable<Message> messages) => messages.fold(
  0,
  (total, message) => total + estimateMessageTokens(message),
);

int _countTowardsCap(Iterable<Message> messages) => messages
    .where(
      (message) =>
          message.role == MessageRole.user ||
          (message.role == MessageRole.assistant &&
              (message.toolCalls?.isEmpty ?? true)),
    )
    .length;

/// Splits [conversation] before each user message. Anything ahead of the first
/// one is dropped, as templates expect history to open with the user.
List<List<Message>> _splitIntoTurns(List<Message> conversation) {
  final starts = [
    for (var i = 0; i < conversation.length; i++)
      if (conversation[i].role == MessageRole.user) i,
  ];
  if (starts.isEmpty) return [conversation];
  return [
    for (var i = 0; i < starts.length; i++)
      conversation.sublist(
        starts[i],
        i + 1 < starts.length ? starts[i + 1] : conversation.length,
      ),
  ];
}

/// The latest [turn], whole if it fits [budget]. Otherwise its question, its
/// newest step, and as many of the steps just before that as fit. A step is an
/// assistant message and what follows it, which keeps calls with their results.
List<Message> _fitCurrentTurn(List<Message> turn, int budget) {
  if (_estimateTokens(turn) <= budget) return turn;

  final stepStarts = [
    for (var i = 0; i < turn.length; i++)
      if (turn[i].role == MessageRole.assistant) i,
  ];
  if (stepStarts.isEmpty) return turn;

  final question = turn.sublist(0, stepStarts.first);
  var keptFrom = stepStarts.last;
  var usedTokens =
      _estimateTokens(question) + _estimateTokens(turn.sublist(keptFrom));
  for (final start in stepStarts.reversed.skip(1)) {
    usedTokens += _estimateTokens(turn.sublist(start, keptFrom));
    if (usedTokens > budget) break;
    keptFrom = start;
  }
  return [...question, ...turn.sublist(keptFrom)];
}

int _computeReplyReserve(int contextLength, int? maxOutputTokens) {
  if (maxOutputTokens != null && maxOutputTokens > 0) {
    final capped = min(maxOutputTokens, (contextLength * 0.35).floor());
    final floor = min(256, contextLength ~/ 4);
    return max(0, max(capped, floor));
  }
  final defaultReserve = min(1024, (contextLength * 0.20).floor());
  final floor = contextLength >= 512 ? 128 : contextLength ~/ 4;
  return max(0, max(defaultReserve, floor));
}
