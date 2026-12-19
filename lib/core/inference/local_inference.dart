import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Synthetic message ids whose presence signals an auxiliary generation
/// (title, smart-reply, AI-suggested user message) rather than a real chat
/// turn. Auxiliary runs are preemptible by user turns and isolated from any
/// retained chat session so they never block the user or bleed into history.
/// Keep this list in sync with the synthetic ids emitted by
/// `title_generation_service.dart` and `smart_reply_service.dart`.
const Set<String> auxiliaryOnDeviceMessageIds = {
  'title-generation-prompt',
  'smart-reply-prompt',
  'ai-user-response-prompt',
};

/// One owner across generation and model transitions. Model changes wait for
/// native cleanup, and incoming HTTP requests never join the wait queue.
class InferenceCoordinator {
  Completer<void>? _active;
  bool _activeIsPreemptible = false;
  void Function()? _activeOnPreempt;
  int _waiting = 0;
  Completer<void>? _transitionReleased;
  final _retainedSessions = <Future<void> Function()>{};

  /// Attempts to acquire the coordinator immediately without waiting.
  ///
  /// When [preemptible] is true, a later [acquireOrWait] call with
  /// `preemptAuxiliary: true` may invoke [onPreempt] so a user turn does not
  /// fail with a busy error behind background work.
  InferenceLease? tryAcquire({
    bool preemptible = false,
    void Function()? onPreempt,
  }) {
    if (_active != null || _waiting != 0) return null;
    return _acquire(preemptible: preemptible, onPreempt: onPreempt);
  }

  /// Acquires the coordinator lease, waiting up to [timeout] for an active
  /// lease or transition to release.
  ///
  /// When [preemptAuxiliary] is true and the current owner acquired its lease
  /// with `preemptible: true`, its `onPreempt` callback is invoked once so it
  /// can yield promptly. Returns `null` if cancelled or if [timeout] expires.
  Future<InferenceLease?> acquireOrWait({
    required Duration timeout,
    bool preemptAuxiliary = true,
    bool Function()? isCancelled,
    Future<void>? cancelSignal,
  }) async {
    final deadline = DateTime.now().add(timeout);
    Completer<void>? preemptedOwner;

    while (true) {
      if (isCancelled?.call() == true) return null;
      if (_active == null && _waiting == 0) {
        return _acquire();
      }

      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) return null;

      final active = _active;
      if (preemptAuxiliary &&
          active != null &&
          _activeIsPreemptible &&
          !identical(preemptedOwner, active)) {
        preemptedOwner = active;
        final onPreempt = _activeOnPreempt;
        _activeOnPreempt = null;
        if (onPreempt != null) {
          try {
            onPreempt();
          } catch (_) {
            // Never let a preemption callback wedge the wait loop.
          }
        }
      }

      final waiter =
          active?.future ?? (_transitionReleased ??= Completer<void>()).future;
      final timerCompleter = Completer<void>();
      final timer = Timer(remaining, () {
        if (!timerCompleter.isCompleted) timerCompleter.complete();
      });
      try {
        await Future.any([waiter, timerCompleter.future, ?cancelSignal]);
      } finally {
        timer.cancel();
      }
    }
  }

  InferenceLease _acquire({
    bool preemptible = false,
    void Function()? onPreempt,
  }) {
    final active = _active = Completer<void>();
    _activeIsPreemptible = preemptible;
    _activeOnPreempt = onPreempt;
    return InferenceLease(() {
      if (identical(_active, active)) {
        _active = null;
        _activeIsPreemptible = false;
        _activeOnPreempt = null;
      }
      if (!active.isCompleted) active.complete();
      if (_active == null && _waiting == 0) {
        _notifyTransitionReleased();
      }
    });
  }

  void _notifyTransitionReleased() {
    final released = _transitionReleased;
    _transitionReleased = null;
    if (released != null && !released.isCompleted) released.complete();
  }

  Future<T> transition<T>(Future<T> Function() operation) async {
    _waiting++;
    try {
      while (_active != null) {
        await _active!.future;
      }
    } catch (_) {
      _waiting--;
      if (_active == null && _waiting == 0) {
        _notifyTransitionReleased();
      }
      rethrow;
    }
    _waiting--;
    final lease = _acquire();
    try {
      await clearRetainedSessions();
      return await operation();
    } finally {
      lease.release();
    }
  }

  void retain(Future<void> Function() close) => _retainedSessions.add(close);
  void forget(Future<void> Function() close) => _retainedSessions.remove(close);

  Future<void> clearRetainedSessions() async {
    for (final close in _retainedSessions.toList()) {
      await close();
    }
  }
}

class InferenceLease {
  InferenceLease(this._release);
  void Function()? _release;

  void release() {
    final release = _release;
    _release = null;
    release?.call();
  }
}

final inferenceCoordinatorProvider = Provider<InferenceCoordinator>(
  (ref) => InferenceCoordinator(),
);

final localInferenceProvider = Provider<LocalInference?>((ref) => null);

final localInferenceModelProvider = Provider<LocalInferenceModel?>(
  (ref) => ref.watch(localInferenceProvider)?.model,
);

abstract interface class LocalInference {
  LocalInferenceModel? get model;
  Stream<InferenceEvent> generate(
    InferenceRequest request,
    InferenceCancellation cancellation,
  );
}

class LocalInferenceModel {
  const LocalInferenceModel(
    this.id, {
    required this.supportsTools,
    required this.supportsSampling,
  });
  final String id;
  final bool supportsTools;
  final bool supportsSampling;
}

enum InferenceRole { system, user, assistant, tool }

class InferenceMessage {
  const InferenceMessage(
    this.role,
    this.text, {
    this.calls = const [],
    this.toolCallId,
  });
  final InferenceRole role;
  final String text;
  final List<InferenceToolCall> calls;
  final String? toolCallId;
}

class InferenceTool {
  const InferenceTool(this.name, this.description, this.parameters);
  final String name;
  final String description;
  final Map<String, dynamic> parameters;
}

class InferenceToolCall {
  const InferenceToolCall(this.name, this.arguments, {this.id});
  final String name;
  final String arguments;
  final String? id;
}

class InferenceRequest {
  const InferenceRequest({
    required this.model,
    required this.messages,
    required this.tools,
    this.temperature,
    this.topP,
    this.maxTokens,
  });
  final String model;
  final List<InferenceMessage> messages;
  final List<InferenceTool> tools;
  final double? temperature;
  final double? topP;
  final int? maxTokens;
}

sealed class InferenceEvent {
  const InferenceEvent();
}

class InferenceText extends InferenceEvent {
  const InferenceText(this.text);
  final String text;
}

class InferenceCall extends InferenceEvent {
  const InferenceCall(this.call);
  final InferenceToolCall call;
}

class InferenceFinished extends InferenceEvent {
  const InferenceFinished({this.length = false});
  final bool length;
}

/// Native adapters race the pending stream read against this signal and
/// await their native stream's cancellation before returning.
class InferenceCancellation {
  final _cancelled = Completer<bool>();
  bool get isCancelled => _cancelled.isCompleted;

  void cancel() {
    if (!isCancelled) _cancelled.complete(false);
  }

  Future<bool> moveNext<T>(StreamIterator<T> iterator) => isCancelled
      ? Future.value(false)
      : Future.any([iterator.moveNext(), _cancelled.future]);
}
