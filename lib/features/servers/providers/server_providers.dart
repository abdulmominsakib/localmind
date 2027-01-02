import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/server.dart';
import '../data/models/stable_diffusion_options.dart';
import '../../../core/models/enums.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/storage_providers.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/storage/entities.dart';
import '../../models/data/model_cache.dart';

import '../../../objectbox.g.dart';
import '../../models/data/models/model_info.dart';
import '../../on_device/providers/on_device_providers.dart';
import '../../on_device/data/models/on_device_model.dart';

final _modelCache = ModelCache();

void invalidateAvailableModelsCache(String serverId) {
  _modelCache.invalidate(serverId);
}

void invalidateAllAvailableModelsCache() {
  _modelCache.invalidateAll();
}

final serversProvider = AsyncNotifierProvider<ServersNotifier, List<Server>>(
  () {
    return ServersNotifier();
  },
);

final activeServerIdProvider =
    NotifierProvider<ActiveServerIdNotifier, String?>(() {
      return ActiveServerIdNotifier();
    });

/// The id of the On-Device server created at startup.
const onDeviceServerId = 'on-device';

class ActiveServerIdNotifier extends Notifier<String?> {
  static const storageKey = 'defaultServerId';
  static const _key = storageKey;

  @override
  String? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getString(_key);
  }

  void setActiveServerId(String? id) {
    state = id;
    final prefs = ref.read(sharedPreferencesProvider);
    if (id != null) {
      prefs.setString(_key, id);
    } else {
      prefs.remove(_key);
    }
  }

  void setActiveServer(Server? server) {
    setActiveServerId(server?.id);
  }
}

final activeServerProvider = NotifierProvider<ActiveServerNotifier, Server?>(
  () {
    return ActiveServerNotifier();
  },
);

class ActiveServerNotifier extends Notifier<Server?> {
  @override
  Server? build() {
    final activeId = ref.watch(activeServerIdProvider);
    final servers = ref.watch(serversProvider).value ?? [];
    return _resolveServer(servers, activeId);
  }

  Server? _resolveServer(List<Server> servers, String? defaultServerId) {
    if (servers.isEmpty) return null;

    if (defaultServerId != null && defaultServerId.isNotEmpty) {
      final matching = servers.where((s) => s.id == defaultServerId);
      if (matching.isNotEmpty) return matching.first;
    }

    final defaults = servers.where((s) => s.isDefault);
    return defaults.isNotEmpty ? defaults.first : servers.first;
  }

  void setActiveServer(Server? server) {
    ref.read(activeServerIdProvider.notifier).setActiveServer(server);
    state = server;
  }
}

final connectionStatusProvider =
    NotifierProvider<ConnectionStatusNotifier, ConnectionStatus>(() {
      return ConnectionStatusNotifier();
    });

final loadedModelsRefreshProvider =
    NotifierProvider<LoadedModelsRefreshNotifier, int>(() {
      return LoadedModelsRefreshNotifier();
    });

class LoadedModelsRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() {
    state++;
  }
}

final loadedModelsProvider = FutureProvider.family<Set<String>, Server>((
  ref,
  server,
) async {
  ref.watch(loadedModelsRefreshProvider);

  if (server.type == ServerType.onDevice || server.id == 'on-device') {
    final engineState = ref.watch(onDeviceEngineProvider);
    return engineState.status == OnDeviceEngineStatus.loaded &&
            engineState.loadedModelId != null
        ? {engineState.loadedModelId!}
        : {};
  }

  if (server.type == ServerType.openAICompatible ||
      server.type == ServerType.openRouter ||
      server.type == ServerType.requesty ||
      server.type == ServerType.standardCompute ||
      server.type == ServerType.quickSilverPro) {
    return <String>{};
  }

  final apiService = ref.watch(serverApiServiceProvider);
  try {
    return await apiService.fetchRunningModels(server);
  } catch (e) {
    return {};
  }
});

String _imageModelIdsKey(String serverId) => 'imageModelIds.$serverId';

