import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/hugging_face_url.dart';

/// The immutable Hugging Face file identity used by a download and its recovery.
class ImportedModelArtifact {
  const ImportedModelArtifact._(this.url, this.revision, this.digest);

  static final _commitPattern = RegExp(r'^[a-fA-F0-9]{40}$');
  static final _digestPattern = RegExp(
    r'^(?:[a-fA-F0-9]{40}|[a-fA-F0-9]{64})$',
  );

  final Uri url;
  final String revision;
  final String? digest;

  static List<String> _fileSegments(Uri url) {
    final segments = url.pathSegments;
    if (segments.length < 5 ||
        !const {'resolve', 'raw'}.contains(segments[2].toLowerCase()) ||
        segments.any(
          (segment) => segment.isEmpty || segment == '.' || segment == '..',
        )) {
      throw const FormatException('Use a direct Hugging Face model file URL.');
    }
    return segments;
  }

  static Uri _pin(Uri source, List<String> segments, String revision) =>
      source.replace(
        pathSegments: [
          ...segments.take(2),
          'resolve',
          revision,
          ...segments.skip(4),
        ],
      );

  static Future<ImportedModelArtifact> resolve(
    Dio dio,
    String sourceUrl, {
    required String? token,
    String? targetRevision,
  }) async {
    final source = canonicalizeHuggingFaceUrl(sourceUrl);
    final segments = _fileSegments(source);
    if (targetRevision != null && !_commitPattern.hasMatch(targetRevision)) {
      throw const FormatException('The model update revision is invalid.');
    }
    final selected = targetRevision == null
        ? source
        : _pin(source, segments, targetRevision);
    final client = dio.clone(interceptors: Interceptors());
    final Response<void> response;
    try {
      response = await client.headUri<void>(
        selected,
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              HttpHeaders.authorizationHeader: 'Bearer $token',
          },
          followRedirects: false,
          validateStatus: (_) => true,
        ),
      );
    } on DioException {
      throw const HttpException('Could not look up the Hugging Face model.');
    }
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 400) {
      throw HttpException('Hugging Face model lookup failed (HTTP $status).');
    }
    final expectedRevision =
        targetRevision ??
        (_commitPattern.hasMatch(segments[3]) ? segments[3] : null);
    final revision =
        response.headers.value('x-repo-commit') ?? expectedRevision;
    if (revision == null ||
        !_commitPattern.hasMatch(revision) ||
        (expectedRevision != null && revision != expectedRevision)) {
      throw const HttpException(
        'Could not verify the Hugging Face model revision.',
      );
    }
    final etag =
        (response.headers.value('x-linked-etag') ??
                response.headers.value(HttpHeaders.etagHeader))
            ?.replaceAll('"', '');
    final digest = etag != null && _digestPattern.hasMatch(etag)
        ? etag.toLowerCase()
        : null;
    return ImportedModelArtifact._(
      _pin(source, segments, revision),
      revision,
      digest,
    );
  }

  static ImportedModelArtifact? fromTask(Task task) {
    try {
      final url = canonicalizeHuggingFaceUrl(task.url);
      final revision = _fileSegments(url)[3];
      final digest = task.metaData;
      if (url.toString() != task.url ||
          !_commitPattern.hasMatch(revision) ||
          (digest.isNotEmpty && !_digestPattern.hasMatch(digest)) ||
          task.headers.keys.any(
            (key) => key.toLowerCase() == HttpHeaders.authorizationHeader,
          )) {
        return null;
      }
      return ImportedModelArtifact._(
        url,
        revision,
        digest.isEmpty ? null : digest,
      );
    } on FormatException {
      return null;
    }
  }

  bool matchesSource(String sourceUrl) {
    final source = canonicalizeHuggingFaceUrl(sourceUrl);
    final segments = _fileSegments(source);
    return _pin(source, segments, revision) == url;
  }

  Future<void> verify(File file) async {
    final size = await file.exists() ? await file.length() : 0;
    if (size == 0) {
      throw const FileSystemException(
        'The downloaded model was empty or missing.',
      );
    }
    if (digest == null) return;
    final actual = digest!.length == 40
        ? await sha1.bind(_gitBlob(file, size)).first
        : await sha256.bind(file.openRead()).first;
    if (actual.toString() != digest) {
      throw const FormatException(
        'The downloaded model did not match its Hugging Face checksum.',
      );
    }
  }

  Stream<List<int>> _gitBlob(File file, int size) async* {
    yield 'blob $size\x00'.codeUnits;
    yield* file.openRead();
  }
}
