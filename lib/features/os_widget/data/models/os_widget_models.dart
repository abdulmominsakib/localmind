enum OsWidgetAction { chat, newChat, voice }

class OsWidgetInvocation {
  final OsWidgetAction action;
  final String? prompt;
  final Uri? uri;

  const OsWidgetInvocation({required this.action, this.prompt, this.uri});

  factory OsWidgetInvocation.fromUri(Uri uri) {
    // `queryParameters` throws a FormatException on malformed percent
    // encoding; fall back to no parameters so the widget still opens chat.
    Map<String, String> query;
    try {
      query = uri.queryParameters;
    } on FormatException {
      query = const {};
    }
    final actionParam =
        query['action'] ??
        (uri.host.isNotEmpty && uri.host != 'widget' ? uri.host : null);
    final prompt = query['prompt'] ?? query['text'];

    final action = switch (actionParam) {
      'new_chat' || 'newChat' => OsWidgetAction.newChat,
      'voice' => OsWidgetAction.voice,
      // Default to chat for "chat" and any unrecognized action so the
      // user always lands on a usable surface.
      _ => OsWidgetAction.chat,
    };

    return OsWidgetInvocation(
      action: action,
      prompt: prompt != null && prompt.trim().isNotEmpty ? prompt.trim() : null,
      uri: uri,
    );
  }
}
