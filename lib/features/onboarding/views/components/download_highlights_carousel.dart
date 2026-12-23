import 'dart:async';

import 'package:cue/cue.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'ascii_tour_background.dart';

class _HighlightSlide {
  const _HighlightSlide({required this.title, required this.description});

  final String title;
  final String description;
}

/// Full-screen swipeable showcase of LocalMind capabilities displayed while
/// the first on-device model is downloading, over animated ASCII art.
///
/// The slide order matches `AsciiScene`.
class DownloadHighlightsCarousel extends StatefulWidget {
  const DownloadHighlightsCarousel({super.key});

  @override
  State<DownloadHighlightsCarousel> createState() =>
      _DownloadHighlightsCarouselState();
}

class _DownloadHighlightsCarouselState
    extends State<DownloadHighlightsCarousel> {
  static const _autoAdvanceInterval = Duration(seconds: 5);
  static const _resumeDelay = Duration(seconds: 12);
  static const _slideCount = 5;

  /// Far enough from zero to swipe backwards as long as anyone would.
  static const _initialPage = _slideCount * 1000;

  final _pageController = PageController(initialPage: _initialPage);
  Timer? _autoAdvanceTimer;
  int _page = _initialPage;
  bool _dragging = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = null;
    } else if (_autoAdvanceTimer == null && !_dragging) {
      _scheduleAdvance(_autoAdvanceInterval);
    }
  }

  void _scheduleAdvance(Duration delay) {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
    if (_reduceMotion) return;
    _autoAdvanceTimer = Timer(delay, () {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.animateToPage(
        _page + 1,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
      _scheduleAdvance(_autoAdvanceInterval);
    });
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _dragging = true;
      _autoAdvanceTimer?.cancel();
      _autoAdvanceTimer = null;
    } else if (notification is ScrollEndNotification && _dragging) {
      _dragging = false;
      _scheduleAdvance(_resumeDelay);
    }
    return false;
  }

  /// Goes to the nearest page showing `slide`.
  void _goToSlide(int slide) {
    final offset =
        (slide - _page % _slideCount + _slideCount + 2) % _slideCount - 2;
    final target = _page + offset;
    _scheduleAdvance(_resumeDelay);
    if (_reduceMotion) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<_HighlightSlide> _slides(AppLocalizations l10n) => [
    _HighlightSlide(
      title: l10n.setup_highlight_offline_title,
      description: l10n.setup_highlight_offline_desc,
    ),
    _HighlightSlide(
      title: l10n.setup_highlight_servers_title,
      description: l10n.setup_highlight_servers_desc,
    ),
    _HighlightSlide(
      title: l10n.setup_highlight_multimodal_title,
      description: l10n.setup_highlight_multimodal_desc,
    ),
    _HighlightSlide(
      title: l10n.setup_highlight_tools_title,
      description: l10n.setup_highlight_tools_desc,
    ),
    _HighlightSlide(
      title: l10n.setup_highlight_background_title,
      description: l10n.setup_highlight_background_desc,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final slides = _slides(AppLocalizations.of(context)!);
    // Dots, plus a one-line title over a two-line description. Fixed for all
    // slides so the figures hold their place while swiping.
    final textInset = 66 + MediaQuery.textScalerOf(context).scale(100);

    return Cue.onMount(
      motion: .smooth(),
      child: Actor(
        acts: [.fadeIn()],
        child: Stack(
          fit: StackFit.expand,
          children: [
            AsciiTourBackground(
              controller: _pageController,
              textInset: textInset,
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _TextScrim(height: textInset + 48),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (page) => setState(() => _page = page),
                        itemBuilder: (context, page) => _HighlightSlideView(
                          slide: slides[page % slides.length],
                        ),
                      ),
                    ),
                  ),
                  _HighlightDots(
                    labels: [for (final slide in slides) slide.title],
                    selected: _page % slides.length,
                    onSelected: _goToSlide,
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

/// Keeps the slide text readable over the figures.
class _TextScrim extends StatelessWidget {
  const _TextScrim({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              background.withValues(alpha: 0),
              background.withValues(alpha: 0.78),
              background.withValues(alpha: 0.9),
            ],
            stops: const [0, 0.3, 1],
          ),
        ),
        child: SizedBox(width: double.infinity, height: height),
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

    // Text sits low on the page, below the figure, and scrolls when short.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 12, 32, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HighlightDots extends StatelessWidget {
  const _HighlightDots({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < labels.length; i++)
            _HighlightDot(
              label: labels[i],
              selected: i == selected,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _HighlightDot extends StatelessWidget {
  const _HighlightDot({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 40,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: selected ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: selected
                    ? colors.primary
                    : colors.primary.withValues(alpha: isDark ? 0.24 : 0.18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
