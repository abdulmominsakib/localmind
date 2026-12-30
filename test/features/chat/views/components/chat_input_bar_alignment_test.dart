import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/services/app_haptics.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/views/components/chat_input_bar.dart';
import 'package:localmind/features/chat/views/components/token_usage_indicator.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/os_widget/providers/os_widget_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/stt/providers/stt_providers.dart';
import 'package:localmind/features/tts/providers/tts_providers.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart';

class _FixedChatNotifier extends ChatNotifier {
  _FixedChatNotifier(this._fixedState);
  final ChatState _fixedState;

  @override
  ChatState build() => _fixedState;
}

class _MockSettingsNotifier extends SettingsNotifier {
  _MockSettingsNotifier(this._settings);
  final AppSettings _settings;

  @override
  AppSettings build() => _settings;
}

class _NoActiveConversation extends conv.ActiveConversationNotifier {
  @override
  Conversation? build() => null;
}

class _NoActiveConversationId extends conv.ActiveConversationIdNotifier {
  @override
  String? build() => null;
}

class _EmptyConversations extends conv.ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => [];
}

class _StubTtsNotifier extends TtsNotifier {
  @override
  TtsState build() => const TtsState();
}

class _StubSttNotifier extends SttNotifier {
  _StubSttNotifier() : super(speechFactory: SpeechToText.new);

  @override
  SttState build() => const SttState(isAvailable: false);
}

class _StubVoiceModeNotifier extends VoiceModeNotifier {
  @override
  VoiceModeState build() => VoiceModeState();
}

class _ConnectedStatus extends ConnectionStatusNotifier {
  @override
  ConnectionStatus build() => ConnectionStatus.connected;
}

class _ActiveServer extends ActiveServerNotifier {
  @override
  Server? build() => null;
}

class _Servers extends ServersNotifier {
  @override
  Future<List<Server>> build() async => const [];
}

class _SelectedModel extends SelectedModelNotifier {
  @override
  ModelInfo? build() => null;
}

class _ReasoningConfig extends ChatReasoningConfigNotifier {
  @override
  ChatReasoningConfig build() => const ChatReasoningConfig();
}

class _Streaming extends IsStreamingNotifier {
  @override
  bool build() => false;
}

class _ActiveGens extends ActiveGenerationsNotifier {
  @override
  Map<String, ActiveGeneration> build() => const {};
}

class _PendingPrompt extends WidgetPendingPromptNotifier {
  @override
  String? build() => null;
}

class _OnDeviceEngine extends OnDeviceEngineNotifier {
  @override
  OnDeviceEngineState build() =>
      const OnDeviceEngineState(status: OnDeviceEngineStatus.notLoaded);
}

