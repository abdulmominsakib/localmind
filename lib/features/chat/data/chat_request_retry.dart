import 'dart:async';

import 'package:dio/dio.dart';

import '../../../core/logger/app_logger.dart';

/// Waits between two attempts at a chat request. Tests pass one that returns
/// at once.
typedef RetryDelay = Future<void> Function(Duration wait);

Future<void> defaultRetryDelay(Duration wait) => Future<void>.delayed(wait);

/// Statuses that say the server could not take the request right now.
const _retryableStatuses = {408, 429, 502, 503, 504};
const _backoff = [Duration(seconds: 1), Duration(seconds: 2)];
const _maxRetryAfter = Duration(seconds: 10);

/// Sends the request that opens a chat stream, trying again at most twice when
/// the server answers with a retryable status.
///
/// Only the response status is looked at, so connection errors are not
/// retried, and neither is anything that goes wrong once a response has been
/// handed back. The failure is returned or thrown untouched when there is no
/// retry left. Cancelling [cancelToken] ends a wait at once.
Future<Response<ResponseBody>> postWithRetry(
  Future<Response<ResponseBody>> Function() post, {
  required CancelToken cancelToken,
  required RetryDelay delay,
}) async {
  for (var retry = 0; ; retry++) {
    Duration wait;
    try {
      // Dio throws for a failed status unless `validateStatus` lets it
      // through, as the Ollama request does.
      final response = await post();
      final next = _waitBeforeRetry(response, retry);
      if (next == null) return response;
      _discard(response.data);
      wait = next;
    } on DioException catch (e) {
      final next = _waitBeforeRetry(e.response, retry);
      if (next == null) rethrow;
      _discard(e.response?.data);
      wait = next;
    }

    if (cancelToken.cancelError case final error?) throw error;
    await Future.any<void>([
      delay(wait),
      cancelToken.whenCancel.then<void>((error) => throw error),
    ]);
    if (cancelToken.cancelError case final error?) throw error;
  }
}

/// How long to wait before retry number [retry] (from 0), or null when
/// [response] is not to be retried.
Duration? _waitBeforeRetry(Response<dynamic>? response, int retry) {
  final status = response?.statusCode;
  if (retry >= _backoff.length || !_retryableStatuses.contains(status)) {
    return null;
  }
  final header = response!.headers['retry-after']?.firstOrNull;
  final seconds = int.tryParse(header?.trim() ?? '');
  var wait = _backoff[retry];
  if (seconds != null && seconds >= 0) {
    wait = Duration(seconds: seconds);
    // Too long to sit through: the user is told about the error instead.
    if (wait > _maxRetryAfter) return null;
  }
  Log.warning(
    'Chat request answered HTTP $status; retrying in ${wait.inSeconds}s.',
  );
  return wait;
}

/// Closes the body of a response that is being thrown away, so its connection
/// is not left open.
void _discard(Object? body) {
  if (body is! ResponseBody) return;
  unawaited(body.stream.listen(null, onError: (_) {}).cancel());
}
