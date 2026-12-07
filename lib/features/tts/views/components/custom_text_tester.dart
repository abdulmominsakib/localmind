import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Collapsible field to hear the current voice read any text.
class CustomTextTester extends StatefulWidget {
  const CustomTextTester({
    super.key,
    required this.speaking,
    required this.onSpeak,
    required this.onStop,
  });

  final bool speaking;
  final ValueChanged<String> onSpeak;
  final VoidCallback onStop;

  @override
  State<CustomTextTester> createState() => _CustomTextTesterState();
}

class _CustomTextTesterState extends State<CustomTextTester> {
  final _controller = TextEditingController();
  bool _expanded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const ValueKey('customTextToggle'),
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tts_try_your_own_text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                HugeIcon(
                  icon: _expanded
                      ? HugeIcons.strokeRoundedArrowUp01
                      : HugeIcons.strokeRoundedArrowDown01,
                  size: 18,
                  color: muted,
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 4),
          TextField(
            key: const ValueKey('customTextField'),
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: l10n.test_tts_hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ShadButton.outline(
            key: const ValueKey('customTextSpeak'),
            onPressed: widget.speaking
                ? widget.onStop
                : () => widget.onSpeak(_controller.text),
            leading: HugeIcon(
              icon: widget.speaking
                  ? HugeIcons.strokeRoundedStop
                  : HugeIcons.strokeRoundedVolumeHigh,
              size: 18,
              color: theme.colorScheme.onSurface,
            ),
            child: Text(widget.speaking ? l10n.stop : l10n.test_speak_button),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
