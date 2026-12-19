import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../logger/app_logger.dart';
import '../utils/async_operation_queue.dart';

/// Chat and TTS downloads share one window flag. CPU and Wi-Fi locks belong
/// to the native foreground service and remain independent of screen state.
class ScreenAwake with WidgetsBindingObserver {
  ScreenAwake({Future<void> Function(bool)? toggle})
    : _toggle = toggle ?? _setEnabled;

  static final shared = ScreenAwake();
  static Future<void> _setEnabled(bool enabled) =>
      WakelockPlus.toggle(enable: enabled);

  final Future<void> Function(bool) _toggle;
  final _updates = AsyncOperationQueue();
  int _holders = 0;
  bool _enabled = false;
  bool _resumed = false;

  void acquire() {
    if (++_holders != 1) return;
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    _resumed =
        binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    _sync();
  }

  void release() {
    if (_holders == 0 || --_holders != 0) return;
    WidgetsBinding.instance.removeObserver(this);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    unawaited(
      _updates.run(() async {
        final wanted = _holders > 0 && _resumed;
        if (_enabled == wanted) return;
        try {
          await _toggle(wanted);
          _enabled = wanted;
        } catch (error) {
          // Activity teardown can race the method channel. Never block a
          // download or service teardown on the optional display lock.
          Log.warning('Could not change screen wake lock: $error');
          _enabled = false;
        }
      }),
    );
  }
}
