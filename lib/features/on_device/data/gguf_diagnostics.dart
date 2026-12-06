import 'dart:collection';
import 'dart:io';

/// Process figures taken at one moment. Fields are null where the platform
/// does not expose them (only Linux and Android have `/proc`).
class ProcessSnapshot {
  const ProcessSnapshot({
    this.rssKb,
    this.threads,
    this.runningThreads,
    this.majorFaults,
    this.cpuTicks,
    this.memAvailableKb,
    this.backgroundWorkers,
  });

  final int? rssKb;
  final int? threads;

  /// Threads of this process in state R (running or runnable). Several of
  /// them while nothing is generating means native work is still spinning.
  final int? runningThreads;

  /// Page faults that had to read from storage. A fast rise during generation
  /// means the model weights are being paged back in.
  final int? majorFaults;

  /// User plus system CPU time of the whole process, in clock ticks.
  final int? cpuTicks;
  final int? memAvailableKb;

  /// Dart worker threads running below the default priority (nice above 0).
  /// llama.cpp compute threads inherit the priority of the worker that
  /// creates them, so any here can make GGUF generation slow.
  final int? backgroundWorkers;

  String describe() {
    final parts = <String>[
      if (rssKb != null) 'rss=${_mb(rssKb!)}',
      if (threads != null) 'threads=$threads',
      if (runningThreads != null) 'running=$runningThreads',
      if (majorFaults != null) 'majflt=$majorFaults',
      if (memAvailableKb != null) 'memAvail=${_mb(memAvailableKb!)}',
      if (backgroundWorkers != null) 'bgWorkers=$backgroundWorkers',
    ];
    return parts.isEmpty ? 'n/a' : parts.join(' ');
  }

  static String _mb(int kb) => '${(kb / 1024).round()}MB';

  /// Reads `/proc/self` on Linux and Android, and only RSS elsewhere.
  static ProcessSnapshot read() {
    if (!Platform.isAndroid && !Platform.isLinux) {
      return ProcessSnapshot(rssKb: ProcessInfo.currentRss ~/ 1024);
    }
    int? rssKb;
    int? threads;
    int? majorFaults;
    int? cpuTicks;
    int? runningThreads;
    int? memAvailableKb;
    int? backgroundWorkers;
    try {
      for (final line in File('/proc/self/status').readAsLinesSync()) {
        if (line.startsWith('VmRSS:')) rssKb = _firstInt(line);
        if (line.startsWith('Threads:')) threads = _firstInt(line);
      }
    } catch (_) {}
    try {
      final fields = _statFields(File('/proc/self/stat').readAsStringSync());
      majorFaults = int.tryParse(fields[9]);
      final utime = int.tryParse(fields[11]);
      final stime = int.tryParse(fields[12]);
      if (utime != null && stime != null) cpuTicks = utime + stime;
    } catch (_) {}
    try {
      var running = 0;
      var background = 0;
      for (final entry in Directory('/proc/self/task').listSync()) {
        try {
          final stat = File('${entry.path}/stat').readAsStringSync();
          final fields = _statFields(stat);
          if (fields.first == 'R') running++;
          if (isBackgroundWorker(stat)) background++;
        } catch (_) {}
      }
      runningThreads = running;
      backgroundWorkers = background;
    } catch (_) {}
    try {
      for (final line in File('/proc/meminfo').readAsLinesSync()) {
        if (line.startsWith('MemAvailable:')) {
          memAvailableKb = _firstInt(line);
          break;
        }
      }
    } catch (_) {}
    return ProcessSnapshot(
      rssKb: rssKb ?? ProcessInfo.currentRss ~/ 1024,
      threads: threads,
      runningThreads: runningThreads,
      majorFaults: majorFaults,
      cpuTicks: cpuTicks,
      memAvailableKb: memAvailableKb,
      backgroundWorkers: backgroundWorkers,
    );
  }

  /// Whether a `/proc/<pid>/task/<tid>/stat` line is a Dart worker thread
  /// running with a nice value above 0.
  static bool isBackgroundWorker(String stat) {
    final open = stat.indexOf('(');
    final close = stat.lastIndexOf(')');
    if (open < 0 || close < open) return false;
    if (!stat.substring(open + 1, close).startsWith('DartWorker')) {
      return false;
    }
    final fields = _statFields(stat);
    // Field 19 of stat is the nice value; fields here start at field 3.
    if (fields.length < 17) return false;
    final nice = int.tryParse(fields[16]);
    return nice != null && nice > 0;
  }

  static int? _firstInt(String line) =>
      int.tryParse(RegExp(r'\d+').firstMatch(line)?.group(0) ?? '');

  /// The fields after the command name, starting at the state (field 3).
  static List<String> _statFields(String stat) =>
      stat.substring(stat.lastIndexOf(')') + 2).trim().split(' ');
}

/// Records GGUF engine lifecycles and generation timings so a user can copy
/// a report when on-device generation gets slow. Holds no prompt text.
class GgufDiagnostics {
  GgufDiagnostics({
    DateTime Function()? clock,
    ProcessSnapshot Function()? snapshot,
    this.maxEvents = 60,
  }) : _clock = clock ?? DateTime.now,
       _snapshot = snapshot ?? ProcessSnapshot.read;

  /// Linux reports CPU time in ticks of 1/100 s on every Android device.
  static const ticksPerSecond = 100;

  final DateTime Function() _clock;
  final ProcessSnapshot Function() _snapshot;
  final int maxEvents;
  final _events = ListQueue<String>();

