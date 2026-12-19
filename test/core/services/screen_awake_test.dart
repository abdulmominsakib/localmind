import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/services/screen_awake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('overlapping downloads and chat share one window update', () async {
    final changes = <bool>[];
    final lock = ScreenAwake(toggle: (enabled) async => changes.add(enabled));
    lock.acquire();
    lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
    lock.acquire();
    await pumpEventQueue();
    lock.release();
    await pumpEventQueue();
    expect(changes, [true]);
    lock.didChangeAppLifecycleState(AppLifecycleState.paused);
    await pumpEventQueue();
    lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await pumpEventQueue();
    lock.release();
    await pumpEventQueue();
    expect(changes, [true, false, true, false]);
  });

  test('a pending enable cannot leave the display on after release', () async {
    final changes = <bool>[];
    final gate = Completer<void>();
    final lock = ScreenAwake(
      toggle: (enabled) async {
        changes.add(enabled);
        await gate.future;
      },
    );
    lock.acquire();
    lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await pumpEventQueue();
    lock.release();
    gate.complete();
    await pumpEventQueue();
    expect(changes, [true, false]);
  });
}
