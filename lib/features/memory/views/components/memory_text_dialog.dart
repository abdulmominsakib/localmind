import 'package:flutter/material.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Asks for a piece of memory text. Returns null when cancelled.
Future<String?> showMemoryTextDialog(
  BuildContext context, {
  required String title,
  required String hint,
  String initialText = '',
  int minLines = 1,
  int maxLines = 4,
}) {
  return showDialog<String?>(
    context: context,
    builder: (_) => MemoryTextDialog(
      title: title,
      hint: hint,
      initialText: initialText,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}

class MemoryTextDialog extends StatefulWidget {
  const MemoryTextDialog({
    super.key,
    required this.title,
    required this.hint,
    this.initialText = '',
    this.minLines = 1,
    this.maxLines = 4,
  });

  final String title;
  final String hint;
  final String initialText;
  final int minLines;
  final int maxLines;

  @override
  State<MemoryTextDialog> createState() => _MemoryTextDialogState();
}

class _MemoryTextDialogState extends State<MemoryTextDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('memory_text_field'),
        controller: _controller,
        autofocus: true,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: widget.hint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('memory_text_save'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
