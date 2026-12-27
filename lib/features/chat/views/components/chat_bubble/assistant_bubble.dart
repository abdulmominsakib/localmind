import 'dart:async';
import 'package:flutter/material.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/views/components/processing_indicator.dart';
import 'package:localmind/features/chat/views/components/awaiting_reply_indicator.dart';
import 'package:localmind/features/chat/views/components/reasoning_widget.dart';
import 'package:localmind/features/chat/views/components/message_action_bar.dart';
import 'package:localmind/features/chat/views/components/message_actions_sheet.dart';
import 'package:localmind/features/chat/views/components/message_variant_navigator.dart';
import 'package:localmind/features/chat/views/components/reply_cost_badge.dart';
import 'markdown/themed_gpt_markdown.dart';
import 'tool_bubble/tool_timeline.dart';
import 'chat_error_display.dart';
import 'thinking_only_notice.dart';
import 'attachment_list.dart';
import 'picture_tag_content.dart';
import 'package:localmind/core/services/generated_image_files.dart';
import '../../../data/image_generation_service.dart';
import '../../../utils/picture_tags.dart';

class AssistantBubble extends StatelessWidget {
  const AssistantBubble({
    super.key,
    required this.message,
    this.onCopy,
    this.onRetry,
    this.onDelete,
    this.onEdit,
    this.onBranch,
    this.onContinue,
    this.onModelTap,
    this.onModelLongPress,
    this.onCycleVariant,
    this.onSave,
    this.onShare,
    this.allMessages = const [],
    this.isStreaming = false,
    this.showReasoning = true,
  });

  final Message message;
  final List<Message> allMessages;
  final VoidCallback? onCopy;
  final VoidCallback? onRetry;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onBranch;
  final VoidCallback? onContinue;
  final void Function(Message message)? onSave;
  final VoidCallback? onShare;
  final VoidCallback? onModelTap;
  final VoidCallback? onModelLongPress;
  final void Function(int direction)? onCycleVariant;
  final bool isStreaming;

