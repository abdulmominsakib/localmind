import 'package:flutter_edge_ai/flutter_edge_ai.dart' show PreferredBackend;
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/on_device/data/models/on_device_model.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';

void main() {
  group('effectiveOnDeviceBackend', () {
    test('MLX models always run on the GPU', () {
      final mlx = OnDeviceModel.curatedMlxModels.first;
      expect(
        effectiveOnDeviceBackend(mlx, PreferredBackend.cpu),
        PreferredBackend.gpu,
      );
    });

    test('CPU-only models ignore a GPU preference', () {
      final cpuOnly = OnDeviceModel.curatedModels.firstWhere(
        (m) => m.isCpuOnly && !m.isMlx,
      );
      expect(
        effectiveOnDeviceBackend(cpuOnly, PreferredBackend.gpu),
        PreferredBackend.cpu,
      );
    });

    test('other models follow the preference', () {
      final model = OnDeviceModel.curatedModels.firstWhere(
        (m) => !m.isCpuOnly && !m.isMlx,
      );
      expect(
        effectiveOnDeviceBackend(model, PreferredBackend.cpu),
        PreferredBackend.cpu,
      );
      expect(
        effectiveOnDeviceBackend(model, PreferredBackend.gpu),
        PreferredBackend.gpu,
      );
    });
  });
}
