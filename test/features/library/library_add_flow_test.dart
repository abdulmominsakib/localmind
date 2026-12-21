import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/library/data/library_repository.dart';
import 'package:localmind/features/library/data/models/library_document.dart';
import 'package:localmind/features/library/providers/library_providers.dart';
import 'package:localmind/features/library/views/components/library_add_flow.dart';
import 'package:localmind/l10n/app_localizations.dart';

class _RecordingLibraryNotifier extends LibraryDocumentsNotifier {
  final addedPaths = <String>[];

  @override
  Future<List<LibraryDocument>> build() async => const [];

  @override
  Future<LibraryImportResult> addFiles(List<File> files) async {
    addedPaths.addAll(files.map((f) => f.path));
    return LibraryImportResult(
      added: [
        for (final f in files)
          LibraryDocument(
            id: 'doc-1',
            name: f.uri.pathSegments.last,
            extension: 'txt',
            storedPath: f.path,
            sizeBytes: 10,
            characterCount: 10,
            chunkCount: 1,
            addedAt: DateTime(2026, 12, 21),
          ),
      ],
      failed: const {},
    );
  }
}

class _AddTriggerButton extends ConsumerWidget {
  const _AddTriggerButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      key: const ValueKey('trigger_add'),
      onPressed: () => pickAndAddLibraryDocuments(context, ref),
      child: const Text('Add'),
    );
  }
}

void main() {
  testWidgets(
    'pickAndAddLibraryDocuments does not crash if caller unmounts during file picker (#190)',
    (tester) async {
      const channel = MethodChannel('miguelruivo.flutter.plugins.filepicker');
      final pickerCompleter = Completer<List<Map<String, Object>>>();
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) => pickerCompleter.future,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final notifier = _RecordingLibraryNotifier();
      final showTrigger = ValueNotifier<bool>(true);
      addTearDown(showTrigger.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [libraryDocumentsProvider.overrideWith(() => notifier)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: showTrigger,
                builder: (context, visible, _) =>
                    visible ? const _AddTriggerButton() : const SizedBox(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('trigger_add')));
      await tester.pump();

      // Unmount the ConsumerWidget while the system file picker is open.
      showTrigger.value = false;
      await tester.pump();
      expect(find.byType(_AddTriggerButton), findsNothing);

      // Complete the picker after unmount; import should succeed without throwing.
      pickerCompleter.complete([
        {'name': 'notes.txt', 'path': '/tmp/notes.txt', 'size': 10},
      ]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(notifier.addedPaths, ['/tmp/notes.txt']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
