import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_grant.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/chat/views/components/chat_settings_sheet.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Server server() => Server(
    id: 'server-1',
    name: 'Server',
    type: ServerType.openAICompatible,
    host: 'localhost',
    port: 8080,
    createdAt: DateTime.utc(2026, 12, 15),
    lastConnectedAt: DateTime.utc(2026, 12, 15),
  );

  Conversation makeConv({int? maxTokens}) => Conversation(
    id: 'conv-1',
    title: 'Chat',
    createdAt: DateTime.utc(2026, 12, 15),
    updatedAt: DateTime.utc(2026, 12, 15),
    maxTokens: maxTokens,
  );

  Future<void> pumpSheet(
    WidgetTester tester, {
    required _FakeConversationsNotifier convNotifier,
    required AppSettings settings,
    ChatMcpConfig? mcpConfig,
    String initialTab = 'parameters',
    Size surfaceSize = const Size(430, 900),
    EdgeInsets viewInsets = EdgeInsets.zero,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          settingsProvider.overrideWith(() => _FakeSettingsNotifier(settings)),
          conversationsProvider.overrideWith(() => convNotifier),
          activeConversationProvider.overrideWith(
            () => _ReactiveActiveConversationNotifier(),
          ),
          activeServerProvider.overrideWith(
            () => _FakeActiveServerNotifier(server()),
          ),
          selectedModelProvider.overrideWith(
            () => _FakeSelectedModelNotifier(
              ModelInfo(
                id: 'model-1',
                name: 'Model 1',
                serverType: ServerType.openAICompatible,
                serverId: 'server-1',
              ),
            ),
          ),
          activeModelContextLengthProvider.overrideWith((ref) => null),
          chatMcpConfigProvider.overrideWith(
            () =>
                _FakeChatMcpConfigNotifier(mcpConfig ?? const ChatMcpConfig()),
          ),
          chatProvider.overrideWith(() => _FakeChatNotifier()),
          activeModelSupportsToolsProvider.overrideWithValue(true),
        ],
        child: ShadTheme(
          data: AppTheme.lightShadTheme,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: MediaQueryData(size: surfaceSize, viewInsets: viewInsets),
              child: Scaffold(body: ChatSettingsSheet(initialTab: initialTab)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('ChatSettingsSheet max tokens input', () {
    testWidgets(
      'syncs text on Reset to defaults, skips unchanged writes, and clamps on submit',
      (tester) async {
        final convNotifier = _FakeConversationsNotifier(
          makeConv(maxTokens: 512),
        );

        await pumpSheet(
          tester,
          convNotifier: convNotifier,
          settings: AppSettings(maxTokens: 2048),
        );

        final inputFinder = find.byKey(const ValueKey('chat_max_tokens'));
        EditableText editableText() => tester.widget<EditableText>(
          find.descendant(of: inputFinder, matching: find.byType(EditableText)),
        );

        expect(editableText().controller.text, '512');

        // Re-entering the same numeric value (e.g. with leading zero) or
        // invalid value ('0', '') must not trigger DB writes.
        await tester.enterText(inputFinder, '0512');
        await tester.pump();
        await tester.enterText(inputFinder, '0');
        await tester.pump();
        await tester.enterText(inputFinder, '');
        await tester.pump();
        expect(convNotifier.updateCalls, 0);

        // Entering an oversized number writes the capped value and snaps text
        // on submit.
        await tester.enterText(inputFinder, '9999999');
        await tester.pumpAndSettle();
        expect(convNotifier.updateCalls, 1);
        expect(convNotifier.lastMaxTokens, AppSettings.maxTokensLimit);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(editableText().controller.text, '${AppSettings.maxTokensLimit}');

        // Tapping "Reset to defaults" updates the controller text back to 2048.
        final l10n = lookupAppLocalizations(const Locale('en'));
        await tester.tap(find.text(l10n.reset_defaults));
        await tester.pumpAndSettle();
        expect(editableText().controller.text, '2048');
      },
    );

    testWidgets('toggling Limit max tokens disables the max tokens input', (
      tester,
    ) async {
      final convNotifier = _FakeConversationsNotifier(makeConv());

      await pumpSheet(
        tester,
        convNotifier: convNotifier,
        settings: AppSettings(maxTokens: 2048, sendMaxTokens: true),
      );

      final inputFinder = find.byKey(const ValueKey('chat_max_tokens'));
      final toggleFinder = find.byKey(
        const ValueKey('chat_max_tokens_limit_toggle'),
      );
      expect(tester.widget<ShadInput>(inputFinder).enabled, isTrue);

      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();

      expect(tester.widget<ShadInput>(inputFinder).enabled, isFalse);
    });
  });

  group('ChatSettingsSheet MCP tab scrolling', () {
    testWidgets(
      'scrolls cleanly without overflow on a small screen with keyboard and auto-approved tools',
      (tester) async {
        final convNotifier = _FakeConversationsNotifier(makeConv());
        final tools = [
          for (var i = 0; i < 6; i++)
            ToolGrant(
              providerType: ToolProviderType.mcp,
              toolName: 'tool_$i',
              serverLabel: 'srv',
            ),
        ];
        final integrations = [
          for (var i = 0; i < 4; i++)
            McpIntegration(
              type: McpIntegrationType.ephemeralMcp,
              serverLabel: 'mcp-$i',
              serverUrl: 'https://example.com/$i',
            ),
        ];

        await pumpSheet(
          tester,
          convNotifier: convNotifier,
          initialTab: 'mcp',
          surfaceSize: const Size(430, 480),
          viewInsets: const EdgeInsets.only(bottom: 200),
          settings: AppSettings(
            mcpEnabled: true,
            conversationAutoApprovedTools: {'conv-1': tools},
          ),
          mcpConfig: ChatMcpConfig(enabled: true, integrations: integrations),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsWidgets);

        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('mcp-0'), findsOneWidget);
      },
    );
  });
}

class _FakeSettingsNotifier extends SettingsNotifier {
  _FakeSettingsNotifier(this._initial);
  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _FakeConversationsNotifier extends ConversationsNotifier {
  _FakeConversationsNotifier(this._conv);
  Conversation _conv;
  int updateCalls = 0;
  int? lastMaxTokens;

  @override
  Future<List<Conversation>> build() async => [_conv];

  @override
  Future<void> updateChatParams(
    String id, {
    double? temperature,
    bool clearTemperature = false,
    double? topP,
    bool clearTopP = false,
    int? maxTokens,
    bool clearMaxTokens = false,
    int? contextLength,
    bool clearContextLength = false,
  }) async {
    updateCalls++;
    lastMaxTokens = maxTokens;
    _conv = _conv.copyWith(
      temperature: temperature,
      clearTemperature: clearTemperature,
      topP: topP,
      clearTopP: clearTopP,
      maxTokens: maxTokens,
      clearMaxTokens: clearMaxTokens,
      contextLength: contextLength,
      clearContextLength: clearContextLength,
    );
    state = AsyncData([_conv]);
  }
}

class _ReactiveActiveConversationNotifier extends ActiveConversationNotifier {
  @override
  Conversation? build() => ref.watch(conversationsProvider).value?.firstOrNull;
}

class _FakeActiveServerNotifier extends ActiveServerNotifier {
  _FakeActiveServerNotifier(this._server);
  final Server? _server;

  @override
  Server? build() => _server;
}

class _FakeSelectedModelNotifier extends SelectedModelNotifier {
  _FakeSelectedModelNotifier(this._model);
  final ModelInfo? _model;

  @override
  ModelInfo? build() => _model;
}

class _FakeChatMcpConfigNotifier extends ChatMcpConfigNotifier {
  _FakeChatMcpConfigNotifier(this._config);
  final ChatMcpConfig _config;

  @override
  ChatMcpConfig build() => _config;
}

class _FakeChatNotifier extends ChatNotifier {
  @override
  ChatState build() => const ChatState();

  @override
  String? get openConversationId => 'conv-1';
}
