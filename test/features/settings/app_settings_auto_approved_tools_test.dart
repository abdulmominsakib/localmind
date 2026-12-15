import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_grant.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _webSearch = ToolGrant(
  providerType: ToolProviderType.builtIn,
  toolName: 'web.search',
);
const _webFetch = ToolGrant(
  providerType: ToolProviderType.builtIn,
  toolName: 'web.fetch',
);
const _homeSearch = ToolGrant(
  providerType: ToolProviderType.mcp,
  toolName: 'search',
  serverLabel: 'Home',
  serverUrl: 'http://home.test/mcp',
);

void main() {
  group('ToolGrant', () {
    ToolDefinition tool({
      String name = 'search',
      ToolProviderType type = ToolProviderType.mcp,
      String? server = 'Home',
      String? url = 'http://home.test/mcp',
    }) => ToolDefinition(
      name: name,
      description: '',
      inputSchema: const {},
      providerType: type,
      providerRef: server,
      providerUrl: url,
    );

    test('covers one tool of one server of one provider', () {
      expect(ToolGrant.forTool(tool()), _homeSearch);
      for (final other in [
        tool(name: 'fetch'),
        tool(server: 'Work'),
        tool(url: 'http://work.test/mcp'),
        tool(type: ToolProviderType.lmStudioServer),
        tool(type: ToolProviderType.builtIn, server: null, url: null),
      ]) {
        expect(ToolGrant.forTool(other), isNot(_homeSearch));
      }
    });

    test('round-trips through JSON', () {
      for (final grant in [_webSearch, _homeSearch]) {
        expect(ToolGrant.fromJson(grant.toJson()), grant);
      }
      expect(_webSearch.toJson(), {
        'provider': 'builtIn',
        'tool': 'web.search',
      });
    });

    test('reads nothing from a bare name or from junk', () {
      for (final saved in <Object?>[
        'web.search',
        null,
        3,
        const {'tool': 'web.search'},
        const {'provider': 'cloud', 'tool': 'web.search'},
        const {'provider': 'mcp', 'tool': ''},
        const {'provider': 'mcp'},
      ]) {
        expect(ToolGrant.fromJson(saved), isNull, reason: '$saved');
      }
    });

    test('trims server label and URL and drops whitespace-only values', () {
      final fromTool = ToolGrant.forTool(
        tool(server: '  Home  ', url: '  http://home.test/mcp  '),
      );
      expect(fromTool, _homeSearch);

      final blankFromTool = ToolGrant.forTool(
        tool(type: ToolProviderType.builtIn, server: '   ', url: '  '),
      );
      expect(blankFromTool.serverLabel, isNull);
      expect(blankFromTool.serverUrl, isNull);

      final fromJson = ToolGrant.fromJson({
        'provider': 'mcp',
        'tool': 'search',
        'server': '  Home ',
        'url': ' http://home.test/mcp ',
      });
      expect(fromJson, _homeSearch);

      final blankFromJson = ToolGrant.fromJson({
        'provider': 'builtIn',
        'tool': 'web.search',
        'server': ' ',
        'url': '\t',
      });
      expect(blankFromJson, _webSearch);
    });
  });

  test('always-accepted tools round-trip', () {
    final restored = AppSettings.fromJson(
      AppSettings(
        autoApprovedTools: const [_webSearch, _homeSearch],
        conversationAutoApprovedTools: const {
          'chat-1': [_webFetch, _homeSearch],
        },
      ).toJson(),
    );

    expect(restored.autoApprovedTools, [_webSearch, _homeSearch]);
    expect(restored.conversationAutoApprovedTools, {
      'chat-1': [_webFetch, _homeSearch],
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
      // Bare names do not say whose tool was meant, so they grant nothing.
      const {
        'autoApprovedTools': ['web.search'],
        'conversationAutoApprovedTools': {
          'chat-1': ['web.fetch'],
        },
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
      notifier.setToolAutoApproved(_webSearch, true);
      notifier.setToolAutoApproved(_webSearch, true);
      notifier.setToolAutoApproved(_homeSearch, true);
      expect(settings().autoApprovedTools, [_webSearch, _homeSearch]);

      notifier.setToolAutoApproved(_webSearch, false);
      expect(settings().autoApprovedTools, [_homeSearch]);
    });

    test('accepts and stops accepting a tool in one conversation', () {
      notifier.setToolAutoApprovedInConversation('chat-1', _webFetch, true);
      notifier.setToolAutoApprovedInConversation('chat-2', _homeSearch, true);
      expect(settings().conversationAutoApprovedTools, {
        'chat-1': [_webFetch],
        'chat-2': [_homeSearch],
      });
      expect(settings().autoApprovedTools, isEmpty);

      notifier.setToolAutoApprovedInConversation('chat-1', _webFetch, false);
      expect(settings().conversationAutoApprovedTools, {
        'chat-2': [_homeSearch],
      });
    });

    test('forgets the choices of deleted conversations', () {
      notifier.setToolAutoApproved(_webSearch, true);
      notifier.setToolAutoApprovedInConversation('chat-1', _webFetch, true);
      notifier.setToolAutoApprovedInConversation('chat-2', _homeSearch, true);

      notifier.forgetConversationToolApprovals('chat-1');
      expect(settings().conversationAutoApprovedTools.keys, ['chat-2']);

      notifier.forgetConversationToolApprovals();
      expect(settings().conversationAutoApprovedTools, isEmpty);
      expect(settings().autoApprovedTools, [_webSearch]);
    });
  });
}
