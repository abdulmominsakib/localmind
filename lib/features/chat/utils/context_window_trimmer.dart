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
/// system instructions, reserving headroom for the assistant's reply, keeping
/// the newest message intact, and dropping orphaned leading assistant/tool
/// turns so prompt templates remain valid.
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
  if (conversation.isEmpty) return leadingSystem;

  var systemTokens = 0;
  for (final message in leadingSystem) {
    systemTokens += estimateMessageTokens(message);
  }

  final replyReserve = _computeReplyReserve(contextLength, maxOutputTokens);
  final historyBudget = max(0, contextLength - systemTokens - replyReserve);

  final candidateHistory =
      maxHistoryMessages != null &&
          maxHistoryMessages > 0 &&
          conversation.length > maxHistoryMessages
      ? conversation.sublist(conversation.length - maxHistoryMessages)
      : conversation;

  final kept = <Message>[];
  var usedTokens = 0;
  for (var i = candidateHistory.length - 1; i >= 0; i--) {
    final message = candidateHistory[i];
    final tokens = estimateMessageTokens(message);
    if (i == candidateHistory.length - 1) {
      kept.add(message);
      usedTokens += tokens;
      continue;
    }
    if (usedTokens + tokens > historyBudget) {
      break;
    }
    kept.insert(0, message);
    usedTokens += tokens;
  }

  if (kept.any((m) => m.role == MessageRole.user)) {
    while (kept.length > 1 &&
        (kept.first.role == MessageRole.tool ||
            kept.first.role == MessageRole.assistant)) {
      kept.removeAt(0);
    }
  }

  final callIds = {
    for (final message in kept)
      for (final call in message.toolCalls ?? const <ToolCallData>[]) call.id,
  };
  final cleaned = kept
      .where(
        (message) =>
            message.role != MessageRole.tool ||
            callIds.contains(message.toolCallId),
      )
      .toList();

  return [...leadingSystem, ...cleaned];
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