final manualImageModelIdsProvider =
    NotifierProvider.family<ManualImageModelIdsNotifier, List<String>, String>(
      ManualImageModelIdsNotifier.new,
    );

class ManualImageModelIdsNotifier extends Notifier<List<String>> {
  ManualImageModelIdsNotifier(this.serverId);

  final String serverId;

  @override
  List<String> build() =>
      ref
          .watch(sharedPreferencesProvider)
          .getStringList(_imageModelIdsKey(serverId)) ??
      const [];

  Future<void> setIds(String input) async {
    final ids = input
        .split(RegExp(r'[,\n]'))
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    final prefs = ref.read(sharedPreferencesProvider);
    final key = _imageModelIdsKey(serverId);
    final saved = ids.isEmpty
        ? await prefs.remove(key)
        : await prefs.setStringList(key, ids);
    if (!saved) throw StateError('Could not save image model IDs');
    if (ref.mounted) state = ids;
  }
}

String _stableDiffusionOptionsKey(String serverId) =>
    'stableDiffusionOptions.$serverId';

final stableDiffusionOptionsProvider =
    NotifierProvider.family<
      StableDiffusionOptionsNotifier,
      StableDiffusionOptions,
      String
    >(StableDiffusionOptionsNotifier.new);

class StableDiffusionOptionsNotifier extends Notifier<StableDiffusionOptions> {
  StableDiffusionOptionsNotifier(this.serverId);

  final String serverId;

  @override
  StableDiffusionOptions build() => StableDiffusionOptions.decode(
    ref
        .watch(sharedPreferencesProvider)
        .getString(_stableDiffusionOptionsKey(serverId)),
  );

  Future<void> save(StableDiffusionOptions options) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final key = _stableDiffusionOptionsKey(serverId);
    final saved = options.isDefault
        ? await prefs.remove(key)
        : await prefs.setString(key, options.encode());
    if (!saved) throw StateError('Could not save Stable Diffusion options');
    if (ref.mounted) state = options;
  }
}

final additionalImageModelsProvider = FutureProvider.autoDispose
    .family<List<ModelInfo>, String>((ref, serverId) async {
      final server = (ref.watch(serversProvider).value ?? [])
          .where((server) => server.id == serverId)
          .firstOrNull;
      if (server == null) return [];
      if (server.type == ServerType.openRouter) {
        return ref
            .watch(serverApiServiceProvider)
            .fetchOpenRouterImageModels(server);
      }
      if (server.type != ServerType.openAICompatible) return [];
      return [
        for (final id in ref.watch(manualImageModelIdsProvider(serverId)))
          ModelInfo(
            id: id,
            name: id,
            serverType: server.type,
            serverId: serverId,
            isImageGeneration: true,
          ),
      ];
    });

final availableModelsProvider = FutureProvider.family<List<dynamic>, String>((
  ref,
  serverId,
) async {
  final serversAsync = ref.watch(serversProvider);
  final servers = serversAsync.value ?? [];
  final server = servers.firstWhere(
    (s) => s.id == serverId,
    orElse: () => throw Exception('Server not found'),
  );
  final apiService = ref.watch(serverApiServiceProvider);

  if (server.type == ServerType.onDevice || server.id == 'on-device') {
    final models = ref
        .watch(onDeviceModelsProvider)
        .map(
          (m) => ModelInfo(
            id: m.id,
            name: m.name,
            description: m.description,
            parameterCount: double.tryParse(
              m.parameterLabel.replaceAll(RegExp(r'[^0-9\.]'), ''),
            ),
            contextLength: m.effectiveMaxContextLength,
            fileSize: m.fileSizeBytes,
            quantization: m.format == OnDeviceModelFormat.gguf
                ? 'GGUF'
                : m.format == OnDeviceModelFormat.mlx
                ? 'MLX 4-bit'
                : m.format == OnDeviceModelFormat.builtIn
                ? 'System AI'
                : null,
            architecture: m.runtime == OnDeviceModelRuntime.llamaCpp
                ? 'llama.cpp'
                : m.runtime == OnDeviceModelRuntime.mlx
                ? 'Apple MLX'
                : m.isBuiltIn
                ? 'Built-in OS AI'
                : null,
            serverType: ServerType.onDevice,
            serverId: server.id,
            modifiedAt: m.importedAt,
            onDeviceRuntime: m.runtime,
            onDeviceFormat: m.format,
            localPath: m.localPath,
            supportsVision: m.supportsVision,
            supportsReasoning: m.supportsThinking,
            supportsToolUse: m.supportsFunctionCalling,
          ),
        )
        .toList();
    _modelCache.put(serverId, models);
    return models;
  }

  final cached = _modelCache.get(serverId);
  if (cached != null) return cached;

  final models = await apiService.fetchModels(server);
  _modelCache.put(serverId, models);
  return models;
});

