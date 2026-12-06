import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/generated_image_files.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/data/image_generation_service.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/providers/picture_tag_providers.dart';
import 'package:localmind/features/chat/utils/picture_tags.dart';
import 'package:localmind/features/chat/views/components/image_preview_dialog.dart';
import 'package:localmind/l10n/app_localizations.dart';

import 'chat_error_display.dart';
import 'markdown/themed_gpt_markdown.dart';

/// An assistant reply with its `[picture]` tags drawn in place: the text
/// around each tag renders as markdown, and each tag becomes its image, a
/// "drawing" placeholder, or a short note on why it has no image.
class PictureTagContent extends StatelessWidget {
  const PictureTagContent({
    super.key,
    required this.message,
    required this.content,
    required this.isDark,
    this.streaming = false,
  });

  final Message message;

  /// The text to show, which while streaming trails [message.content].
  final String content;
  final bool isDark;
  final bool streaming;

  @override
  Widget build(BuildContext context) {
    final parts = splitPictureTags(content, streaming: streaming);
    final images = <int, String>{};
    for (final path in message.attachmentPaths ?? const <String>[]) {
      final index = GeneratedImageFiles.pictureIndexOf(path, message.id);
      if (index != null) images[index] = path;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final part in parts)
          switch (part) {
            PictureTagText(:final text) when text.trim().isEmpty =>
              const SizedBox.shrink(),
            PictureTagText(:final text) => MarkdownBodyContent(
              content: text,
              isDark: isDark,
              selectable: !streaming,
            ),
            PictureTagSlot(:final tag) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: tag == null
                  ? const PictureTagPlaceholder()
                  : PictureTagSlotView(
                      messageId: message.id,
                      tag: tag,
                      imagePath: images[tag.index],
                      streaming: streaming,
                    ),
            ),
          },
      ],
    );
  }
}

/// One picture tag: its image once drawn, otherwise its current state.
class PictureTagSlotView extends ConsumerWidget {
  const PictureTagSlotView({
    super.key,
    required this.messageId,
    required this.tag,
    required this.imagePath,
    this.streaming = false,
  });

  final String messageId;
  final PictureTag tag;
  final String? imagePath;
  final bool streaming;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final path = imagePath;
    if (path != null) return PictureTagImage(path: path, prompt: tag.prompt);
    if (streaming) return const PictureTagPlaceholder();

    final settings = ref.watch(settingsProvider);
    if (!settings.pictureTagsEnabled || !tag.isDrawn) {
      return PictureTagCaption(prompt: tag.prompt);
    }
    final status = ref.watch(
      pictureTagStatusProvider.select((all) => all[messageId]?[tag.index]),
    );
    void retry() =>
        ref.read(chatProvider.notifier).redrawPictureTags(messageId);
    final failure = ImageGenerationFailure.fromCode(status?.failureCode);

    return switch (status?.state) {
      PictureTagState.drawing => const PictureTagPlaceholder(),
      PictureTagState.temporary => PictureTagNote(
        prompt: tag.prompt,
        message: l10n.image_generation_temporary,
      ),
      PictureTagState.noModel => PictureTagNote(
        prompt: tag.prompt,
        message: l10n.picture_tag_no_model,
      ),
      _ when settings.pictureTagModelId.isEmpty => PictureTagNote(
        prompt: tag.prompt,
        message: l10n.picture_tag_no_model,
      ),
      PictureTagState.failed => PictureTagNote(
        prompt: tag.prompt,
        message: failure == null
            ? l10n.picture_tag_failed
            : imageGenerationFailureMessage(l10n, failure),
        onRetry: retry,
      ),
      null => PictureTagNote(
        prompt: tag.prompt,
        message: l10n.picture_tag_failed,
        onRetry: retry,
      ),
    };
  }
}

/// A drawn picture. Tapping it opens the full-size preview.
class PictureTagImage extends StatelessWidget {
  const PictureTagImage({super.key, required this.path, required this.prompt});

  final String path;
  final String prompt;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: prompt,
      child: GestureDetector(
        key: ValueKey('picture_tag_image_$path'),
        onTap: () => showImagePreview(context, path),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360, maxHeight: 360),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(path),
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  PictureTagCaption(prompt: prompt),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown while a picture is being written or drawn.
class PictureTagPlaceholder extends StatelessWidget {
  const PictureTagPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    return Container(
      key: const ValueKey('picture_tag_placeholder'),
      width: 240,
      height: 160,
      decoration: BoxDecoration(
        color: muted.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: muted.withValues(alpha: 0.18)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: muted),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.picture_tag_drawing,
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ],
      ),
    );
  }
}

/// A picture tag shown as its description, when picture tags are off or the
/// reply has more tags than are drawn.
class PictureTagCaption extends StatelessWidget {
  const PictureTagCaption({super.key, required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedImage02,
            size: 16,
            color: muted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            prompt,
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// A picture tag with no image: its description, why, and a retry when one
/// can help.
class PictureTagNote extends StatelessWidget {
  const PictureTagNote({
    super.key,
    required this.prompt,
    required this.message,
    this.onRetry,
  });

  final String prompt;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    return Container(
      key: const ValueKey('picture_tag_note'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: muted.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: muted.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PictureTagCaption(prompt: prompt),
          const SizedBox(height: 6),
          Text(message, style: TextStyle(fontSize: 13, color: muted)),
          if (onRetry != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('picture_tag_retry'),
                onPressed: onRetry,
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedRefresh,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                label: Text(l10n.retry),
              ),
            ),
        ],
      ),
    );
  }
}
