import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/app_update_providers.dart';
import '../services/app_update_service.dart';

/// Offers Google Play updates once the app shell is on screen.
///
/// The check waits [delay] so it does not compete with startup work, and a
/// downloaded flexible update is only installed when the user taps Restart.
class AppUpdateHost extends ConsumerStatefulWidget {
  const AppUpdateHost({
    required this.child,
    this.delay = const Duration(seconds: 4),
    super.key,
  });

  final Widget child;
  final Duration delay;

  @override
  ConsumerState<AppUpdateHost> createState() => _AppUpdateHostState();
}

class _AppUpdateHostState extends ConsumerState<AppUpdateHost> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () => unawaited(_check()));
  }

  Future<void> _check() async {
    final service = ref.read(appUpdateServiceProvider);
    final outcome = await service.checkAndPrompt();
    if (!mounted || outcome != AppUpdateOutcome.readyToInstall) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (l10n == null || messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.app_update_ready),
        duration: const Duration(days: 1),
        showCloseIcon: true,
        action: SnackBarAction(
          label: l10n.app_update_restart,
          onPressed: () => unawaited(service.installDownloadedUpdate()),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
