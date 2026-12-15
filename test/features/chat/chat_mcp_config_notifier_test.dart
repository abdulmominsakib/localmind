import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/chat/data/mcp_client.dart';
import 'package:localmind/features/chat/data/mcp_server_manager.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/tooling_providers.dart';

class RecordingMcpServerManager extends McpServerManager {
  final List<({String label, String url, Map<String, String>? headers})>
  addedServers = [];
  final List<String> removedServers = [];
  final Set<String> unreachableLabels = {};

  @override
  Future<void> addServer(
    String label,
    String url, {
    Map<String, String>? headers,
  }) async {
    addedServers.add((label: label, url: url, headers: headers));
    if (unreachableLabels.contains(label)) {
      throw McpException('Connection refused');
    }
  }

  @override
  Future<void> removeServer(String label) async {
    removedServers.add(label);
  }
}

const _remoteServer = McpIntegration(
  type: McpIntegrationType.ephemeralMcp,
  serverLabel: 'Remote tools',
  serverUrl: 'https://example.com/mcp',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChatMcpConfigNotifier Tests', () {
    late ProviderContainer container;
    late RecordingMcpServerManager mcpServerManager;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      mcpServerManager = RecordingMcpServerManager();
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          mcpServerManagerProvider.overrideWithValue(mcpServerManager),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('importIntegrationsFromJson parses mcpServers JSON correctly', () {
      const jsonStr = '''
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp"]
    },
    "danielsig/duckduckgo": {
      "command": "npx",
      "args": ["-y", "@danielsig/duckduckgo"]
    },
    "duckduckgo": {
      "url": "http://localhost:8000/sse"
    }
  }
}
''';

      final notifier = container.read(chatMcpConfigProvider.notifier);
      final count = notifier.importIntegrationsFromJson(jsonStr);

      expect(count, equals(3));
      final state = container.read(chatMcpConfigProvider);
      expect(state.integrations.length, equals(3));

      final playwright = state.integrations.firstWhere(
        (i) => i.serverLabel == 'playwright',
      );
      expect(playwright.type, equals(McpIntegrationType.plugin));
      expect(playwright.pluginId, equals('mcp/playwright'));

      final ddgPlugin = state.integrations.firstWhere(
        (i) => i.serverLabel == 'danielsig/duckduckgo',
      );
      expect(ddgPlugin.type, equals(McpIntegrationType.plugin));
      expect(ddgPlugin.pluginId, equals('danielsig/duckduckgo'));

      final ddg = state.integrations.firstWhere(
        (i) => i.serverLabel == 'duckduckgo',
      );
      expect(ddg.type, equals(McpIntegrationType.ephemeralMcp));
      expect(ddg.serverUrl, equals('http://localhost:8000/sse'));
    });

    test('toggleIntegration toggles integration enabled state', () {
      final notifier = container.read(chatMcpConfigProvider.notifier);
      notifier.addIntegration(
        const McpIntegration(
          type: McpIntegrationType.plugin,
          pluginId: 'mcp/playwright',
          enabled: true,
        ),
      );

      expect(
        container.read(chatMcpConfigProvider).integrations[0].enabled,
        isTrue,
      );

      notifier.toggleIntegration(0, false);
      expect(
        container.read(chatMcpConfigProvider).integrations[0].enabled,
        isFalse,
      );

      notifier.toggleIntegration(0, true);
      expect(
        container.read(chatMcpConfigProvider).integrations[0].enabled,
        isTrue,
      );
    });

    test(
      'imports OpenViking authentication and reuses it on restart',
      () async {
        const json = '''
{
  "mcpServers": {
    "openviking": {
      "url": "https://example.com/mcp",
      "headers": {"Authorization": "Bearer example", "X-Test-Header": "test"}
    }
  }
}
''';
        const headers = {
          'Authorization': 'Bearer example',
          'X-Test-Header': 'test',
        };
        final notifier = container.read(chatMcpConfigProvider.notifier);

        expect(notifier.importIntegrationsFromJson(json), 1);
        await notifier.connectionsReady;
        expect(mcpServerManager.addedServers.single.headers, headers);

        final restartedManager = RecordingMcpServerManager();
        final restartedContainer = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
            mcpServerManagerProvider.overrideWithValue(restartedManager),
          ],
        );
        addTearDown(restartedContainer.dispose);
        await restartedContainer
            .read(chatMcpConfigProvider.notifier)
            .connectionsReady;

        expect(restartedManager.addedServers.single.headers, headers);
      },
    );

    test('addIntegrationFromInput connects an HTTPS MCP server', () {
      final notifier = container.read(chatMcpConfigProvider.notifier);

      final added = notifier.addIntegrationFromInput(
        label: 'Remote tools',
        url: 'https://example.com/mcp/sse',
      );

      expect(added, isTrue);
      final integration = container
          .read(chatMcpConfigProvider)
          .integrations
          .single;
      expect(integration.type, McpIntegrationType.ephemeralMcp);
      expect(integration.serverLabel, 'Remote tools');
      expect(integration.serverUrl, 'https://example.com/mcp/sse');
      expect(integration.pluginId, isNull);
      expect(mcpServerManager.addedServers, hasLength(1));
      expect(mcpServerManager.addedServers.single.label, 'Remote tools');
      expect(
        mcpServerManager.addedServers.single.url,
        'https://example.com/mcp/sse',
      );
    });

    test('addIntegrationFromInput still accepts a plugin id', () {
      final notifier = container.read(chatMcpConfigProvider.notifier);

      final added = notifier.addIntegrationFromInput(
        label: 'mcp/playwright',
        url: '',
      );

      expect(added, isTrue);
      final integration = container
          .read(chatMcpConfigProvider)
          .integrations
          .single;
      expect(integration.type, McpIntegrationType.plugin);
      expect(integration.pluginId, 'mcp/playwright');
      expect(integration.serverUrl, isNull);
      expect(mcpServerManager.addedServers, isEmpty);
    });

    test('reconnects enabled saved servers when the config is built', () async {
      final settings = container.read(settingsProvider.notifier);
      settings.addSavedMcpIntegration(_remoteServer);
      settings.addSavedMcpIntegration(
        const McpIntegration(
          type: McpIntegrationType.ephemeralMcp,
          serverLabel: 'Disabled tools',
          serverUrl: 'https://example.com/disabled',
          enabled: false,
        ),
      );

      container.read(chatMcpConfigProvider);
      await container.read(chatMcpConfigProvider.notifier).connectionsReady;

      expect(mcpServerManager.addedServers.map((s) => s.label), [
        'Remote tools',
      ]);
      expect(container.read(chatMcpConfigProvider).connectionErrors, isEmpty);
    });

    test('records a failed connection and clears it when disabled', () async {
      mcpServerManager.unreachableLabels.add('Remote tools');
      container
          .read(settingsProvider.notifier)
          .addSavedMcpIntegration(_remoteServer);

      final notifier = container.read(chatMcpConfigProvider.notifier);
      await notifier.connectionsReady;
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(chatMcpConfigProvider).connectionErrors['Remote tools'],
        contains('Connection refused'),
      );

      notifier.toggleIntegration(0, false);

      expect(container.read(chatMcpConfigProvider).connectionErrors, isEmpty);
      expect(mcpServerManager.removedServers, ['Remote tools']);
    });

    test('re-enabling a saved server connects it again', () async {
      container
          .read(settingsProvider.notifier)
          .addSavedMcpIntegration(_remoteServer.copyWith(enabled: false));
      final notifier = container.read(chatMcpConfigProvider.notifier);
      expect(mcpServerManager.addedServers, isEmpty);

      notifier.toggleIntegration(0, true);
      await notifier.connectionsReady;

      expect(mcpServerManager.addedServers.single.label, 'Remote tools');
    });

    test(
      'connectionsReady is safe for Future.timeout with a void onTimeout',
      () async {
        // Regression test for the crash reported in MCP-enabled chats:
        // ChatNotifier._toolsForTurn calls
        // `connectionsReady.timeout(Duration(seconds: 10), onTimeout: () {})`
        // through a `Future`-typed reference. Future.wait returns an object
        // whose runtime type argument is List<void>, so Future.timeout's
        // runtime check rejected the `() {}` callback with
        // "type '() => Null' is not a subtype of type
        // '(() => FutureOr<List<void>>)?' of 'onTimeout'".
        final notifier = container.read(chatMcpConfigProvider.notifier);
        await notifier.connectionsReady.timeout(
          const Duration(seconds: 1),
          onTimeout: () {},
        );
      },
    );

    test('addIntegrationFromInput rejects an unlabeled MCP URL', () {
      final notifier = container.read(chatMcpConfigProvider.notifier);

      final added = notifier.addIntegrationFromInput(
        label: '',
        url: 'https://example.com/mcp/sse',
      );

      expect(added, isFalse);
      expect(container.read(chatMcpConfigProvider).integrations, isEmpty);
      expect(mcpServerManager.addedServers, isEmpty);
    });

    test(
      'importIntegrationsFromJson trims labels/URLs and skips empty or invalid entries',
      () {
        const jsonStr = '''
{
  "mcpServers": {
    "   ": {
      "url": "https://example.com/ignored"
    },
    "blank_url": {
      "url": "   "
    },
    "invalid_url": {
      "url": "ftp://example.com/mcp"
    },
    "  Trimmed Server  ": {
      "url": "  https://example.com/mcp  "
    }
  }
}
''';

        final notifier = container.read(chatMcpConfigProvider.notifier);
        final count = notifier.importIntegrationsFromJson(jsonStr);

        expect(count, 1);
        final integration = container
            .read(chatMcpConfigProvider)
            .integrations
            .single;
        expect(integration.serverLabel, 'Trimmed Server');
        expect(integration.serverUrl, 'https://example.com/mcp');
      },
    );
  });
}
