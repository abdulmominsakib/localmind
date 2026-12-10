import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/providers/storage_providers.dart';
import '../data/huggingface_model_search_service.dart';
import '../utils/model_modality_classifier.dart';
import '../utils/model_param_size_parser.dart';
import '../utils/model_search_sort.dart';

const String kShowSplitModelsPref = 'on_device_show_split_models';
const String kModelSearchSortPref = 'on_device_search_sort';
const int kModelSearchParamSortLimit = 100;

/// How long a successful search stays fresh.
///
/// Trending and Recently created are derived from values Hugging Face keeps
/// updating, and this provider is kept alive for the whole session, so cached
/// results would otherwise never expire.
const Duration kModelSearchCacheTtl = Duration(minutes: 5);

final modelSearchCacheTtlProvider = Provider<Duration>(
  (ref) => kModelSearchCacheTtl,
);

enum UnifiedModelTypeFilter { both, litert, gguf, none }

class UnifiedModelSearchState {
  const UnifiedModelSearchState({
    this.query = '',
    this.modelType = UnifiedModelTypeFilter.both,
    this.modality, // null = all
    this.minParamBillions,
    this.maxParamBillions,
    this.includeUnknownParam = false,
    this.showSplitModels = false,
    this.sort = ModelSearchSort.mostDownloads,
    this.results = const <HuggingFaceModelSearchResult>[],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.hiddenUnknownCount = 0,
    this.hasSearched = false,
  });

  final String query;
  final UnifiedModelTypeFilter modelType;
  final ModelModality? modality;
  final double? minParamBillions;
  final double? maxParamBillions;
  final bool includeUnknownParam;
  final bool showSplitModels;
  final ModelSearchSort sort;
  final List<HuggingFaceModelSearchResult> results;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final int hiddenUnknownCount;
  final bool hasSearched;

  UnifiedModelSearchState copyWith({
    String? query,
    UnifiedModelTypeFilter? modelType,
    ModelModality? modality,
    bool clearModality = false,
    double? minParamBillions,
    bool clearMinParam = false,
    double? maxParamBillions,
    bool clearMaxParam = false,
    bool? includeUnknownParam,
    bool? showSplitModels,
    ModelSearchSort? sort,
    List<HuggingFaceModelSearchResult>? results,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
    int? hiddenUnknownCount,
    bool? hasSearched,
  }) {
    return UnifiedModelSearchState(
      query: query ?? this.query,
      modelType: modelType ?? this.modelType,
      modality: clearModality ? null : (modality ?? this.modality),
      minParamBillions: clearMinParam
          ? null
          : (minParamBillions ?? this.minParamBillions),
      maxParamBillions: clearMaxParam
          ? null
          : (maxParamBillions ?? this.maxParamBillions),
      includeUnknownParam: includeUnknownParam ?? this.includeUnknownParam,
      showSplitModels: showSplitModels ?? this.showSplitModels,
      sort: sort ?? this.sort,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: clearError ? null : (error ?? this.error),
      hiddenUnknownCount: hiddenUnknownCount ?? this.hiddenUnknownCount,
      hasSearched: hasSearched ?? this.hasSearched,
    );
  }
}

class UnifiedModelSearchNotifier extends Notifier<UnifiedModelSearchState> {
  static const int _cacheMaxEntries = 12;

  CancelToken? _cancelToken;
  CancelToken? _refreshCancelToken;
  int _generation = 0;

  /// Trimmed query that the currently displayed results belong to.
  String? _resultsQuery;
  final Map<String, _CachedSearchResults> _cache = {};

  @override
  UnifiedModelSearchState build() {
    bool showSplit = false;
    try {
      showSplit =
          ref.read(sharedPreferencesProvider).getBool(kShowSplitModelsPref) ??
          false;
    } catch (_) {
      showSplit = false;
    }
    ModelSearchSort sort = _defaultSort;
    try {
      final stored = ref
          .read(sharedPreferencesProvider)
          .getString(kModelSearchSortPref);
      if (stored != null) {
        sort = ModelSearchSort.values.byName(stored);
      }
    } catch (_) {
      sort = _defaultSort;
    }
    ref.onDispose(() {
      _cancelToken?.cancel('Search provider disposed');
      _cancelToken = null;
      _refreshCancelToken?.cancel('Search provider disposed');
      _refreshCancelToken = null;
      _cache.clear();
    });
    return UnifiedModelSearchState(showSplitModels: showSplit, sort: sort);
  }

  /// Downloads keeps the historical on-device search ordering as the default;
  /// Trending is one tap away in the sort menu.
  static const ModelSearchSort _defaultSort = ModelSearchSort.mostDownloads;

  HuggingFaceModelSearchService get _service =>
      HuggingFaceModelSearchService(dio: ref.read(dioProvider));

