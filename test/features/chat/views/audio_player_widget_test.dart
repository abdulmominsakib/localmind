import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/views/components/audio_player_widget.dart';
import 'package:localmind/l10n/app_localizations.dart';

void main() {
  testWidgets('a failing playback shows a snackbar instead of crashing', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    const player = MethodChannel('xyz.luan/audioplayers');
    final mocked = <MethodChannel>[
      player,
      const MethodChannel('xyz.luan/audioplayers.global'),
      const MethodChannel('xyz.luan/audioplayers.global/events'),
    ];
    messenger.setMockMethodCallHandler(player, (call) async {
      if (call.method == 'create') {
        final id = (call.arguments as Map)['playerId'];
        final events = MethodChannel('xyz.luan/audioplayers/events/$id');
        mocked.add(events);
        messenger.setMockMethodCallHandler(events, (_) async => null);
        return null;
      }
      // The source never reports `prepared`, like an unreachable URL while
      // offline: audioplayers gives up with a TimeoutException.
      return null;
    });
    messenger.setMockMethodCallHandler(mocked[1], (_) async => null);
    messenger.setMockMethodCallHandler(mocked[2], (_) async => null);
    addTearDown(() {
      for (final channel in mocked) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AudioPlayerWidget(source: 'https://example.invalid/a.mp3'),
        ),
      ),
    );

    // play() times out; the widget must report it instead of
    // leaking the error to the zone (which would trigger the crash screen).
    await tester.tap(find.byType(IconButton));
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
