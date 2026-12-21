import 'dart:async';

import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../l10n/app_localizations.dart';

class _HighlightSlide {
  const _HighlightSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final List<List<dynamic>> icon;
  final String title;
  final String description;
}

/// Swipeable showcase of LocalMind capabilities displayed while the first
/// on-device model is downloading.
class DownloadHighlightsCarousel extends StatefulWidget {
  const DownloadHighlightsCarousel({super.key});

  @override
  State<DownloadHighlightsCarousel> createState() =>
      _DownloadHighlightsCarouselState();
}

class _DownloadHighlightsCarouselState
    extends State<DownloadHighlightsCarousel> {
  static const _autoAdvanceInterval = Duration(seconds: 5);
  static const _slideCount = 5;

  late final PageController _pageController;
  Timer? _autoAdvanceTimer;
  int _currentPage = 0;
  bool _pausedByUser = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAutoAdvance();
  }

  void _syncAutoAdvance() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations || _pausedByUser) {
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = null;
      return;
    }
    _autoAdvanceTimer ??= Timer.periodic(_autoAdvanceInterval, (_) {
      if (!mounted || !_pageController.hasClients || _pausedByUser) return;
      final next = (_currentPage + 1) % _slideCount;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _pauseAutoAdvance() {
    if (_pausedByUser) return;
    _pausedByUser = true;
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<_HighlightSlide> _slides(AppLocalizations l10n) => [
    _HighlightSlide(
      icon: HugeIcons.strokeRoundedShield01,
      title: l10n.setup_highlight_offline_title,
      description: l10n.setup_highlight_offline_desc,
    ),
    _HighlightSlide(
      icon: HugeIcons.strokeRoundedCloudServer,
      title: l10n.setup_highlight_servers_title,
      description: l10n.setup_highlight_servers_desc,
    ),
    _HighlightSlide(
      icon: HugeIcons.strokeRoundedAiVoiceGenerator,
      title: l10n.setup_highlight_multimodal_title,
      description: l10n.setup_highlight_multimodal_desc,
    ),
    _HighlightSlide(
      icon: HugeIcons.strokeRoundedSparkles,
      title: l10n.setup_highlight_tools_title,
      description: l10n.setup_highlight_tools_desc,
    ),
    _HighlightSlide(
      icon: HugeIcons.strokeRoundedNotification03,
      title: l10n.setup_highlight_background_title,
      description: l10n.setup_highlight_background_desc,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final slides = _slides(l10n);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final viewportHeight = (132.0 * textScale.clamp(1.0, 1.5)).roundToDouble();

    return Cue.onMount(
      motion: .smooth(),
      child: Actor(
        acts: [.fadeIn(), .slideY(from: 0.08)],
        child: Container(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: colors.surface,
            border: Border.all(
              color: colors.outline.withValues(alpha: isDark ? 0.65 : 0.85),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NotificationListener<ScrollStartNotification>(
                onNotification: (notification) {
                  if (notification.dragDetails != null) {
                    _pauseAutoAdvance();
                  }
                  return false;
                },
                child: SizedBox(
                  height: viewportHeight,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: slides.length,
                    onPageChanged: (index) {
                      if (mounted) setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) =>
                        _HighlightSlideView(slide: slides[index]),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _pauseAutoAdvance();
                        _pageController.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          width: i == _currentPage ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: i == _currentPage
                                ? colors.primary
                                : colors.primary.withValues(
                                    alpha: isDark ? 0.24 : 0.18,
                                  ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightSlideView extends StatelessWidget {
  const _HighlightSlideView({required this.slide});

  final _HighlightSlide slide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: HugeIcon(
                icon: slide.icon,
                size: 20,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slide.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  slide.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
