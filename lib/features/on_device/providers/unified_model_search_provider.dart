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
    this.sort = ModelSearchSort.trending,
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
  int _generation = 0;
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
    ModelSearchSort sort = ModelSearchSort.trending;
    try {
      final stored = ref
          .read(sharedPreferencesProvider)
          .getString(kModelSearchSortPref);
      if (stored != null) {
        sort = ModelSearchSort.values.byName(stored);
      }
    } catch (_) {
      sort = ModelSearchSort.trending;
    }
    return UnifiedModelSearchState(showSplitModels: showSplit, sort: sort);
  }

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
    final generation = ++_generation;

    final trimmedQuery = state.query.trim();

    if (trimmedQuery.isEmpty) {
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
      state = state.copyWith(
        results: cached.results,
        hiddenUnknownCount: cached.hiddenUnknownCount,
        isLoading: false,
        isRefreshing: false,
        hasSearched: true,
        clearError: true,
      );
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
    int hiddenUnknown = 0;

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
          // One filter failing should not abort the whole search; continue.
          state = state.copyWith(error: e.toString());
        }
      }
      if (cancelToken.isCancelled || generation != _generation) return;

      // Modality filter (client-side).
      var filtered = merged.values.toList();
      if (state.modality != null) {
        filtered = filtered.where((r) {
          final m = classifyModality(
            pipelineTag: r.pipelineTag,
            tags: r.tags,
            name: r.name,
          );
          return m == state.modality;
        }).toList();
      }

      // Param size filter (client-side) with hidden-unknown counting.
      final hasRange =
          state.minParamBillions != null || state.maxParamBillions != null;
      if (hasRange) {
        final kept = <HuggingFaceModelSearchResult>[];
        for (final r in filtered) {
          final size = parseParameterSizeBillions(r.repoId);
          if (size == null) {
            hiddenUnknown++;
            if (state.includeUnknownParam) kept.add(r);
          } else {
            final min = state.minParamBillions;
            final max = state.maxParamBillions;
            final okMin = min == null || size >= min;
            final okMax = max == null || size <= max;
            if (okMin && okMax) kept.add(r);
          }
        }
        filtered = kept;
      }

      filtered = sortModelSearchResults(filtered, sort);

      final completed = state.copyWith(
        results: filtered,
        isLoading: false,
        isRefreshing: false,
        hiddenUnknownCount: hiddenUnknown,
        hasSearched: true,
      );
      state = completed;
      // Never cache failures: only fully successful searches are stored.
      if (completed.error == null) {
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
      // Keep previous results on screen; surface the error alongside them.
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: e.toString(),
      );
    } finally {
      if (identical(_cancelToken, cancelToken)) {
        _cancelToken = null;
      }
    }
  }

  void cancel() {
    _cancelToken?.cancel('User canceled');
    _cancelToken = null;
    state = state.copyWith(isLoading: false, isRefreshing: false);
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
    return [
      trimmedQuery,
      sort.name,
      modelType.name,
      modality?.name ?? '',
      '$minParamBillions',
      '$maxParamBillions',
      '$includeUnknownParam',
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
  const _CachedSearchResults({
    required this.results,
    required this.hiddenUnknownCount,
  });

  final List<HuggingFaceModelSearchResult> results;
  final int hiddenUnknownCount;
}

final unifiedModelSearchProvider =
    NotifierProvider<UnifiedModelSearchNotifier, UnifiedModelSearchState>(
      UnifiedModelSearchNotifier.new,
    );
