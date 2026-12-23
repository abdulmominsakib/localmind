import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/onboarding/views/components/ascii_tour_background.dart';
import 'package:localmind/features/onboarding/views/components/download_highlights_carousel.dart';
import 'package:localmind/l10n/app_localizations.dart';

const _titles = [
  'Private & offline',
  'Desktop or cloud anytime',
  'Voice, images & documents',
  'Personas, memory & tools',
  'Continues in the background',
];

Future<void> _pump(
  WidgetTester tester, {
  bool reduceMotion = false,
  Size size = const Size(412, 915),
  double? height,
  double textScale = 1,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
          padding: padding,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: height,
            child: const DownloadHighlightsCarousel(),
          ),
        ),
      ),
    ),
  );
}

double _page(WidgetTester tester) =>
    tester.widget<PageView>(find.byType(PageView)).controller!.page!;

/// Runs long enough for a page transition to finish.
Future<void> _transition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('auto-advances through every slide and wraps forwards', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AsciiTourBackground), findsOneWidget);
    final start = _page(tester);

    for (var i = 1; i <= 5; i++) {
      await tester.pump(const Duration(seconds: 5));
      await _transition(tester);
      expect(_page(tester), start + i);
      expect(find.text(_titles[i % 5]), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == _titles[i % 5] &&
              widget.properties.selected == true,
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('auto-advance resumes 12 seconds after a drag', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 1));
    final start = _page(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 900);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_page(tester), start + 1);

    await tester.pump(const Duration(seconds: 8));
    expect(_page(tester), start + 1);
    await tester.pump(const Duration(seconds: 5));
    await _transition(tester);
    expect(_page(tester), start + 2);
  });

  testWidgets('can swipe backwards from the first slide', (tester) async {
    await _pump(tester, reduceMotion: true);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text(_titles.last), findsOneWidget);
  });

  testWidgets('dots are labelled, large enough and take the short way', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, reduceMotion: true);
    await tester.pumpAndSettle();
    final start = _page(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel(_titles.first).last),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    final last = find.bySemanticsLabel(_titles.last);
    expect(tester.getSize(last).width, greaterThanOrEqualTo(24));
    expect(tester.getSize(last).height, greaterThanOrEqualTo(40));

    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(_page(tester), start - 1);
    expect(find.text(_titles.last), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reduced motion settles and does not advance', (tester) async {
    await _pump(tester, reduceMotion: true);
    await tester.pumpAndSettle();
    final start = _page(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(_page(tester), start);
  });

  for (final (name, size, height) in [
    ('small phone', const Size(320, 568), null),
    ('landscape', const Size(700, 320), null),
    ('squeezed above a dock', const Size(320, 568), 160.0),
  ]) {
    testWidgets('does not overflow on a $name with large text', (tester) async {
      await _pump(
        tester,
        size: size,
        height: height,
        textScale: 1.3,
        padding: const EdgeInsets.only(top: 80, left: 24, right: 24),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 5));
        await _transition(tester);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
