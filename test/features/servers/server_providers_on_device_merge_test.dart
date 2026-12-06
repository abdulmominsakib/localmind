import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/storage/entities.dart';
import 'package:localmind/core/storage/objectbox_store.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/objectbox.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onboarding used to add a second On-Device server beside the one created at
/// startup, and On-Device servers can't be deleted (#165).
void main() {
  final now = DateTime(2026, 1, 1);

  ServerEntity onDevice(String id, {bool isDefault = false}) => ServerEntity(
    id: id,
    name: 'On-Device',
    typeIndex: ServerType.onDevice.index,
    host: '',
    port: 0,
    isDefault: isDefault,
    createdAt: now,
    lastConnectedAt: now,
    statusIndex: 1,
  );

  ConversationEntity chat(String id, String serverId) => ConversationEntity(
    id: id,
    title: id,
    createdAt: now,
    updatedAt: now,
    serverId: serverId,
  );

  Future<
    ({
      List<String> serverIds,
      _FakeBox<ServerEntity> servers,
      _FakeBox<ConversationEntity> chats,
      SharedPreferences prefs,
    })
  >
  load(
    List<ServerEntity> servers,
    List<ConversationEntity> chats, {
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sharedPrefs = await SharedPreferences.getInstance();
    final serverBox = _FakeBox<ServerEntity>(
      servers,
      getId: (e) => e.internalId,
      setId: (e, id) => e.internalId = id,
    );
    final chatBox = _FakeBox<ConversationEntity>(
      chats,
      getId: (e) => e.internalId,
      setId: (e, id) => e.internalId = id,
    );
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(_FakeStore(serverBox, chatBox)),
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
    );
    addTearDown(container.dispose);
    final loaded = await container.read(serversProvider.future);
    return (
      serverIds: [for (final s in loaded) s.id],
      servers: serverBox,
      chats: chatBox,
      prefs: sharedPrefs,
    );
  }

  test('keeps the startup On-Device server and moves chats to it', () async {
    final result = await load(
      [onDevice(onDeviceServerId), onDevice('1765000000000', isDefault: true)],
      [chat('a', '1765000000000'), chat('b', onDeviceServerId)],
      prefs: {ActiveServerIdNotifier.storageKey: '1765000000000'},
    );

    expect(result.serverIds, [onDeviceServerId]);
    expect(result.servers.getAll().single.isDefault, isTrue);
    expect(
      result.chats.getAll().map((c) => c.serverId),
      everyElement(onDeviceServerId),
    );
    expect(
      result.prefs.getString(ActiveServerIdNotifier.storageKey),
      onDeviceServerId,
    );
  });

  test('leaves a single On-Device server alone', () async {
    final result = await load([onDevice(onDeviceServerId)], const []);

    expect(result.serverIds, [onDeviceServerId]);
    expect(result.servers.getAll().single.isDefault, isFalse);
  });
}

class _FakeBox<T> extends Fake implements Box<T> {
  _FakeBox(List<T> initial, {required this.getId, required this.setId}) {
    for (final e in initial) {
      put(e);
    }
  }

  final int Function(T) getId;
  final void Function(T, int) setId;
  final _entities = <T>[];
  int _nextId = 1;

  @override
  List<T> getAll() => List<T>.from(_entities);

  @override
  int put(T entity, {PutMode mode = PutMode.put}) {
    if (getId(entity) == 0) {
      setId(entity, _nextId++);
      _entities.add(entity);
    } else {
      final idx = _entities.indexWhere((e) => getId(e) == getId(entity));
      if (idx >= 0) {
        _entities[idx] = entity;
      } else {
        _entities.add(entity);
      }
    }
    return getId(entity);
  }

  @override
  List<int> putMany(List<T> entities, {PutMode mode = PutMode.put}) => [
    for (final e in entities) put(e),
  ];

  @override
  bool remove(int id) {
    final before = _entities.length;
    _entities.removeWhere((e) => getId(e) == id);
    return _entities.length < before;
  }
}

class _FakeStore extends Fake implements ObjectBoxStore {
  _FakeStore(this.serverBox, this.conversationBox);

  @override
  final Box<ServerEntity> serverBox;

  @override
  final Box<ConversationEntity> conversationBox;
}
