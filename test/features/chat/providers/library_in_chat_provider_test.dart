import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/providers/library_in_chat_provider.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Keep the provider alive like the composer does.
    container.listen(useLibraryInChatProvider, (_, _) {});
  });

  void setActive(String? id) => container
      .read(activeConversationIdProvider.notifier)
      .setActiveConversationId(id);

  bool read() => container.read(useLibraryInChatProvider);

  test('stays on when a new chat gets its id on the first send', () {
    container.read(useLibraryInChatProvider.notifier).set(true);
    setActive('new-chat');
    expect(read(), isTrue);
  });

  test('turns off when switching to another chat', () {
    setActive('a');
    container.read(useLibraryInChatProvider.notifier).set(true);
    setActive('b');
    expect(read(), isFalse);
  });

  test('turns off when starting a new chat', () {
    setActive('a');
    container.read(useLibraryInChatProvider.notifier).set(true);
    setActive(null);
    expect(read(), isFalse);
  });
}
