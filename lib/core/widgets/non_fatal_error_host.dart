import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;

import '../../l10n/app_localizations.dart';
import '../services/crash_report_service.dart';

/// App-wide [ScaffoldMessengerState] key, passed to `MaterialApp.router` so
/// snackbars can be shown from outside a `Scaffold` subtree.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Shows a snackbar for recoverable I/O errors that escaped uncaught
/// ([CrashReportService.nonFatalErrors]) instead of the crash screen.
///
/// Place it below `MaterialApp`'s localizations (e.g. in its `builder`).
class NonFatalErrorHost extends StatefulWidget {
  const NonFatalErrorHost({
    required this.child,
    this.messengerKey,
    this.errors,
    super.key,
  });

  final Widget child;

  /// Defaults to [rootScaffoldMessengerKey].
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  /// Defaults to [CrashReportService.nonFatalErrors].
  final Stream<Object>? errors;

  @override
  State<NonFatalErrorHost> createState() => _NonFatalErrorHostState();
}

class _NonFatalErrorHostState extends State<NonFatalErrorHost> {
  static const Duration _repeatCooldown = Duration(seconds: 10);

  StreamSubscription<Object>? _subscription;
  String? _lastMessage;
  DateTime? _lastShownAt;

  @override
  void initState() {
    super.initState();
    _subscription =
        (widget.errors ?? CrashReportService.instance.nonFatalErrors).listen(
          _onError,
        );
  }

  void _onError(Object error) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger =
        (widget.messengerKey ?? rootScaffoldMessengerKey).currentState;
    if (l10n == null || messenger == null) return;
    final message = error is PlatformException
        ? l10n.something_went_wrong
        : l10n.connection_error;
    // A background loop that keeps failing (e.g. polling an unreachable
    // server) would otherwise re-show the same snackbar every few seconds.
    final now = DateTime.now();
    final lastShownAt = _lastShownAt;
    if (message == _lastMessage &&
        lastShownAt != null &&
        now.difference(lastShownAt) < _repeatCooldown) {
      return;
    }
    _lastMessage = message;
    _lastShownAt = now;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
