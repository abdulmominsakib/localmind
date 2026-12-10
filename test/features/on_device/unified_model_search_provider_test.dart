import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/service_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/on_device/data/huggingface_model_search_service.dart';
import 'package:localmind/features/on_device/providers/unified_model_search_provider.dart';
import 'package:localmind/features/on_device/utils/model_modality_classifier.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers `huggingface.co/api/models` requests with a per-request payload and
/// records every call, so tests can assert on caching and request counts.
class _FakeSearchInterceptor extends Interceptor {
  _FakeSearchInterceptor({required this.payloadFor});

  /// Returns the JSON rows for a request, or throws to simulate a failure.
  List<Map<String, dynamic>> Function(Map<String, dynamic> query) payloadFor;

  final List<Map<String, dynamic>> calls = <Map<String, dynamic>>[];
  Completer<void>? gate;
  Duration? delay;

  int get callCount => calls.length;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final query = Map<String, dynamic>.from(options.queryParameters);
    calls.add(query);
    final gate = this.gate;
    if (gate != null) {
      await gate.future;
    }
    final delay = this.delay;
    if (delay != null) {
      await Future<void>.delayed(delay);
    }
    try {
      final rows = payloadFor(query);
      handler.resolve(
        Response<List<dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: rows,
        ),
      );
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          message: error.toString(),
        ),
      );
    }
  }
}

Map<String, dynamic> _row(
  String repoId, {
  int downloads = 0,
  int likes = 0,
  int trendingScore = 0,
}) {
  return <String, dynamic>{
    'modelId': repoId,
    'downloads': downloads,
    'likes': likes,
    'trendingScore': trendingScore,
    'tags': const <String>[],
  };
}

/// One isolated subject per test: its own Dio, fake interceptor, prefs and
/// container. Sharing them would let a pending background refresh from an
/// earlier test write into the next one.
class _Harness {
  _Harness._({
    required this.container,
    required this.interceptor,
    required this.prefs,
  });

  final ProviderContainer container;
  final _FakeSearchInterceptor interceptor;
  final SharedPreferences prefs;

  UnifiedModelSearchNotifier get notifier =>
      container.read(unifiedModelSearchProvider.notifier);

  UnifiedModelSearchState get state =>
      container.read(unifiedModelSearchProvider);

