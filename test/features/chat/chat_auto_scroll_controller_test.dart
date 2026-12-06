import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/views/components/chat_auto_scroll_controller.dart';

/// Minimal stand-in for the chat list: 20 messages where the last one grows
/// by one 100px line per streamed chunk, driven by the same scroll +
/// auto-scroll wiring as `ChatScreen`.
class _Harness extends StatefulWidget {
  const _Harness({required this.autoScroll, required this.controller});

  final ChatAutoScrollController autoScroll;
  final ScrollController controller;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int streamedLines = 1;
  bool isStreaming = true;

  void addLine() => setState(() => streamedLines++);

  void setStreaming(bool value) => setState(() => isStreaming = value);

  @override
  Widget build(BuildContext context) {
    final needsScroll = widget.autoScroll.checkAndUpdate(
      messageCount: 1,
      streamingLength: streamedLines,
      isStreaming: isStreaming,
    );
    if (needsScroll) {
      widget.autoScroll.scheduleAutoScroll(
        controller: widget.controller,
        streaming: isStreaming,
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ListView.builder(
        controller: widget.controller,
        itemCount: 20,
        itemBuilder: (_, i) => SizedBox(
          height: i == 19 ? 100.0 * streamedLines : 100,
          child: Text('message $i'),
        ),
      ),
    );
  }
}

void main() {
  late ScrollController controller;
  late ChatAutoScrollController autoScroll;

  setUp(() {
    autoScroll = ChatAutoScrollController();
    controller = ScrollController();
    controller.addListener(() => autoScroll.onScrollChanged(controller));
  });

  tearDown(() => controller.dispose());

  Future<_HarnessState> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      _Harness(autoScroll: autoScroll, controller: controller),
    );
    await tester.pumpAndSettle();
    return tester.state<_HarnessState>(find.byType(_Harness));
  }

  Future<void> streamLines(
    WidgetTester tester,
    _HarnessState state,
    int count,
  ) async {
    for (var i = 0; i < count; i++) {
      state.addLine();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('follows streaming output while the user stays at the bottom', (
    tester,
  ) async {
    final state = await pump(tester);
    await streamLines(tester, state, 5);

    expect(autoScroll.isFollowing, isTrue);
    expect(controller.position.pixels, controller.position.maxScrollExtent);
  });

  testWidgets('a small scroll up while streaming stops the snap to bottom', (
    tester,
  ) async {
    final state = await pump(tester);
    await streamLines(tester, state, 2);

    // Drag content down by less than the old 120px threshold.
    await tester.drag(find.byType(ListView), const Offset(0, 60));
    await tester.pumpAndSettle();
    final readingOffset = controller.position.pixels;

    await streamLines(tester, state, 10);

    expect(autoScroll.isFollowing, isFalse);
    expect(controller.position.pixels, readingOffset);
    expect(
      controller.position.maxScrollExtent - controller.position.pixels,
      greaterThan(900),
    );
  });

  testWidgets('scrolling back to the bottom resumes following', (tester) async {
    final state = await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await streamLines(tester, state, 3);
    expect(autoScroll.isFollowing, isFalse);

    await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
    await tester.pumpAndSettle();
    expect(autoScroll.isFollowing, isTrue);

    await streamLines(tester, state, 3);
    expect(controller.position.pixels, controller.position.maxScrollExtent);
  });

  testWidgets('a new response re-attaches to the bottom', (tester) async {
    final state = await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(autoScroll.isFollowing, isFalse);

    // Previous stream ends, then the user sends a new message.
    state.setStreaming(false);
    await tester.pumpAndSettle();
    expect(autoScroll.isFollowing, isFalse);

    state.setStreaming(true);
    await tester.pump();
    expect(autoScroll.isFollowing, isTrue);
  });
}
