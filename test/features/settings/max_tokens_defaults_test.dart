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
import 'package:localmind/features/settings/data/models/app_settings.dart';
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
    int maxTokens({
      required AppSettings settings,
      Conversation? conversation,
      String modelId = 'qwen',
    }) {
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(() => _SettingsNotifier(settings)),
          selectedModelProvider.overrideWith(
            () => _SelectedModelNotifier(
              ModelInfo(
                id: modelId,
                name: modelId,
                serverType: ServerType.openAICompatible,
                serverId: 'server',
              ),
            ),
          ),
          activeConversationProvider.overrideWith(
            () => _ActiveConversationNotifier(conversation),
          ),
          activeModelContextLengthProvider.overrideWith((ref) => null),
        ],
      );
      addTearDown(container.dispose);
      return container.read(chatParamsProvider).maxTokens;
    }

    final withModelLimit = AppSettings(
      maxTokens: 4096,
      modelMaxTokens: {AppSettings.modelKey('server', 'qwen'): 16384},
    );
    Conversation chat({int? maxTokens}) => Conversation(
      id: 'chat',
      title: 'Chat',
      createdAt: DateTime.utc(2026, 12, 12),
      updatedAt: DateTime.utc(2026, 12, 12),
      maxTokens: maxTokens,
    );

    test('is the app default when nothing else is set', () {
      expect(maxTokens(settings: AppSettings(maxTokens: 4096)), 4096);
      expect(maxTokens(settings: withModelLimit, modelId: 'other'), 4096);
    });

    test("is the model's limit when the model has one", () {
      expect(maxTokens(settings: withModelLimit), 16384);
      expect(maxTokens(settings: withModelLimit, conversation: chat()), 16384);
    });

    test("is the chat's limit when the chat has one", () {
      expect(
        maxTokens(settings: withModelLimit, conversation: chat(maxTokens: 512)),
        512,
      );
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
