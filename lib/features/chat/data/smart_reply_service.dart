import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/models/enums.dart';
import '../../../core/utils/text_truncation.dart';
import '../../servers/data/models/server.dart';
import 'chat_service.dart';
import 'models/chat_parameters.dart';
import 'models/message.dart';
import 'tools/tool_definition.dart';

class SmartReplyService {
  /// Room for the model to think briefly and still finish three short
  /// replies. Models that can't switch thinking off spent the old limit of
  /// 128 tokens before writing anything.
  static const int _maxTokens = 512;

  static final RegExp _greetingPattern = RegExp(
    r'\b(?:hello|hi|hey|greetings|good morning|good afternoon|good evening|welcome)\b',
    caseSensitive: false,
  );

  final Map<String, Future<List<String>>> _inFlightSuggestions = {};

  /// Asks the model for replies the user might send next.
  ///
  /// [messages], [tools] and [params] are what the next chat message would
  /// be sent with (see `ChatNotifier.nextTurnPrefix`). The request is that
  /// chat with one instruction added at the end, so a server that has
  /// already processed the chat only reads the instruction. Changing
  /// anything earlier in the request (the system prompt, the history, the
  /// tool list) makes the server read the whole chat again.
  ///
  /// [matchPersonaTone] lets the replies follow the tone of the chat's
  /// persona; otherwise they are asked for in a plain voice.
  /// [reasoningMandatory] is true for a model that can't answer without
  /// thinking.
  Future<List<String>> suggestRepliesWithLLM({
    required ChatService chatService,
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<ToolDefinition>? tools,
    bool matchPersonaTone = false,
    bool reasoningMandatory = false,
  }) async {
    if (messages.isEmpty) return [];

    final lastMessage = messages.last;
    final requestKey =
        '${lastMessage.conversationId}:${lastMessage.id}:$modelId';
    final existing = _inFlightSuggestions[requestKey];
    if (existing != null) return existing;

    final request = _suggestRepliesWithLLM(
      chatService: chatService,
      server: server,
      modelId: modelId,
      messages: messages,
      params: params,
      tools: tools,
      matchPersonaTone: matchPersonaTone,
      reasoningMandatory: reasoningMandatory,
    );
    _inFlightSuggestions[requestKey] = request;
    try {
      return await request;
    } finally {
      if (identical(_inFlightSuggestions[requestKey], request)) {
        _inFlightSuggestions.remove(requestKey);
      }
    }
  }

  /// The instruction added after the chat. It has to carry the whole task:
  /// the system prompt in front of it is the chat's own.
  @visibleForTesting
  static String instructionFor({
    required bool matchPersonaTone,
    required bool hasTools,
  }) {
    final tone = matchPersonaTone
        ? 'Match the tone of this conversation. '
        : 'Write them in a plain, neutral voice, whatever persona the assistant has. ';
    final noTools = hasTools ? 'Do not call any tools. ' : '';
    return 'Do not answer or continue the conversation above. Instead, suggest 3 short, natural, context-appropriate reply options that the user (human) might want to send next. '
        '$tone$noTools'
        'Return them strictly as a JSON array of strings, for example: ["Reply 1", "Reply 2", "Reply 3"]. '
        'Each reply should be brief (under 8 words). Return ONLY the raw JSON array, with no markdown code block formatting (do not wrap in ```json), explanations, or extra text.';
  }

  /// [params] for a suggestion request: the chat's own settings with a low
  /// temperature, a small output limit that is always sent, and thinking
  /// off where the model allows it.
  ///
  /// Thinking is left as the chat has it when the model can't run without
  /// it, or doesn't offer "off" / "none". Sending a different effort there
  /// would fail on some servers and change the start of the prompt on others.
  @visibleForTesting
  static ChatParameters suggestionParams(
    ChatParameters params, {
    bool reasoningMandatory = false,
  }) {
    final adjusted = params.copyWith(
      temperature: 0.2,
      maxTokens: _maxTokens,
      sendMaxTokens: true,
    );
    if (params.reasoningEnabled != true || reasoningMandatory) return adjusted;
    final allowed = params.reasoningAllowedOptions
        ?.map((option) => option.trim().toLowerCase())
        .where((option) => option.isNotEmpty)
        .toSet();
    final offAllowed =
        allowed == null ||
        allowed.isEmpty ||
        allowed.contains('off') ||
        allowed.contains('none');
    return offAllowed ? adjusted.copyWith(reasoningEnabled: false) : adjusted;
  }

