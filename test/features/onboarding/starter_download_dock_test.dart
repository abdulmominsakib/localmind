import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/onboarding/views/components/starter_model_card.dart';
import 'package:localmind/l10n/app_localizations.dart';

Future<void> _pumpDock(
  WidgetTester tester,
  String locale, {
  String? speed,
  String? eta,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: StarterDownloadDock(
              name: 'Qwen 3 0.6B',
              size: '586 MB',
              progress: 0.4,
              speedLabel: speed,
              etaLabel: eta,
              onCancel: () {},
              onBrowseAll: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in ['en', 'de', 'bn', 'pt', 'it', 'ar']) {
    testWidgets('dock fits a small phone in $locale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpDock(tester, locale);
      expect(tester.takeException(), isNull);
      final emptyHeight = tester.getSize(find.byType(StarterDownloadDock));

      await _pumpDock(tester, locale, speed: '2.4 MB/s', eta: 'ETA 3 min');
      expect(tester.takeException(), isNull);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.getSize(find.byType(StarterDownloadDock)), emptyHeight);

      final meta = find.textContaining('2.4 MB/s');
      final buttons = find.byType(TextButton);
      expect(buttons, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final rect = tester.getRect(buttons.at(i));
        expect(rect.height, greaterThanOrEqualTo(40));
        expect(rect.top, greaterThanOrEqualTo(tester.getRect(meta).bottom));
      }
    });
  }
}
