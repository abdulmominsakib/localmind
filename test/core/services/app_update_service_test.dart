import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_update_providers.dart';
import 'package:localmind/core/services/app_update_service.dart';
import 'package:localmind/core/widgets/app_update_host.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAppUpdateClient implements AppUpdateClient {
  FakeAppUpdateClient(
    this.snapshot, {
    this.isSupported = true,
    this.acceptFlexible = true,
  });

  AppUpdateSnapshot snapshot;
  @override
  bool isSupported;
  bool acceptFlexible;
  Object? checkError;
  int checks = 0;
  int immediate = 0;
  int flexible = 0;
  int completes = 0;

  @override
  Future<AppUpdateSnapshot> check() async {
    checks++;
    if (checkError case final error?) throw error;
    return snapshot;
  }

  @override
  Future<bool> performImmediateUpdate() async {
    immediate++;
    return true;
  }

  @override
  Future<bool> startFlexibleUpdate() async {
    flexible++;
    return acceptFlexible;
  }

  @override
  Future<void> completeFlexibleUpdate() async => completes++;
}

AppUpdateSnapshot update({
  bool available = true,
  bool downloaded = false,
  bool immediate = true,
  bool flexible = true,
  int? stalenessDays,
  int priority = 0,
}) => AppUpdateSnapshot(
  isAvailable: available,
  isDownloaded: downloaded,
  immediateAllowed: immediate,
  flexibleAllowed: flexible,
  stalenessDays: stalenessDays,
  priority: priority,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  var now = DateTime.utc(2026, 11, 29, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime.utc(2026, 11, 29, 12);
  });

  AppUpdateService service(FakeAppUpdateClient client) =>
      AppUpdateService(prefs: prefs, client: client, now: () => now);

  test(
    'recent updates download in the background and wait for restart',
    () async {
      final client = FakeAppUpdateClient(update(stalenessDays: 2));

      expect(
        await service(client).checkAndPrompt(),
        AppUpdateOutcome.readyToInstall,
      );
      expect(client.flexible, 1);
      expect(client.immediate, 0);
    },
  );

  test('long-outdated installs get the immediate update', () async {
    final client = FakeAppUpdateClient(update(stalenessDays: 30));

    expect(await service(client).checkAndPrompt(), AppUpdateOutcome.none);
    expect(client.immediate, 1);
    expect(client.flexible, 0);
  });

  test('high-priority releases get the immediate update', () async {
    final client = FakeAppUpdateClient(update(stalenessDays: 0, priority: 4));

    await service(client).checkAndPrompt();

    expect(client.immediate, 1);
  });

  test('falls back to flexible when immediate is not allowed', () async {
    final client = FakeAppUpdateClient(
      update(stalenessDays: 30, immediate: false),
    );

    await service(client).checkAndPrompt();

    expect(client.flexible, 1);
  });

  test('a declined update is not offered again during the cooldown', () async {
    final client = FakeAppUpdateClient(update(), acceptFlexible: false);

    expect(await service(client).checkAndPrompt(), AppUpdateOutcome.none);
    now = now.add(const Duration(days: 1));
    await service(client).checkAndPrompt();
    expect(client.flexible, 1);

    now = now.add(const Duration(days: 2));
    await service(client).checkAndPrompt();
    expect(client.flexible, 2);
  });

  test('an already downloaded update is offered without prompting', () async {
    final client = FakeAppUpdateClient(update(downloaded: true));
    await prefs.setInt(
      AppUpdateService.lastPromptMillisKey,
      now.millisecondsSinceEpoch,
    );

    expect(
      await service(client).checkAndPrompt(),
      AppUpdateOutcome.readyToInstall,
    );
    expect(client.flexible, 0);
  });

  test(
    'does nothing when no update, unsupported, or Play is unreachable',
    () async {
      final none = FakeAppUpdateClient(update(available: false));
      final unsupported = FakeAppUpdateClient(update(), isSupported: false);
      final failing = FakeAppUpdateClient(update())
        ..checkError = Exception('ERROR_APP_NOT_OWNED');

      for (final client in [none, unsupported, failing]) {
        expect(await service(client).checkAndPrompt(), AppUpdateOutcome.none);
        expect(client.immediate + client.flexible, 0);
      }
      expect(unsupported.checks, 0);
    },
  );

  test('checks Play once per app process', () async {
    final client = FakeAppUpdateClient(update(available: false));
    final updates = service(client);

    await Future.wait([updates.checkAndPrompt(), updates.checkAndPrompt()]);

    expect(client.checks, 1);
  });

  testWidgets('host offers a restart once the update has downloaded', (
    tester,
  ) async {
    final client = FakeAppUpdateClient(update(stalenessDays: 1));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdateServiceProvider.overrideWithValue(service(client)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppUpdateHost(delay: Duration.zero, child: SizedBox()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text(
        'An update has been downloaded. Restart LocalMind to install it.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Restart'));
    await tester.pump();
    expect(client.completes, 1);
  });
}
