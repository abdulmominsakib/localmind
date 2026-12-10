import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/cloud_sync/data/models/cloud_sync_models.dart';
import 'package:localmind/features/cloud_sync/data/repositories/cloud_sync_local_repository.dart';
import 'package:localmind/features/cloud_sync/providers/cloud_sync_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingLocalRepository extends CloudSyncLocalRepository {
  _FailingLocalRepository(super.preferences);

  @override
  S3SyncConfig? loadConfig() => const S3SyncConfig(
    endpoint: 'https://s3.example.com',
    bucket: 'bucket',
    enabled: true,
  );

  @override
  Future<CloudSyncCredentials?> loadCredentials() =>
      throw const FileSystemException('keystore unavailable');

  @override
  Future<void> disconnect() =>
      throw const FileSystemException('cannot delete journal');
}

void main() {
  Future<ProviderContainer> makeContainer() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        cloudSyncLocalRepositoryProvider.overrideWithValue(
          _FailingLocalRepository(preferences),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'syncNow turns a credential load failure into the error phase',
    () async {
      final container = await makeContainer();
      final controller = container.read(cloudSyncControllerProvider.notifier);

      await controller.syncNow();

      final status = container.read(cloudSyncControllerProvider);
      expect(status.phase, CloudSyncPhase.error);
      expect(status.message, contains('keystore unavailable'));
    },
  );

  test('syncNow rethrows the load failure only when asked', () async {
    final container = await makeContainer();
    final controller = container.read(cloudSyncControllerProvider.notifier);

    await expectLater(
      controller.syncNow(rethrowErrors: true),
      throwsA(isA<FileSystemException>()),
    );
    expect(
      container.read(cloudSyncControllerProvider).phase,
      CloudSyncPhase.error,
    );
  });

  test('disconnect reports a storage failure instead of throwing', () async {
    final container = await makeContainer();
    final controller = container.read(cloudSyncControllerProvider.notifier);

    await controller.disconnect();

    final status = container.read(cloudSyncControllerProvider);
    expect(status.phase, CloudSyncPhase.error);
    expect(status.message, contains('cannot delete journal'));
  });
}