class ServersNotifier extends AsyncNotifier<List<Server>> {
  @override
  Future<List<Server>> build() async {
    return _loadAll();
  }

  Future<List<Server>> _loadAll() async {
    if (!ref.mounted) return [];
    final db = ref.read(databaseProvider);
    final entities = db.serverBox.getAll();

    // Group entities by id to detect and remove duplicate records.
    final entitiesById = <String, List<ServerEntity>>{};
    for (final entity in entities) {
      entitiesById.putIfAbsent(entity.id, () => []).add(entity);
    }

    final sanitizedEntities = <ServerEntity>[];
    for (final entry in entitiesById.entries) {
      final list = entry.value;
      if (list.length == 1) {
        sanitizedEntities.add(list.first);
      } else {
        // Prefer isDefault, then entity whose typeIndex matches the resolved domain type,
        // then lowest internalId.
        list.sort((a, b) {
          if (a.isDefault != b.isDefault) {
            return a.isDefault ? -1 : 1;
          }
          final aResolved = a.toDomain().type.index == a.typeIndex;
          final bResolved = b.toDomain().type.index == b.typeIndex;
          if (aResolved != bResolved) {
            return aResolved ? -1 : 1;
          }
          return a.internalId.compareTo(b.internalId);
        });

        final keep = list.first;
        sanitizedEntities.add(keep);

        for (var i = 1; i < list.length; i++) {
          db.serverBox.remove(list[i].internalId);
        }
      }
    }

    // Persist any healed typeIndex back to ObjectBox.
    for (final entity in sanitizedEntities) {
      final domain = entity.toDomain();
      if (entity.typeIndex != domain.type.index) {
        entity.typeIndex = domain.type.index;
        db.serverBox.put(entity);
      }
    }

    _mergeOnDeviceServers(sanitizedEntities);

    return sanitizedEntities.map((e) => e.toDomain()).toList();
  }

