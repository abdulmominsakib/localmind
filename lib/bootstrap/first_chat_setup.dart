import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/enums.dart';
import '../core/providers/app_providers.dart';
import '../features/chat/providers/model_selection_providers.dart';
import '../features/models/data/models/model_info.dart';
import '../features/on_device/providers/on_device_providers.dart';
import '../features/servers/data/models/server.dart';
import '../features/servers/providers/server_providers.dart';

final firstChatSetupProvider = Provider(FirstChatSetup.new);

/// Coordinates setup across the server, inference and chat providers.
class FirstChatSetup {
  FirstChatSetup(this.ref);
  final Ref ref;

  Future<void> activate(String? modelId) async {
    final servers = await ref.read(serversProvider.future);
    var server = servers.where((s) => s.isOnDevice).firstOrNull;
    if (server == null) {
      server = Server(
        id: onDeviceServerId,
        name: 'On-Device',
        type: ServerType.onDevice,
        host: '',
        port: 0,
        isDefault: true,
        createdAt: DateTime.now(),
        lastConnectedAt: DateTime.now(),
        status: ConnectionStatus.connected,
        iconName: 'strokeRoundedSmartPhone01',
      );
      await ref.read(serversProvider.notifier).addServer(server);
    }

    ModelInfo? selection;
    if (modelId != null) {
      final available = await ref.read(
        availableModelsProvider(server.id).future,
      );
      selection = available.cast<ModelInfo>().firstWhere(
        (m) => m.id == modelId,
      );
      final engine = ref.read(onDeviceEngineProvider);
      if (engine.status != OnDeviceEngineStatus.loaded ||
          engine.loadedModelId != modelId) {
        await ref
            .read(onDeviceEngineProvider.notifier)
            .loadModel(modelId, ref.read(settingsProvider).preferredBackend);
        final result = ref.read(onDeviceEngineProvider);
        if (result.status != OnDeviceEngineStatus.loaded ||
            result.loadedModelId != modelId) {
          throw StateError(result.error ?? modelId);
        }
      }
    }

    await ref.read(serversProvider.notifier).setDefault(server.id);
    ref.read(activeServerIdProvider.notifier).setActiveServer(server);
    if (selection != null) {
      ref.read(selectedModelProvider.notifier).setModel(selection);
    }
    if (!ref.read(settingsProvider).hasCompletedOnboarding) {
      await ref
          .read(settingsProvider.notifier)
          .updateSettings(
            ref.read(settingsProvider).copyWith(hasCompletedOnboarding: true),
          );
    }
  }
}
