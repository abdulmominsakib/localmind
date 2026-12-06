import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/views/components/chat_bubble/assistant_bubble.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildHarness({
    required SharedPreferences prefs,
    required Message message,
    required bool isStreaming,
  }) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AssistantBubble(message: message, isStreaming: isStreaming),
        ),
      ),
    );
  }

  testWidgets('an image-only reply shows preview and share controls', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final message = Message(
      id: 'image',
      conversationId: 'conv-1',
      role: MessageRole.assistant,
      content: '',
      attachmentPaths: ['/missing/generated-image-abcdef.png'],
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AssistantBubble(
              message: message,
              onShare: () {},
              onRetry: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('No response'), findsNothing);
    expect(find.byKey(const ValueKey('message_action_copy')), findsNothing);
    expect(find.byKey(const ValueKey('message_action_speak')), findsNothing);
    expect(find.byKey(const ValueKey('message_action_retry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('message_action_more')));
    await tester.pumpAndSettle();
    expect(find.text('Share image'), findsOneWidget);
  });

  group('picture tags', () {
    const reply =
        'A kite:\n[picture]a red kite[/picture]\nA lighthouse:\n'
        '[picture]a lighthouse at dusk[/picture]\nDone.';

    Future<void> pump(
      WidgetTester tester,
      Message message, {
      bool enabled = true,
      bool streaming = false,
    }) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: streaming),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AssistantBubble)),
      );
      container.read(settingsProvider.notifier)
        ..setPictureTagsEnabled(enabled)
        ..setPictureTagModel(serverId: 'sd', modelId: 'dreamshaper_8');
      await tester.pump();
    }

    testWidgets('draws images in place and offers a retry for a missing one', (
      tester,
    ) async {
      final message = Message(
        id: 'reply',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: reply,
        attachmentPaths: ['/missing/attachments/generated-image-reply-p0.png'],
        createdAt: DateTime.now(),
      );
      await pump(tester, message);

      expect(
        find.byKey(
          const ValueKey(
            'picture_tag_image_/missing/attachments/generated-image-reply-p0.png',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('picture_tag_note')), findsOneWidget);
      expect(find.byKey(const ValueKey('picture_tag_retry')), findsOneWidget);
      expect(find.text('a lighthouse at dusk'), findsOneWidget);
      expect(find.textContaining('[picture]'), findsNothing);
      expect(find.textContaining('Done.'), findsOneWidget);
    });

    testWidgets('a tag being streamed shows a placeholder, not raw text', (
      tester,
    ) async {
      final message = Message(
        id: 'stream',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Look:\n[picture]a half-written',
        createdAt: DateTime.now(),
        status: MessageStatus.streaming,
      );
      await pump(tester, message, streaming: true);

      expect(
        find.byKey(const ValueKey('picture_tag_placeholder')),
        findsOneWidget,
      );
      expect(find.textContaining('[picture]'), findsNothing);
      expect(find.textContaining('half-written'), findsNothing);
    });

    testWidgets('with picture tags off, a tag reads as its description', (
      tester,
    ) async {
      final message = Message(
        id: 'off',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: reply,
        createdAt: DateTime.now(),
      );
      await pump(tester, message, enabled: false);

      expect(find.text('a red kite'), findsOneWidget);
      expect(find.byKey(const ValueKey('picture_tag_note')), findsNothing);
      expect(find.byKey(const ValueKey('picture_tag_retry')), findsNothing);
    });
  });

  testWidgets(
    'AssistantBubble streaming content disables SelectionArea to prevent concurrent modification crash',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final message = Message(
        id: 'msg-stream',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Streaming response token by token...',
        createdAt: DateTime.now(),
        status: MessageStatus.streaming,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: true),
      );
      await tester.pump();

      // When streaming, SelectionArea must not wrap the live-mutating markdown
      expect(find.byType(SelectionArea), findsNothing);
      expect(find.text('Streaming response token by token...'), findsOneWidget);
    },
  );

  testWidgets(
    'AssistantBubble completed content enables SelectionArea for copy and selection',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final message = Message(
        id: 'msg-done',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Final completed response.',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: false),
      );
      await tester.pump();

      // When completed, SelectionArea should wrap the markdown content
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.text('Final completed response.'), findsOneWidget);
    },
  );
}