  String? get _token {
    try {
      return ref.read(settingsProvider).huggingFaceToken;
    } catch (_) {
      return null;
    }
  }

  void setQuery(String value) {
    state = state.copyWith(query: value);
  }

  void setModelType(UnifiedModelTypeFilter value) {
    state = state.copyWith(modelType: value);
  }

  void setLitertEnabled(bool enabled) {
    final gguf =
        state.modelType == UnifiedModelTypeFilter.gguf ||
        state.modelType == UnifiedModelTypeFilter.both;
    UnifiedModelTypeFilter next;
    if (enabled && gguf) {
      next = UnifiedModelTypeFilter.both;
    } else if (enabled) {
      next = UnifiedModelTypeFilter.litert;
    } else if (gguf) {
      next = UnifiedModelTypeFilter.gguf;
    } else {
      next = UnifiedModelTypeFilter.none;
    }
    state = state.copyWith(modelType: next);
  }

  void setGgufEnabled(bool enabled) {
    final litert =
        state.modelType == UnifiedModelTypeFilter.litert ||
        state.modelType == UnifiedModelTypeFilter.both;
    UnifiedModelTypeFilter next;
    if (litert && enabled) {
      next = UnifiedModelTypeFilter.both;
    } else if (litert) {
      next = UnifiedModelTypeFilter.litert;
    } else if (enabled) {
      next = UnifiedModelTypeFilter.gguf;
    } else {
      next = UnifiedModelTypeFilter.none;
    }
    state = state.copyWith(modelType: next);
  }

  void setModality(ModelModality? value) {
    if (value == null) {
      state = state.copyWith(clearModality: true);
    } else {
      state = state.copyWith(modality: value);
    }
  }

  void setMinParam(String? text) {
    final parsed = _parseParam(text);
    if (parsed == null && (text == null || text.trim().isEmpty)) {
      state = state.copyWith(clearMinParam: true);
    } else if (parsed != null) {
      state = state.copyWith(minParamBillions: parsed);
    }
  }

  void setMaxParam(String? text) {
    final parsed = _parseParam(text);
    if (parsed == null && (text == null || text.trim().isEmpty)) {
      state = state.copyWith(clearMaxParam: true);
    } else if (parsed != null) {
      state = state.copyWith(maxParamBillions: parsed);
    }
  }

  double? _parseParam(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    return double.tryParse(text.trim());
  }

  void setIncludeUnknownParam(bool value) {
    state = state.copyWith(includeUnknownParam: value);
  }

  void setShowSplitModels(bool value) {
    state = state.copyWith(showSplitModels: value);
    try {
      ref.read(sharedPreferencesProvider).setBool(kShowSplitModelsPref, value);
    } catch (_) {}
  }

  void setSort(ModelSearchSort value) {
    if (value == state.sort) return;
    state = state.copyWith(sort: value);
    _persistSort(value);
  }

  /// Applies a new sort and re-runs the current search when one is on screen.
  void changeSort(ModelSearchSort value) {
    setSort(value);
    if (state.hasSearched && state.query.trim().isNotEmpty) {
      unawaited(search());
    }
  }

  void _persistSort(ModelSearchSort value) {
    try {
      ref
          .read(sharedPreferencesProvider)
          .setString(kModelSearchSortPref, value.name);
    } catch (_) {}
  }

  Future<void> search() async {
    final sort = state.sort;
    _cancelToken?.cancel('New search started');
    _cancelToken = null;
    _refreshCancelToken?.cancel('New search started');
    _refreshCancelToken = null;
    final generation = ++_generation;

    final trimmedQuery = state.query.trim();

    if (trimmedQuery.isEmpty) {
      _resultsQuery = null;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        results: const [],
        clearError: true,
        hiddenUnknownCount: 0,
        hasSearched: false,
      );
      return;
    }

    final cacheKey = _cacheKey(
      trimmedQuery,
      sort,
      state.modelType,
      state.modality,
      state.minParamBillions,
      state.maxParamBillions,
      state.includeUnknownParam,
    );
    final cached = _cacheLookup(cacheKey);
    if (cached != null) {
      _resultsQuery = trimmedQuery;
      state = state.copyWith(
        results: cached.results,
        hiddenUnknownCount: cached.hiddenUnknownCount,
        isLoading: false,
        isRefreshing: false,
        hasSearched: true,
        clearError: true,
      );
      // Refresh in the background so a long-lived provider cannot serve stale
      // ordering forever; results above stay on screen while it runs.
      if (cached.isStale(_cacheTtl)) {
        unawaited(_refreshIgnoringCache(key: cacheKey, generation: generation));
      }
      return;
    }

    // Keep previous results visible while the new search loads.
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;
    state = state.copyWith(
      isLoading: true,
      isRefreshing: state.hasSearched,
      clearError: true,
    );

