# LocalMind dependency patch

Baseline: speech_to_text 7.4.0, published pub.dev archive. Original LICENSE
retained. Not vendored: `example/`, `test/`.

Local Android-only change (`SpeechToTextPlugin.kt`, `startListening`): the
posted `SpeechRecognizer.startListening` call is wrapped so a
`SecurityException` or `IllegalStateException` becomes an `error_client`
recognizer error instead of an uncaught crash. Android throws
`SecurityException: Not allowed to bind to service` when the device's default
recognition service belongs to another app that refuses the bind (Play vitals
on build 96: a third-party assistant set as the default recognizer).

Do not patch the global pub cache. Remove the override only after equivalent
upstream behavior is verified.
