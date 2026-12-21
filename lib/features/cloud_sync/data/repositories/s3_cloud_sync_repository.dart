import 'dart:convert';
import 'dart:math';

import 'package:aws_common/aws_common.dart';
import 'package:aws_signature_v4/aws_signature_v4.dart';

import '../models/cloud_sync_models.dart';

class S3CloudSyncRepository {
  S3CloudSyncRepository({required this.config, required this.credentials})
    : _signer = AWSSigV4Signer(
        credentialsProvider: AWSCredentialsProvider(
          AWSCredentials(
            credentials.accessKeyId,
            credentials.secretAccessKey,
            credentials.sessionToken,
          ),
        ),
      );

  final S3SyncConfig config;
  final CloudSyncCredentials credentials;
  final AWSSigV4Signer _signer;

  final _scopeTimeout = const Duration(seconds: 30);

  String get stateKey => _key('v1/state.enc');
  String attachmentKey(String identifier) =>
      _key('v1/attachments/$identifier.enc');

  String _key(String suffix) {
    final prefix = config.prefix.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    return prefix.isEmpty ? suffix : '$prefix/$suffix';
  }

  Uri _objectUri(String key) {
    final endpoint = config.endpointUri;
    final normalizedKey = key
        .split('/')
        .where((part) => part.isNotEmpty)
        .join('/');
    final basePath = endpoint.path.replaceAll(RegExp(r'/+$'), '');
    if (config.pathStyle) {
      return endpoint.replace(
        path: '$basePath/${config.bucket}/$normalizedKey',
        query: null,
        fragment: null,
      );
    }
    return endpoint.replace(
      host: '${config.bucket}.${endpoint.host}',
      path: '$basePath/$normalizedKey',
      query: null,
      fragment: null,
    );
  }

  Future<AWSHttpResponse> _send(
    AWSHttpRequest request, {
    Set<int> success = const {200},
  }) async {
    try {
      final signed = await _signer.sign(
        request,
        credentialScope: AWSCredentialScope(
          region: config.region,
          service: AWSService.s3,
        ),
        serviceConfiguration: S3ServiceConfiguration(),
      );
      final response = await signed.send().response.timeout(_scopeTimeout);
      final flattened = AWSHttpResponse(
        statusCode: response.statusCode,
        headers: response.headers,
        body: await Future<List<int>>.value(response.bodyBytes),
      );
      await response.close();
      if (!success.contains(flattened.statusCode)) {
        final kind = switch (flattened.statusCode) {
          401 || 403 => CloudSyncFailureKind.credentials,
          409 || 412 => CloudSyncFailureKind.conflict,
          _ => CloudSyncFailureKind.connectivity,
        };
        final body = flattened.bodyBytes.isEmpty
            ? ''
            : utf8.decode(flattened.bodyBytes, allowMalformed: true);
        throw CloudSyncFailure(
          kind,
          _friendlyError(flattened.statusCode, body),
          statusCode: flattened.statusCode,
        );
      }
      return flattened;
    } on CloudSyncFailure {
      rethrow;
    } catch (error) {
      throw CloudSyncFailure(
        CloudSyncFailureKind.connectivity,
        'Could not reach the S3 server: $error',
      );
    }
  }

  String _friendlyError(int status, String body) {
    final code = RegExp(r'<Code>([^<]+)</Code>').firstMatch(body)?.group(1);
    return switch (status) {
      401 || 403 => 'S3 rejected the credentials or bucket permissions.',
      404 => 'The configured S3 bucket or object was not found.',
      409 || 412 => 'The cloud data changed on another device.',
      _ => 'S3 request failed ($status${code == null ? '' : ', $code'}).',
    };
  }

  Future<CloudSyncRemoteState?> readState() => readObject(stateKey);

  Future<AWSHttpResponse> _headObject(String key) {
    final uri = _objectUri(key);
    return _send(
      AWSHttpRequest.head(uri, headers: {AWSHeaders.host: uri.authority}),
      success: const {200, 404},
    );
  }

  Future<bool> objectExists(String key) async =>
      (await _headObject(key)).statusCode == 200;

  Future<CloudSyncRemoteState?> readObject(String key) async {
    final uri = _objectUri(key);
    final response = await _send(
      AWSHttpRequest.get(uri, headers: {AWSHeaders.host: uri.authority}),
      success: const {200, 404},
    );
    if (response.statusCode == 404) return null;
    return CloudSyncRemoteState(
      bytes: response.bodyBytes,
      etag: response.headers['etag'],
    );
  }