    final filters = _filtersFor(state.modelType);
    final merged = <String, HuggingFaceModelSearchResult>{};
    String? error;

    try {
      for (final filter in filters) {
        if (cancelToken.isCancelled) return;
        try {
          final repos = await _service.searchModels(
            query: trimmedQuery,
            filter: filter,
            token: _token,
            cancelToken: cancelToken,
            sort: sort,
            limit: sort.clientSideParameters ? kModelSearchParamSortLimit : 20,
          );
          if (cancelToken.isCancelled || generation != _generation) return;
          for (final repo in repos) {
            merged.putIfAbsent(repo.repoId, () => repo);
          }
        } on DioException catch (e) {
          if (CancelToken.isCancel(e)) return;
          // One filter failing should not abort the whole search; remember the
          // failure and continue with the others.
          error = e.toString();
        }
      }
      if (cancelToken.isCancelled || generation != _generation) return;

      // Every request failed, so there is nothing new to show. Keep the
      // previous list on screen and surface the error next to it.
      if (merged.isEmpty && error != null) {
        _showFailure(error, trimmedQuery);
        return;
      }

      final applied = _applyClientFilters(
        merged.values.toList(),
        sort: sort,
        modality: state.modality,
        minParam: state.minParamBillions,
        maxParam: state.maxParamBillions,
        includeUnknown: state.includeUnknownParam,
      );
      final filtered = applied.results;
      final hiddenUnknown = applied.hiddenUnknownCount;

      final completed = state.copyWith(
        results: filtered,
        isLoading: false,
        isRefreshing: false,
        hiddenUnknownCount: hiddenUnknown,
        hasSearched: true,
        error: error,
      );
      _resultsQuery = trimmedQuery;
      state = completed;
      // Never cache partial failures: only fully successful searches are
      // stored, so a half-failed result set is retried next time.
      if (error == null) {
        _cacheStore(
          cacheKey,
          _CachedSearchResults(
            results: filtered,
            hiddenUnknownCount: hiddenUnknown,
          ),
        );
      }
    } catch (e) {
      if (cancelToken.isCancelled || generation != _generation) return;
      _showFailure(e.toString(), trimmedQuery);
    } finally {
      if (identical(_cancelToken, cancelToken)) {
        _cancelToken = null;
      }
    }
  }

  /// Surfaces a total failure. Previous results stay visible only when they
  /// belong to the same query (e.g. a sort change); otherwise they are cleared.
  void _showFailure(String error, String trimmedQuery) {
    final keep = _resultsQuery == trimmedQuery && state.results.isNotEmpty;
    if (!keep) _resultsQuery = null;
    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      hasSearched: true,
      error: error,
      results: keep ? null : const <HuggingFaceModelSearchResult>[],
      hiddenUnknownCount: keep ? null : 0,
    );
  }

  void cancel() {
    _cancelToken?.cancel('User canceled');
    _cancelToken = null;
    _refreshCancelToken?.cancel('User canceled');
    _refreshCancelToken = null;
    state = state.copyWith(isLoading: false, isRefreshing: false);
  }

  /// Re-runs a search that was served from the cache, skipping the cache read.
  ///
  /// Runs silently in the background, so results and errors are only replaced
  /// when the refresh actually succeeds.
  ///
  /// Every input is snapshotted here rather than read at the end, and the write
  /// is skipped if the state moved meanwhile. The filter setters do not bump
  /// `_generation`, so changing a filter during the request would otherwise
  /// store results filtered for the new filters under the old cache key.
  Future<void> _refreshIgnoringCache({
    required String key,
    required int generation,
  }) async {
    _refreshCancelToken?.cancel('Background refresh started');
    final cancelToken = CancelToken();
    _refreshCancelToken = cancelToken;
    final query = state.query.trim();
    final sort = state.sort;
    final modelType = state.modelType;
    final modality = state.modality;
    final minParam = state.minParamBillions;
    final maxParam = state.maxParamBillions;
    final includeUnknown = state.includeUnknownParam;
    final filters = _filtersFor(modelType);
    final merged = <String, HuggingFaceModelSearchResult>{};

    bool aborted() =>
        !ref.mounted || cancelToken.isCancelled || generation != _generation;

    try {
      for (final filter in filters) {
        if (aborted()) return;
        final repos = await _service.searchModels(
          query: query,
          filter: filter,
          token: _token,
          cancelToken: cancelToken,
          sort: sort,
          limit: sort.clientSideParameters ? kModelSearchParamSortLimit : 20,
        );
        if (aborted()) return;
        for (final repo in repos) {
          merged.putIfAbsent(repo.repoId, () => repo);
        }
      }
      if (aborted() || merged.isEmpty) return;

      // Only write when the live state still describes exactly this request.
      // The filter setters do not bump `_generation`, so a filter change during
      // the request would otherwise be filtered with the new values and stored
      // under the old key.
      final liveKey = _cacheKey(
        state.query.trim(),
        state.sort,
        state.modelType,
        state.modality,
        state.minParamBillions,
        state.maxParamBillions,
        state.includeUnknownParam,
      );
      if (key != liveKey) return;

      final filtered = _applyClientFilters(
        merged.values.toList(),
        sort: sort,
        modality: modality,
        minParam: minParam,
        maxParam: maxParam,
        includeUnknown: includeUnknown,
      );
      _cacheStore(
        key,
        _CachedSearchResults(
          results: filtered.results,
          hiddenUnknownCount: filtered.hiddenUnknownCount,
        ),
      );
      _resultsQuery = query;
      state = state.copyWith(
        results: filtered.results,
        hiddenUnknownCount: filtered.hiddenUnknownCount,
      );
    } catch (_) {
      // A failed or cancelled background refresh keeps the cached results on
      // screen and stays silent.
    } finally {
      if (identical(_refreshCancelToken, cancelToken)) {
        _refreshCancelToken = null;
      }
    }
  }

  /// Applies the modality and parameter filters that run on the client.
  ({List<HuggingFaceModelSearchResult> results, int hiddenUnknownCount})
  _applyClientFilters(
    List<HuggingFaceModelSearchResult> input, {
    required ModelSearchSort sort,
    required ModelModality? modality,
    required double? minParam,
    required double? maxParam,
    required bool includeUnknown,
  }) {
    var filtered = input;
    if (modality != null) {
      filtered = filtered.where((r) {
        final m = classifyModality(
          pipelineTag: r.pipelineTag,
          tags: r.tags,
          name: r.name,
        );
        return m == modality;
      }).toList();
    }

    int hiddenUnknown = 0;
    if (minParam != null || maxParam != null) {
      final kept = <HuggingFaceModelSearchResult>[];
      for (final r in filtered) {
        final size = parseParameterSizeBillions(r.repoId);
        if (size == null) {
          hiddenUnknown++;
          if (includeUnknown) kept.add(r);
        } else {
          final okMin = minParam == null || size >= minParam;
          final okMax = maxParam == null || size <= maxParam;
          if (okMin && okMax) kept.add(r);
        }
      }
      filtered = kept;
    }

    return (
      results: sortModelSearchResults(filtered, sort),
      hiddenUnknownCount: hiddenUnknown,
    );
  }

  Duration get _cacheTtl {
    try {
      return ref.read(modelSearchCacheTtlProvider);
    } catch (_) {
      return kModelSearchCacheTtl;
    }
  }

  String _cacheKey(
    String trimmedQuery,
    ModelSearchSort sort,
    UnifiedModelTypeFilter modelType,
    ModelModality? modality,
    double? minParamBillions,
    double? maxParamBillions,
    bool includeUnknownParam,
  ) {
    final token = _token;
    return [
      trimmedQuery,
      sort.name,
      modelType.name,
      modality?.name ?? '',
      '$minParamBillions',
      '$maxParamBillions',
      '$includeUnknownParam',
      // Identity only: the raw token must never end up in the key.
      if (token == null || token.isEmpty) '' else token.hashCode.toString(),
    ].join('|');
  }

  _CachedSearchResults? _cacheLookup(String key) {
    final cached = _cache.remove(key);
    if (cached == null) return null;
    _cache[key] = cached; // refresh recency
    return cached;
  }

  void _cacheStore(String key, _CachedSearchResults value) {
    _cache.remove(key);
    _cache[key] = value;
    while (_cache.length > _cacheMaxEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  void clearResults() {
    _resultsQuery = null;
    state = state.copyWith(
      results: const [],
      hiddenUnknownCount: 0,
      isRefreshing: false,
    );
  }

  List<String?> _filtersFor(UnifiedModelTypeFilter type) {
    switch (type) {
      case UnifiedModelTypeFilter.both:
        return ['gguf', 'litert-lm', 'litertlm'];
      case UnifiedModelTypeFilter.litert:
        return ['litert-lm', 'litertlm'];
      case UnifiedModelTypeFilter.gguf:
        return ['gguf'];
      case UnifiedModelTypeFilter.none:
        return [null];
    }
  }
}

/// Cached outcome of one successful search, keyed by query + filters + sort.
class _CachedSearchResults {
  _CachedSearchResults({required this.results, this.hiddenUnknownCount = 0})
    : storedAt = DateTime.now();

  final List<HuggingFaceModelSearchResult> results;
  final int hiddenUnknownCount;
  final DateTime storedAt;

  bool isStale(Duration ttl) => DateTime.now().difference(storedAt) > ttl;
}

final unifiedModelSearchProvider =
    NotifierProvider<UnifiedModelSearchNotifier, UnifiedModelSearchState>(
      UnifiedModelSearchNotifier.new,
    );
