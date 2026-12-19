typedef ThinkTagPart = ({String text, bool isReasoning});

/// Splits a leading inline thinking block out of streamed answer text.
///
/// Servers without a reasoning parser — legacy Ollama models, LM Studio or
/// llama.cpp with reasoning extraction off, some OpenAI-compatible hosts —
/// leave the model's reasoning inline in the content. A native reasoning
/// field takes precedence. Only a leading block is parsed, so tags quoted
/// later in an ordinary answer remain ordinary answer text.
class ThinkTagDecoder {
  static const List<({String opening, String closing})> _tagPairs = [
    (opening: '<think>', closing: '</think>'),
    (opening: '<thought>', closing: '</thought>'),
    (opening: '<thinking>', closing: '</thinking>'),
    (opening: '<|channel>thought\n', closing: '<channel|>'),
  ];

  String _pending = '';
  bool _checkedPrefix = false;
  bool _inReasoning = false;
  String? _closingTag;

  List<ThinkTagPart> add(String text, {required bool nativeThinking}) {
    _pending += text;
    if (nativeThinking) {
      _checkedPrefix = true;
      _inReasoning = false;
      _closingTag = null;
      return flush();
    }
    if (!_checkedPrefix) {
      final trimmed = _pending.trimLeft();
      if (trimmed.isEmpty) return [];
      for (final pair in _tagPairs) {
        if (trimmed.startsWith(pair.opening)) {
          _checkedPrefix = true;
          _inReasoning = true;
          _closingTag = pair.closing;
          _pending = trimmed.substring(pair.opening.length);
          break;
        }
      }
      if (!_checkedPrefix) {
        final mayMatch = _tagPairs.any(
          (pair) => pair.opening.startsWith(trimmed),
        );
        if (mayMatch) return [];
        _checkedPrefix = true;
      }
    }
    if (!_inReasoning) return flush();

    final closing = _closingTag!;
    final end = _pending.indexOf(closing);
    if (end >= 0) {
      final reasoning = _pending.substring(0, end);
      final answer = _pending.substring(end + closing.length);
      _pending = '';
      _inReasoning = false;
      _closingTag = null;
      return [
        if (reasoning.isNotEmpty) (text: reasoning, isReasoning: true),
        if (answer.isNotEmpty) (text: answer, isReasoning: false),
      ];
    }
    // Keep only a possible partial closing tag across stream boundaries.
    var keep = 0;
    for (var length = 1; length < closing.length; length++) {
      if (_pending.endsWith(closing.substring(0, length))) keep = length;
    }
    final ready = _pending.substring(0, _pending.length - keep);
    _pending = _pending.substring(_pending.length - keep);
    return [if (ready.isNotEmpty) (text: ready, isReasoning: true)];
  }

  List<ThinkTagPart> flush() {
    final text = _pending;
    _pending = '';
    return [if (text.isNotEmpty) (text: text, isReasoning: _inReasoning)];
  }
}
