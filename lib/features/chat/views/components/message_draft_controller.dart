import 'package:flutter/widgets.dart';

/// RenderEditable shapes the entire value, even with a small maxLines.
/// Keep large pastes in memory and expose just one page to the keyboard.
class MessageDraftController extends TextEditingController {
  MessageDraftController([String initial = '']) {
    draft = initial;
  }

  static const pageSize = 8192;
  final _pages = <String>[''];
  int _page = 0;
  int get page => _page;
  int get pageCount => _pages.length;
  String get draft => pageCount == 1 ? text : _pages.join();
  bool get hasContent => _pages.any((p) => p.trim().isNotEmpty);

  set draft(String text) {
    _pages.clear();
    _pages.add('');
    _page = 0;
    value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  void clear() => draft = '';

  void showPage(int index) {
    if (index < 0 || index >= pageCount || index == page) return;
    _page = index;
    _setPageValue(
      TextEditingValue(
        text: _pages[index],
        selection: const TextSelection.collapsed(offset: 0),
      ),
    );
  }

  void _setPageValue(TextEditingValue next) {
    // A page change can leave both the visible text and selection unchanged.
    if (value == next) {
      notifyListeners();
    } else {
      super.value = next;
    }
  }

  @override
  set value(TextEditingValue next) {
    if (next.text.length <= pageSize || !next.composing.isCollapsed) {
      _pages[_page] = next.text;
      super.value = next;
      return;
    }
    final parts = <String>[];
    var start = 0;
    var cursorPage = 0;
    var cursor = 0;
    final caret = next.selection.isValid
        ? next.selection.extentOffset
        : next.text.length;
    while (start < next.text.length) {
      var end = (start + pageSize).clamp(0, next.text.length);
      if (end < next.text.length &&
          TextPainter.isHighSurrogate(next.text.codeUnitAt(end - 1))) {
        end--;
      }
      if (start <= caret && caret <= end) {
        cursorPage = parts.length;
        cursor = caret - start;
      }
      parts.add(next.text.substring(start, end));
      start = end;
    }
    _pages.replaceRange(_page, _page + 1, parts);
    _page += cursorPage;
    _setPageValue(
      TextEditingValue(
        text: _pages[_page],
        selection: TextSelection.collapsed(offset: cursor),
      ),
    );
  }
}
