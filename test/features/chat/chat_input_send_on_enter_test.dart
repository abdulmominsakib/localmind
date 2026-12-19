import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/views/components/chat_input_bar.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/tts/providers/tts_providers.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<List<String>> pumpBar(
    WidgetTester tester, {
    required bool sendOnEnter,
  }) async {
    SharedPreferences.setMockInitialValues({
      'appSettings': AppSettings(sendOnEnter: sendOnEnter).toJson(),
    });
    final prefs = await SharedPreferences.getInstance();
    final sent = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          chatProvider.overrideWith(_StubChatNotifier.new),
          activeServerProvider.overrideWith(_StubActiveServerNotifier.new),
          serversProvider.overrideWith(_StubServersNotifier.new),
          ttsProvider.overrideWith(_StubTtsNotifier.new),
          activeChatTargetProvider.overrideWithValue(
            ActiveChatTarget(
              server: _server,
              selectedModel: null,
              effectiveModelId: 'test-model',
              modelLabel: 'Test',
            ),
          ),
        ],
        child: ShadTheme(
          data: AppTheme.lightShadTheme,
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ChatInputBar(
                onSend: (text, {List<File>? attachments}) => sent.add(text),
                onStop: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('chat_input')), 'hello');
    await tester.pump();
    return sent;
  }

  testWidgets('Enter sends the draft when Send on Enter is on', (tester) async {
    final sent = await pumpBar(tester, sendOnEnter: true);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sent, ['hello']);
  });

  testWidgets('large pastes stay editable and send every page', (tester) async {
    final sent = await pumpBar(tester, sendOnEnter: true);
    final field = find.byKey(const ValueKey('chat_input'));
    final prefix = 'x' * 8191;
    await tester.enterText(field, '$prefix🌍after');
    await tester.pump();
    final controller = tester.widget<TextField>(field).controller!;
    expect(controller.text, '🌍after');
    await tester.tap(find.byTooltip('Previous page'));
    await tester.pump();
    expect(controller.text, prefix);
    await tester.enterText(field, 'before');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(sent, ['before🌍after']);
    expect(controller.text, isEmpty);
    expect(find.byTooltip('Next page'), findsNothing);
  });

  testWidgets('Shift+Enter does not send when Send on Enter is on', (
    tester,
  ) async {
    final sent = await pumpBar(tester, sendOnEnter: true);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(sent, isEmpty);
  });

  testWidgets('Enter does not send when Send on Enter is off', (tester) async {
    final sent = await pumpBar(tester, sendOnEnter: false);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sent, isEmpty);
  });

  test('IME composition keeps Enter for the input method', () {
    const event = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.enter,
      logicalKey: LogicalKeyboardKey.enter,
      timeStamp: Duration.zero,
    );
    expect(
      isSendOnEnterKey(
        event: event,
        sendOnEnter: true,
        isShiftPressed: false,
        isComposing: true,
      ),
      isFalse,
    );
    expect(
      isSendOnEnterKey(
        event: event,
        sendOnEnter: true,
        isShiftPressed: false,
        isComposing: false,
      ),
      isTrue,
    );
  });
}

final _server = Server(
  id: 'srv',
  name: 'Test',
  type: ServerType.ollama,
  host: 'localhost',
  port: 11434,
  createdAt: DateTime(2026),
  lastConnectedAt: DateTime(2026),
);

class _StubChatNotifier extends ChatNotifier {
  @override
  ChatState build() => const ChatState();
}

class _StubActiveServerNotifier extends ActiveServerNotifier {
  @override
  Server? build() => _server;
}

class _StubServersNotifier extends ServersNotifier {
  @override
  Future<List<Server>> build() async => [_server];
}

class _StubTtsNotifier extends TtsNotifier {
  @override
  TtsState build() => const TtsState();
}