  /// False when a list of steps above this bubble already shows the
  /// thinking.
  final bool showReasoning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final attachments = message.attachmentPaths ?? const <String>[];
    final hasPictures = hasPictureTags(message.content);
    // Picture-tag images render in place, so only the rest go at the end.
    final trailingAttachments = hasPictures
        ? [
            for (final path in attachments)
              if (GeneratedImageFiles.pictureIndexOf(path, message.id) == null)
                path,
          ]
        : attachments;
    final imageOnly = message.content.trim().isEmpty && attachments.isNotEmpty;
    final imageError =
        ImageGenerationFailure.fromCode(message.errorMessage) != null;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showReasoning &&
              message.reasoningContent != null &&
              message.reasoningContent!.isNotEmpty)
            ReasoningWidget(
              reasoningContent: message.reasoningContent,
              isStreaming: isStreaming,
              hasMainContent: message.content.trim().isNotEmpty,
            ),
          if (isStreaming && message.content.isEmpty && message.isProcessing)
            const ProcessingIndicator()
          else if (isStreaming && message.content.isEmpty)
            const AwaitingReplyIndicator()
          else if (isStreaming)
            _StreamingContent(message: message, isDark: isDark)
          else if (message.content.isEmpty &&
              !imageOnly &&
              !imageError &&
              (message.reasoningContent?.isEmpty ?? true) &&
              (message.toolEvents?.isEmpty ?? true))
            Text(
              AppLocalizations.of(context)!.no_response,
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: muted,
              ),
            )
          else if (hasPictures)
            PictureTagContent(
              message: message,
              content: message.content,
              isDark: isDark,
            )
          else if (message.content.trim().isNotEmpty)
            MarkdownContent(content: message.content, isDark: isDark)
          else if ((message.reasoningContent?.trim().isNotEmpty ?? false) &&
              !imageOnly &&
              !imageError &&
              message.status != MessageStatus.error &&
              (message.toolEvents?.isEmpty ?? true))
            ThinkingOnlyNotice(hitTokenLimit: message.stopReason == 'length'),
          if (trailingAttachments.isNotEmpty)
            AttachmentList(paths: trailingAttachments, isUser: false),
          if (message.status == MessageStatus.error &&
              message.errorMessage != null &&
              message.errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                ),
                child: ChatErrorDisplay(errorMessage: message.errorMessage!),
              ),
            ),
          if (message.toolEvents != null && message.toolEvents!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ToolTimeline(events: message.toolEvents!),
            ),
          if (isStreaming && message.content.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: _StreamingIndicator(),
            ),
          // Per-reply provider cost (when reported, e.g. OpenRouter) is shown
          // inline alongside the action bar; full generation stats live in the
          // actions sheet ("more").
          if (!isStreaming)
            Builder(
              builder: (context) {
                final actions = MessageActions(
                  content: imageOnly || imageError
                      ? ''
                      : message.content.isEmpty
                      ? AppLocalizations.of(context)!.no_response
                      : stripPictureTags(message.content),
                  messageId: message.id,
                  conversationId: message.conversationId,
                  modelId: message.modelId,
                  createdAt: message.createdAt,
                  tokenCount: message.tokenCount,
                  inputTokenCount: message.inputTokenCount,
                  generationTimeMs: message.generationTimeMs,
                  ttftMs: message.ttftMs,
                  tokensPerSecond: message.tokensPerSecond,
                  stopReason: message.stopReason,
                  costUsd: message.costUsd,
                  onCopy: onCopy,
                  onRetry: onRetry,
                  onDelete: onDelete,
                  onEdit: imageOnly || imageError ? null : onEdit,
                  onBranch: onBranch,
                  onContinue: imageOnly || imageError ? null : onContinue,
                  onSave: imageOnly || imageError || onSave == null
                      ? null
                      : () => onSave!(message),
                  onShare: imageError ? null : onShare,
                  onModelInfo: imageOnly || imageError
                      ? null
                      : onModelLongPress,
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 2,
                      children: [
                        Transform.translate(
                          offset: const Offset(-10, 0),
                          child: MessageActionBar(actions: actions),
                        ),
                        if (message.costUsd != null || onCycleVariant != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (message.costUsd != null)
                                ReplyCostBadge(
                                  costUsd: message.costUsd!,
                                  onTap: () =>
                                      showMessageActionsSheet(context, actions),
                                ),
                              if (onCycleVariant != null)
                                MessageVariantNavigator(
                                  message: message,
                                  allMessages: allMessages,
                                  onCycle: onCycleVariant!,
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _StreamingContent extends StatefulWidget {
  const _StreamingContent({required this.message, required this.isDark});

  final Message message;
  final bool isDark;

  String get content => message.content;

  @override
  State<_StreamingContent> createState() => _StreamingContentState();
}

class _StreamingContentState extends State<_StreamingContent> {
  static const Duration _updateInterval = Duration(milliseconds: 80);
  Timer? _flushTimer;
  String _visibleContent = '';

  @override
  void initState() {
    super.initState();
    _visibleContent = widget.content;
  }

  @override
  void didUpdateWidget(covariant _StreamingContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.content == widget.content) {
      return;
    }

    if (widget.content.length < _visibleContent.length) {
      _flushTimer?.cancel();
      _visibleContent = widget.content;
      return;
    }

    _flushTimer ??= Timer(_updateInterval, () {
      _flushTimer = null;
      if (mounted) {
        setState(() {
          _visibleContent = widget.content;
        });
      }
    });
  }

  @override
  void dispose() {
    _flushTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (hasPictureTags(_visibleContent, streaming: true)) {
      return PictureTagContent(
        message: widget.message,
        content: _visibleContent,
        isDark: widget.isDark,
        streaming: true,
      );
    }
    return MarkdownBodyContent(
      content: _visibleContent,
      isDark: widget.isDark,
      selectable: false,
    );
  }
}

class _StreamingIndicator extends StatefulWidget {
  const _StreamingIndicator();

  @override
  State<_StreamingIndicator> createState() => _StreamingIndicatorState();
}

class _StreamingIndicatorState extends State<_StreamingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1100),
      vsync: this,
    )..repeat();

    _animations = List.generate(3, (index) {
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            index * 0.2,
            0.6 + index * 0.2,
            curve: Curves.easeInOut,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dotColor = isDark
        ? AppColors.darkMutedText
        : AppColors.lightMutedText;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: EdgeInsets.only(right: index == 2 ? 0 : 4),
              child: Transform.translate(
                offset: Offset(0, -2.5 * _animations[index].value),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: dotColor.withValues(
                      alpha: 0.35 + 0.65 * _animations[index].value,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
