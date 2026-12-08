import '../data/huggingface_model_search_service.dart';
import 'model_param_size_parser.dart';

/// Returns a new list of [results] ordered according to [sort].
///
/// Rules:
/// - `trending` → `trendingScore` descending
/// - `mostLikes` → `likes` descending
/// - `mostDownloads` → `downloads` descending
/// - `recentlyCreated` → `createdAt` descending, null dates last
/// - `recentlyUpdated` → `lastModified` descending, null dates last
/// - `mostParameters` → parsed billions descending, unknown sizes last
/// - `leastParameters` → parsed billions ascending, unknown sizes last
///
/// Every mode breaks ties by `repoId` ascending so ordering is deterministic.
/// The input iterable is never mutated.
List<HuggingFaceModelSearchResult> sortModelSearchResults(
  Iterable<HuggingFaceModelSearchResult> results,
  ModelSearchSort sort,
) {
  final sorted = List<HuggingFaceModelSearchResult>.of(results);

  // Parse parameter sizes once per repo id to keep the comparator cheap.
  final parameterSizes = sort.clientSideParameters
      ? <String, double?>{
          for (final result in sorted)
            result.repoId: parseParameterSizeBillions(result.repoId),
        }
      : const <String, double?>{};

  int compare(HuggingFaceModelSearchResult a, HuggingFaceModelSearchResult b) {
    final primary = switch (sort) {
      ModelSearchSort.trending => _compareIntDesc(
        a.trendingScore,
        b.trendingScore,
      ),
      ModelSearchSort.mostLikes => _compareIntDesc(a.likes, b.likes),
      ModelSearchSort.mostDownloads => _compareIntDesc(
        a.downloads,
        b.downloads,
      ),
      ModelSearchSort.recentlyCreated => _compareDateDesc(
        a.createdAt,
        b.createdAt,
      ),
      ModelSearchSort.recentlyUpdated => _compareDateDesc(
        a.lastModified,
        b.lastModified,
      ),
      ModelSearchSort.mostParameters => _compareSize(
        parameterSizes[a.repoId],
        parameterSizes[b.repoId],
        descending: true,
      ),
      ModelSearchSort.leastParameters => _compareSize(
        parameterSizes[a.repoId],
        parameterSizes[b.repoId],
        descending: false,
      ),
    };
    if (primary != 0) return primary;
    return a.repoId.compareTo(b.repoId);
  }

  sorted.sort(compare);
  return sorted;
}

/// Descending integer comparison (larger first).
int _compareIntDesc(int a, int b) => b.compareTo(a);

/// Descending date comparison with null values always last.
int _compareDateDesc(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return b.compareTo(a);
}

/// Numeric size comparison with unknown (`null`) sizes always last.
int _compareSize(double? a, double? b, {required bool descending}) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return descending ? b.compareTo(a) : a.compareTo(b);
}