  Future<void> searchFor(String query) async {
    notifier.setQuery(query);
    await notifier.search();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_Harness> createHarness({
    Map<String, Object> storedPrefs = const {},
    Duration cacheTtl = kModelSearchCacheTtl,
    String? token,
  }) async {
    SharedPreferences.setMockInitialValues(storedPrefs);
    final prefs = await SharedPreferences.getInstance();
    final interceptor = _FakeSearchInterceptor(
      payloadFor: (query) => [_row('owner/${query['search']}')],
    );
    final dio = Dio()..interceptors.add(interceptor);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dioProvider.overrideWithValue(dio),
        settingsProvider.overrideWith(() => _StubSettingsNotifier(token)),
        modelSearchCacheTtlProvider.overrideWithValue(cacheTtl),
      ],
    );
    addTearDown(container.dispose);
    return _Harness._(
      container: container,
      interceptor: interceptor,
      prefs: prefs,
    );
  }

  group('search cache', () {
    test('switching back to a previous sort is served from cache', () async {
      final h = await createHarness();
      await h.searchFor('gemma');
      final afterFirst = h.interceptor.callCount;
      expect(afterFirst, greaterThan(0));

      h.notifier.setSort(ModelSearchSort.trending);
      await h.notifier.search();
      final afterTrending = h.interceptor.callCount;
      expect(afterTrending, greaterThan(afterFirst));

      h.notifier.setSort(ModelSearchSort.mostDownloads);
      await h.notifier.search();

      expect(
        h.interceptor.callCount,
        afterTrending,
        reason: 'returning to a cached sort must not hit the network',
      );
      expect(h.state.sort, ModelSearchSort.mostDownloads);
      expect(h.state.isLoading, isFalse);
      expect(h.state.results, isNotEmpty);
    });

    test(
      'expired entries still render immediately and refresh after',
      () async {
        final h = await createHarness(cacheTtl: Duration.zero);
        await h.searchFor('gemma');
        h.notifier.setSort(ModelSearchSort.trending);
        await h.notifier.search();
        final beforeReturn = h.interceptor.callCount;

        h.interceptor.payloadFor = (query) => [
          _row('owner/${query['search']}'),
          _row('fresh/new-model'),
        ];
        h.notifier.setSort(ModelSearchSort.mostDownloads);
        await h.notifier.search();

        // The expired cache entry is shown at once, with no loading state.
        expect(h.state.results, isNotEmpty);
        expect(h.state.isLoading, isFalse);

        // Then a background refresh replaces it.
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(h.interceptor.callCount, greaterThan(beforeReturn));
        expect(
          h.state.results.map((r) => r.repoId),
          contains('fresh/new-model'),
          reason: 'a stale entry is refreshed in the background',
        );
      },
    );
  });

  group('cache correctness', () {
    test('a cache hit restores the hidden unknown count', () async {
      final h = await createHarness();
      h.interceptor.payloadFor = (_) => [
        _row('owner/model-7B'),
        _row('owner/no-size-here'),
      ];
      h.notifier.setQuery('gemma');
      h.notifier.setMinParam('1');
      await h.notifier.search();
      expect(h.state.hiddenUnknownCount, 1);

      h.notifier.setMinParam('');
      await h.notifier.search();
      expect(h.state.hiddenUnknownCount, 0);

      final calls = h.interceptor.callCount;
      h.notifier.setMinParam('1');
      await h.notifier.search();
      expect(h.interceptor.callCount, calls, reason: 'served from cache');
      expect(h.state.hiddenUnknownCount, 1);
    });

    test(
      'a different Hugging Face token does not share cache entries',
      () async {
        final h = await createHarness(token: 'token-a');
        await h.searchFor('gemma');
        final afterFirst = h.interceptor.callCount;

        await h.notifier.search();
        expect(
          h.interceptor.callCount,
          afterFirst,
          reason: 'same token: cached',
        );

        (h.container.read(settingsProvider.notifier) as _StubSettingsNotifier)
            .setToken('token-b');
        await h.notifier.search();
        expect(
          h.interceptor.callCount,
          greaterThan(afterFirst),
          reason: 'a new token must not reuse results fetched with the old one',
        );
      },
    );
  });

  group('refresh behaviour', () {
    test('total failure for a different query clears old results', () async {
      final h = await createHarness();
      await h.searchFor('gemma');
      expect(h.state.results, isNotEmpty);

      h.interceptor.payloadFor = (_) => throw StateError('network down');
      await h.searchFor('llama');

      expect(h.state.error, isNotNull);
      expect(
        h.state.results,
        isEmpty,
        reason: 'results of another query must not stay under the new error',
      );
      expect(h.state.hiddenUnknownCount, 0);
    });

    test('disposing mid background refresh is silent and cancels it', () async {
      final h = await createHarness(cacheTtl: Duration.zero);
      await h.searchFor('gemma');
      h.notifier.setSort(ModelSearchSort.trending);
      await h.notifier.search();

      h.interceptor.delay = const Duration(milliseconds: 50);
      h.notifier.setSort(ModelSearchSort.mostDownloads);
      await h.notifier.search(); // cache hit, refresh now in flight
      h.container.dispose();

      // Any unhandled error from the refresh would fail the test here.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });

    test('a filter change during a background refresh is not cached under the '
        'old key', () async {
      final h = await createHarness(cacheTtl: Duration.zero);
      await h.searchFor('gemma');
      h.notifier.setSort(ModelSearchSort.trending);
      await h.notifier.search();

      // Returning to `mostDownloads` hits an expired entry, so the list is
      // shown from cache and a background refresh starts. Do not await: the
      // refresh has to still be in flight when the filter changes below.
      h.interceptor.delay = const Duration(milliseconds: 60);
      h.interceptor.payloadFor = (query) => [
        _row('owner/${query['search']}'),
        _row('stale/written-by-refresh'),
      ];
      h.notifier.setSort(ModelSearchSort.mostDownloads);
      final pending = h.notifier.search();

      // The filter setters do not bump the generation counter, and modality
      // is applied on the client, so a late read would filter these results
      // for Text and store them under the all-modalities key.
      h.notifier.setModality(ModelModality.text);
      await pending;
      await Future<void>.delayed(const Duration(milliseconds: 200));

      // Restore the filter and re-search without the delay. If the stale
      // refresh wrote the key, this is served from cache and the stale rows
      // appear. It must reach the network instead.
      h.interceptor.delay = null;
      h.interceptor.payloadFor = (query) => [_row('owner/${query['search']}')];
      h.notifier.setModality(null);
      await h.notifier.search();

      expect(
        h.state.results.map((r) => r.repoId),
        isNot(contains('stale/written-by-refresh')),
        reason: 'results from a stale refresh must never be cached',
      );
    });

    test('keeps old results visible while a sort refresh runs', () async {
      final h = await createHarness();
      await h.searchFor('gemma');
      final oldResults = h.state.results;
      expect(oldResults, isNotEmpty);

      h.interceptor.gate = Completer<void>();
      h.notifier.setSort(ModelSearchSort.trending);
      final pending = h.notifier.search();

      expect(h.state.isLoading, isTrue);
      expect(h.state.isRefreshing, isTrue);
      expect(
        h.state.results,
        oldResults,
        reason: 'the previous list stays on screen during a refresh',
      );

      h.interceptor.gate!.complete();
      h.interceptor.gate = null;
      await pending;

      expect(h.state.isLoading, isFalse);
      expect(h.state.isRefreshing, isFalse);
    });

    test('shows old results and the error when a refresh fails', () async {
      final h = await createHarness();
      await h.searchFor('gemma');
      final oldResults = h.state.results;
      expect(oldResults, isNotEmpty);

      h.interceptor.payloadFor = (_) => throw StateError('network down');
      h.notifier.setSort(ModelSearchSort.trending);
      await h.notifier.search();

      expect(h.state.error, isNotNull);
      expect(
        h.state.results,
        oldResults,
        reason: 'a failed refresh must not clear the list',
      );
      expect(h.state.isLoading, isFalse);
      expect(h.state.isRefreshing, isFalse);
    });
  });

  group('sort changes', () {
    test('a sort change re-searches the submitted query', () async {
      final h = await createHarness();
      await h.searchFor('gemma');
      final callsBefore = h.interceptor.callCount;

      h.notifier.changeSort(ModelSearchSort.trending);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(h.state.sort, ModelSearchSort.trending);
      expect(h.state.query, 'gemma');
      expect(h.state.results, isNotEmpty);
      final newSearches = h.interceptor.calls
          .skip(callsBefore)
          .map((c) => c['search']);
      expect(newSearches, everyElement('gemma'));
    });

    test(
      'a sort change with nothing searched does not start a search',
      () async {
        final h = await createHarness();

        h.notifier.changeSort(ModelSearchSort.trending);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(h.state.sort, ModelSearchSort.trending);
        expect(h.interceptor.callCount, 0);
      },
    );
  });

  group('sort preference', () {
    test('defaults to most downloads', () async {
      final h = await createHarness();
      expect(h.state.sort, ModelSearchSort.mostDownloads);
    });

    test('restores the stored sort after a restart', () async {
      final h = await createHarness(
        storedPrefs: {kModelSearchSortPref: ModelSearchSort.trending.name},
      );
      expect(h.state.sort, ModelSearchSort.trending);

      // A fresh container over the same prefs simulates an app restart.
      final restarted = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(h.prefs),
          settingsProvider.overrideWith(() => _StubSettingsNotifier(null)),
        ],
      );
      addTearDown(restarted.dispose);
      expect(
        restarted.read(unifiedModelSearchProvider).sort,
        ModelSearchSort.trending,
      );
    });

    test('persists the sort when it changes', () async {
      final h = await createHarness();
      h.notifier.setSort(ModelSearchSort.recentlyUpdated);
      expect(
        h.prefs.getString(kModelSearchSortPref),
        ModelSearchSort.recentlyUpdated.name,
      );
    });

    test('ignores an unknown stored sort name', () async {
      final h = await createHarness(
        storedPrefs: {kModelSearchSortPref: 'not-a-real-sort'},
      );
      expect(h.state.sort, ModelSearchSort.mostDownloads);
    });
  });
}

class _StubSettingsNotifier extends SettingsNotifier {
  _StubSettingsNotifier(this._initialToken);

  final String? _initialToken;

  @override
  AppSettings build() => AppSettings(huggingFaceToken: _initialToken);

  void setToken(String? token) {
    state = AppSettings(huggingFaceToken: token);
  }
}
