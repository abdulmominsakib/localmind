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
    outcome = await ref.read(libraryDocumentsProvider.notifier).addFiles(files);
  } catch (error) {
    Log.warning('Failed to import library documents: $error');
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(l10n.error_with_message(error.toString()))),
    );
    return;
  }
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final messages = [
    if (outcome.added.isNotEmpty) l10n.library_added(outcome.added.length),
    if (outcome.failed.isNotEmpty)
      l10n.library_not_added(outcome.failed.keys.join(', ')),
  ];
  if (messages.isEmpty) return;
  ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(messages.join('\n'))));
}