  int enginesCreated = 0;
  int enginesDisposed = 0;
  int failedDisposals = 0;
  int activeGenerations = 0;
  int peakConcurrentGenerations = 0;
  int generations = 0;

  int get liveEngines => enginesCreated - enginesDisposed;

  List<String> get events => List.unmodifiable(_events);

  void record(String message) {
    _events.addLast('${_time(_clock())} $message');
    while (_events.length > maxEvents) {
      _events.removeFirst();
    }
  }

  DateTime loadStarted(
    String modelId, {
    required int contextLength,
    required int gpuLayers,
  }) {
    record(
      'load start $modelId ctx=$contextLength gpuLayers=$gpuLayers '
      'liveEngines=$liveEngines ${_snapshot().describe()}',
    );
    return _clock();
  }

  void loadFinished(String modelId, DateTime startedAt, {Object? error}) {
    final ms = _clock().difference(startedAt).inMilliseconds;
    record(
      error == null
          ? 'load done $modelId in ${ms}ms ${_snapshot().describe()}'
          : 'load failed $modelId after ${ms}ms: $error',
    );
  }

  void engineCreated() {
    enginesCreated++;
    record('engine created (live=$liveEngines)');
  }

  void engineDisposed({Object? error}) {
    if (error != null) {
      failedDisposals++;
      record('engine dispose FAILED: $error');
      return;
    }
    enginesDisposed++;
    record('engine disposed (live=$liveEngines) ${_snapshot().describe()}');
  }

  GgufGenerationTrace startGeneration(
    String source, {
    required String modelId,
    int promptChars = 0,
    int historyMessages = 0,
  }) {
    generations++;
    activeGenerations++;
    if (activeGenerations > peakConcurrentGenerations) {
      peakConcurrentGenerations = activeGenerations;
    }
    final snapshot = _snapshot();
    record(
      'gen #$generations start ($source) $modelId prompt=${promptChars}ch '
      'history=$historyMessages active=$activeGenerations '
      '${snapshot.describe()}',
    );
    return GgufGenerationTrace._(this, generations, source, _clock(), snapshot);
  }

  String report() {
    final buffer = StringBuffer()
      ..writeln('LocalMind GGUF diagnostics')
      ..writeln('Generated: ${_clock().toIso8601String()}')
      ..writeln('OS: ${Platform.operatingSystemVersion}')
      ..writeln('CPU cores: ${Platform.numberOfProcessors}')
      ..writeln('Now: ${_snapshot().describe()}')
      ..writeln(
        'Engines: created=$enginesCreated disposed=$enginesDisposed '
        'live=$liveEngines failedDisposals=$failedDisposals',
      )
      ..writeln(
        'Generations: total=$generations active=$activeGenerations '
        'peakConcurrent=$peakConcurrentGenerations',
      )
      ..writeln('Events (oldest first):');
    for (final event in _events) {
      buffer.writeln('  $event');
    }
    return buffer.toString();
  }

  static String _time(DateTime t) =>
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}.'
      '${t.millisecond.toString().padLeft(3, '0')}';

  static String _two(int v) => v.toString().padLeft(2, '0');
}

/// One generation, from request to its last chunk.
class GgufGenerationTrace {
  GgufGenerationTrace._(
    this._owner,
    this.number,
    this.source,
    this._startedAt,
    this._startSnapshot,
  );

  final GgufDiagnostics _owner;
  final int number;
  final String source;
  final DateTime _startedAt;
  final ProcessSnapshot _startSnapshot;
  DateTime? _firstChunkAt;
  int _chunks = 0;
  bool _finished = false;

  bool get isFinished => _finished;

  void chunk() {
    if (_finished) return;
    _firstChunkAt ??= _owner._clock();
    _chunks++;
  }

  /// Ends the trace once; later calls are ignored.
  void finish(String outcome) {
    if (_finished) return;
    _finished = true;
    _owner.activeGenerations--;
    final end = _owner._clock();
    final endSnapshot = _owner._snapshot();
    final firstAt = _firstChunkAt;
    final totalMs = end.difference(_startedAt).inMilliseconds;
    final parts = <String>[
      'gen #$number $outcome ($source) total=${totalMs}ms chunks=$_chunks',
    ];
    if (firstAt != null) {
      parts.add(
        'firstChunk=${firstAt.difference(_startedAt).inMilliseconds}ms',
      );
      final decodeMs = end.difference(firstAt).inMilliseconds;
      if (_chunks > 1 && decodeMs > 0) {
        final rate = (_chunks - 1) * 1000 / decodeMs;
        parts.add('decode=${rate.toStringAsFixed(2)}chunks/s');
      }
    }
    final startTicks = _startSnapshot.cpuTicks;
    final endTicks = endSnapshot.cpuTicks;
    if (startTicks != null && endTicks != null && totalMs > 0) {
      final busyCores =
          (endTicks - startTicks) /
          GgufDiagnostics.ticksPerSecond /
          (totalMs / 1000);
      parts.add('avgBusyCores=${busyCores.toStringAsFixed(2)}');
    }
    final startFaults = _startSnapshot.majorFaults;
    final endFaults = endSnapshot.majorFaults;
    if (startFaults != null && endFaults != null) {
      parts.add('majfltDelta=${endFaults - startFaults}');
    }
    parts.add(endSnapshot.describe());
    _owner.record(parts.join(' '));
  }
}