Widget _inputHost({TextDirection textDirection = TextDirection.ltr}) {
  final target = ActiveChatTarget(
    server: Server(
      id: 's1',
      name: 'Server',
      type: ServerType.ollama,
      host: 'localhost',
      port: 11434,
      createdAt: DateTime.utc(2026),
      lastConnectedAt: DateTime.utc(2026),
      status: ConnectionStatus.connected,
    ),
    selectedModel: null,
    effectiveModelId: 'm1',
    modelLabel: 'Model',
  );
  return ProviderScope(
    overrides: [
      chatProvider.overrideWith(() => _FixedChatNotifier(const ChatState())),
      settingsProvider.overrideWith(
        () => _MockSettingsNotifier(AppSettings(alwaysShowContextUsage: true)),
      ),
      chatParamsProvider.overrideWithValue(
        const ChatParameters(
          temperature: 0.7,
          topP: 0.9,
          maxTokens: 2048,
          contextLength: 16384,
        ),
      ),
      conv.activeConversationProvider.overrideWith(_NoActiveConversation.new),
      conv.activeConversationIdProvider.overrideWith(
        () => _NoActiveConversationId(),
      ),
      conv.conversationsProvider.overrideWith(_EmptyConversations.new),
      ttsProvider.overrideWith(_StubTtsNotifier.new),
      sttProvider.overrideWith(_StubSttNotifier.new),
      voiceModeProvider.overrideWith(_StubVoiceModeNotifier.new),
      appHapticsProvider.overrideWith((ref) => AppHaptics(() => false)),
      connectionStatusProvider.overrideWith(_ConnectedStatus.new),
      activeServerProvider.overrideWith(_ActiveServer.new),
      serversProvider.overrideWith(_Servers.new),
      activeChatTargetProvider.overrideWithValue(target),
      selectedModelProvider.overrideWith(_SelectedModel.new),
      chatReasoningConfigProvider.overrideWith(_ReasoningConfig.new),
      isStreamingProvider.overrideWith(_Streaming.new),
      activeGenerationsProvider.overrideWith(_ActiveGens.new),
      widgetPendingPromptProvider.overrideWith(_PendingPrompt.new),
      onDeviceEngineProvider.overrideWith(_OnDeviceEngine.new),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Directionality(
        textDirection: textDirection,
        child: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: ChatInputBar(
              onSend: (_, {attachments}) {},
              onStop: () {},
              totalTokenCount: 4096,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The 36pt box a composer button is laid out in.
Rect _button(WidgetTester tester, String tooltip) {
  final box = find.ancestor(
    of: find.byTooltip(tooltip),
    matching: find.byElementPredicate((element) {
      final box = element.renderObject;
      return box is RenderBox && box.size == const Size(36, 36);
    }),
  );
  return tester.getRect(box.first);
}

/// The composer's rounded box, without the margin around it.
Rect _bar(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(ChatInputBar),
        matching: find.byType(DecoratedBox),
      )
      .first,
);

void main() {
  testWidgets('an empty composer centres its buttons and the context ring on '
      'one line', (tester) async {
    await tester.pumpWidget(_inputHost());
    await tester.pump();

    final bar = _bar(tester);
    final add = _button(tester, 'Add attachment');
    final mic = _button(tester, 'Start listening');
    final voice = _button(tester, 'Voice mode');
    final ring = tester.getRect(
      find.descendant(
        of: find.byType(TokenUsageIndicator),
        matching: find.byType(CircularProgressIndicator),
      ),
    );

    for (final item in [add, mic, voice, ring]) {
      expect(item.center.dy, moreOrLessEquals(bar.center.dy, epsilon: 0.01));
    }
    // The same space left of the first button and right of the last one.
    expect(
      add.left - bar.left,
      moreOrLessEquals(bar.right - voice.right, epsilon: 0.01),
    );
    // Ring, microphone and voice mode are evenly spaced.
    expect(
      mic.center.dx - ring.center.dx,
      moreOrLessEquals(voice.center.dx - mic.center.dx, epsilon: 0.01),
    );
  });

  testWidgets('a composer with text keeps add, microphone and send on one '
      'line', (tester) async {
    await tester.pumpWidget(_inputHost());
    await tester.enterText(find.byType(TextField).first, 'Hello');
    await tester.pump();

    final bar = _bar(tester);
    final add = _button(tester, 'Add attachment');
    final mic = _button(tester, 'Start listening');
    final send = _button(tester, 'Send message');

    for (final item in [add, mic, send]) {
      expect(item.center.dy, moreOrLessEquals(bar.center.dy, epsilon: 0.01));
    }
    expect(
      add.left - bar.left,
      moreOrLessEquals(bar.right - send.right, epsilon: 0.01),
    );
  });

  testWidgets('in RTL, the context ring sits beside the microphone button', (
    tester,
  ) async {
    await tester.pumpWidget(_inputHost(textDirection: TextDirection.rtl));
    await tester.pump();

    final add = _button(tester, 'Add attachment');
    final mic = _button(tester, 'Start listening');
    final voice = _button(tester, 'Voice mode');
    final ring = tester.getRect(
      find.descendant(
        of: find.byType(TokenUsageIndicator),
        matching: find.byType(CircularProgressIndicator),
      ),
    );

    // In RTL the row flows right-to-left: add is rightmost, then the text
    // area with the ring at its end (left), then mic, then voice.
    expect(ring.center.dx, greaterThan(mic.center.dx));
    expect(ring.center.dx, lessThan(add.center.dx));
    expect(
      ring.center.dx - mic.center.dx,
      moreOrLessEquals(mic.center.dx - voice.center.dx, epsilon: 0.01),
    );
  });
}
