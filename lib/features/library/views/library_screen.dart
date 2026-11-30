import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/l10n/app_localizations.dart';

import '../data/models/library_document.dart';
import '../providers/library_providers.dart';
import 'components/library_delete_dialog.dart';
import 'components/library_document_sheet.dart';
import 'components/library_document_tile.dart';
import 'components/library_empty_state.dart';
import 'components/library_header.dart';
import 'components/library_hit_tile.dart';
import 'components/library_search_field.dart';

/// The user's document library: files indexed on this device that chats can
/// search with "Use my library".
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(libraryDocumentsProvider);
    final importing = ref.watch(libraryImportingProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LibraryHeader(),
        if (importing) const LibraryImportingBar(),
        Expanded(
          child: documentsAsync.when(
            data: (documents) => documents.isEmpty
                ? const LibraryEmptyState()
                : LibraryContent(documents: documents),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(err.toString())),
          ),
        ),
      ],
    );
  }
}

class LibraryImportingBar extends StatelessWidget {
  const LibraryImportingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.library_indexing, style: const TextStyle(fontSize: 12.5)),
          const SizedBox(height: 6),
          const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}

class LibraryContent extends ConsumerWidget {
  const LibraryContent({super.key, required this.documents});

  final List<LibraryDocument> documents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final hasQuery = ref.watch(libraryQueryProvider).trim().isNotEmpty;
    final byId = {for (final d in documents) d.id: d};

    Widget body;
    if (hasQuery) {
      final results = ref.watch(librarySearchResultsProvider);
      final hits = results.value ?? const [];
      body = !results.hasValue
          ? const SizedBox.shrink()
          : hits.isEmpty
          ? Center(
              child: Text(
                l10n.no_results_found,
                style: TextStyle(color: muted),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: hits.length,
              itemBuilder: (context, index) {
                final hit = hits[index];
                return LibraryHitTile(
                  hit: hit,
                  query: ref.read(libraryQueryProvider),
                  onTap: () {
                    final doc = byId[hit.documentId];
                    if (doc != null) showLibraryDocumentSheet(context, doc);
                  },
                );
              },
            );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: documents.length + 1,
        itemBuilder: (context, index) {
          if (index == documents.length) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                l10n.library_privacy_note,
                style: TextStyle(fontSize: 12.5, height: 1.4, color: muted),
              ),
            );
          }
          final doc = documents[index];
          return LibraryDocumentTile(
            document: doc,
            onTap: () => showLibraryDocumentSheet(context, doc),
            onDelete: () async {
              if (!await confirmLibraryDelete(context, doc.name)) return;
              await ref.read(libraryDocumentsProvider.notifier).delete(doc.id);
            },
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LibrarySearchField(),
        Expanded(child: body),
      ],
    );
  }
}
