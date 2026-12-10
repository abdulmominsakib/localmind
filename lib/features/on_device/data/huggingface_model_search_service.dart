import 'dart:io';

import 'package:dio/dio.dart';
import 'models/huggingface_model_info.dart';

class HuggingFaceModelSearchResult {
  const HuggingFaceModelSearchResult({
    required this.repoId,
    required this.downloads,
    required this.likes,
    this.tags = const <String>[],
    this.createdAt,
    this.pipelineTag,
    this.libraryName,
    this.trendingScore = 0,
    this.lastModified,
  });

  final String repoId;
  final int downloads;
  final int likes;
  final List<String> tags;
  final DateTime? createdAt;
  final String? pipelineTag;
  final String? libraryName;
  final int trendingScore;
  final DateTime? lastModified;

  String get name => repoId.split('/').last;
}

enum ModelSearchSort {
  trending('trendingScore', -1),
  mostLikes('likes', -1),
  mostDownloads('downloads', -1),
  recentlyCreated('createdAt', -1),
  recentlyUpdated('lastModified', -1),
  mostParameters('downloads', -1, clientSideParameters: true),
  leastParameters('downloads', -1, clientSideParameters: true);

  const ModelSearchSort(
    this.apiSort,
    this.direction, {
    this.clientSideParameters = false,
  });

  final String apiSort;
  final int direction;
  final bool clientSideParameters;
}

class HuggingFaceModelFile {
  const HuggingFaceModelFile({
    required this.repoId,
    required this.path,
    required this.size,
  });

  final String repoId;
  final String path;
  final int size;

  String get name => path.split('/').last;

  String get downloadUrl {
    final encodedPath = path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    return 'https://huggingface.co/$repoId/resolve/main/$encodedPath';
  }
}

class HuggingFaceModelSearchService {
  HuggingFaceModelSearchService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Supported filter values (Hugging Face `filter` query param):
  /// `gguf`, `litert-lm`, `litertlm`. Only one value is honored by the API
  /// (chaining does not AND); callers merge client-side for "Both".
  Future<List<HuggingFaceModelSearchResult>> searchModels({
    required String query,
    String? author,
    String? filter,
    String? token,
    CancelToken? cancelToken,
    int limit = 20,
    ModelSearchSort sort = ModelSearchSort.mostDownloads,
  }) async {
    final trimmed = query.trim();
    final params = <String, dynamic>{
      'limit': limit,
      'sort': sort.apiSort,
      'direction': sort.direction,
    };
    if (trimmed.isNotEmpty) {
      params['search'] = trimmed;
    }
    if (author != null && author.trim().isNotEmpty) {
      params['author'] = author.trim();
    }
    if (filter != null && filter.trim().isNotEmpty) {
      params['filter'] = filter.trim();
    }

    final response = await _dio.get(
      'https://huggingface.co/api/models',
      queryParameters: params,
      options: _options(token),
      cancelToken: cancelToken,
    );

    final data = response.data;
    if (data is! List) return const <HuggingFaceModelSearchResult>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map((json) {
          return HuggingFaceModelSearchResult(
            repoId: (json['modelId'] ?? json['id'] ?? '').toString(),
            downloads: _parseInt(json['downloads']),
            likes: _parseInt(json['likes']),
            tags:
                (json['tags'] as List<dynamic>?)
                    ?.map((tag) => tag.toString())
                    .toList() ??
                const <String>[],
            createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
            pipelineTag: (json['pipeline_tag'] ?? json['pipelineTag'])
                ?.toString(),
            libraryName: (json['library_name'] ?? json['libraryName'])
                ?.toString(),
            trendingScore: _parseInt(json['trendingScore']),
            lastModified: _parseDate(
              json['lastModified'] ?? json['last_modified'],
            ),
          );
        })
        .where((result) => result.repoId.isNotEmpty)
        .toList();
  }

  Future<List<HuggingFaceModelFile>> listFiles({
    required String repoId,
    required String extension,
    String? token,
    CancelToken? cancelToken,
  }) async {
    final normalizedExtension = extension.toLowerCase();
    final response = await _dio.get(
      'https://huggingface.co/api/models/$repoId/tree/main',
      queryParameters: const {'recursive': 'true'},
      options: _options(token),
      cancelToken: cancelToken,
    );

    final data = response.data;
    if (data is! List) return const <HuggingFaceModelFile>[];

    return data
        .whereType<Map<String, dynamic>>()
        .where((json) => json['type'] == 'file')
        .map((json) {
          final path = (json['path'] ?? '').toString();
          return HuggingFaceModelFile(
            repoId: repoId,
            path: path,
            size: (json['size'] as num?)?.toInt() ?? 0,
          );
        })
        .where((file) => file.path.toLowerCase().endsWith(normalizedExtension))
        .toList();
  }

  /// Best-effort fetch of extended metadata for a specific repository ref.
  Future<HuggingFaceModelInfo?> fetchModelInfo(
    String repoId, {
    String? rfilename,
    String? revision,
    String? token,
  }) async {
    try {
      final repository = repoId.split('/');
      if (repository.isEmpty ||
          repository.length > 2 ||
          repository.any(
            (segment) =>
                !RegExp(r'^[a-zA-Z0-9_][a-zA-Z0-9_.-]*$').hasMatch(segment),
          )) {
        return null;
      }
      final uri = Uri(
        scheme: 'https',
        host: 'huggingface.co',
        pathSegments: [
          'api',
          'models',
          ...repository,
          if (revision != null) ...['revision', revision],
        ],
      );
      final response = await _dio.getUri(
        uri.replace(queryParameters: const {'blobs': 'true'}),
        options: _options(
          token,
        ).copyWith(receiveTimeout: const Duration(seconds: 15)),
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) return null;
      return HuggingFaceModelInfo.fromJson(data, rfilename: rfilename);
    } catch (_) {
      return null;
    }
  }

  Options _options(String? token) {
    return Options(
      headers: {
        if (token != null && token.isNotEmpty)
          HttpHeaders.authorizationHeader: 'Bearer $token',
      },
      followRedirects: true,
      receiveTimeout: const Duration(minutes: 2),
      validateStatus: (status) =>
          status != null && status >= 200 && status < 400,
    );
  }
}

/// Parses an ISO-8601 date value from a Hugging Face search hit.
///
/// Returns `null` for missing or malformed values.
DateTime? _parseDate(Object? raw) {
  if (raw is! String) return null;
  return DateTime.tryParse(raw);
}

/// Parses an integer count from a Hugging Face search hit.
///
/// Accepts numbers and numeric strings; returns `0` for missing or invalid
/// values instead of throwing on an unexpected API type.
int _parseInt(Object? raw) {
  if (raw is num) return raw.toInt();
  if (raw is String) return int.tryParse(raw) ?? 0;
  return 0;
}
