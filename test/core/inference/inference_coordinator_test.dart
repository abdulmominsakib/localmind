import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/inference/local_inference.dart';

void main() {
  group('InferenceCoordinator', () {
    test('preempts auxiliary lease when a user turn waits', () async {
      final coordinator = InferenceCoordinator();
      var preempted = false;
      late final InferenceLease auxLease;
      auxLease = coordinator.tryAcquire(
        preemptible: true,
        onPreempt: () {
          preempted = true;
          scheduleMicrotask(auxLease.release);
        },
      )!;

      final userLease = await coordinator.acquireOrWait(
        timeout: const Duration(milliseconds: 500),
      );
      expect(preempted, isTrue);
      expect(userLease, isNotNull);
      userLease!.release();
    });

    test('waits for a draining non-preemptible lease to release', () async {
      final coordinator = InferenceCoordinator();
      final lease = coordinator.tryAcquire()!;
      Timer(const Duration(milliseconds: 25), lease.release);

      final next = await coordinator.acquireOrWait(
        timeout: const Duration(milliseconds: 500),
      );
      expect(next, isNotNull);
      next!.release();
    });

    test('returns null when timeout expires', () async {
      final coordinator = InferenceCoordinator();
      final lease = coordinator.tryAcquire()!;
      addTearDown(lease.release);

      final next = await coordinator.acquireOrWait(
        timeout: const Duration(milliseconds: 30),
      );
      expect(next, isNull);
    });

    test('returns null immediately when cancelSignal fires', () async {
      final coordinator = InferenceCoordinator();
      final lease = coordinator.tryAcquire()!;
      addTearDown(lease.release);
      final cancel = Completer<void>();
      var cancelled = false;

      final future = coordinator.acquireOrWait(
        timeout: const Duration(seconds: 2),
        isCancelled: () => cancelled,
        cancelSignal: cancel.future,
      );
      cancelled = true;
      cancel.complete();

      expect(await future, isNull);
    });

    test('tryAcquire still fails fast when coordinator is held', () {
      final coordinator = InferenceCoordinator();
      final lease = coordinator.tryAcquire()!;
      addTearDown(lease.release);

      expect(coordinator.tryAcquire(), isNull);
    });
  });
}