  /// Keeps a single On-Device server. Onboarding used to add a second one
  /// beside the one created at startup, and On-Device servers can't be
  /// deleted from the UI (#165). Chats, the default flag and the active
  /// selection of each duplicate move to the one that is kept.
  void _mergeOnDeviceServers(List<ServerEntity> entities) {
    final onDevice = [
      for (final entity in entities)
        if (entity.toDomain().isOnDevice) entity,
    ];
    if (onDevice.length < 2) return;
    final keep = onDevice.firstWhere(
      (entity) => entity.id == onDeviceServerId,
      orElse: () => onDevice.first,
    );
    final db = ref.read(databaseProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    var keepIsDefault = keep.isDefault;
    for (final duplicate in onDevice) {
      if (identical(duplicate, keep)) continue;
      keepIsDefault = keepIsDefault || duplicate.isDefault;
      // Runs once per affected install, so a full scan is fine.
      final conversations = [
        for (final conversation in db.conversationBox.getAll())
          if (conversation.serverId == duplicate.id) conversation,
      ];
      for (final conversation in conversations) {
        conversation.serverId = keep.id;
      }
      if (conversations.isNotEmpty) {
        db.conversationBox.putMany(conversations);
      }
      if (prefs.getString(ActiveServerIdNotifier.storageKey) == duplicate.id) {
        prefs.setString(ActiveServerIdNotifier.storageKey, keep.id);
      }
      db.serverBox.remove(duplicate.internalId);
      entities.remove(duplicate);
    }
    if (keepIsDefault != keep.isDefault) {
      keep.isDefault = keepIsDefault;
      db.serverBox.put(keep);
    }
  }

  Future<void> addServer(Server server) async {
    if (!ref.mounted) return;
    final db = ref.read(databaseProvider);
    final existing = db.serverBox
        .getAll()
        .where((e) => e.id == server.id)
        .firstOrNull;

    final entity = ServerEntity.fromDomain(server);
    if (existing != null) {
      entity.internalId = existing.internalId;
    }
    db.serverBox.put(entity);
    invalidateAvailableModelsCache(server.id);
    final data = await _loadAll();
    if (ref.mounted) {
      state = AsyncData(data);
    }
  }

  Future<void> updateServer(Server server) async {
    if (!ref.mounted) return;
    final db = ref.read(databaseProvider);
    final query = db.serverBox
        .query(ServerEntity_.id.equals(server.id))
        .build();
    final existing = query.findFirst();
    query.close();

    final entity = ServerEntity.fromDomain(server);
    if (existing != null) {
      entity.internalId = existing.internalId;
    }
    db.serverBox.put(entity);
    invalidateAvailableModelsCache(server.id);
    final data = await _loadAll();
    if (ref.mounted) {
      state = AsyncData(data);
    }
  }

  Future<void> deleteServer(String serverId) async {
    if (!ref.mounted) return;
    final db = ref.read(databaseProvider);
    final query = db.serverBox.query(ServerEntity_.id.equals(serverId)).build();
    db.serverBox.removeMany(query.findIds());
    query.close();
    invalidateAvailableModelsCache(serverId);
    final prefs = ref.read(sharedPreferencesProvider);
    final imageKey = _imageModelIdsKey(serverId);
    if (prefs.containsKey(imageKey)) await prefs.remove(imageKey);
    final sdKey = _stableDiffusionOptionsKey(serverId);
    if (prefs.containsKey(sdKey)) await prefs.remove(sdKey);
    if (!ref.mounted) return;
    ref.read(settingsProvider.notifier).forgetServerModelMaxTokens(serverId);
    ref.invalidate(manualImageModelIdsProvider(serverId));
    ref.invalidate(stableDiffusionOptionsProvider(serverId));
    final data = await _loadAll();
    if (ref.mounted) {
      state = AsyncData(data);
    }
  }

  /// Marks [serverId] as the default server, or clears the default when it
  /// is null.
  Future<void> setDefault(String? serverId) async {
    if (!ref.mounted) return;
    final db = ref.read(databaseProvider);
    final servers = state.value ?? [];
    final updatedServers = servers.map((s) {
      return s.copyWith(isDefault: s.id == serverId);
    }).toList();

    for (final server in updatedServers) {
      final query = db.serverBox
          .query(ServerEntity_.id.equals(server.id))
          .build();
      final existing = query.findFirst();
      query.close();

      final entity = ServerEntity.fromDomain(server);
      if (existing != null) {
        entity.internalId = existing.internalId;
      }
      db.serverBox.put(entity);
      invalidateAvailableModelsCache(server.id);
    }
    final data = await _loadAll();
    if (ref.mounted) {
      state = AsyncData(data);
    }
  }

  Future<void> updateServerStatus(
    String serverId,
    ConnectionStatus status,
  ) async {
    final servers = state.value ?? [];
    final index = servers.indexWhere((s) => s.id == serverId);
    if (index == -1) return;
    final server = servers[index];
    if (server.status == status) return;

    final updatedServer = server.copyWith(
      status: status,
      lastConnectedAt: status == ConnectionStatus.connected
          ? DateTime.now()
          : server.lastConnectedAt,
    );
    final db = ref.read(databaseProvider);

    final query = db.serverBox
        .query(ServerEntity_.id.equals(updatedServer.id))
        .build();
    final existing = query.findFirst();
    query.close();

    final entity = ServerEntity.fromDomain(updatedServer);
    if (existing != null) {
      entity.internalId = existing.internalId;
    }
    db.serverBox.put(entity);
    invalidateAvailableModelsCache(updatedServer.id);

    if (!ref.mounted) return;
    state = AsyncData(await _loadAll());
  }

  Future<ConnectionStatus> testConnection(
    String serverId,
    dynamic apiService,
  ) async {
    final servers = state.value ?? [];
    final index = servers.indexWhere((s) => s.id == serverId);
    if (index == -1) return ConnectionStatus.disconnected;
    final server = servers[index];

    if (server.type == ServerType.onDevice || server.id == 'on-device') {
      await updateServerStatus(serverId, ConnectionStatus.connected);
      return ConnectionStatus.connected;
    }

    final isConnected = await apiService.testConnection(server);
    if (!ref.mounted) {
      return isConnected
          ? ConnectionStatus.connected
          : ConnectionStatus.disconnected;
    }
    final status = isConnected
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;

    await updateServerStatus(serverId, status);
    return status;
  }

  Future<void> testAllConnections(dynamic apiService) async {
    final servers = state.value ?? [];
    for (final server in servers) {
      if (!ref.mounted) return;
      await testConnection(server.id, apiService);
    }
  }
}

class ConnectionStatusNotifier extends Notifier<ConnectionStatus> {
  int _checkGeneration = 0;