  Future<List<String>> _suggestRepliesWithLLM({
    required ChatService chatService,
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<ToolDefinition>? tools,
    bool matchPersonaTone = false,
    bool reasoningMandatory = false,
  }) async {
    if (messages.isEmpty) return [];

    final lastMessage = messages.last;
    final offeredTools = (tools == null || tools.isEmpty) ? null : tools;

    final promptMessage = Message(
      id: 'smart-reply-prompt',
      conversationId: lastMessage.conversationId,
      role: MessageRole.user,
      content: instructionFor(
        matchPersonaTone: matchPersonaTone,
        hasTools: offeredTools != null,
      ),
      createdAt: DateTime.now(),
    );

    // The chat exactly as sent, then the instruction. Nothing is put in
    // front of the chat, so the server can reuse what it has processed.
    final apiMessages = [...messages, promptMessage];

    try {
      final completer = Completer<String>();
      String accumulatedContent = '';

      final stream = chatService.sendMessage(
        server: server,
        modelId: modelId,
        messages: apiMessages,
        params: suggestionParams(
          params,
          reasoningMandatory: reasoningMandatory,
        ),
        // Offered only so the request starts like the chat's. A tool the
        // model calls anyway is never run; the request just yields nothing.
        tools: offeredTools,
      );

      StreamSubscription? subscription;
      subscription = stream.listen(
        (response) {
          if (response.type == ChatResponseType.message &&
              response.content != null) {
            accumulatedContent += response.content!;
          } else if (response.type == ChatResponseType.toolCall) {
            // A model ignored "do not call any tools"; discard any preamble
            // text emitted before the call instead of turning it into a chip.
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.complete('');
            }
          } else if (response.type == ChatResponseType.done) {
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.complete(accumulatedContent);
            }
          } else if (response.type == ChatResponseType.error) {
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.completeError(
                response.content ?? 'Unknown streaming error',
              );
            }
          }
        },
        onError: (err) {
          subscription?.cancel();
          if (!completer.isCompleted) {
            completer.completeError(err);
          }
        },
        onDone: () {
          subscription?.cancel();
          if (!completer.isCompleted) {
            completer.complete(accumulatedContent);
          }
        },
        cancelOnError: true,
      );

      final rawResponse = await completer.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          subscription?.cancel();
          return accumulatedContent;
        },
      );

      return _parseSuggestions(rawResponse);
    } catch (e) {
      Log.warning('LLM SmartReply generation failed: $e');
      return [];
    }
  }

  Future<String?> generateUserMessage({
    required ChatService chatService,
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
  }) async {
    if (messages.isEmpty) return null;

    return _generateUserMessageViaChat(
      chatService: chatService,
      server: server,
      modelId: modelId,
      messages: messages,
      params: params,
    );
  }

  Future<String?> _generateUserMessageViaChat({
    required ChatService chatService,
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
  }) async {
    final promptMessage = Message(
      id: 'ai-user-response-prompt',
      conversationId: messages.last.conversationId,
      role: MessageRole.user,
      content:
          'Based on the conversation above, write the next user message that a human would naturally send. '
          'Return ONLY the raw message text with no quotes, labels, markdown, or explanation.',
      createdAt: DateTime.now(),
    );

    final suggestionParams = params.copyWith(
      temperature: 0.7,
      maxTokens: 256,
      sendMaxTokens: true,
      reasoningEnabled: params.reasoningEnabled == null ? null : false,
      systemPrompt:
          'You write realistic user messages for chat conversations. Output only the user message text.',
    );

    try {
      final completer = Completer<String>();
      var accumulatedContent = '';

      final stream = chatService.sendMessage(
        server: server,
        modelId: modelId,
        messages: [...messages, promptMessage],
        params: suggestionParams,
      );

      StreamSubscription? subscription;
      subscription = stream.listen(
        (response) {
          if (response.type == ChatResponseType.message &&
              response.content != null) {
            accumulatedContent += response.content!;
          } else if (response.type == ChatResponseType.toolCall) {
            // A model ignored "do not call any tools"; discard any preamble
            // text emitted before the call instead of turning it into a chip.
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.complete('');
            }
          } else if (response.type == ChatResponseType.done) {
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.complete(accumulatedContent);
            }
          } else if (response.type == ChatResponseType.error) {
            subscription?.cancel();
            if (!completer.isCompleted) {
              completer.completeError(response.content ?? 'Unknown error');
            }
          }
        },
        onError: (err) {
          subscription?.cancel();
          if (!completer.isCompleted) completer.completeError(err);
        },
        onDone: () {
          subscription?.cancel();
          if (!completer.isCompleted) completer.complete(accumulatedContent);
        },
        cancelOnError: true,
      );

      final rawResponse = await completer.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          subscription?.cancel();
          return accumulatedContent;
        },
      );

      return _cleanGeneratedUserMessage(rawResponse);
    } catch (e) {
      Log.warning('AI user message generation failed: $e');
      return null;
    }
  }

  String? _cleanGeneratedUserMessage(String? rawResponse) {
    if (rawResponse == null) return null;
    final cleaned = rawResponse.trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('"') && cleaned.endsWith('"')) {
      return cleaned.substring(1, cleaned.length - 1).trim();
    }
    return cleaned;
  }

  static final RegExp _codeFence = RegExp(
    r'^\s*```[\w-]*|```\s*$',
    multiLine: true,
  );

  /// A `[` that opens a JSON array, as opposed to one inside a sentence.
  static final RegExp _arrayStart = RegExp(r'''\[\s*(?=["'{\[\]]|$)''');

  /// A finished JSON string, and the `:` after it when it is an object key.
  static final RegExp _quotedString = RegExp(r'("(?:\\.|[^"\\\n])*")(\s*:)?');

  /// Anything worth showing: a letter or digit in any language, or an emoji.
  static final RegExp _readable = RegExp(r'[\p{L}\p{N}\p{So}]', unicode: true);

  /// Longest suggestion, in characters as the user sees them, that still
  /// reads as a chip. Longer ones are left out rather than cut short.
  static const int maxSuggestionLength = 80;

  List<String> _parseSuggestions(String text) {
    final cleaned = text.replaceAll(_codeFence, '').trim();
    final start = _arrayStart.firstMatch(cleaned)?.start;

    // A reply that is an array is never read line by line: that would offer
    // its brackets and unfinished strings as replies.
    final suggestions = start == null
        ? _parseLines(cleaned)
        : _parseArray(cleaned.substring(start));

    // The same reply twice is one choice, however it is capitalised.
    final seen = <String>{};
    return suggestions
        .map((s) => s.trim())
        .where(_readable.hasMatch)
        .where(_fitsChip)
        .where((s) => seen.add(s.toLowerCase()))
        .take(3)
        .toList();
  }

  /// Whether [suggestion] is whole after a cut to [maxSuggestionLength].
  /// The cut counts characters as the user sees them, so a script that
  /// needs several code units per character is not taken for longer than
  /// it looks.
  static bool _fitsChip(String suggestion) =>
      truncateChars(suggestion, maxSuggestionLength, ellipsis: '') ==
      suggestion;

  /// Reads a JSON array, or the finished strings of a cut off or broken one.
  Iterable<String> _parseArray(String text) {
    try {
      final end = text.lastIndexOf(']');
      final decoded = jsonDecode(text.substring(0, end + 1));
      if (decoded is List) return decoded.map(_replyText).nonNulls;
    } on FormatException {
      // Cut off or malformed: salvage what is complete.
    }

    return _quotedString
        .allMatches(text)
        .where((match) => match[2] == null)
        .map((match) => _unquote(match[1]!));
  }

  String _unquote(String literal) {
    try {
      return jsonDecode(literal) as String;
    } on FormatException {
      // An escape JSON doesn't allow, such as \'.
      return literal.substring(1, literal.length - 1).replaceAll(r"\'", "'");
    }
  }

  /// The text of one array item, or null when it has none.
  String? _replyText(Object? item) {
    if (item is String) return item;
    if (item is num) return '$item';
    if (item is! Map) return null;
    final named = item['text'] ?? item['reply'];
    if (named is String) return named;
    final strings = item.values.whereType<String>();
    return strings.length == 1 ? strings.first : null;
  }

  /// Numbered lists, bullet points, or one reply per line.
  Iterable<String> _parseLines(String text) {
    return text.split('\n').map(_cleanLine);
  }

  String _cleanLine(String line) {
    // Remove numbered list prefixes like "1. ", "2)", etc.
    // Also remove bullet points like "- ", "* "
    final item = line
        .trim()
        .replaceFirst(RegExp(r'^(\d+\.\s*|\d+\)\s*|[-*+]\s*)'), '')
        .replaceFirst(RegExp(r'[\s,]+$'), '')
        .trim();

    // Strip surrounding quotes, or a single stray double quote.
    if (item.length > 1 &&
        ((item.startsWith('"') && item.endsWith('"')) ||
            (item.startsWith("'") && item.endsWith("'")))) {
      return item.substring(1, item.length - 1);
    }
    if ('"'.allMatches(item).length == 1) {
      return item.replaceFirst(RegExp(r'^"|"$'), '');
    }
    return item;
  }

  /// Matches any of [terms] as whole words, so "plan" is not found in
  /// "explanation" or "story" in "history". Plain endings are allowed
  /// ("errors", "crashed").
  static RegExp _anyWord(List<String> terms) => RegExp(
    '\\b(?:${terms.map(RegExp.escape).join('|')})(?:s|es|d|ed|ing)?\\b',
    caseSensitive: false,
  );

  static final RegExp _gratitudeWords = _anyWord([
    'thank you',
    'thanks',
    'great help',
    'solved',
    'goodbye',
    'bye',
    'see you',
  ]);

  /// Code is recognised by its shape, not by words such as "function" or
  /// "class" that are just as common in ordinary writing.
  static final List<Pattern> _codeShapes = [
    '```',
    'std::',
    'package:',
    RegExp(r'\bpublic\s+static\b'),
    RegExp(r'\bfunction\s*\w*\s*\('),
    RegExp(r'\bclass\s+\w+\s*(?:\{|:|\(|<|extends\b|implements\b)'),
    RegExp(r'^\s*import\s+\S+', multiLine: true),
    RegExp(r'^\s*from\s+[\w.]+\s+import\b', multiLine: true),
    RegExp(r'\b(?:const|let|var|final)\s+\w+\s*='),
    RegExp(r'\bdef\s+\w+\s*\('),
    RegExp(r'\bfn\s+\w+\s*[(<]'),
  ];

  /// "problem", "issue", "failed" and "broken" are left out: people use
  /// them about anything, and they turned personal chats into bug reports.
  static final RegExp _debuggingWords = _anyWord([
    'error',
    'exception',
    'crash',
    'bug',
    'debug',
    'debugging',
    'debugged',
    'stacktrace',
    'stack trace',
    'traceback',
  ]);

  static final RegExp _stepWords = _anyWord([
    'step 1',
    'firstly',
    'secondly',
    'finally',
  ]);

  static final RegExp _yesNoWords = _anyWord([
    'do you',
    'can you',
    'is it',
    'are you',
    'would you',
    'should we',
  ]);

  static final RegExp _writingWords = _anyWord([
    'write',
    'writing',
    'essay',
    'poem',
    'story',
    'summarize',
    'draft',
    'paragraph',
    'grammar',
    'article',
    'translation',
    'translate',
  ]);

  static final RegExp _dataWords = _anyWord([
    'data',
    'json',
    'csv',
    'table',
    'chart',
    'database',
    'sql',
    'format',
    'query',
    'analytics',
  ]);

  static final RegExp _planningWords = _anyWord([
    'plan',
    'planned',
    'planning',
    'idea',
    'brainstorm',
    'suggest',
    'suggestion',
    'recommend',
    'recommendation',
    'options',
    'alternatives',
    'strategies',
    'tips',
  ]);

  /// Stock replies picked from the wording of the assistant's message, for
  /// when the model gave no usable suggestions.
  List<String> getFallbackReplies(String content) {
    final cleanContent = content.trim();
    final lowerContent = cleanContent.toLowerCase();

    // 1. Greetings & Welcomes
    if (_greetingPattern.hasMatch(cleanContent)) {
      return [
        'Hello! How are you?',
        'I have a question',
        'Let\'s get started!',
      ];
    }

    // 2. Gratitude & Farewells
    if (_gratitudeWords.hasMatch(cleanContent)) {
      return ['You\'re welcome!', 'Thanks for your help!', 'Have a great day!'];
    }

    // 3. Code & Programming
    if (_codeShapes.any(cleanContent.contains)) {
      return [
        'Explain this code',
        'How can I improve this?',
        'Add error handling',
        'Write tests for this',
      ];
    }

    // 4. Debugging & Errors
    if (_debuggingWords.hasMatch(cleanContent)) {
      return [
        'How do I fix this error?',
        'What causes this issue?',
        'Show me a fix',
        'How to prevent this?',
      ];
    }

    // 5. Lists & Steps
    final hasNumberedList = RegExp(r'\b\d+\.\s').hasMatch(cleanContent);
    final hasBulletList = RegExp(
      r'^[\s]*[-*+]\s',
      multiLine: true,
    ).hasMatch(cleanContent);
    if (hasNumberedList ||
        hasBulletList ||
        _stepWords.hasMatch(cleanContent) ||
        lowerContent.contains('steps:')) {
      return [
        'Can you elaborate on step 1?',
        'What is the next step?',
        'Give me a summary',
        'Can you simplify this?',
      ];
    }

    // 6. Questions asked by the assistant
    if (cleanContent.endsWith('?')) {
      if (_yesNoWords.hasMatch(cleanContent)) {
        return ['Yes, please.', 'No, thank you.', 'Can you explain more?'];
      }
      return [
        'Sure, tell me more.',
        'I\'m not sure, what do you think?',
        'Can you give me an example?',
      ];
    }

    // 7. Writing & Content Creation
    if (_writingWords.hasMatch(cleanContent)) {
      return [
        'Can you make it shorter?',
        'Make it more professional',
        'Can you change the tone?',
        'Check for grammatical errors',
      ];
    }

    // 8. Data & Tables
    if (_dataWords.hasMatch(cleanContent)) {
      return [
        'Format this as a markdown table',
        'Convert this to JSON',
        'How do I query this?',
        'Summarize key insights',
      ];
    }

    // 9. Planning & Ideas
    if (_planningWords.hasMatch(cleanContent)) {
      return [
        'Give me more options',
        'Which one do you recommend?',
        'What are the pros and cons?',
        'Help me choose between them',
      ];
    }

    // 10. Default General suggestions
    return [
      'Tell me more',
      'Give me an example',
      'Can you explain this simpler?',
      'What are the alternatives?',
    ];
  }

  void reset() {
    _inFlightSuggestions.clear();
  }

  void dispose() {
    _inFlightSuggestions.clear();
  }
}
