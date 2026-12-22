import 'package:characters/characters.dart';

/// Cuts [text] to at most [maxChars] user-perceived characters and appends
/// [ellipsis] when something was removed.
///
/// Counting grapheme clusters instead of UTF-16 code units keeps an emoji
/// (surrogate pair, ZWJ sequence, flag) from being split at the cut. A lone
/// surrogate makes Flutter's `Text` throw "string is not well-formed UTF-16".
String truncateChars(
  String text,
  int maxChars, {
  String ellipsis = '...',
  bool trimRight = false,
}) {
  if (text.length <= maxChars) return text;
  final prefix = text.characters.take(maxChars);
  if (prefix.string.length == text.length) return text;
  final cut = trimRight ? prefix.string.trimRight() : prefix.string;
  return '$cut$ellipsis';
}
