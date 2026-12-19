import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/providers/chat_params_providers.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/personas/data/models/persona.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/settings/views/chat_settings_page.dart';
import 'package:localmind/features/settings/views/components/setting_controls.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The reply limit: a chat's own value, else the model's, else the default.

void main() {
  group('AppSettings.modelMaxTokens', () {
    test('round-trips and is looked up by server and model', () {
      final restored = AppSettings.fromJson(
        AppSettings(
          modelMaxTokens: {AppSettings.modelKey('server', 'qwen'): 16384},
        ).toJson(),
      );

      expect(restored.maxTokensForModel('server', 'qwen'), 16384);
      expect(restored.maxTokensForModel('server', 'other'), isNull);
      expect(restored.maxTokensForModel('elsewhere', 'qwen'), isNull);
    });

    test('settings saved without it, or with junk, have no model limits', () {
      for (final saved in <Map<String, dynamic>>[
        const {},
        const {'modelMaxTokens': 4096},
        const {
          'modelMaxTokens': {'a::b': 0, 'c::d': 'many', 'e::f': null},
        },
      ]) {
        expect(AppSettings.fromMap(saved).modelMaxTokens, isEmpty);
      }
    });
  });

  group('SettingsNotifier.setModelMaxTokens', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
    });

    test('sets, changes and removes a model limit', () {
      final notifier = container.read(settingsProvider.notifier);
      AppSettings settings() => container.read(settingsProvider);

      notifier.setModelMaxTokens('server', 'qwen', 8192);
      notifier.setModelMaxTokens('server', 'small', 1024);
      expect(settings().maxTokensForModel('server', 'qwen'), 8192);

      notifier.setModelMaxTokens('server', 'qwen', 16384);
      expect(settings().maxTokensForModel('server', 'qwen'), 16384);

      // No number, or one below 1, returns the model to the default.
      notifier.setModelMaxTokens('server', 'qwen', null);
      notifier.setModelMaxTokens('server', 'small', 0);
      expect(settings().modelMaxTokens, isEmpty);
    });

    test('a limit above the most the app accepts is brought down', () {
      final notifier = container.read(settingsProvider.notifier);
      AppSettings settings() => container.read(settingsProvider);

      notifier.setModelMaxTokens('server', 'qwen', 999999999999);
      notifier.setMaxTokens(999999999999);

      expect(
        settings().maxTokensForModel('server', 'qwen'),
        AppSettings.maxTokensLimit,
      );
      expect(settings().maxTokens, AppSettings.maxTokensLimit);
    });

    test('a default that is not a limit is ignored', () {
      final notifier = container.read(settingsProvider.notifier);
      notifier.setMaxTokens(4096);

      notifier.setMaxTokens(0);
      notifier.setMaxTokens(-5);

      expect(container.read(settingsProvider).maxTokens, 4096);
    });
    test('forgetServerModelMaxTokens removes only that server entries', () {
      final notifier = container.read(settingsProvider.notifier);
      notifier.setModelMaxTokens('server-a', 'qwen', 8192);
      notifier.setModelMaxTokens('server-a', 'llama', 4096);
      notifier.setModelMaxTokens('server-b', 'qwen', 16384);

      notifier.forgetServerModelMaxTokens('server-a');

      final modelLimits = container.read(settingsProvider).modelMaxTokens;
      expect(modelLimits, {AppSettings.modelKey('server-b', 'qwen'): 16384});
    });
  });

  group('SettingsNotifier.setMaxTokensInEffect', () {
    late ProviderContainer container;
    late SettingsNotifier notifier;
    AppSettings settings() => container.read(settingsProvider);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      notifier = container.read(settingsProvider.notifier)..setMaxTokens(4096);
    });

    test("changes the model's limit when the model has one", () {
      notifier.setModelMaxTokens('server', 'qwen', 8192);

      notifier.setMaxTokensInEffect(1000, serverId: 'server', modelId: 'qwen');

      // The limit a new chat with this model gets is the one that changed.
      expect(settings().maxTokensForModel('server', 'qwen'), 1000);
      expect(settings().maxTokens, 4096);
    });

    test('changes the default for a model without a limit', () {
      notifier.setModelMaxTokens('server', 'qwen', 8192);

      notifier.setMaxTokensInEffect(1000, serverId: 'server', modelId: 'small');
      expect(settings().maxTokens, 1000);
      expect(settings().modelMaxTokens, {
        AppSettings.modelKey('server', 'qwen'): 8192,
      });

      notifier.setMaxTokensInEffect(2000);
      expect(settings().maxTokens, 2000);
    });

    test("never removes the model's limit", () {
      notifier.setModelMaxTokens('server', 'qwen', 8192);

      notifier.setMaxTokensInEffect(0, serverId: 'server', modelId: 'qwen');

      expect(settings().maxTokensForModel('server', 'qwen'), 8192);
    });
  });

  group('AppSettings.maxTokensFrom', () {
    test('keeps a limit, caps a large one and rejects the rest', () {
      expect(AppSettings.maxTokensFrom(8192), 8192);
      expect(AppSettings.maxTokensFrom(8192.0), 8192);
      expect(
        AppSettings.maxTokensFrom(AppSettings.maxTokensLimit + 1),
        AppSettings.maxTokensLimit,
      );
      for (final value in <Object?>[null, 0, -1, 'many']) {
        expect(AppSettings.maxTokensFrom(value), isNull, reason: '$value');
      }
    });

    test('saved limits above the cap are brought down', () {
      final restored = AppSettings.fromMap({
        'maxTokens': 999999999999,
        'modelMaxTokens': {'server::qwen': 999999999999},
      });

      expect(restored.maxTokens, AppSettings.maxTokensLimit);
      expect(
        restored.maxTokensForModel('server', 'qwen'),
        AppSettings.maxTokensLimit,
      );
      expect(AppSettings.fromMap({'maxTokens': 0}).maxTokens, 2048);
    });

    test('the fields take as many digits as the cap has', () {
      expect(
        '${AppSettings.maxTokensLimit}'.length,
        AppSettings.maxTokensDigits,
      );
    });
  });

  group('chatParamsProvider reply limit', () {
    Server testServer(String id) => Server(
      id: id,
      name: id,
      type: ServerType.openAICompatible,
      host: 'localhost',
      port: 8080,
      createdAt: DateTime.utc(2026, 12, 12),
      lastConnectedAt: DateTime.utc(2026, 12, 12),
    );

    Future<int> maxTokens({
      required AppSettings settings,
      Conversation? conversation,
      String modelId = 'qwen',
      String modelServerId = 'server',
      String? activeServerId = 'server',
      int? modelContextLength,
      int? loadedContextLength,
      List<Persona> personas = const [],
      bool readBeforeLoad = false,
    }) async {
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(() => _SettingsNotifier(settings)),
          activeServerProvider.overrideWith(
            () => _ActiveServerNotifier(
              activeServerId == null ? null : testServer(activeServerId),
            ),
          ),
          selectedModelProvider.overrideWith(
            () => _SelectedModelNotifier(
              ModelInfo(
                id: modelId,
                name: modelId,
                contextLength: modelContextLength,
                serverType: ServerType.openAICompatible,
                serverId: modelServerId,
              ),
            ),
          ),
          activeConversationProvider.overrideWith(
            () => _ActiveConversationNotifier(conversation),
          ),
          activeModelContextLengthProvider.overrideWith(
            (ref) => loadedContextLength,
          ),
          personasNotifierProvider.overrideWith(
            () => _PersonasNotifier(personas),
          ),
        ],
      );
      addTearDown(container.dispose);
      if (personas.isNotEmpty) {
        if (readBeforeLoad) {
          expect(container.read(chatParamsProvider).systemPrompt, isNull);
        }
        await container.read(personasNotifierProvider.future);
        if (readBeforeLoad) {
          await container.pump();
          expect(
            container.read(chatParamsProvider).systemPrompt,
            'Be concise.',
          );
        }
      }
      return container.read(chatParamsProvider).maxTokens;
    }

    final withModelLimit = AppSettings(
      maxTokens: 4096,
      modelMaxTokens: {AppSettings.modelKey('server', 'qwen'): 16384},
    );
    Conversation chat({
      int? maxTokens,
      String? personaId,
      int? contextLength,
    }) => Conversation(
      id: 'chat',
      title: 'Chat',
      createdAt: DateTime.utc(2026, 12, 12),
      updatedAt: DateTime.utc(2026, 12, 12),
      maxTokens: maxTokens,
      personaId: personaId,
      contextLength: contextLength,
    );

    test('is the app default when nothing else is set', () async {
      expect(await maxTokens(settings: AppSettings(maxTokens: 4096)), 4096);
      expect(await maxTokens(settings: withModelLimit, modelId: 'other'), 4096);
    });

    test("is the model's limit when the model has one", () async {
      expect(await maxTokens(settings: withModelLimit), 16384);
      expect(
        await maxTokens(settings: withModelLimit, conversation: chat()),
        16384,
      );
    });

    test("is the chat's limit when the chat has one", () async {
      expect(
        await maxTokens(
          settings: withModelLimit,
          conversation: chat(maxTokens: 512),
        ),
        512,
      );
    });

    test(
      'ignores stale selectedModel limit when activeServer differs',
      () async {
        expect(
          await maxTokens(
            settings: withModelLimit,
            modelServerId: 'server',
            activeServerId: 'other-server',
          ),
          4096,
        );
        expect(
          await maxTokens(
            settings: withModelLimit,
            modelServerId: 'server',
            activeServerId: null,
          ),
          4096,
        );
      },
    );

    test(
      'precedence is per-chat > persona > per-model > global default and validates persona maxTokens',
      () async {
        Persona personaWith(Object? maxTokensValue) => Persona(
          id: 'p1',
          name: 'Concise',
          emoji: '✂️',
          systemPrompt: 'Be concise.',
          createdAt: DateTime.utc(2026, 12, 12),
          updatedAt: DateTime.utc(2026, 12, 12),
          preferredParams: {'maxTokens': maxTokensValue},
        );

        // Persona overrides per-model and global default.
        expect(
          await maxTokens(
            settings: withModelLimit,
            conversation: chat(personaId: 'p1'),
            personas: [personaWith(1024)],
          ),
          1024,
        );

        expect(
          await maxTokens(
            settings: withModelLimit,
            conversation: chat(personaId: 'p1'),
            personas: [personaWith(1024)],
            readBeforeLoad: true,
          ),
          1024,
        );

        // Explicit per-chat value wins over persona.
        expect(
          await maxTokens(
            settings: withModelLimit,
            conversation: chat(personaId: 'p1', maxTokens: 512),
            personas: [personaWith(1024)],
          ),
          512,
        );

        // Invalid persona values fall back to per-model / global default.
        for (final invalid in <Object?>[0, -10, 'many', null]) {
          expect(
            await maxTokens(
              settings: withModelLimit,
              conversation: chat(personaId: 'p1'),
              personas: [personaWith(invalid)],
            ),
            16384,
            reason: 'invalid persona maxTokens=$invalid',
          );
        }

        // Oversized persona value is capped via AppSettings.maxTokensFrom.
        expect(
          await maxTokens(
            settings: withModelLimit,
            conversation: chat(personaId: 'p1'),
            personas: [personaWith(999999999)],
          ),
          AppSettings.maxTokensLimit,
        );
      },
    );

    test('clamps maxTokens to known active model context length', () async {
      // Loaded context reported from server clamps maxTokens.
      expect(
        await maxTokens(
          settings: withModelLimit,
          loadedContextLength: 8192,
          modelContextLength: 32768,
        ),
        8192,
      );

      // Model-listed context length clamps when loaded context is null.
      expect(
        await maxTokens(settings: withModelLimit, modelContextLength: 4096),
        4096,
      );

      // Explicit chat context length clamps even without model context.
      expect(
        await maxTokens(
          settings: withModelLimit,
          conversation: chat(contextLength: 2048),
        ),
        2048,
      );

      // Unknown context length (default 4096, not overridden) does not clamp.
      expect(await maxTokens(settings: withModelLimit), 16384);
    });
  });

  group('DefaultMaxTokensSetting', () {
    Future<List<int>> pump(WidgetTester tester) async {
      final saved = <int>[];
      await tester.pumpWidget(
        ShadTheme(
          data: AppTheme.lightShadTheme,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: DefaultMaxTokensSetting(value: 2048, onChanged: saved.add),
            ),
          ),
        ),
      );
      return saved;
    }

    final l10n = lookupAppLocalizations(const Locale('en'));
    final field = find.byKey(const ValueKey('default_max_tokens_field'));

    Future<void> edit(WidgetTester tester, String entry) async {
      await tester.tap(find.byKey(const ValueKey('default_max_tokens_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(field, entry);
    }

    testWidgets('shows the default and saves the number typed', (tester) async {
      final saved = await pump(tester);
      expect(find.text('2048'), findsOneWidget);

      await edit(tester, '8192');
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(saved, [8192]);
      expect(field, findsNothing);
    });

    testWidgets('saves when the field is submitted', (tester) async {
      final saved = await pump(tester);

      await edit(tester, '4096');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(saved, [4096]);
    });

    testWidgets('keeps the old value on cancel or an entry that is no limit', (
      tester,
    ) async {
      final saved = await pump(tester);

      await edit(tester, '8192');
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      for (final entry in ['0', '', '2048']) {
        await edit(tester, entry);
        await tester.tap(find.text(l10n.save));
        await tester.pumpAndSettle();
      }

      expect(saved, isEmpty);
    });

    testWidgets('a number too long is cut to what the app accepts', (
      tester,
    ) async {
      final saved = await pump(tester);

      await edit(tester, '99999999999999999999999');
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(saved, [AppSettings.maxTokensLimit]);
    });

    testWidgets('shows Unlimited when disabled', (tester) async {
      await tester.pumpWidget(
        ShadTheme(
          data: AppTheme.lightShadTheme,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: DefaultMaxTokensSetting(
                value: 2048,
                enabled: false,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('default_max_tokens_value')),
            )
            .data,
        l10n.max_tokens_unlimited,
      );
    });

    testWidgets('ChatSettingsPage renders the Limit max tokens toggle', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsProvider.overrideWith(
              () => _SettingsNotifier(AppSettings(sendMaxTokens: true)),
            ),
          ],
          child: ShadTheme(
            data: AppTheme.lightShadTheme,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ChatSettingsPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text(l10n.limit_max_tokens),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(l10n.limit_max_tokens), findsOneWidget);
    });
  });
}

class _SettingsNotifier extends SettingsNotifier {
  _SettingsNotifier(this._initial);

  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _SelectedModelNotifier extends SelectedModelNotifier {
  _SelectedModelNotifier(this._initial);

  final ModelInfo? _initial;

  @override
  ModelInfo? build() => _initial;
}

class _ActiveConversationNotifier extends ActiveConversationNotifier {
  _ActiveConversationNotifier(this._initial);

  final Conversation? _initial;

  @override
  Conversation? build() => _initial;
}

class _ActiveServerNotifier extends ActiveServerNotifier {
  _ActiveServerNotifier(this._initial);

  final Server? _initial;

  @override
  Server? build() => _initial;
}

class _PersonasNotifier extends PersonasNotifier {
  _PersonasNotifier(this._personas);

  final List<Persona> _personas;

  @override
  Future<List<Persona>> build() async => _personas;
}
