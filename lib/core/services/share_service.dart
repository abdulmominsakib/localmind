import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ShareTextFormat {
  plainText('txt', 'text/plain'),
  markdown('md', 'text/markdown'),
  json('json', 'application/json');

  const ShareTextFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

class ShareService {
  ShareService._();

  // Android parcels strings as UTF-16 and shares the 1 MiB Binder buffer
  // with other transactions. Leave room for the chooser and concurrent work.
  static const _androidInlineLimit = 128 * 1024;

  static Future<void> shareFiles(List<String> paths, {Rect? origin}) async {
    final files = [
      for (final path in paths)
        if (await File(path).exists()) XFile(path),
    ];
    if (files.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(files: files, sharePositionOrigin: origin),
    );
  }

  static Future<void> shareText(
    String text, {
    String? subject,
    ShareTextFormat format = ShareTextFormat.plainText,
  }) async {
    if (text.trim().isEmpty) return;

    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    final subjectLength = subject?.length ?? 0;
    if (!isAndroid || text.length + subjectLength < _androidInlineLimit) {
      try {
        await SharePlus.instance.share(
          ShareParams(
            text: text,
            subject: subject,
            downloadFallbackEnabled: false,
            mailToFallbackEnabled: false,
          ),
        );
        return;
      } on PlatformException catch (error) {
        if (!isAndroid ||
            !error.toString().contains('TransactionTooLargeException')) {
          rethrow;
        }
      }
    }

    final cache = await getTemporaryDirectory();
    final staging = await cache.createTemp('localmind-share-');
    try {
      final file = File(
        p.join(staging.path, 'localmind-export.${format.extension}'),
      );
      await file.writeAsString(text);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: format.mimeType)],
          subject: subjectLength < _androidInlineLimit ? subject : null,
          downloadFallbackEnabled: false,
          mailToFallbackEnabled: false,
        ),
      );
    } finally {
      // share_plus makes its own readable copy for the receiving app on Android.
      try {
        await staging.delete(recursive: true);
      } on FileSystemException {
        // Cache eviction can remove the staging file before cleanup.
      }
    }
  }
}
