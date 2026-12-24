import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/data/models/conversation_folder.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';
import 'package:localmind/features/conversations/views/chat_history_screen.dart';
import 'package:localmind/features/conversations/views/components/conversation_tile.dart';
import 'package:localmind/l10n/app_localizations.dart';

/// Chat `n` is newer the smaller `n` is, so the list order is 0, 1, 2…
Conversation _conv(int n) => Conversation(
  id: '$n',
  // Chats 2, 3 and 4 and every tenth chat are findable by search.
  title: n >= 2 && n <= 4
      ? 'Needle $n'
      : n % 2 == 0
      ? 'Even $n'
      : 'Chat $n',
  createdAt: DateTime.utc(2020).subtract(Duration(hours: n)),
  updatedAt: DateTime.utc(2020).subtract(Duration(hours: n)),
);

class _FakeConversations extends ConversationsNotifier {
  @override
  Future<List<Conversation>> build() async => List.generate(60, _conv);

  void replace(Conversation updated) {
    final list = [
      for (final c in state.value!) c.id == updated.id ? updated : c,
    ];
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    state = AsyncData(list);
  }
}

class _FakeFolders extends ConversationFoldersNotifier {
  @override
  Future<List<ConversationFolder>> build() async => const [];
}

Future<ProviderContainer> _pumpHistory(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [
      conversationsProvider.overrideWith(_FakeConversations.new),
      conversationFoldersProvider.overrideWith(_FakeFolders.new),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ChatHistoryScreen()),
      ),
    ),
  );
  await _settle(tester);
  return container;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

final _list = find.byType(ListView);

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _list, matching: find.byType(Scrollable)).first,
    )
    .position;

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _position(tester).jumpTo(offset);
  await _settle(tester);
}

/// Fails unless the tile titled [title] is inside the list and painted opaque.
void _expectVisible(WidgetTester tester, String title) {
  final finder = find.ancestor(
    of: find.text(title),
    matching: find.byType(ConversationTile),
  );
  expect(finder, findsOneWidget, reason: '$title is not in the tree');

  var opacity = 1.0;
  RenderObject? node = tester.renderObject(finder);
  while (node != null) {
    if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
    if (node is RenderOpacity) opacity *= node.opacity;
    node = node.parent;
  }
  final tile = tester.getRect(finder);
  final viewport = tester.getRect(_list);
  final position = _position(tester);
  final details =
      '$title: opacity $opacity, tile $tile, viewport $viewport, '
      'pixels ${position.pixels}, max ${position.maxScrollExtent}';
  expect(viewport.overlaps(tile), isTrue, reason: details);
  expect(opacity, greaterThan(0.9), reason: details);
}

void _search(ProviderContainer container, String query) =>
    container.read(conversationSearchProvider.notifier).setSearchQuery(query);

void main() {
  final platforms = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('search after scrolling shows the matches from the top', (
    tester,
  ) async {
    final container = await _pumpHistory(tester);
    await _scrollTo(tester, 600);

    _search(container, 'needle');
    await _settle(tester);

    expect(_position(tester).pixels, 0);
    _expectVisible(tester, 'Needle 2');
    _expectVisible(tester, 'Needle 4');
  }, variant: platforms);

  testWidgets('a long result list also starts at the top, then clears', (
    tester,
  ) async {
    final container = await _pumpHistory(tester);
    await _scrollTo(tester, 1500);

    _search(container, 'even');
    await _settle(tester);
    expect(_position(tester).pixels, 0);
    _expectVisible(tester, 'Even 0');

    await _scrollTo(tester, 600);
    container.read(conversationSearchProvider.notifier).clearSearch();
    await _settle(tester);
    expect(_position(tester).pixels, 0);
    _expectVisible(tester, 'Even 0');
    _expectVisible(tester, 'Needle 2');
  }, variant: platforms);

  testWidgets('changing the sort or the list filter starts at the top', (
    tester,
  ) async {
    final container = await _pumpHistory(tester);
    await _scrollTo(tester, 1500);

    container
        .read(historySortOptionProvider.notifier)
        .setOption(HistorySortOption.created);
    await _settle(tester);
    expect(_position(tester).pixels, 0);
    _expectVisible(tester, 'Even 0');

    await _scrollTo(tester, 1500);
    container
        .read(historyListFilterProvider.notifier)
        .setFilter(HistoryListFilter.archived);
    await _settle(tester);
    container
        .read(historyListFilterProvider.notifier)
        .setFilter(HistoryListFilter.all);
    await _settle(tester);
    expect(_position(tester).pixels, 0);
    _expectVisible(tester, 'Even 0');
  }, variant: platforms);

  testWidgets('rename, pin and a new reply do not jump to the top', (
    tester,
  ) async {
    final container = await _pumpHistory(tester);
    final notifier =
        container.read(conversationsProvider.notifier) as _FakeConversations;
    await _scrollTo(tester, 1500);
    final offset = _position(tester).pixels;
    final onScreen = tester
        .widgetList<ConversationTile>(find.byType(ConversationTile))
        .map((tile) => tile.conversation)
        .where((c) {
          final rect = tester.getRect(find.text(c.title));
          return tester.getRect(_list).deflate(80).overlaps(rect);
        })
        .toList();
    final target = onScreen[2];

    notifier.replace(target.copyWith(title: 'Renamed'));
    await _settle(tester);
    expect(_position(tester).pixels, offset);
    _expectVisible(tester, 'Renamed');

    // A new reply moves the chat to the top of the list.
    notifier.replace(
      target.copyWith(title: 'Replied', updatedAt: DateTime.utc(2020, 1, 2)),
    );
    await _settle(tester);
    expect(_position(tester).pixels, offset);
    _expectVisible(tester, onScreen[1].title);
    _expectVisible(tester, onScreen[3].title);

    notifier.replace(onScreen[3].copyWith(isPinned: true));
    await _settle(tester);
    expect(_position(tester).pixels, offset);
    _expectVisible(tester, onScreen[1].title);

    await _scrollTo(tester, 0);
    _expectVisible(tester, onScreen[3].title);
    _expectVisible(tester, 'Replied');
  }, variant: platforms);

  testWidgets('a chat moved up from off screen is visible there', (
    tester,
  ) async {
    final container = await _pumpHistory(tester);
    final notifier =
        container.read(conversationsProvider.notifier) as _FakeConversations;

    // Chat 12 starts just below the screen, hidden until scrolled to.
    notifier.replace(_conv(12).copyWith(isPinned: true));
    await _settle(tester);

    _expectVisible(tester, 'Even 12');
    _expectVisible(tester, 'Chat 1');
  }, variant: platforms);
}
