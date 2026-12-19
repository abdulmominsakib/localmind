import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/data/tools/calendar_service.dart';
import 'package:localmind/features/chat/data/tools/location_service.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_grant.dart';
import 'package:localmind/features/chat/providers/tooling_providers.dart';
import 'package:localmind/features/mcp/views/mcp_tools_screen.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithApp({required Widget child, List<dynamic>? overrides}) {
  return ProviderScope(
    overrides: [...?overrides?.cast()],
    child: ShadTheme(
      data: AppTheme.lightShadTheme,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('McpToolsScreen Widget Tests', () {
    testWidgets('renders without throwing setState during build exception', (
      tester,
    ) async {
      final List<ToolDefinition> tools = [
        const ToolDefinition(
          name: 'get_current_weather',
          description: 'Get weather for location',
          inputSchema: {},
          providerType: ToolProviderType.mcp,
          providerRef: 'weather_server',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          overrides: [
            availableToolsProvider.overrideWith((ref) => Future.value(tools)),
            settingsProvider.overrideWith(
              () => _TestSettingsNotifier(
                AppSettings(mcpEnabled: true, newChatMcpEnabled: true),
              ),
            ),
          ],
          child: const McpToolsScreen(),
        ),
      );

      // Verify no exceptions were thrown during first build/mount
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();

      expect(find.text('get_current_weather'), findsOneWidget);
      expect(find.text('Get weather for location'), findsOneWidget);
      expect(find.text('weather_server'), findsOneWidget);
      expect(find.text('MCP'), findsOneWidget);
    });

    testWidgets('displays disabled warning when mcpEnabled is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          overrides: [
            settingsProvider.overrideWith(
              () => _TestSettingsNotifier(AppSettings(mcpEnabled: false)),
            ),
          ],
          child: const McpToolsScreen(),
        ),
      );

      await tester.pumpAndSettle();

      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.mcp_disabled_warning), findsOneWidget);
    });

    testWidgets('displays empty state when tools list is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          overrides: [
            availableToolsProvider.overrideWith(
              (ref) => Future.value(const <ToolDefinition>[]),
            ),
            settingsProvider.overrideWith(
              () => _TestSettingsNotifier(
                AppSettings(mcpEnabled: true, newChatMcpEnabled: true),
              ),
            ),
          ],
          child: const McpToolsScreen(),
        ),
      );

      await tester.pumpAndSettle();

      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.no_tools_registered), findsOneWidget);
    });

    testWidgets('displays error panel when availableToolsProvider fails', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          overrides: [
            availableToolsProvider.overrideWith(
              (ref) => Future.error('Connection failed to MCP socket'),
            ),
            settingsProvider.overrideWith(
              () => _TestSettingsNotifier(
                AppSettings(mcpEnabled: true, newChatMcpEnabled: true),
              ),
            ),
          ],
          child: const McpToolsScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Connection failed to MCP socket'), findsOneWidget);
    });
  });

  // Regression for issue #111: granting a permission after the screen was
  // unmounted crashed with "Using ref when a widget ... has been unmounted".
  // Regression for issue #154: a crash screen replaced the app (disposing
  // the container) while an OS permission prompt was open, and answering the
  // prompt then threw "Cannot use the Ref of NotifierProvider<SettingsNotifier>
  // after it has been disposed".
  test('settings writes after the container is disposed are dropped', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    final notifier = container.read(settingsProvider.notifier);
    container.dispose();

    expect(() => notifier.setLocationToolsEnabled(true), returnsNormally);
    expect(() => notifier.setCalendarToolsEnabled(true), returnsNormally);
    await expectLater(notifier.updateSettings(AppSettings()), completes);
  });

  group('McpToolsScreen tool call limit', () {
    Future<ProviderContainer> pumpScreen(WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableToolsProvider.overrideWith(
            (ref) => Future.value(const <ToolDefinition>[]),
          ),
          settingsProvider.overrideWith(
            () => _TestSettingsNotifier(AppSettings(mcpEnabled: true)),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _wrapWithApp(child: const McpToolsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    final field = find.byKey(const ValueKey('mcp_tool_round_limit'));
    String shown(WidgetTester tester) =>
        tester.widget<ShadInput>(field).controller!.text;

    testWidgets('shows the limit and saves the number typed', (tester) async {
      final container = await pumpScreen(tester);
      expect(shown(tester), '${AppSettings.defaultMaxToolRounds}');

      await tester.ensureVisible(field);
      await tester.enterText(field, '25');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(container.read(settingsProvider).maxToolRounds, 25);
    });

    testWidgets('saves when the field loses focus', (tester) async {
      final container = await pumpScreen(tester);

      await tester.ensureVisible(field);
      await tester.enterText(field, '12');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      expect(container.read(settingsProvider).maxToolRounds, 12);
    });

    testWidgets('brings a number above the most allowed down to it', (
      tester,
    ) async {
      final container = await pumpScreen(tester);

      for (final entry in ['101', '6000', '99999999999999999999999']) {
        await tester.ensureVisible(field);
        await tester.enterText(field, entry);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(
          container.read(settingsProvider).maxToolRounds,
          AppSettings.maxToolRoundsLimit,
        );
        expect(shown(tester), '${AppSettings.maxToolRoundsLimit}');
      }
      expect(
        find.textContaining('up to ${AppSettings.maxToolRoundsLimit}'),
        findsOneWidget,
      );
    });

    testWidgets('keeps the old limit when the entry is not a round count', (
      tester,
    ) async {
      final container = await pumpScreen(tester);

      for (final entry in ['0', '', 'abc']) {
        await tester.ensureVisible(field);
        await tester.enterText(field, entry);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(
          container.read(settingsProvider).maxToolRounds,
          AppSettings.defaultMaxToolRounds,
        );
        expect(shown(tester), '${AppSettings.defaultMaxToolRounds}');
      }

      // Even if non-numeric text bypasses the input formatter, it must keep
      // the current limit rather than clamping to 100.
      for (final entry in ['abc', '12a']) {
        await tester.ensureVisible(field);
        await tester.pump();
        await tester.showKeyboard(field);
        tester.widget<ShadInput>(field).controller!.text = entry;
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(
          container.read(settingsProvider).maxToolRounds,
          AppSettings.defaultMaxToolRounds,
        );
        expect(shown(tester), '${AppSettings.defaultMaxToolRounds}');
      }
    });

    testWidgets('saves a pending edit when disposed while focused', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableToolsProvider.overrideWith(
            (ref) => Future.value(const <ToolDefinition>[]),
          ),
          settingsProvider.overrideWith(
            () => _TestSettingsNotifier(AppSettings(mcpEnabled: true)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final showScreen = ValueNotifier(true);
      addTearDown(showScreen.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _wrapWithApp(
            child: ValueListenableBuilder<bool>(
              valueListenable: showScreen,
              builder: (_, show, _) =>
                  show ? const McpToolsScreen() : const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(field);
      await tester.enterText(field, '25');
      await tester.pump();

      // Leave the screen while focus is still in the field.
      showScreen.value = false;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(settingsProvider).maxToolRounds, 25);
    });

    testWidgets('saves a pending edit when MCP is toggled off while focused', (
      tester,
    ) async {
      final container = await pumpScreen(tester);

      await tester.ensureVisible(field);
      await tester.enterText(field, '18');
      await tester.pump();

      container.read(settingsProvider.notifier).setMcpEnabled(false);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(settingsProvider).maxToolRounds, 18);
    });
  });

  group('McpToolsScreen always-accepted tools', () {
    Future<ProviderContainer> pumpScreen(
      WidgetTester tester,
      AppSettings settings,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableToolsProvider.overrideWith(
            (ref) => Future.value(const <ToolDefinition>[]),
          ),
          settingsProvider.overrideWith(() => _TestSettingsNotifier(settings)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _wrapWithApp(child: const McpToolsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    final l10n = lookupAppLocalizations(const Locale('en'));
    const homeSearch = ToolGrant(
      providerType: ToolProviderType.mcp,
      toolName: 'search',
      serverLabel: 'Home',
      serverUrl: 'http://home.test/mcp',
    );
    const workSearch = ToolGrant(
      providerType: ToolProviderType.mcp,
      toolName: 'search',
      serverLabel: 'Work',
      serverUrl: 'http://work.test/mcp',
    );
    const webFetch = ToolGrant(
      providerType: ToolProviderType.builtIn,
      toolName: 'web.fetch',
    );

    testWidgets('are listed and can be made to ask again', (tester) async {
      final container = await pumpScreen(
        tester,
        AppSettings(
          mcpEnabled: true,
          autoApprovedTools: const [homeSearch, workSearch, webFetch],
        ),
      );
      expect(find.text(l10n.auto_approved_tools_all_chats), findsOneWidget);
      // Two servers' tools of one name are told apart by their server.
      expect(find.text('search'), findsNWidgets(2));
      expect(find.text(l10n.tool_approval_server('Home')), findsOneWidget);
      expect(find.text(l10n.tool_approval_server('Work')), findsOneWidget);

      final remove = find.byKey(ValueKey(homeSearch));
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).autoApprovedTools, [
        workSearch,
        webFetch,
      ]);
      expect(find.text(l10n.tool_approval_server('Home')), findsNothing);
      expect(find.text('search'), findsOneWidget);
    });

    testWidgets('the list is hidden when there are none', (tester) async {
      await pumpScreen(tester, AppSettings(mcpEnabled: true));

      expect(find.text(l10n.auto_approved_tools_all_chats), findsNothing);
    });

    testWidgets('are still shown and revocable when mcpEnabled is false', (
      tester,
    ) async {
      final container = await pumpScreen(
        tester,
        AppSettings(
          mcpEnabled: false,
          autoApprovedTools: const [homeSearch, webFetch],
        ),
      );

      expect(find.text(l10n.auto_approved_tools_all_chats), findsOneWidget);
      expect(find.text('search'), findsOneWidget);
      expect(find.text('web.fetch'), findsOneWidget);

      final remove = find.byKey(ValueKey(homeSearch));
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).autoApprovedTools, [webFetch]);
      expect(find.text('search'), findsNothing);
    });
  });

  group('McpToolsScreen permission toggles', () {
    Future<ProviderContainer> pumpUnmountableScreen(
      WidgetTester tester, {
      required Completer<bool> permission,
      required ValueNotifier<bool> showScreen,
    }) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableToolsProvider.overrideWith(
            (ref) => Future.value(const <ToolDefinition>[]),
          ),
          settingsProvider.overrideWith(
            () => _TestSettingsNotifier(AppSettings(mcpEnabled: true)),
          ),
          calendarServiceProvider.overrideWithValue(
            _FakeCalendarService(permission.future),
          ),
          locationServiceProvider.overrideWithValue(
            _FakeLocationService(permission.future),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _wrapWithApp(
            child: ValueListenableBuilder<bool>(
              valueListenable: showScreen,
              builder: (context, show, _) =>
                  show ? const McpToolsScreen() : const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    Future<void> tapToggle(WidgetTester tester, String label) async {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(Row),
      );
      final toggle = find.descendant(
        of: row.first,
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pump();
    }

    final l10n = lookupAppLocalizations(const Locale('en'));

    for (final (label, isEnabled) in [
      (l10n.location_access, (AppSettings s) => s.locationToolsEnabled),
      (l10n.calendar_access, (AppSettings s) => s.calendarToolsEnabled),
    ]) {
      testWidgets('$label grant after unmount enables the tool', (
        tester,
      ) async {
        final permission = Completer<bool>();
        final showScreen = ValueNotifier(true);
        addTearDown(showScreen.dispose);
        final container = await pumpUnmountableScreen(
          tester,
          permission: permission,
          showScreen: showScreen,
        );

        await tapToggle(tester, label);

        // The user leaves the screen while the OS prompt is still up.
        showScreen.value = false;
        await tester.pump();

        permission.complete(true);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(isEnabled(container.read(settingsProvider)), isTrue);
      });
    }
  });
}

class _TestSettingsNotifier extends SettingsNotifier {
  _TestSettingsNotifier(this._initial);
  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _FakeCalendarService implements CalendarService {
  _FakeCalendarService(this._access);
  final Future<bool> _access;

  @override
  bool get isRequestingAccess => false;

  @override
  Future<bool> requestAccess() => _access;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocationService implements LocationService {
  _FakeLocationService(this._access);
  final Future<bool> _access;

  @override
  bool get isRequestingAccess => false;

  @override
  Future<bool> requestAccess() => _access;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
