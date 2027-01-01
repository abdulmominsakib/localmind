import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/utils/tool_result_content.dart';

// What the model is told about a finished tool call (#77, #200). The follow-up
// request itself is covered in `providers/chat_background_generation_test.dart`.

ToolEvent _event(ToolEventStatus status, {String? result, String? error}) =>
    ToolEvent(
      eventId: '1_1_lookup.${status.name}',
      timestamp: DateTime.utc(2026, 9, 5),
      status: status,
      toolName: 'lookup',
      providerType: ToolProviderType.mcp,
      result: result,
      error: error,
    );

String _failure(String? error) =>
    toolResultContent(_event(ToolEventStatus.failed, error: error));

void main() {
  test('only a completed, failed or rejected call has a result to send', () {
    expect(
      ToolEventStatus.values.where(
        (status) => isFinishedToolEvent(_event(status)),
      ),
      unorderedEquals([
        ToolEventStatus.completed,
        ToolEventStatus.failed,
        ToolEventStatus.rejected,
      ]),
    );
  });

  test('a completed call sends its output unchanged', () {
    final output = 'See https://example.com/a?token=abc ${'x' * 5000}';
    expect(
      toolResultContent(_event(ToolEventStatus.completed, result: output)),
      output,
    );
  });

  test('a failed call sends its error', () {
    expect(_failure('Tool not found'), 'Error: Tool not found');
    expect(_failure(null), 'Error: The tool failed.');
  });

  test('a rejected call is reported as not run', () {
    expect(
      toolResultContent(
        _event(ToolEventStatus.rejected, error: 'Approval timed out'),
      ),
      rejectedToolCallResult,
    );
  });

  test('a long error is cut', () {
    expect(
      _failure('x' * 5000).length,
      'Error: '.length + maxToolErrorLength + 1,
    );
  });

  test('an address in an error keeps only its scheme, host and port', () {
    expect(
      _failure(
        'HttpException: Connection closed, uri = '
        'https://user:hunter2@mcp.example.com:8443/s/tok123/mcp?api_key=abc',
      ),
      'Error: HttpException: Connection closed, uri = '
      'https://mcp.example.com:8443',
    );
  });

  test('keys and tokens in an error are removed', () {
    const secrets = [
      'Authorization: Bearer abcdef123456',
      'api_key=abcdef123456',
      '{"access_token": "abcdef123456"}',
      'Incorrect key sk-abcdef123456',
    ];
    for (final secret in secrets) {
      expect(_failure(secret), isNot(contains('abcdef123456')), reason: secret);
      expect(_failure(secret), contains('[redacted]'), reason: secret);
    }
  });
}
