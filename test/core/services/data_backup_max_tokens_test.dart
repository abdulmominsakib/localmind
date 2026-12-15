import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/services/data_backup_service.dart';
import 'package:localmind/core/storage/entities.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/objectbox.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return '/tmp/localmind-test-docs';
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, null);
  });

  test(
    'DataBackupService import validates Conversation.maxTokens via AppSettings.maxTokensFrom',
    () async {
      final convBox = _FakeConversationBox();
      final store = _FakeStore({
        ConversationEntity: convBox,
        MessageEntity: _EmptyBox<MessageEntity>(),
        PersonaEntity: _EmptyBox<PersonaEntity>(),
        SavedMessageEntity: _EmptyBox<SavedMessageEntity>(),
        SavedMessageFolderEntity: _EmptyBox<SavedMessageFolderEntity>(),
        ServerEntity: _EmptyBox<ServerEntity>(),
        ConversationFolderEntity: _EmptyBox<ConversationFolderEntity>(),
      });

      final now = '2026-12-15T00:00:00.000Z';
      final payload = jsonEncode({
        'conversations': [
          {
            'id': 'c-valid',
            'createdAt': now,
            'updatedAt': now,
            'maxTokens': 4096,
          },
          {
            'id': 'c-over',
            'createdAt': now,
            'updatedAt': now,
            'maxTokens': 999999999,
          },
          {'id': 'c-zero', 'createdAt': now, 'updatedAt': now, 'maxTokens': 0},
          {'id': 'c-neg', 'createdAt': now, 'updatedAt': now, 'maxTokens': -50},
          {
            'id': 'c-bad-type',
            'createdAt': now,
            'updatedAt': now,
            'maxTokens': 'many',
          },
        ],
      });

      await DataBackupService().importFromJson(store, payload);

      final byId = {for (final e in convBox.items) e.id: e.maxTokens};
      expect(byId['c-valid'], 4096);
      expect(byId['c-over'], AppSettings.maxTokensLimit);
      expect(byId['c-zero'], isNull);
      expect(byId['c-neg'], isNull);
      expect(byId['c-bad-type'], isNull);
    },
  );
}

class _FakeStore extends Fake implements Store {
  _FakeStore(this._boxes);
  final Map<Type, Object> _boxes;

  @override
  Box<T> box<T>() => _boxes[T] as Box<T>;

  @override
  Future<R> runInTransactionAsync<R, P>(
    TxMode mode,
    R Function(Store, P) callback,
    P param,
  ) async => callback(this, param);
}

class _FakeConversationBox extends Fake implements Box<ConversationEntity> {
  final List<ConversationEntity> items = [];
  int _nextId = 1;

  @override
  QueryBuilder<ConversationEntity> query([Condition<ConversationEntity>? qc]) =>
      _NullQueryBuilder<ConversationEntity>();

  @override
  int put(ConversationEntity entity, {PutMode mode = PutMode.put}) {
    if (entity.internalId == 0) entity.internalId = _nextId++;
    items.add(entity);
    return entity.internalId;
  }
}

class _EmptyBox<T> extends Fake implements Box<T> {}

class _NullQueryBuilder<T> extends Fake implements QueryBuilder<T> {
  @override
  Query<T> build() => _NullQuery<T>();
}

class _NullQuery<T> extends Fake implements Query<T> {
  @override
  T? findFirst() => null;

  @override
  void close() {}
}
