import 'markdown_code_segments.dart';

/// `[picture]a description[/picture]` in a chat reply, drawn by the
/// picture-tag image model once the reply finishes.
class PictureTag {
  const PictureTag({
    required this.index,
    required this.start,
    required this.end,
    required this.prompt,
  });

  /// Position among the reply's picture tags, starting at 0. The generated
  /// file for this tag is named after it, see
  /// `GeneratedImageFiles.pictureIndexOf`.
  final int index;

  /// Offsets of the whole tag, `[picture]` through `[/picture]`, in the reply.
  final int start;
  final int end;

  /// The trimmed description sent to the image model.
  final String prompt;

  /// Whether this tag is drawn. Later tags show as text so one reply cannot
  /// queue an unbounded number of images.
  bool get isDrawn => index < maxDrawnPictureTags;
}

const maxDrawnPictureTags = 3;
const maxPictureTagPromptLength = 1000;

final _tag = RegExp(r'\[picture\]([\s\S]*?)\[/picture\]', caseSensitive: false);
final _open = RegExp(r'\[picture\]', caseSensitive: false);

/// The picture tags in [content], skipping any inside fenced code blocks and
/// any with an empty description.
List<PictureTag> parsePictureTags(String content) {
  if (!content.toLowerCase().contains('[picture]')) return const [];
  final tags = <PictureTag>[];
  var offset = 0;
  for (final segment in splitFencedCode(content)) {
    if (!segment.isCode) {
      for (final match in _tag.allMatches(segment.text)) {
        var prompt = match[1]!.trim();
        if (prompt.isEmpty) continue;
        if (prompt.length > maxPictureTagPromptLength) {
          prompt = prompt.substring(0, maxPictureTagPromptLength);
        }
        tags.add(
          PictureTag(
            index: tags.length,
            start: offset + match.start,
            end: offset + match.end,
            prompt: prompt,
          ),
        );
      }
    }
    offset += segment.text.length;
  }
  return tags;
}

/// A piece of a reply split at its picture tags: either markdown text or one
/// tag.
sealed class PictureTagPart {
  const PictureTagPart();
}

class PictureTagText extends PictureTagPart {
  const PictureTagText(this.text);
  final String text;
}

class PictureTagSlot extends PictureTagPart {
  const PictureTagSlot(this.tag);

  /// Null for a `[picture]` that is still being streamed.
  final PictureTag? tag;
}

/// Splits [content] into text and picture slots, in order. With
/// [streaming], an opened `[picture]` with no closing tag yet becomes a
/// pending slot rather than raw text.
List<PictureTagPart> splitPictureTags(
  String content, {
  bool streaming = false,
}) {
  final tags = parsePictureTags(content);
  final parts = <PictureTagPart>[];
  var cursor = 0;
  for (final tag in tags) {
    if (tag.start > cursor) {
      parts.add(PictureTagText(content.substring(cursor, tag.start)));
    }
    parts.add(PictureTagSlot(tag));
    cursor = tag.end;
  }
  var rest = content.substring(cursor);
  if (streaming) {
    final open = _lastUnclosedOpen(rest);
    if (open != null) {
      if (open > 0) parts.add(PictureTagText(rest.substring(0, open)));
      parts.add(const PictureTagSlot(null));
      rest = '';
    }
  }
  if (rest.isNotEmpty) parts.add(PictureTagText(rest));
  return parts;
}

/// Whether [content] has anything [splitPictureTags] would turn into a slot.
bool hasPictureTags(String content, {bool streaming = false}) =>
    parsePictureTags(content).isNotEmpty ||
    (streaming && _lastUnclosedOpen(content) != null);

int? _lastUnclosedOpen(String text) {
  final opens = _open.allMatches(text).toList();
  if (opens.isEmpty) return null;
  final start = opens.last.start;
  final segments = splitFencedCode(text.substring(0, start + 1));
  // An opener inside a still-open code fence is code, not a tag.
  if (segments.isNotEmpty && segments.last.isCode) return null;
  return start;
}

/// [content] without its picture tags, for copying, sharing and reading
/// aloud. Each tag becomes its description in brackets so nothing the model
/// wrote is lost.
String stripPictureTags(String content) {
  final tags = parsePictureTags(content);
  if (tags.isEmpty) return content;
  final buffer = StringBuffer();
  var cursor = 0;
  for (final tag in tags) {
    buffer
      ..write(content.substring(cursor, tag.start))
      ..write('[${tag.prompt}]');
    cursor = tag.end;
  }
  buffer.write(content.substring(cursor));
  return buffer.toString();
}

/// The system prompt line that tells a chat model it can draw.
const pictureTagInstruction =
    'You can show the user pictures. To add one, write '
    '[picture]a detailed visual description of the image[/picture] on its '
    'own line, where the picture should appear. The description is sent to '
    'an image generator, so describe the subject, setting, style and '
    'lighting instead of referring to the conversation. Use at most '
    '$maxDrawnPictureTags per reply, and only when a picture helps or the '
    'user asks for one.';
