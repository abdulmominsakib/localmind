import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/data/tools/web/web_search_client.dart';
import 'package:localmind/features/chat/data/tools/web/web_search_service.dart';
import 'package:localmind/features/chat/providers/tooling_providers.dart';
import 'package:localmind/features/mcp/views/components/web_search_settings_card.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryKeyStore extends WebSearchKeyStore {
  final keys = <WebSearchProviderKind, String>{};

  @override
  Future<String?> read(WebSearchProviderKind kind) async => keys[kind];

  @override
  Future<void> write(WebSearchProviderKind kind, String? value) async {
    if (value == null || value.trim().isEmpty) {
      keys.remove(kind);
    } else {
      keys[kind] = value.trim();
    }
  }
}

/// Searches only work once a key is in the store, like the real service.
class _FakeService extends WebSearchService {
  _FakeService(this.store)
    : super(kind: WebSearchProviderKind.brave, searxngUrl: '', keyStore: store);

  final _MemoryKeyStore store;

  @override
  Future<List<WebSearchResult>> search(String query, {int count = 5}) async {
    if (store.keys[WebSearchProviderKind.brave] == null) {
      throw const WebSearchException('No API key is set for Brave Search.');
    }
    return const [
      WebSearchResult(title: 'a', url: 'https://a.test'),
      WebSearchResult(title: 'b', url: 'https://b.test'),
    ];
  }
}

Future<_MemoryKeyStore> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final store = _MemoryKeyStore();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      webSearchKeyStoreProvider.overrideWithValue(store),
      webSearchServiceProvider.overrideWith((ref) => _FakeService(store)),
    ],
  );
  addTearDown(container.dispose);
  container.read(settingsProvider.notifier)
    ..setWebSearchEnabled(true)
    ..setWebSearchProvider(WebSearchProviderKind.brave.name);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadTheme(
        data: AppTheme.lightShadTheme,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(child: WebSearchSettingsCard()),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('the button is off until there is a key to test with', (
    tester,
  ) async {
    await _pump(tester);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('web_search_test')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a typed key is saved and tested in one tap', (tester) async {
    final store = await _pump(tester);
    await tester.enterText(
      find.byKey(const ValueKey('web_search_api_key')),
      '  brave-key  ',
    );
    await tester.pump();
    expect(find.text('Save and test'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('web_search_test')));
    await tester.pumpAndSettle();

    expect(store.keys[WebSearchProviderKind.brave], 'brave-key');
    expect(find.text('Search works: 2 results.'), findsOneWidget);
    expect(find.byKey(const ValueKey('web_search_key_saved')), findsOneWidget);
    // Nothing left to save, so the button goes back to a plain test.
    expect(find.text('Test search'), findsOneWidget);
  });

  testWidgets('pressing done on the keyboard also saves and tests', (
    tester,
  ) async {
    final store = await _pump(tester);
    await tester.enterText(
      find.byKey(const ValueKey('web_search_api_key')),
      'brave-key',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(store.keys[WebSearchProviderKind.brave], 'brave-key');
    expect(find.text('Search works: 2 results.'), findsOneWidget);
  });

  testWidgets('removing the saved key turns the button off again', (
    tester,
  ) async {
    final store = await _pump(tester);
    await tester.enterText(
      find.byKey(const ValueKey('web_search_api_key')),
      'brave-key',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('web_search_test')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('web_search_remove_key')));
    await tester.pumpAndSettle();
    expect(store.keys, isEmpty);
    expect(find.byKey(const ValueKey('web_search_key_saved')), findsNothing);
    expect(find.byKey(const ValueKey('web_search_test_message')), findsNothing);
  });
}
