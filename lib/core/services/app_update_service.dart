import 'dart:io';

import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logger/app_logger.dart';

/// What Google Play reports about a newer release of this install.
class AppUpdateSnapshot {
  const AppUpdateSnapshot({
    required this.isAvailable,
    required this.isDownloaded,
    required this.immediateAllowed,
    required this.flexibleAllowed,
    this.stalenessDays,
    this.priority = 0,
  });

  /// A newer release can be installed.
  final bool isAvailable;

  /// A flexible update already finished downloading and waits for a restart.
  final bool isDownloaded;
  final bool immediateAllowed;
  final bool flexibleAllowed;

  /// Days since Play learned about the update, when Play knows.
  final int? stalenessDays;

  /// Release priority set in the Play Console (0–5).
  final int priority;
}

abstract class AppUpdateClient {
  bool get isSupported;
  Future<AppUpdateSnapshot> check();

  /// Returns whether the user accepted the update.
  Future<bool> performImmediateUpdate();

  /// Returns whether the update was accepted and finished downloading.
  Future<bool> startFlexibleUpdate();
  Future<void> completeFlexibleUpdate();
}

class PlayAppUpdateClient implements AppUpdateClient {
  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<AppUpdateSnapshot> check() async {
    final info = await InAppUpdate.checkForUpdate();
    return AppUpdateSnapshot(
      isAvailable:
          info.updateAvailability == UpdateAvailability.updateAvailable ||
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress,
      isDownloaded: info.installStatus == InstallStatus.downloaded,
      immediateAllowed: info.immediateUpdateAllowed,
      flexibleAllowed: info.flexibleUpdateAllowed,
      stalenessDays: info.clientVersionStalenessDays,
      priority: info.updatePriority,
    );
  }

  @override
  Future<bool> performImmediateUpdate() async =>
      await InAppUpdate.performImmediateUpdate() == AppUpdateResult.success;

  @override
  Future<bool> startFlexibleUpdate() async =>
      await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;

  @override
  Future<void> completeFlexibleUpdate() => InAppUpdate.completeFlexibleUpdate();
}

enum AppUpdateOutcome {
  /// Nothing to show: up to date, declined, cooling down, or unsupported.
  none,

  /// A downloaded update waits for the user to restart the app.
  readyToInstall,
}

/// Asks Google Play whether a newer LocalMind release exists and offers it.
///
/// Recent releases get Play's flexible flow, which downloads in the
/// background while the app stays usable. Releases Play has known about for
/// [immediateAfterDays] or that are marked high priority use the full-screen
/// immediate flow, so long-outdated installs that keep hitting fixed crashes
/// are moved forward. Prompts are spaced by [cooldown] so a declined update
/// is not offered on every launch.
class AppUpdateService {
  AppUpdateService({
    required this.prefs,
    required this.client,
    DateTime Function()? now,
    this.cooldown = const Duration(days: 2),
    this.immediateAfterDays = 14,
    this.immediatePriority = 4,
  }) : _now = now ?? DateTime.now;

  static const lastPromptMillisKey = 'appUpdate.lastPromptMillis';

  final SharedPreferences prefs;
  final AppUpdateClient client;
  final DateTime Function() _now;
  final Duration cooldown;
  final int immediateAfterDays;
  final int immediatePriority;

  Future<AppUpdateOutcome>? _check;

  /// Runs at most once per service instance (one app process).
  Future<AppUpdateOutcome> checkAndPrompt() => _check ??= _checkAndPrompt();

  Future<AppUpdateOutcome> _checkAndPrompt() async {
    if (!client.isSupported) return AppUpdateOutcome.none;
    try {
      final update = await client.check();
      if (update.isDownloaded) return AppUpdateOutcome.readyToInstall;
      if (!update.isAvailable || _isCoolingDown()) {
        return AppUpdateOutcome.none;
      }

      final isUrgent =
          (update.stalenessDays ?? 0) >= immediateAfterDays ||
          update.priority >= immediatePriority;
      if (isUrgent && update.immediateAllowed) {
        await _recordPrompt();
        await client.performImmediateUpdate();
        return AppUpdateOutcome.none;
      }
      if (update.flexibleAllowed) {
        await _recordPrompt();
        final downloaded = await client.startFlexibleUpdate();
        return downloaded
            ? AppUpdateOutcome.readyToInstall
            : AppUpdateOutcome.none;
      }
      return AppUpdateOutcome.none;
    } catch (error) {
      // Sideloaded, debug, or offline installs cannot reach Play's update API.
      Log.info('In-app update check skipped: $error');
      return AppUpdateOutcome.none;
    }
  }

  /// Restarts the app into the downloaded release.
  Future<void> installDownloadedUpdate() async {
    try {
      await client.completeFlexibleUpdate();
    } catch (error) {
      Log.warning('Could not install the downloaded update: $error');
    }
  }

  bool _isCoolingDown() {
    final last = prefs.getInt(lastPromptMillisKey);
    if (last == null) return false;
    final elapsed = _now().difference(
      DateTime.fromMillisecondsSinceEpoch(last),
    );
    return !elapsed.isNegative && elapsed < cooldown;
  }

  Future<void> _recordPrompt() =>
      prefs.setInt(lastPromptMillisKey, _now().millisecondsSinceEpoch);
}