  @override
  ConnectionStatus build() {
    final activeServer = ref.watch(activeServerProvider);
    final apiService = ref.watch(serverApiServiceProvider);

    if (activeServer == null) {
      return ConnectionStatus.disconnected;
    }

    if (activeServer.type == ServerType.onDevice ||
        activeServer.id == 'on-device') {
      return ConnectionStatus.connected;
    }

    final generation = ++_checkGeneration;
    Future.microtask(
      () => _checkConnection(activeServer, apiService, generation),
    );
    return ConnectionStatus.checking;
  }

  Future<void> _checkConnection(
    Server server,
    dynamic apiService,
    int generation,
  ) async {
    try {
      final isConnected = await apiService.testConnection(server);
      if (!ref.mounted || generation != _checkGeneration) return;
      state = isConnected
          ? ConnectionStatus.connected
          : ConnectionStatus.disconnected;
    } catch (e) {
      if (!ref.mounted || generation != _checkGeneration) return;
      state = ConnectionStatus.error;
    }
  }

  Future<void> refresh() async {
    if (!ref.mounted) return;
    final activeServer = ref.read(activeServerProvider);
    final apiService = ref.read(serverApiServiceProvider);
    if (activeServer != null) {
      state = ConnectionStatus.checking;
      final generation = ++_checkGeneration;
      await _checkConnection(activeServer, apiService, generation);
    }
  }
}

/// Every image model on every server, for pickers that are not tied to the
/// active server (the picture-tag image model). A server that cannot be
/// reached is skipped rather than failing the whole list.
final allImageModelsProvider = FutureProvider.autoDispose<List<ModelInfo>>((
  ref,
) async {
  final servers = (ref.watch(serversProvider).value ?? const <Server>[]).where(
    (server) => !server.isOnDevice,
  );
  final models = <String, ModelInfo>{};
  void addAll(Iterable<dynamic> items) {
    for (final model in items.whereType<ModelInfo>()) {
      if (!model.isImageGeneration) continue;
      models.putIfAbsent('${model.serverId}\n${model.id}', () => model);
    }
  }

  await Future.wait([
    for (final server in servers) ...[
      ref
          .watch(availableModelsProvider(server.id).future)
          .then(addAll, onError: (_) {}),
      ref
          .watch(additionalImageModelsProvider(server.id).future)
          .then(addAll, onError: (_) {}),
    ],
  ]);
  return models.values.toList();
});
