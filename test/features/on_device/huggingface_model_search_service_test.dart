import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/on_device/data/huggingface_model_search_service.dart';

class _CapturingInterceptor extends Interceptor {
  _CapturingInterceptor(this.captured, {this.payload});

  final Map<String, dynamic> captured;
  final Object? payload;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    captured.addAll(options.queryParameters);
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: payload ?? <Map<String, dynamic>>[],
      ),
    );
  }
}

void main() {
  group('HuggingFaceModelSearchService.searchModels', () {
    test('omits filter param when null/empty', () async {
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
      );
      await service.searchModels(query: 'gemma');
      expect(captured.containsKey('filter'), isFalse);
      expect(captured['search'], 'gemma');
    });

    test('emits filter param when provided', () async {
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
      );
      await service.searchModels(query: 'gemma', filter: 'gguf');
      expect(captured['filter'], 'gguf');
    });

    test('trims filter value', () async {
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
      );
      await service.searchModels(query: 'gemma', filter: '  litert-lm  ');
      expect(captured['filter'], 'litert-lm');
    });

    test('ignores empty/whitespace filter', () async {
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
      );
      await service.searchModels(query: 'gemma', filter: '   ');
      expect(captured.containsKey('filter'), isFalse);
    });

    test('passes through gguf/litert-lm/litertlm values', () async {
      for (final value in ['gguf', 'litert-lm', 'litertlm']) {
        final captured = <String, dynamic>{};
        final service = HuggingFaceModelSearchService(
          dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
        );
        await service.searchModels(query: '', filter: value);
        expect(captured['filter'], value);
      }
    });

    test('defaults to mostDownloads sort (back-compat)', () async {
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
      );
      await service.searchModels(query: 'gemma');
      expect(captured['sort'], 'downloads');
      expect(captured['direction'], -1);
    });

    test('sends sort/direction for each server-side sort mode', () async {
      final expected = {
        ModelSearchSort.trending: 'trendingScore',
        ModelSearchSort.mostLikes: 'likes',
        ModelSearchSort.mostDownloads: 'downloads',
        ModelSearchSort.recentlyCreated: 'createdAt',
        ModelSearchSort.recentlyUpdated: 'lastModified',
      };
      for (final entry in expected.entries) {
        final captured = <String, dynamic>{};
        final service = HuggingFaceModelSearchService(
          dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
        );
        await service.searchModels(query: 'gemma', sort: entry.key);
        expect(captured['sort'], entry.value, reason: '${entry.key}');
        expect(captured['direction'], -1, reason: '${entry.key}');
      }
    });

    test(
      'parameter sorts send the downloads sort and requested limit',
      () async {
        for (final sort in [
          ModelSearchSort.mostParameters,
          ModelSearchSort.leastParameters,
        ]) {
          final captured = <String, dynamic>{};
          final service = HuggingFaceModelSearchService(
            dio: Dio()..interceptors.add(_CapturingInterceptor(captured)),
          );
          await service.searchModels(query: 'gemma', sort: sort, limit: 100);
          expect(captured['sort'], 'downloads', reason: '$sort');
          expect(captured['direction'], -1, reason: '$sort');
          expect(captured['limit'], 100, reason: '$sort');
        }
      },
    );

    test('parses trendingScore and lastModified', () async {
      final payload = <Map<String, dynamic>>[
        {
          'modelId': 'org/model-a',
          'downloads': 12,
          'likes': 3,
          'trendingScore': 421,
          'createdAt': '2025-01-02T03:04:05.000Z',
          'lastModified': '2026-02-03T04:05:06.000Z',
        },
        {
          'id': 'org/model-b',
          'trendingScore': 7,
          'last_modified': '2026-03-04T05:06:07.000Z',
        },
        {'modelId': 'org/model-c'},
      ];
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()
          ..interceptors.add(_CapturingInterceptor(captured, payload: payload)),
      );

      final results = await service.searchModels(query: 'gemma');

      expect(results, hasLength(3));
      expect(results[0].trendingScore, 421);
      expect(results[0].lastModified, DateTime.utc(2026, 2, 3, 4, 5, 6));
      expect(results[0].createdAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
      expect(results[1].trendingScore, 7);
      expect(results[1].lastModified, DateTime.utc(2026, 3, 4, 5, 6, 7));
      expect(results[1].createdAt, isNull);
      expect(results[2].trendingScore, 0);
      expect(results[2].lastModified, isNull);
    });

    test('ignores malformed date values', () async {
      final payload = <Map<String, dynamic>>[
        {
          'modelId': 'org/model-a',
          'createdAt': 'not-a-date',
          'lastModified': 12345,
        },
      ];
      final captured = <String, dynamic>{};
      final service = HuggingFaceModelSearchService(
        dio: Dio()
          ..interceptors.add(_CapturingInterceptor(captured, payload: payload)),
      );

      final results = await service.searchModels(query: 'gemma');

      expect(results, hasLength(1));
      expect(results.single.createdAt, isNull);
      expect(results.single.lastModified, isNull);
    });
  });
}
