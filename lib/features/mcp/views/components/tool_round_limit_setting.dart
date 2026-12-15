import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../settings/data/models/app_settings.dart';

/// How many rounds of tool calls one reply may run, as a number the user
/// types. Saved when the field is submitted, loses focus, or is disposed.
class ToolRoundLimitSetting extends ConsumerStatefulWidget {
  const ToolRoundLimitSetting({super.key});

  @override
  ConsumerState<ToolRoundLimitSetting> createState() =>
      _ToolRoundLimitSettingState();
}

class _ToolRoundLimitSettingState extends ConsumerState<ToolRoundLimitSetting> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late SettingsNotifier _settingsNotifier;

  @override
  void initState() {
    super.initState();
    _settingsNotifier = ref.read(settingsProvider.notifier);
    _controller = TextEditingController(
      text: '${ref.read(settingsProvider).maxToolRounds}',
    );
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    _savePendingOnDispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // Most people leave the field by tapping elsewhere, which does not
    // submit it.
    if (!_focusNode.hasFocus) _save();
  }

  int _resolvedRounds(int current) {
    final text = _controller.text.trim();
    final isDigitsOnly = text.isNotEmpty && RegExp(r'^\d+$').hasMatch(text);
    // An all-digits string too long for an int is still a number above the
    // limit; any other non-numeric text leaves the current limit alone.
    final typed = int.tryParse(text) ?? (isDigitsOnly ? double.infinity : null);
    return AppSettings.toolRoundsFrom(typed) ?? current;
  }

  void _savePendingOnDispose() {
    final current = _settingsNotifier.state.maxToolRounds;
    final rounds = _resolvedRounds(current);
    if (rounds == current) return;
    // Mutating a watched provider synchronously during tree teardown throws if
    // another active widget listens to it; defer to a microtask.
    final notifier = _settingsNotifier;
    Future.microtask(() => notifier.setMaxToolRounds(rounds));
  }

  void _save() {
    if (!mounted) return;
    final current = ref.read(settingsProvider).maxToolRounds;
    final rounds = _resolvedRounds(current);
    if (rounds != current) {
      final notifier = ref.read(settingsProvider.notifier);
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        Future.microtask(() => notifier.setMaxToolRounds(rounds));
      } else {
        notifier.setMaxToolRounds(rounds);
      }
    }
    // Show what was saved: the field may hold more than the limit allows.
    if (_controller.text != '$rounds') _controller.text = '$rounds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    _settingsNotifier = ref.read(settingsProvider.notifier);

    ref.listen(settingsProvider.select((s) => s.maxToolRounds), (_, rounds) {
      if (!_focusNode.hasFocus) _controller.text = '$rounds';
    });

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.mcp_tool_round_limit,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.mcp_tool_round_limit_desc(
                    AppSettings.maxToolRoundsLimit,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 88,
            child: ShadInput(
              key: const ValueKey('mcp_tool_round_limit'),
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _save(),
            ),
          ),
        ],
      ),
    );
  }
}
