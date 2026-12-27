import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/chat/data/models/live_generation.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/providers/chat_notifier.dart';
import 'package:localmind/features/chat/views/components/chat_bubble/assistant_bubble.dart';
import 'package:localmind/features/chat/views/components/typing_indicator.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixedChatNotifier extends ChatNotifier {
  _FixedChatNotifier(this._fixedState);
  final ChatState _fixedState;

  @override
  ChatState build() => _fixedState;
}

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

  group('reply with no text yet', () {
    Future<void> pump(
      WidgetTester tester, {
      required LiveGenerationPhase phase,
      required bool isProcessingImage,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatProvider.overrideWith(
              () => _FixedChatNotifier(
                ChatState(
                  liveGeneration: LiveGeneration(
                    phase: phase,
                    startedAt: DateTime.now(),
                    estimatedPrefillMs: 1000,
                    isProcessingImage: isProcessingImage,
                  ),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AssistantBubble(
                message: Message(
                  id: 'waiting',
                  conversationId: 'conv-1',
                  role: MessageRole.assistant,
                  content: '',
                  createdAt: DateTime.now(),
                  status: MessageStatus.streaming,
                ),
                isStreaming: true,
              ),
            ),
          ),
        ),
      );
      // Both indicators animate forever, so the tree never settles.
      await tester.pump();
    }

    testWidgets('says an image is being processed', (tester) async {
      await pump(
        tester,
        phase: LiveGenerationPhase.processingPrompt,
        isProcessingImage: true,
      );

      expect(find.text('Processing image…'), findsOneWidget);
      expect(find.byType(TypingIndicator), findsNothing);
    });

    for (final (name, phase, isProcessingImage) in [
      ('a text prompt', LiveGenerationPhase.processingPrompt, false),
      ('an image already processed', LiveGenerationPhase.generating, true),
    ]) {
      testWidgets('shows the typing dots for $name', (tester) async {
        await pump(tester, phase: phase, isProcessingImage: isProcessingImage);

        expect(find.byType(TypingIndicator), findsOneWidget);
        expect(find.text('Processing image…'), findsNothing);
      });
    }
  });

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

  group('reply cost badge', () {
    testWidgets('renders inline cost and shows cost in actions sheet on tap', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final message = Message(
        id: 'msg-cost',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Paid reply.',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
        costUsd: 0.0012,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: false),
      );
      await tester.pumpAndSettle();

      final badgeFinder = find.byKey(const ValueKey('reply_cost_badge'));
      expect(badgeFinder, findsOneWidget);
      expect(find.text('\$0.0012'), findsOneWidget);

      await tester.tap(badgeFinder);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Cost \$0.0012', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('renders Free for zero cost and hides badge when null', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final freeMessage = Message(
        id: 'msg-free',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Free reply.',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
        costUsd: 0.0,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: freeMessage, isStreaming: false),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('reply_cost_badge')), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);

      final localMessage = Message(
        id: 'msg-local',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Local reply.',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: localMessage, isStreaming: false),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('reply_cost_badge')), findsNothing);
    });

    testWidgets('does not overflow on narrow 320px viewport with variants', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final v1 = Message(
        id: 'v1',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Variant 1',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
        variantGroupId: 'grp-1',
        variantIndex: 0,
        isActiveVariant: true,
        costUsd: 0.000032,
      );
      final v2 = Message(
        id: 'v2',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: 'Variant 2',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
        variantGroupId: 'grp-1',
        variantIndex: 1,
        isActiveVariant: false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 320,
                child: AssistantBubble(
                  message: v1,
                  allMessages: [v1, v2],
                  onRetry: () {},
                  onCycleVariant: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('reply_cost_badge')), findsOneWidget);
      expect(find.text('<\$0.0001'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
    });
  });

  group('thinking-only notice', () {
    testWidgets('explains max tokens limit when stopReason is length', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final message = Message(
        id: 'thinking-limit',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: '',
        reasoningContent: 'Working through the problem...',
        stopReason: 'length',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: false),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'The model reached the max tokens limit while thinking and did not '
          'produce a final answer. Increase Max Tokens in chat settings or '
          'continue the reply.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('explains missing final answer for non-length stopReason', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final message = Message(
        id: 'thinking-empty',
        conversationId: 'conv-1',
        role: MessageRole.assistant,
        content: '',
        reasoningContent: 'Finished thinking.',
        stopReason: 'complete',
        createdAt: DateTime.now(),
        status: MessageStatus.complete,
      );

      await tester.pumpWidget(
        buildHarness(prefs: prefs, message: message, isStreaming: false),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'The model finished thinking without producing a final answer. '
          'Try regenerating or increasing Max Tokens.',
        ),
        findsOneWidget,
      );
    });
  });
}
