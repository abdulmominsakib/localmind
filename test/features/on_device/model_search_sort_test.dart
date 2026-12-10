import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/on_device/data/huggingface_model_search_service.dart';
import 'package:localmind/features/on_device/utils/model_search_sort.dart';

HuggingFaceModelSearchResult _result(
  String repoId, {
  int downloads = 0,
  int likes = 0,
  int trendingScore = 0,
  DateTime? createdAt,
  DateTime? lastModified,
}) {
  return HuggingFaceModelSearchResult(
    repoId: repoId,
    downloads: downloads,
    likes: likes,
    trendingScore: trendingScore,
    createdAt: createdAt,
    lastModified: lastModified,
  );
}

List<String> _ids(List<HuggingFaceModelSearchResult> results) {
  return results.map((result) => result.repoId).toList();
}

void main() {
  group('sortModelSearchResults', () {
    test('mostDownloads orders descending', () {
      final results = [
        _result('a', downloads: 10),
        _result('b', downloads: 300),
        _result('c', downloads: 50),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.mostDownloads)),
        ['b', 'c', 'a'],
      );
    });

    test('mostLikes orders descending', () {
      final results = [
        _result('a', likes: 1),
        _result('b', likes: 90),
        _result('c', likes: 42),
      ];
      expect(_ids(sortModelSearchResults(results, ModelSearchSort.mostLikes)), [
        'b',
        'c',
        'a',
      ]);
    });

    test('trending orders by trendingScore descending', () {
      final results = [
        _result('a', trendingScore: 0),
        _result('b', trendingScore: 1200),
        _result('c', trendingScore: 300),
      ];
      expect(_ids(sortModelSearchResults(results, ModelSearchSort.trending)), [
        'b',
        'c',
        'a',
      ]);
    });

    test('recentlyCreated orders descending with null dates last', () {
      final results = [
        _result('old', createdAt: DateTime.utc(2024, 1, 1)),
        _result('none'),
        _result('new', createdAt: DateTime.utc(2026, 6, 1)),
        _result('mid', createdAt: DateTime.utc(2025, 3, 1)),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.recentlyCreated)),
        ['new', 'mid', 'old', 'none'],
      );
    });

    test('recentlyUpdated orders descending with null dates last', () {
      final results = [
        _result('old', lastModified: DateTime.utc(2024, 1, 1)),
        _result('none'),
        _result('new', lastModified: DateTime.utc(2026, 6, 1)),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.recentlyUpdated)),
        ['new', 'old', 'none'],
      );
    });

    test('mostParameters orders 7B > 3B > 135M with unknown last', () {
      final results = [
        _result('org/mystery'),
        _result('org/model-135M'),
        _result('org/model-7B'),
        _result('org/model-3B'),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.mostParameters)),
        ['org/model-7B', 'org/model-3B', 'org/model-135M', 'org/mystery'],
      );
    });

    test('leastParameters reverses size order with unknown last', () {
      final results = [
        _result('org/mystery'),
        _result('org/model-7B'),
        _result('org/model-135M'),
        _result('org/model-3B'),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.leastParameters)),
        ['org/model-135M', 'org/model-3B', 'org/model-7B', 'org/mystery'],
      );
    });

    test('mostParameters orders unknown sizes last for widths above 1000', () {
      final results = [
        _result('org/mystery-one'),
        _result('org/mystery-two'),
        _result('org/model-405B'),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.mostParameters)),
        ['org/model-405B', 'org/mystery-one', 'org/mystery-two'],
      );
    });

    test('equal values fall back to repoId ascending for every mode', () {
      final sameInstant = DateTime.utc(2025, 1, 1);
      for (final sort in ModelSearchSort.values) {
        final results = [
          _result('zeta', createdAt: sameInstant, lastModified: sameInstant),
          _result('alpha', createdAt: sameInstant, lastModified: sameInstant),
          _result('mike', createdAt: sameInstant, lastModified: sameInstant),
        ];
        expect(_ids(sortModelSearchResults(results, sort)), [
          'alpha',
          'mike',
          'zeta',
        ], reason: 'tie-break failed for $sort');
      }
    });

    test('tie-break applies after equal dates in date modes', () {
      final sameInstant = DateTime.utc(2025, 5, 5);
      final results = [
        _result('b', createdAt: sameInstant),
        _result('a', createdAt: sameInstant),
        _result('newest', createdAt: DateTime.utc(2026, 1, 1)),
      ];
      expect(
        _ids(sortModelSearchResults(results, ModelSearchSort.recentlyCreated)),
        ['newest', 'a', 'b'],
      );
    });

    test('merging pre-sorted groups yields one globally sorted list', () {
      final gguf = [
        _result('g/top', downloads: 900),
        _result('g/low', downloads: 5),
      ];
      final litertLm = [
        _result('l/top', downloads: 800),
        _result('l/low', downloads: 3),
      ];
      final litert = [
        _result('t/top', downloads: 850),
        _result('t/low', downloads: 4),
      ];
      final merged = <String, HuggingFaceModelSearchResult>{
        for (final result in [...gguf, ...litertLm, ...litert])
          result.repoId: result,
      };

      final sorted = sortModelSearchResults(
        merged.values,
        ModelSearchSort.mostDownloads,
      );

      expect(_ids(sorted), [
        'g/top',
        't/top',
        'l/top',
        'g/low',
        't/low',
        'l/low',
      ]);
    });

    test('does not mutate the input iterable or list', () {
      final original = [
        _result('c', downloads: 1),
        _result('a', downloads: 50),
        _result('b', downloads: 10),
      ];
      final snapshot = List<HuggingFaceModelSearchResult>.of(original);

      final sorted = sortModelSearchResults(
        original,
        ModelSearchSort.mostDownloads,
      );

      expect(original, snapshot, reason: 'input list was mutated');
      expect(_ids(original), ['c', 'a', 'b']);
      expect(_ids(sorted), ['a', 'b', 'c']);
      expect(identical(sorted, original), isFalse);
    });

    test('returns a new list for an empty input', () {
      final original = <HuggingFaceModelSearchResult>[];
      final sorted = sortModelSearchResults(original, ModelSearchSort.trending);
      expect(sorted, isEmpty);
      expect(identical(sorted, original), isFalse);
    });
  });
}
