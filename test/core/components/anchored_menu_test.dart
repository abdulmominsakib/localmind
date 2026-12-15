import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/core/components/anchored_menu.dart';

void main() {
  const entries = [
    AnchoredMenuEntry(
      value: 'rename',
      icon: HugeIcons.strokeRoundedPencilEdit02,
      label: 'Rename',
    ),
    AnchoredMenuEntry.divider(),
    AnchoredMenuEntry(
      value: 'clear',
      icon: HugeIcons.strokeRoundedDelete01,
      label: 'Clear',
      isDestructive: true,
    ),
  ];

  Future<List<String?>> pumpMenuButton(WidgetTester tester) async {
    final results = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: Builder(
              builder: (context) => IconButton(
                key: const ValueKey('open'),
                icon: const SizedBox.shrink(),
                onPressed: () async =>
                    results.add(await showAnchoredMenu(context, entries)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('returns the tapped entry and closes', (tester) async {
    final results = await pumpMenuButton(tester);

    expect(find.byType(AnchoredMenu), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(results, ['clear']);
    expect(find.byType(AnchoredMenu), findsNothing);
  });

  testWidgets('back closes the menu without choosing', (tester) async {
    final results = await pumpMenuButton(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(results, [null]);
    expect(find.byType(AnchoredMenu), findsNothing);
  });

  // The app's pages live in a navigator nested in the root one, and the menu
  // opens on the root. Flutter tells Android whether it will handle Back
  // from the last navigator that reported: if that is the root saying "no"
  // after a page's sheet said "yes", Back leaves the app with the sheet
  // still open.
  testWidgets('a sheet opened from an entry leaves Back to the app', (
    tester,
  ) async {
    final canHandleBack = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            NotificationListener<NavigationNotification>(
              onNotification: (notification) {
                canHandleBack.add(notification.canHandlePop);
                return false;
              },
              child: child!,
            ),
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: Align(
                alignment: Alignment.topRight,
                child: Builder(
                  builder: (context) => IconButton(
                    key: const ValueKey('open'),
                    icon: const SizedBox.shrink(),
                    onPressed: () async {
                      final action = await showAnchoredMenu(context, entries);
                      if (action == null || !context.mounted) return;
                      showModalBottomSheet<void>(
                        context: context,
                        builder: (_) => const Text('sheet'),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    expect(find.text('sheet'), findsOneWidget);
    expect(canHandleBack.last, isTrue, reason: '$canHandleBack');
  });
}