  Future<String?> writeState(
    List<int> bytes, {
    String? expectedEtag,
    bool createOnly = false,
  }) => writeObject(
    stateKey,
    bytes,
    expectedEtag: expectedEtag,
    createOnly: createOnly,
  );

  Future<String?> writeObject(
    String key,
    List<int> bytes, {
    String? expectedEtag,
    bool createOnly = false,
  }) async {
    try {
      return await _putObject(
        key,
        bytes,
        expectedEtag: expectedEtag,
        createOnly: createOnly,
      );
    } on CloudSyncFailure catch (error) {
      if (error.kind != CloudSyncFailureKind.connectivity ||
          error.statusCode != null ||
          (!createOnly && expectedEtag == null)) {
        rethrow;
      }
      // MinIO can reset a rejected upload before the client reads its 412.
      // Only trigger a fresh merge if HEAD confirms the condition is now false.
      AWSHttpResponse? current;
      try {
        current = await _headObject(key);
      } on CloudSyncFailure {
        // Preserve the original upload error when verification is unavailable.
      }
      if (current == null) rethrow;
      final etag = current.headers['etag'];
      final changed = createOnly
          ? current.statusCode == 200
          : current.statusCode == 404 || (etag != null && etag != expectedEtag);
      if (!changed) rethrow;
      throw const CloudSyncFailure(
        CloudSyncFailureKind.conflict,
        'The cloud data changed on another device.',
      );
    }
  }

  Future<String?> _putObject(
    String key,
    List<int> bytes, {
    String? expectedEtag,
    bool createOnly = false,
  }) async {
    final uri = _objectUri(key);
    final headers = <String, String>{
      AWSHeaders.host: uri.authority,
      AWSHeaders.contentType: 'application/octet-stream',
      AWSHeaders.contentLength: bytes.length.toString(),
    };
    if (expectedEtag != null) headers['if-match'] = expectedEtag;
    if (createOnly) headers['if-none-match'] = '*';
    final response = await _send(
      AWSHttpRequest.put(uri, body: bytes, headers: headers),
    );
    return response.headers['etag'];
  }

  Future<void> deleteObject(String key) async {
    final uri = _objectUri(key);
    await _send(
      AWSHttpRequest.delete(uri, headers: {AWSHeaders.host: uri.authority}),
      success: const {200, 204, 404},
    );
  }

  Future<void> testConnection() async {
    final validation = config.validate();
    if (validation != null) {
      throw CloudSyncFailure(CloudSyncFailureKind.validation, validation);
    }
    if (!credentials.isValid) {
      throw const CloudSyncFailure(
        CloudSyncFailureKind.validation,
        'Access key and secret key are required.',
      );
    }
    final suffix = Random.secure().nextInt(1 << 32).toRadixString(16);
    final key = _key('v1/.connection-test-$suffix');
    try {
      final firstEtag = await _putObject(key, const [1], createOnly: true);
      final read = await readObject(key);
      if (read == null || read.bytes.length != 1 || read.bytes.single != 1) {
        throw const CloudSyncFailure(
          CloudSyncFailureKind.incompatibleServer,
          'The S3 server did not return the test object correctly.',
        );
      }
      if (firstEtag == null) {
        throw const CloudSyncFailure(
          CloudSyncFailureKind.incompatibleServer,
          'The S3 server does not expose ETags required for safe sync.',
        );
      }
      final secondEtag = await _putObject(key, const [
        2,
      ], expectedEtag: firstEtag);
      if (secondEtag == null) {
        throw const CloudSyncFailure(
          CloudSyncFailureKind.incompatibleServer,
          'The S3 server stopped returning ETags during the connection test.',
        );
      }
      try {
        // A server may reject the stale ETag before reading a PUT body and
        // reset the connection. Probe with an empty object so the client can
        // reliably read the precondition failure.
        await _putObject(key, const [], expectedEtag: firstEtag);
      } on CloudSyncFailure catch (error) {
        if (error.kind == CloudSyncFailureKind.conflict) return;
        rethrow;
      }
      throw const CloudSyncFailure(
        CloudSyncFailureKind.incompatibleServer,
        'The S3 server does not enforce conditional writes required for safe sync.',
      );
    } finally {
      try {
        await deleteObject(key);
      } catch (_) {}
    }
  }
}
