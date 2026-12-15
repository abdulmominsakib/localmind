import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/storage/entities.dart';
import 'package:localmind/core/storage/objectbox_store.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/objectbox.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'ServersNotifier.deleteServer removes serverId::* modelMaxTokens entries',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final now = DateTime.utc(2026, 12, 15);
      final serverBox = _FakeServerBox([
        ServerEntity(
          internalId: 1,
          id: 'srv-1',
          name: 'Server 1',
          typeIndex: ServerType.openAICompatible.index,
          host: 'localhost',
          port: 8080,
          createdAt: now,
          lastConnectedAt: now,
          statusIndex: ConnectionStatus.disconnected.index,
        ),
        ServerEntity(
          internalId: 2,
          id: 'srv-2',
          name: 'Server 2',
          typeIndex: ServerType.openAICompatible.index,
          host: 'localhost',
          port: 8081,
          createdAt: now,
          lastConnectedAt: now,
          statusIndex: ConnectionStatus.disconnected.index,
        ),
      ]);
      final store = _FakeObjectBoxStore(serverBox);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await container.read(serversProvider.future);
      final settingsNotifier = container.read(settingsProvider.notifier);
      settingsNotifier.setModelMaxTokens('srv-1', 'qwen', 8192);
      settingsNotifier.setModelMaxTokens('srv-1', 'llama', 4096);
      settingsNotifier.setModelMaxTokens('srv-2', 'qwen', 16384);

      await container.read(serversProvider.notifier).deleteServer('srv-1');

      expect(container.read(settingsProvider).modelMaxTokens, {
        AppSettings.modelKey('srv-2', 'qwen'): 16384,
      });
    },
  );
}

class _FakeServerBox extends Fake implements Box<ServerEntity> {
  _FakeServerBox(this._entities);
  final List<ServerEntity> _entities;

  @override
  List<ServerEntity> getAll() => List<ServerEntity>.from(_entities);

  @override
  QueryBuilder<ServerEntity> query([Condition<ServerEntity>? qc]) =>
      _FakeQueryBuilder(_entities);

  @override
  int removeMany(List<int> ids) {
    final idSet = ids.toSet();
    final before = _entities.length;
    _entities.removeWhere((e) => idSet.contains(e.internalId));
    return before - _entities.length;
  }
}

class _FakeQueryBuilder extends Fake implements QueryBuilder<ServerEntity> {
  _FakeQueryBuilder(this._entities);
  final List<ServerEntity> _entities;

  @override
  Query<ServerEntity> build() => _FakeQuery(_entities);
}

class _FakeQuery extends Fake implements Query<ServerEntity> {
  _FakeQuery(this._entities);
  final List<ServerEntity> _entities;

  @override
  List<int> findIds() {
    return [
      for (final entity in _entities)
        if (entity.id == 'srv-1') entity.internalId,
    ];
  }

  @override
  void close() {}
}

class _FakeObjectBoxStore extends Fake implements ObjectBoxStore {
  _FakeObjectBoxStore(this.serverBox);

  @override
  final Box<ServerEntity> serverBox;
}
