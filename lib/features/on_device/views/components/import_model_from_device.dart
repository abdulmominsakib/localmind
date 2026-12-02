import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/safe_file_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/gguf_header_inspector.dart';
import '../../providers/on_device_providers.dart';

/// Lets the user pick a GGUF or LiteRT file and imports it, showing a
/// spinner while it copies and a snack bar with the outcome. Used by the
/// Local Models screen and onboarding.
Future<void> importModelFromDevice(
  BuildContext context,
  AppLocalizations l10n,
) async {
  // The button that started this import can be unmounted while the system
  // picker is open or while the import runs: Android may rebuild the screen
  // when the picker activity returns (#161), and importing the first model
  // adds the model list (#157). Capture everything
  // that needs this context before the first await, so neither a stale
  // context nor a leftover non-dismissible barrier can follow.
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);

  final result = await SafeFilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['gguf', 'litertlm'],
    context: context,
  );
  if (result == null || result.files.isEmpty) return;
  final path = result.files.single.path;
  final name = result.files.single.name;
  if (path == null) return;

  DialogRoute<void>? spinner;
  if (navigator.mounted) {
    spinner = DialogRoute<void>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    unawaited(navigator.push(spinner));
  }

  String message;
  try {
    if (name.toLowerCase().endsWith('.gguf')) {
      await container
          .read(importedGgufModelsProvider.notifier)
          .importModel(path);
    } else {
      await container
          .read(importedLitertModelsProvider.notifier)
          .addFromPath(path);
    }
    message = l10n.add_model_file_added(name);
  } catch (e) {
    message = e is UnsupportedGgufException
        ? l10n.gguf_mtp_only_file
        : 'Import failed. Please check the file and try again.';
  } finally {
    if (spinner != null && navigator.mounted && spinner.isActive) {
      navigator.removeRoute(spinner);
    }
  }
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
