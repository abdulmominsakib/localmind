import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/models/components/model_list.dart';
import 'package:localmind/features/models/data/model_metadata_repository.dart';
import 'package:localmind/features/models/data/models/model_info.dart';
import 'package:localmind/features/models/providers/model_metadata_providers.dart';
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'ModelList _showModelOptions catches setModelMaxTokens failures inside _guard',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final model = ModelInfo(
        id: 'qwen',
        name: 'Qwen',
        serverType: ServerType.openAICompatible,
        serverId: 'server-1',
      );
      final server = Server(
        id: 'server-1',
        name: 'Server',
        type: ServerType.openAICompatible,
        host: 'localhost',
        port: 8080,
        createdAt: DateTime.utc(2026, 12, 15),
        lastConnectedAt: DateTime.utc(2026, 12, 15),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsProvider.overrideWith(_ThrowingSettingsNotifier.new),
            connectionStatusProvider.overrideWith(_ConnectedStatusNotifier.new),
            availableModelsProvider(
              'server-1',
            ).overrideWith((ref) async => [model]),
            serversProvider.overrideWith(() => _SingleServerNotifier(server)),
            loadedModelsProvider(
              server,
            ).overrideWith((ref) async => <String>{}),
            modelMetadataProvider.overrideWith(_StubMetadataNotifier.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: ModelList(
                serverId: 'server-1',
                selectedModelId: null,
                isDark: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Qwen'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('model_max_tokens')),
        '4096',
      );
      await tester.pump();

      final l10n = lookupAppLocalizations(const Locale('en'));
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('boom'), findsOneWidget);
    },
  );
}

class _ThrowingSettingsNotifier extends SettingsNotifier {
  @override
  AppSettings build() => AppSettings();

  @override
  void setModelMaxTokens(String serverId, String modelId, int? maxTokens) {
    throw StateError('boom');
  }
}

class _ConnectedStatusNotifier extends ConnectionStatusNotifier {
  @override
  ConnectionStatus build() => ConnectionStatus.connected;
}

class _SingleServerNotifier extends ServersNotifier {
  _SingleServerNotifier(this._server);
  final Server _server;

  @override
  Future<List<Server>> build() async => [_server];
}

class _StubMetadataNotifier extends ModelMetadataNotifier {
  @override
  Map<String, ModelMetadata> build() => const {};

  @override
  void loadForServer(String serverId) {}
}
