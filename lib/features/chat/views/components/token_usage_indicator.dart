import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Context usage at which the indicator starts showing, unless the user has
/// chosen to always see it.
const _visibleFromRatio = 0.5;

/// The ring's diameter: the size of the microphone icon beside it.
const double _ringSize = 22;

/// The area that opens the usage sheet, as tall as the composer's buttons.
const double _tapTargetSize = 36;

class TokenUsageIndicator extends ConsumerWidget {
  const TokenUsageIndicator({super.key, required this.totalTokenCount});

  final int totalTokenCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // LM Studio's native chat API accepts context_length per request. Use the
    // configured per-chat value here so the indicator reflects the request the
    // app will actually send instead of a stale load-time model value.
    final contextLength = ref.watch(
      chatParamsProvider.select((params) => params.contextLength),
    );

    // totalTokenCount only updates once a response finishes (it's the real
    // server-reported count), so while one is streaming in, grow the ring
    // with a rough chars-per-token estimate of the in-progress reply —
    // corrected back to the exact figure the moment the stream ends.
    final isStreaming = ref.watch(chatProvider.select((s) => s.isStreaming));
    final streamingLength = ref.watch(
      chatProvider.select((s) => s.streamingMessage?.content.length ?? 0),
    );
    final estimatedTokenCount = isStreaming
        ? totalTokenCount + (streamingLength / 4).round()
        : totalTokenCount;

    final ratio = contextLength > 0
        ? (estimatedTokenCount / contextLength).clamp(0.0, 1.0)
        : 0.0;
    // Only worth the space in the composer once the context is filling up,
    // unless the user asked to always see it. With a large context the ring
    // would otherwise stay hidden for the whole chat.
    final alwaysShow = ref.watch(
      settingsProvider.select((s) => s.alwaysShowContextUsage),
    );
    final visible = alwaysShow ? contextLength > 0 : ratio >= _visibleFromRatio;
    if (!visible) return const SizedBox.shrink();
    final ringColor = ratio >= 0.9 ? Colors.red : theme.colorScheme.primary;
    final l10n = AppLocalizations.of(context)!;

    // The ring alone, drawn as large as the icons of the buttons beside it:
    // how full it is says enough at a glance, and a tap gives the numbers.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showTokenUsageSheet(context, contextLength, ratio),
      child: SizedBox(
        width: _tapTargetSize,
        height: _tapTargetSize,
        child: Center(
          child: SizedBox(
            width: _ringSize,
            height: _ringSize,
            child: CircularProgressIndicator(
              value: ratio,
              strokeWidth: 2,
              strokeCap: StrokeCap.round,
              backgroundColor: (isDark ? Colors.white : Colors.black)
                  .withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
              semanticsLabel: l10n.token_usage_title,
              semanticsValue: '${(ratio * 100).round()}%',
            ),
          ),
        ),
      ),
    );
  }

  void _showTokenUsageSheet(
    BuildContext context,
    int contextLength,
    double ratio,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        final sheetTheme = Theme.of(ctx);
        final isDark = sheetTheme.brightness == Brightness.dark;
        final muted = isDark
            ? AppColors.darkMutedText
            : AppColors.lightMutedText;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.token_usage_title,
                  style: sheetTheme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _usageRow(l10n.total_tokens_label, '$totalTokenCount', muted),
                _usageRow(l10n.context_length, '$contextLength', muted),
                _usageRow(
                  l10n.usage_percent_label,
                  '${(ratio * 100).toStringAsFixed(1)}%',
                  muted,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _usageRow(String label, String value, Color muted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: muted)),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
