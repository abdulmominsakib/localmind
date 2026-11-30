import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;

/// "Use my library" for the open chat, set from the composer.
///
/// While on, every message searches the document library and adds the best
/// passages to the prompt, so it works with models that can't call tools.
/// Unlike web search it stays on across messages. Switching to another chat
/// or starting a new one turns it off, but the first send of a new chat
/// (which gives that chat its id) does not.
final useLibraryInChatProvider =
    NotifierProvider<UseLibraryInChatNotifier, bool>(
      UseLibraryInChatNotifier.new,
    );

class UseLibraryInChatNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(conv.activeConversationIdProvider, (previous, next) {
      if (previous != null && previous != next) state = false;
    });
    return false;
  }

  void set(bool value) => state = value;
}
