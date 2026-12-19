# LocalMind LiteRT-LM patch

Baseline is the published `litertlm_dart` 0.19.1+3 release. Flutter Edge AI
LiteRT-LM 1.21.2 supplies the Flutter adapter. License and native notices come
from the release archive.

- The native delete calls run on worker isolates. Pending deletes keep the
  engine alive, and the virtual conversation lock covers its teardown. Direct
  conversation closes share a completion future.
- Cancellation before a virtual send waits for its pending mutex acquisition
  or create to settle. The upstream send gate now handles the native call and
  final callback lifetime.
- Benchmark info is read only from a live conversation. A virtual turn
  released while it ran (unload, shutdown, session close) has its
  conversation deleted before its end is reported, and the turn-end watcher
  used to read the freed conversation (SIGSEGV in
  `Conversation::GetBenchmarkInfo`, Play vitals on 1.12.0).
- Android CPU loads (including explicit CPU vision/audio executors) pass
  `:nocache` to avoid the XNNPACK mmap weight-cache abort. Other backends
  retain the configured directory. The Android-only Dart define
  `LOCALMIND_LITERT_NO_CACHE=false` restores the original cache for comparison,
  and `true` bypasses it for every backend. Check peak memory and load time
  on physical devices before rollout.

Run the lifecycle regression tests from the repository root with
`fvm flutter test test/features/on_device/native_stream_lifetime_test.dart`.
