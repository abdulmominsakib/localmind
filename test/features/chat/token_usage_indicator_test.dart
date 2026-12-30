import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/views/components/token_usage_indicator.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';

class _TestChatNotifier extends ChatNotifier {
  @override
  ChatState build() => const ChatState();
}

class _FixedSettingsNotifier extends SettingsNotifier {
  _FixedSettingsNotifier(this._settings);
  final AppSettings _settings;

  @override
  AppSettings build() => _settings;
}

Widget _host({
  required int totalTokenCount,
  required int contextLength,
  bool alwaysShow = false,
}) {
  return ProviderScope(
    overrides: [
      chatParamsProvider.overrideWithValue(
        ChatParameters(
          temperature: 0.7,
          topP: 0.9,
          maxTokens: 2048,
          contextLength: contextLength,
        ),
      ),
      chatProvider.overrideWith(_TestChatNotifier.new),
      settingsProvider.overrideWith(
        () => _FixedSettingsNotifier(
          AppSettings(alwaysShowContextUsage: alwaysShow),
        ),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TokenUsageIndicator(totalTokenCount: totalTokenCount),
      ),
    ),
  );
}

CircularProgressIndicator _ring(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator));

void main() {
  testWidgets('uses the configured per-chat context length', (tester) async {
    await tester.pumpWidget(_host(totalTokenCount: 8192, contextLength: 16384));

    expect(_ring(tester).value, 0.5);
    await tester.tap(find.byType(TokenUsageIndicator));
    await tester.pumpAndSettle();

    expect(find.text('16384'), findsOneWidget);
    expect(find.text('50.0%'), findsOneWidget);
  });

  testWidgets('stays hidden under half the context by default', (tester) async {
    await tester.pumpWidget(_host(totalTokenCount: 8000, contextLength: 16384));

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows under half the context when set to always show', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 4096, contextLength: 16384, alwaysShow: true),
    );

    expect(_ring(tester).value, 0.25);
  });

  testWidgets('is the ring alone, the size of the microphone icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 12000, contextLength: 16384, alwaysShow: true),
    );

    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size(22, 22),
    );
    expect(
      find.descendant(
        of: find.byType(TokenUsageIndicator),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
  });

  testWidgets('a tap on the ring gives the numbers of a large context', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 3000, contextLength: 1000000, alwaysShow: true),
    );

    await tester.tap(find.byType(TokenUsageIndicator));
    await tester.pumpAndSettle();

    expect(find.text('3000'), findsOneWidget);
    expect(find.text('1000000'), findsOneWidget);
    expect(find.text('0.3%'), findsOneWidget);
  });

  testWidgets('shows an empty ring in a chat with no messages when set to '
      'always show', (tester) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 0, contextLength: 16384, alwaysShow: true),
    );

    expect(_ring(tester).value, 0);
  });

  testWidgets('uses theme error color when the context is nearly full', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 15000, contextLength: 16384),
    );

    final colorScheme = Theme.of(
      tester.element(find.byType(TokenUsageIndicator)),
    ).colorScheme;
    expect(_ring(tester).valueColor?.value, colorScheme.error);
    expect(_ring(tester).valueColor?.value, AppColors.error);
  });

  testWidgets('exposes a tooltip and button semantics', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _host(totalTokenCount: 4096, contextLength: 16384, alwaysShow: true),
      );

      expect(find.byTooltip('Token Usage'), findsOneWidget);
      final semantics = tester.getSemantics(find.byType(TokenUsageIndicator));
      expect(semantics.label, contains('Token Usage'));
      expect(semantics.value, '25%');
      expect(semantics.flagsCollection.isButton, isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('stays hidden without a context length, even when set to always '
      'show', (tester) async {
    await tester.pumpWidget(
      _host(totalTokenCount: 3000, contextLength: 0, alwaysShow: true),
    );

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  test('always show is off by default and survives a save', () {
    expect(AppSettings().alwaysShowContextUsage, isFalse);
    expect(
      AppSettings.fromMap(const <String, dynamic>{}).alwaysShowContextUsage,
      isFalse,
    );
    expect(
      AppSettings.fromMap(
        AppSettings(alwaysShowContextUsage: true).toMap(),
      ).alwaysShowContextUsage,
      isTrue,
    );
  });
}
