import '../data/tools/tool_event.dart';

/// Longest error text passed on to the model.
const maxToolErrorLength = 2000;

/// What the model is told about a call that was not allowed to run.
const rejectedToolCallResult =
    'This tool call was not approved and was not run. Do not call it again '
    'unless the user asks.';

/// Whether [event] is the last word on its call. Every call that has one needs
/// exactly one result sent back to the model.
bool isFinishedToolEvent(ToolEvent event) => switch (event.status) {
  ToolEventStatus.completed ||
  ToolEventStatus.failed ||
  ToolEventStatus.rejected => true,
  _ => false,
};

/// The result of a finished call, as the model reads it.
String toolResultContent(ToolEvent event) => switch (event.status) {
  ToolEventStatus.failed => 'Error: ${_errorForModel(event.error)}',
  ToolEventStatus.rejected => rejectedToolCallResult,
  _ => event.result ?? event.error ?? '',
};

final _url = RegExp(
  r'''\b[a-z][a-z0-9+.\-]*://[^\s'"<>()\[\]{}]+''',
  caseSensitive: false,
);
final _authScheme = RegExp(
  r'\b(Bearer|Basic)\s+[A-Za-z0-9._~+/=\-]{8,}',
  caseSensitive: false,
);
final _namedSecret = RegExp(
  r'''((?:api[_\-]?key|token|secret|password|passwd|authorization|signature|cookie)["']?\s*[:=]\s*["']?)(?!Bearer\b|Basic\b|\[redacted\])[^\s"'&,;}]+''',
  caseSensitive: false,
);
final _prefixedKey = RegExp(
  r'\b(?:sk|pk|tvly|ghp|gho|github_pat|xox[abpr])[\-_][A-Za-z0-9_\-]{8,}',
);

/// Tool errors quote whatever went wrong, such as the address of an MCP server
/// or a search instance, which can carry a key in its user info, path or
/// query. Addresses are cut down to scheme, host and port.
String _errorForModel(String? error) {
  var text = error?.trim() ?? '';
  if (text.isEmpty) return 'The tool failed.';
  text = text
      .replaceAllMapped(_url, (match) {
        final uri = Uri.tryParse(match[0]!);
        if (uri == null || uri.host.isEmpty) return '[address]';
        final port = uri.hasPort ? ':${uri.port}' : '';
        return '${uri.scheme}://${uri.host}$port';
      })
      .replaceAllMapped(_authScheme, (match) => '${match[1]} [redacted]')
      .replaceAllMapped(_namedSecret, (match) => '${match[1]}[redacted]')
      .replaceAll(_prefixedKey, '[redacted]');
  return text.length <= maxToolErrorLength
      ? text
      : '${text.substring(0, maxToolErrorLength)}…';
}
