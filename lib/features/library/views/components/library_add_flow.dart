import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/logger/app_logger.dart';
import 'package:localmind/core/utils/safe_file_picker.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../../data/library_repository.dart';
import '../../providers/library_providers.dart';

/// Lets the user pick files, adds them to the library and reports the result.
Future<void> pickAndAddLibraryDocuments(
  BuildContext context,
  WidgetRef ref,
) async {
  // Capture everything tied to this context before the first await: Android
  // can rebuild or deactivate the screen while the system file picker is open
  // (#190), which makes reading WidgetRef after the await throw.
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);

  final result = await SafeFilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: LibraryRepository.supportedExtensions,
    allowMultiple: true,
    context: context,
  );
  if (result == null || result.files.isEmpty) return;
  final files = [
    for (final f in result.files)
      if (f.path != null) File(f.path!),
  ];
  if (files.isEmpty) return;

  final LibraryImportResult outcome;
  try {
    outcome = await container
        .read(libraryDocumentsProvider.notifier)
        .addFiles(files);
  } catch (error) {
    Log.warning('Failed to import library documents: $error');
    if (messenger?.mounted ?? false) {
      messenger!.showSnackBar(
        SnackBar(content: Text(l10n.error_with_message(error.toString()))),
      );
    }
    return;
  }
  final messages = [
    if (outcome.added.isNotEmpty) l10n.library_added(outcome.added.length),
    if (outcome.failed.isNotEmpty)
      l10n.library_not_added(outcome.failed.keys.join(', ')),
  ];
  if (messages.isEmpty) return;
  if (messenger?.mounted ?? false) {
    messenger!.showSnackBar(SnackBar(content: Text(messages.join('\n'))));
  }
}
