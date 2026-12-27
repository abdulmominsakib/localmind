import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/live_generation.dart';
import '../../providers/chat_providers.dart';
import 'processing_indicator.dart';
import 'typing_indicator.dart';

/// Stands in for a reply that has no text yet. Says so when the wait is an
/// on-device model encoding an image, which can take long enough to look like
/// a hang.
class AwaitingReplyIndicator extends ConsumerWidget {
  const AwaitingReplyIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final processingImage = ref.watch(
      chatProvider.select((s) {
        final live = s.liveGeneration;
        return live != null &&
            live.phase == LiveGenerationPhase.processingPrompt &&
            live.isProcessingImage;
      }),
    );
    if (!processingImage) return const TypingIndicator();
    return ProcessingIndicator(
      label: AppLocalizations.of(context)!.processing_image_label,
    );
  }
}
