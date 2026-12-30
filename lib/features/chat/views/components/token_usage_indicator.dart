import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/app_haptics.dart';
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
    final ringColor = ratio >= 0.9
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final l10n = AppLocalizations.of(context)!;
    final percentLabel = '${(ratio * 100).round()}%';

    void openSheet() {
      ref.read(appHapticsProvider).light();
      _showTokenUsageSheet(context, contextLength, ratio, ringColor);
    }

    // The ring alone, drawn as large as the icons of the buttons beside it:
    // how full it is says enough at a glance, and a tap gives the numbers.
    return Semantics(
      container: true,
      button: true,
      label: l10n.token_usage_title,
      value: percentLabel,
      onTap: openSheet,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.token_usage_title,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: openSheet,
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
                    backgroundColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.12,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                  ),
                ),
              ),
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
    Color ringColor,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => TokenUsageSheet(
        totalTokenCount: totalTokenCount,
        contextLength: contextLength,
        ratio: ratio,
        ringColor: ringColor,
      ),
    );
  }
}

/// Bottom sheet displaying exact token count, context window, and usage bar.
class TokenUsageSheet extends StatelessWidget {
  const TokenUsageSheet({
    super.key,
    required this.totalTokenCount,
    required this.contextLength,
    required this.ratio,
    required this.ringColor,
  });

  final int totalTokenCount;
  final int contextLength;
  final double ratio;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.65);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.token_usage_title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.12,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(ringColor),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TokenUsageMetricRow(
                    label: l10n.total_tokens_label,
                    value: '$totalTokenCount',
                    mutedColor: muted,
                  ),
                  const Divider(height: 1),
                  TokenUsageMetricRow(
                    label: l10n.context_length,
                    value: '$contextLength',
                    mutedColor: muted,
                  ),
                  const Divider(height: 1),
                  TokenUsageMetricRow(
                    label: l10n.usage_percent_label,
                    value: '${(ratio * 100).toStringAsFixed(1)}%',
                    mutedColor: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One label/value row inside [TokenUsageSheet].
class TokenUsageMetricRow extends StatelessWidget {
  const TokenUsageMetricRow({
    super.key,
    required this.label,
    required this.value,
    required this.mutedColor,
  });

  final String label;
  final String value;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: mutedColor)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
