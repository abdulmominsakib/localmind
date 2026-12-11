import 'dart:io';

import 'package:path/path.dart' as p;

/// Resolves a persisted model path against the current models directory.
///
/// iOS can change the app container UUID on update, so absolute paths stored
/// in metadata may point into a container that no longer exists even though
/// the files were migrated. Returns [stored] when it still exists, otherwise
/// the first existing rebased candidate, otherwise `null`.
Future<String?> resolveStoredModelPath(
  String stored, {
  required String modelsDirPath,
  required String storageDirName,
}) async {
  if (await File(stored).exists()) return stored;
  for (final candidate in rebasedModelPathCandidates(
    stored,
    modelsDirPath: modelsDirPath,
    storageDirName: storageDirName,
  )) {
    if (await File(candidate).exists()) return candidate;
  }
  return null;
}

/// Candidate locations for [stored] under the current models directory:
/// first the path relative to the old `storageDirName` segment (keeps nested
/// layouts), then the bare basename.
List<String> rebasedModelPathCandidates(
  String stored, {
  required String modelsDirPath,
  required String storageDirName,
}) {
  final candidates = <String>[];
  final segments = stored.split(RegExp(r'[\\/]+'));
  final index = segments.lastIndexOf(storageDirName);
  if (index >= 0 && index < segments.length - 1) {
    final relative = segments.sublist(index + 1).where((s) => s.isNotEmpty);
    if (relative.isNotEmpty) {
      candidates.add(p.joinAll([modelsDirPath, ...relative]));
    }
  }
  final base = segments.isEmpty ? '' : segments.last;
  if (base.isNotEmpty) {
    final byName = p.join(modelsDirPath, base);
    if (!candidates.contains(byName)) candidates.add(byName);
  }
  return candidates;
}

/// Lists regular files directly inside [dir] (the on-disk layout is flat).
Future<List<File>> listModelFiles(Directory dir) async {
  final files = <File>[];
  try {
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File) files.add(entity);
    }
  } on FileSystemException {
    return files;
  }
  files.sort((a, b) => a.path.compareTo(b.path));
  return files;
}

/// Whether [fileName] is a temp/staging/in-flight artifact that must never be
/// recovered as a model.
bool isTransientModelFileName(String fileName, Iterable<String> knownIds) {
  final lower = fileName.toLowerCase();
  if (lower.endsWith('.part') ||
      lower.endsWith('.tmp') ||
      lower.endsWith('.download') ||
      lower.startsWith('.') ||
      lower.contains('-update-')) {
    return true;
  }
  // Files named after a known entry belong to it (possibly a download that
  // has not been installed into the metadata yet).
  return knownIds.any((id) => fileName.startsWith('$id-'));
}
