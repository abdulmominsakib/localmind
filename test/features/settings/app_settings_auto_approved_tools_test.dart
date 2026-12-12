import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('always-accepted tools round-trip', () {
    final restored = AppSettings.fromJson(
      AppSettings(
        autoApprovedTools: const ['web.search'],
        conversationAutoApprovedTools: const {
          'chat-1': ['web.fetch', 'calc.add'],
        },
      ).toJson(),
    );

    expect(restored.autoApprovedTools, ['web.search']);
    expect(restored.conversationAutoApprovedTools, {
      'chat-1': ['web.fetch', 'calc.add'],
    });
  });

  test('settings saved without them, or with junk, accept nothing', () {
    for (final saved in <Map<String, dynamic>>[
      const {},
      const {'autoApprovedTools': 'all', 'conversationAutoApprovedTools': 3},
      const {
        'autoApprovedTools': [1, null],
        'conversationAutoApprovedTools': {'chat-1': 'web.fetch', 'chat-2': []},
      },
    ]) {
      final restored = AppSettings.fromMap(saved);

      expect(restored.autoApprovedTools, isEmpty);
      expect(restored.conversationAutoApprovedTools, isEmpty);
    }
  });

  group('SettingsNotifier', () {
    late ProviderContainer container;
    late SettingsNotifier notifier;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      notifier = container.read(settingsProvider.notifier);
    });

    AppSettings settings() => container.read(settingsProvider);

    test('accepts and stops accepting a tool everywhere', () {
      notifier.setToolAutoApproved('web.search', true);
      notifier.setToolAutoApproved('web.search', true);
      notifier.setToolAutoApproved('web.fetch', true);
      expect(settings().autoApprovedTools, ['web.search', 'web.fetch']);

      notifier.setToolAutoApproved('web.search', false);
      expect(settings().autoApprovedTools, ['web.fetch']);
    });

    test('accepts and stops accepting a tool in one conversation', () {
      notifier.setToolAutoApprovedInConversation('chat-1', 'web.fetch', true);
      notifier.setToolAutoApprovedInConversation('chat-2', 'calc.add', true);
      expect(settings().conversationAutoApprovedTools, {
        'chat-1': ['web.fetch'],
        'chat-2': ['calc.add'],
      });
      expect(settings().autoApprovedTools, isEmpty);

      notifier.setToolAutoApprovedInConversation('chat-1', 'web.fetch', false);
      expect(settings().conversationAutoApprovedTools, {
        'chat-2': ['calc.add'],
      });
    });

    test('forgets the choices of deleted conversations', () {
      notifier.setToolAutoApproved('web.search', true);
      notifier.setToolAutoApprovedInConversation('chat-1', 'web.fetch', true);
      notifier.setToolAutoApprovedInConversation('chat-2', 'calc.add', true);

      notifier.forgetConversationToolApprovals('chat-1');
      expect(settings().conversationAutoApprovedTools.keys, ['chat-2']);

      notifier.forgetConversationToolApprovals();
      expect(settings().conversationAutoApprovedTools, isEmpty);
      expect(settings().autoApprovedTools, ['web.search']);
    });
  });
}
