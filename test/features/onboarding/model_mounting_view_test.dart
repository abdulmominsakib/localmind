import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/onboarding/views/components/model_mounting_view.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget _app(String language, MountPhase phase, {double textScale = 1}) =>
    ShadTheme(
      data: AppTheme.lightShadTheme,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: ModelMountingView(
            modelName: 'Qwen 2.5 1.5B Instruct',
            phase: phase,
            onTryChatting: () {},
            onUnload: () {},
          ),
        ),
      ),
    );

void main() {
  for (final size in const [Size(320, 568), Size(700, 320)]) {
    for (final language in ['en', 'de', 'bn', 'ar']) {
      testWidgets('fits $size in $language with large text in every phase', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final phase in MountPhase.values) {
          await tester.pumpWidget(_app(language, phase, textScale: 1.3));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
          // The title and the choice stay on screen; only the text scrolls.
          final title = tester.getRect(
            find.textContaining('Qwen 2.5 1.5B Instruct').first,
          );
          expect(
            title.bottom,
            lessThanOrEqualTo(tester.getRect(find.byType(ShadButton)).top),
          );
          for (final button in [ShadButton, TextButton]) {
            final rect = tester.getRect(find.byType(button));
            expect(rect.top, greaterThanOrEqualTo(0));
            expect(rect.bottom, lessThanOrEqualTo(size.height));
          }
        }
      });
    }
  }

  for (final size in const [Size(412, 915), Size(375, 667), Size(360, 640)]) {
    testWidgets('holds its height when loading finishes at $size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final heights = <double>[];
      for (final phase in [MountPhase.mounting, MountPhase.ready]) {
        await tester.pumpWidget(_app('en', phase));
        await tester.pump(const Duration(seconds: 1));
        heights.add(tester.getSize(find.byType(SingleChildScrollView)).height);
      }
      expect(heights[1], heights[0]);
    });
  }
}
