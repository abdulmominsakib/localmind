import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/models/enums.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/safe_file_picker.dart';
import '../utils/tts_text_processor.dart';
import 'tts_model_providers.dart';
import '../data/piper_tts_model.dart';
import '../data/system_tts_configuration.dart';
import '../data/system_voice.dart';
import '../data/system_voice_catalog.dart';
import 'tts_worker.dart';
import '../utils/wav_merge.dart';

final ttsProvider = NotifierProvider<TtsNotifier, TtsState>(() {
  return TtsNotifier();
});

class TtsState {
  final bool isSpeaking;
  final bool isPaused;
  final bool isInitializing;
  final String? error;
  final EngineId? activeEngine;
  final String? playingContent;
  final String? playingMessageId;
  final String? playingConversationId;
  final bool isPreview;
  final Duration position;
  final Duration duration;
  final bool canSeek;
  final bool isSeekPending;
  final double playbackSpeed;

  /// Text chunks currently being read aloud, in order. Cleared when
  /// playback stops. Useful for word-level progress UI.
  final List<String> chunks;

  /// Index of the chunk currently being read. -1 when nothing is playing.
  final int currentChunkIndex;

  /// Character offset currently reported by a TTS engine with native
  /// word-progress support. Falls back to an estimated offset for engines
  /// that only expose playback time.
  final int spokenCharOffset;

  const TtsState({
    this.isSpeaking = false,
    this.isPaused = false,
    this.isInitializing = false,
    this.error,
    this.activeEngine,
    this.playingContent,
    this.playingMessageId,
    this.playingConversationId,
    this.isPreview = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.canSeek = false,
    this.isSeekPending = false,
    this.playbackSpeed = 1.0,
    this.chunks = const [],
    this.currentChunkIndex = -1,
    this.spokenCharOffset = -1,
  });

  TtsState copyWith({
    bool? isSpeaking,
    bool? isPaused,
    bool? isInitializing,
    String? error,
    EngineId? activeEngine,
    String? playingContent,
    String? playingMessageId,
    String? playingConversationId,
    bool? isPreview,
    Duration? position,
    Duration? duration,
    bool? canSeek,
    bool? isSeekPending,
    double? playbackSpeed,
    bool clearPlayingTarget = false,
    bool resetProgress = false,
    List<String>? chunks,
    int? currentChunkIndex,
    int? spokenCharOffset,
  }) {
    return TtsState(
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isPaused: isPaused ?? this.isPaused,
      isInitializing: isInitializing ?? this.isInitializing,
      error: error,
      activeEngine: activeEngine ?? this.activeEngine,
      playingContent: playingContent,
      playingMessageId: clearPlayingTarget
          ? null
          : (playingMessageId ?? this.playingMessageId),
      playingConversationId: clearPlayingTarget
          ? null
          : (playingConversationId ?? this.playingConversationId),
      isPreview: isPreview ?? this.isPreview,
      position: resetProgress ? Duration.zero : (position ?? this.position),
      duration: resetProgress ? Duration.zero : (duration ?? this.duration),
      canSeek: canSeek ?? this.canSeek,
      isSeekPending: isSeekPending ?? this.isSeekPending,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      chunks: chunks ?? this.chunks,
      currentChunkIndex: currentChunkIndex ?? this.currentChunkIndex,
      spokenCharOffset: resetProgress
          ? -1
          : (spokenCharOffset ?? this.spokenCharOffset),
    );
  }
}

class TtsNotifier extends Notifier<TtsState> {
  TtsNotifier({AudioPlayer? player, this._workerEntry = ttsWorkerEntry})
    : _player = player ?? AudioPlayer();

  FlutterTts? _flutterTts;
  final _systemTtsConfiguration = SystemTtsConfiguration();
  final _systemVoiceApplier = SystemVoiceApplier();
  final AudioPlayer _player;
  final void Function(SendPort) _workerEntry;
  bool _isPlayerDisposed = false;
  bool _isStopping = false;
  Future<void>? _stopFuture;
  List<String> _chunks = [];
  int _currentChunkIndex = 0;
  EngineId? _currentEngine;
  String? _currentVoice;
  String? _currentModelPath;
  String? _currentVoicesPath;
  String? _currentTokensPath;
  String? _currentDataDir;
  String? _currentLexicon;

  // Isolate worker fields
  Isolate? _workerIsolate;
  SendPort? _workerSendPort;
  final ReceivePort _mainReceivePort = ReceivePort();
  final Map<int, Uint8List> _synthesizedChunks = {};
  int _lastEnqueuedChunk = -1;
  static const int _lookAheadCount = 2;
  Completer<void>? _initCompleter;
  bool _isWorkerInitializing = false;
  int _currentSessionId = 0;
  int _speakRequestId = 0;

  StreamSubscription<void>? _playerCompleteSubscription;
  int _playbackSessionId = 0;
  Completer<SendPort>? _workerPortCompleter;

  bool _isPreview = false;
  final Map<int, AudioSource> _playlistBuffer = {};
  int _nextPlaylistIndexToAdd = 0;
  StreamSubscription<int?>? _currentIndexSubscription;
  StreamSubscription<PlaybackEvent>? _playerEventSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  Timer? _systemProgressTimer;

  // Progress tracking
  final Map<int, Duration> _chunkDurations = {};
  Duration _totalDuration = Duration.zero;
  Duration _chunkOffset = Duration.zero;
  final StreamController<void> _onChunkChanged =
      StreamController<void>.broadcast();

  // System TTS approximate seek
  String? _systemFullText;
  Duration _systemSkippedOffset = Duration.zero;
  DateTime? _systemSpeakStart;
  bool _systemHasNativeProgress = false;
  int _systemSpeakGeneration = 0;

  _MessageAudioCache? _messageAudioCache;

  static const playbackSpeedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0];

  AudioPlayer get player => _player;
  Stream<Duration> get onPositionChanged => _player.positionStream;
  Duration get totalDuration => _totalDuration;
  Duration get chunkOffset => _chunkOffset;
  Stream<void> get onChunkChanged => _onChunkChanged.stream;

  @override
  TtsState build() {
    ref.keepAlive();

    ref.listen(settingsProvider, (previous, next) {
      if (previous?.ttsEngine != next.ttsEngine) {
        state = state.copyWith(activeEngine: next.ttsEngine);
      }
    });

    // just_audio forwards platform playback errors into the derived streams
    // below. Recovery is owned by the playbackEventStream onError handler, so
    // these only log (and must not run _onPlaybackFinished a second time).
    _playerCompleteSubscription = _player.playerStateStream.listen(
      (playerState) {
        if (playerState.processingState != ProcessingState.completed) return;
        if (_isStopping || state.isInitializing) return;
        if (_currentSessionId != _playbackSessionId) return;
        if (_nextPlaylistIndexToAdd < _chunks.length) return;
        if (_lastEnqueuedChunk < _chunks.length - 1) return;
        _onPlaybackFinished();
      },
      onError: (Object error) => Log.warning('TTS player state error: $error'),
    );

    _playerEventSubscription = _player.playbackEventStream.listen(
      (_) {},
      onError: (Object error) {
        Log.warning('TTS player event error: $error');
        if (state.isSpeaking && !_isStopping) {
          _onPlaybackFinished();
        }
      },
    );

    _currentIndexSubscription = _player.currentIndexStream.listen(
      (index) {
        if (!_isActivePlayback(_playbackSessionId)) return;
        if (index != null && index != _currentChunkIndex) {
          _currentChunkIndex = index;
          state = state.copyWith(currentChunkIndex: index);
          _updateChunkOffset();
          _onChunkChanged.add(null);
          _enqueueNextChunks();
          _updatePlaybackProgress();
        }
      },
      onError: (Object error) => Log.warning('TTS current index error: $error'),
    );

    _positionSubscription = _player.positionStream.listen((_) {
      _updatePlaybackProgress();
    }, onError: (Object error) => Log.warning('TTS position error: $error'));

    _durationSubscription = _player.durationStream.listen((_) {
      _updatePlaybackProgress();
    }, onError: (Object error) => Log.warning('TTS duration error: $error'));

    _setupWorkerListener();

    ref.onDispose(() {
      _workerPortCompleter?.completeError(StateError('Disposed'));
      _workerPortCompleter = null;
      _workerIsolate?.kill();
      _mainReceivePort.close();
      _playerCompleteSubscription?.cancel();
      _playerEventSubscription?.cancel();
      _currentIndexSubscription?.cancel();
      _positionSubscription?.cancel();
      _durationSubscription?.cancel();
      _systemProgressTimer?.cancel();
      _onChunkChanged.close();
      if (!_isPlayerDisposed) {
        _isPlayerDisposed = true;
        try {
          _player.dispose();
        } catch (_) {}
      }
    });

    final settings = ref.read(settingsProvider);
    return TtsState(activeEngine: settings.ttsEngine);
  }

  void _setupWorkerListener() {
    // Finish adding each worker response before processing the next one.
    _mainReceivePort.asyncMap(_handleWorkerMessage).listen(null);
  }

  Future<void> _handleWorkerMessage(Object? message) async {
    if (message is SendPort) {
      _workerSendPort = message;
      _workerPortCompleter?.complete(message);
      _workerPortCompleter = null;
      return;
    }
    if (message is! TtsWorkerResponse) return;
    if (message.isInitResponse) {
      _initCompleter?.complete();
      _initCompleter = null;
    } else if (message.chunkIndex case final index?) {
      final sessionId = message.sessionId;
      if (sessionId == null || !_isActivePlayback(sessionId)) return;
      try {
        final bytes = message.wavBytes;
        if (bytes == null || bytes.isEmpty) {
          throw StateError(message.error ?? 'TTS worker returned no audio');
        }
        _synthesizedChunks[index] = bytes;
        _computeChunkDuration(index, bytes);
        await _addChunkToPlaylist(sessionId, index, bytes);
        if (_isActivePlayback(sessionId)) _updatePlaybackProgress();
      } catch (error, stackTrace) {
        await _handlePlaybackFailure(sessionId, error, stackTrace);
      }
    } else if (message.error != null) {
      Log.error('Worker general error: ${message.error}');
      _initCompleter?.completeError(message.error!);
      _initCompleter = null;
    }
  }

  Future<void> _ensureWorker() async {
    final pendingPort = _workerPortCompleter;
    if (pendingPort != null) {
      await pendingPort.future.timeout(const Duration(seconds: 10));
      return;
    }
    if (_workerIsolate != null) return;

    Log.info('Spawning TTS worker isolate...');
    final portCompleter = Completer<SendPort>();
    _workerPortCompleter = portCompleter;
    _workerIsolate = await Isolate.spawn(
      _workerEntry,
      _mainReceivePort.sendPort,
    );

    await portCompleter.future.timeout(const Duration(seconds: 10));
  }

  void _computeChunkDuration(int index, Uint8List wavBytes) {
    if (wavBytes.length < 44) return;
    final data = ByteData.view(wavBytes.buffer, wavBytes.offsetInBytes, 44);
    final sampleRate = data.getUint32(24, Endian.little);
    final dataSize = data.getUint32(40, Endian.little);
    final sampleCount = dataSize ~/ 2;
    final durationMs = (sampleCount * 1000) ~/ sampleRate;
    _chunkDurations[index] = Duration(milliseconds: durationMs);
    _totalDuration = Duration.zero;
    for (final d in _chunkDurations.values) {
      _totalDuration += d;
    }
    _updatePlaybackProgress();
  }

  void _updateChunkOffset() {
    var offset = Duration.zero;
    for (var i = 0; i < _currentChunkIndex; i++) {
      offset += _chunkDurations[i] ?? Duration.zero;
    }
    _chunkOffset = offset;
  }

  Duration _averageChunkDuration() {
    if (_chunkDurations.isEmpty) return const Duration(seconds: 3);
    final totalMs = _chunkDurations.values.fold<int>(
      0,
      (sum, d) => sum + d.inMilliseconds,
    );
    return Duration(milliseconds: totalMs ~/ _chunkDurations.length);
  }

  Duration _estimatedTotalDuration() {
    if (_chunks.isEmpty) return Duration.zero;
    if (_chunkDurations.length >= _chunks.length) return _totalDuration;
    final avg = _averageChunkDuration();
    return Duration(milliseconds: avg.inMilliseconds * _chunks.length);
  }

  Duration _computeGlobalPosition() {
    if (state.activeEngine == EngineId.system) {
      return _systemEstimatedPosition();
    }
    _updateChunkOffset();
    return _chunkOffset + _player.position;
  }

  void _updatePlaybackProgress() {
    if (!state.isSpeaking || state.isPreview) return;

    if (state.activeEngine == EngineId.system) {
      return;
    }

    final position = _computeGlobalPosition();
    final duration = _estimatedTotalDuration();
    state = state.copyWith(
      position: position,
      duration: duration,
      canSeek:
          !state.isInitializing &&
          duration > Duration.zero &&
          _nextPlaylistIndexToAdd >= _chunks.length,
    );
  }

  Duration _systemEstimatedDuration() {
    if (_systemFullText == null) return Duration.zero;
    final cps = 12.0 * ref.read(settingsProvider).ttsSpeed;
    return Duration(
      milliseconds: (_systemFullText!.length / cps * 1000).round(),
    );
  }

  Duration _systemEstimatedPosition() {
    if (_systemSpeakStart == null) return _systemSkippedOffset;
    final pos =
        _systemSkippedOffset + DateTime.now().difference(_systemSpeakStart!);
    final total = _systemEstimatedDuration();
    return pos > total ? total : pos;
  }

  void _stopSystemProgressTimer() {
    _systemProgressTimer?.cancel();
    _systemProgressTimer = null;
  }

  void _startSystemProgressTimer(int speakGeneration) {
    _stopSystemProgressTimer();
    _systemProgressTimer = Timer.periodic(const Duration(milliseconds: 80), (
      timer,
    ) {
      if (_isStopping ||
          speakGeneration != _systemSpeakGeneration ||
          !state.isSpeaking ||
          state.activeEngine != EngineId.system) {
        timer.cancel();
        if (identical(_systemProgressTimer, timer)) {
          _systemProgressTimer = null;
        }
        return;
      }

      final duration = _systemEstimatedDuration();
      final position = _systemEstimatedPosition();
      final text = _systemFullText ?? '';
      int? estimatedCharOffset;
      if (!_systemHasNativeProgress && text.isNotEmpty) {
        final durationMicros = duration.inMicroseconds;
        final progress = durationMicros <= 0
            ? 0.0
            : position.inMicroseconds / durationMicros;
        estimatedCharOffset = (progress * text.length).floor().clamp(
          0,
          text.length - 1,
        );
      }

      state = state.copyWith(
        position: position,
        duration: duration,
        spokenCharOffset: estimatedCharOffset,
        playingContent: state.playingContent,
      );
    });
  }

  void _resetSystemSeekState() {
    _systemFullText = null;
    _systemSkippedOffset = Duration.zero;
    _systemSpeakStart = null;
    _systemHasNativeProgress = false;
    _stopSystemProgressTimer();
  }

  void _resetProgress() {
    _chunkDurations.clear();
    _totalDuration = Duration.zero;
    _chunkOffset = Duration.zero;
    _resetSystemSeekState();
  }

  void _deleteChunkFile(int sessionId, int chunkIndex) {
    if (chunkIndex < 0) return;
    Future.microtask(() async {
      try {
        final tempFile = File(
          '${Directory.systemTemp.path}/tts_chunk_${sessionId}_$chunkIndex.wav',
        );
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    });
  }

  void _cleanupSessionFiles(int sessionId, int chunkCount) {
    for (var i = 0; i < chunkCount; i++) {
      _deleteChunkFile(sessionId, i);
    }
  }

  void _onPlaybackFinished() {
    if (_isStopping) return;
    if (_currentSessionId != _playbackSessionId) return;
    _saveMessageAudioCache();
    _cleanupSessionFiles(_currentSessionId, _chunks.length);
    _resetProgress();
    state = state.copyWith(
      isSpeaking: false,
      isPaused: false,
      isInitializing: false,
      playingContent: null,
      isPreview: false,
      clearPlayingTarget: true,
      resetProgress: true,
      chunks: const [],
      currentChunkIndex: -1,
      canSeek: false,
      isSeekPending: false,
    );
    // Hand the iOS audio session back to record so a follow-up
    // STT startListening() can capture audio immediately.
    unawaited(_configureAudioSessionForSpeech());
  }

  Future<void> _configureAudioSessionForSpeech() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (e) {
      Log.error('Error configuring audio session for speech: $e');
    }
  }

  List<String> _splitText(String text) {
    if (text.length <= 250) return [text];

    final regex = RegExp(r'(?<=[.!?])\s+');
    final sentences = text.split(regex);

    final List<String> chunks = [];
    String currentChunk = "";

    for (final sentence in sentences) {
      if ((currentChunk.length + sentence.length) > 250 &&
          currentChunk.isNotEmpty) {
        chunks.add(currentChunk.trim());
        currentChunk = "";
      }

      if (sentence.length > 250) {
        final subRegex = RegExp(r'(?<=[,;])\s+');
        final parts = sentence.split(subRegex);
        for (final part in parts) {
          if ((currentChunk.length + part.length) > 250 &&
              currentChunk.isNotEmpty) {
            chunks.add(currentChunk.trim());
            currentChunk = "";
          }
          currentChunk += "$part ";
        }
      } else {
        currentChunk += "$sentence ";
      }
    }

    if (currentChunk.trim().isNotEmpty) {
      chunks.add(currentChunk.trim());
    }

    return chunks;
  }

  Future<void> _initEngine(
    int sessionId,
    EngineId engineId, {
    String? voiceId,
  }) async {
    await _ensureWorker();

    if (_isWorkerInitializing && _initCompleter != null) {
      await _initCompleter!.future.timeout(const Duration(seconds: 30));
    }
    if (!_isActivePlayback(sessionId)) return;

    String modelPath = '';
    String voicesPath = '';
    String tokensPath = '';
    String dataDir = '';
    String lexicon = '';

    switch (engineId) {
      case EngineId.kitten:
        final variant = ref.read(settingsProvider).kittenTtsModelVariant;
        final kittenDl = ref.read(kittenTtsDownloaderProvider);
        final mPath = await kittenDl.getModelPath(variant);
        final vPath = await kittenDl.getVoicesPath(variant);
        final tPath = await kittenDl.getTokensPath(variant);
        final dDir = await kittenDl.getDataDir(variant);
        if (mPath == null || vPath == null || tPath == null) {
          throw StateError(
            'Kitten model files not found for ${variant.name}. Please download them in the Model Manager.',
          );
        }
        modelPath = mPath;
        voicesPath = vPath;
        tokensPath = tPath;
        dataDir = dDir.path;
        break;
      case EngineId.piper:
        final selectedVoiceId =
            voiceId ??
            ref.read(settingsProvider).ttsVoiceId ??
            piperVoices.first.id;
        final requestedVariant = PiperTtsModelVariant.values.firstWhere(
          (v) => v.id == selectedVoiceId,
          orElse: () => PiperTtsModelVariant.enUsLessacMedium,
        );
        final downloader = ref.read(piperTtsDownloaderProvider);
        final downloadedVariants = await downloader.getDownloadedVariants();
        final variant = downloadedVariants.contains(requestedVariant)
            ? requestedVariant
            : downloadedVariants.isNotEmpty
            ? downloadedVariants.first
            : requestedVariant;
        final mPath = await downloader.getModelPath(variant);
        final tPath = await downloader.getTokensPath(variant);
        final dDir = await downloader.getDataDir(variant);
        if (mPath == null || tPath == null) {
          throw StateError(
            'Piper voice files not found for ${variant.displayName}. Please download them in the Model Manager.',
          );
        }
        modelPath = mPath;
        tokensPath = tPath;
        dataDir = dDir.path;
        break;
      case EngineId.kokoro:
        final kokoroDl = ref.read(kokoroTtsDownloaderProvider);
        final mPath = await kokoroDl.getModelPath();
        final vPath = await kokoroDl.getVoicesPath();
        final tPath = await kokoroDl.getTokensPath();
        final dDir = await kokoroDl.getDataDir();
        if (mPath == null ||
            vPath == null ||
            tPath == null ||
            !await dDir.exists()) {
          throw StateError(
            'Kokoro voice files not found. Please download them in the Model Manager.',
          );
        }
        modelPath = mPath;
        voicesPath = vPath;
        tokensPath = tPath;
        dataDir = dDir.path;
        break;
      default:
        return;
    }
    if (!_isActivePlayback(sessionId)) return;

    if (_currentEngine == engineId &&
        !_isWorkerInitializing &&
        _currentModelPath == modelPath &&
        _currentVoicesPath == voicesPath &&
        _currentTokensPath == tokensPath &&
        _currentDataDir == dataDir &&
        _currentLexicon == lexicon) {
      return;
    }

    _isWorkerInitializing = true;

    try {
      _initCompleter = Completer<void>();
      _workerSendPort!.send(
        TtsInitRequest(
          engineId: engineId,
          modelPath: modelPath,
          voicesPath: voicesPath,
          tokensPath: tokensPath,
          dataDir: dataDir,
          lexicon: lexicon,
        ),
      );

      await _initCompleter!.future.timeout(const Duration(seconds: 30));
      _currentEngine = engineId;
      _currentModelPath = modelPath;
      _currentVoicesPath = voicesPath;
      _currentTokensPath = tokensPath;
      _currentDataDir = dataDir;
      _currentLexicon = lexicon;
    } finally {
      _isWorkerInitializing = false;
    }
  }

  Future<void> speak(
    String text, {
    EngineId? engineId,
    String? voiceId,
    SystemVoiceRef? systemVoice,
    bool isPreview = false,
    String? messageId,
    String? conversationId,
  }) async {
    if (text.trim().isEmpty) return;

    final settings = ref.read(settingsProvider);
    if (settings.ttsProcessMarkdown) {
      text = TtsTextProcessor.process(text, stripMarkdown: true);
      if (text.trim().isEmpty) return;
    }

    engineId ??= settings.ttsEngine;
    final resolvedEngine = engineId;

    final availableVoices = voicesForEngine(resolvedEngine);
    final resolvedVoiceId =
        voiceId ??
        settings.ttsVoiceId ??
        (availableVoices.isNotEmpty ? availableVoices.first.id : null);

    Future<bool> tryPlayCached() async {
      if (isPreview ||
          messageId == null ||
          _messageAudioCache == null ||
          _messageAudioCache!.messageId != messageId ||
          _messageAudioCache!.text != text ||
          _messageAudioCache!.engine != resolvedEngine ||
          _messageAudioCache!.voice != resolvedVoiceId) {
        return false;
      }
      await _playFromCache(
        isPreview: isPreview,
        messageId: messageId,
        conversationId: conversationId,
        engineId: resolvedEngine,
        text: text,
      );
      return true;
    }

    final requestId = ++_speakRequestId;
    final pendingStop = _stopFuture;
    if (pendingStop != null) await pendingStop;
    if (_isPlayerDisposed || requestId != _speakRequestId) return;
    if (state.isSpeaking) {
      await _stopPlayback();
      await Future.delayed(const Duration(milliseconds: 100));
      if (_isPlayerDisposed || _isStopping || requestId != _speakRequestId) {
        return;
      }
    }

    if (await tryPlayCached()) return;

    if (resolvedEngine == EngineId.system) {
      _currentSessionId++;
      _flutterTts ??= FlutterTts();
      _resetSystemSeekState();
      final speakGeneration = ++_systemSpeakGeneration;
      _systemFullText = text;
      _systemSkippedOffset = Duration.zero;
      _systemSpeakStart = null;
      _systemHasNativeProgress = false;
      final estimatedDuration = _systemEstimatedDuration();
      state = state.copyWith(
        isSpeaking: true,
        isPaused: false,
        isInitializing: false,
        error: null,
        activeEngine: EngineId.system,
        playingContent: text,
        playingMessageId: isPreview ? null : messageId,
        playingConversationId: isPreview ? null : conversationId,
        isPreview: isPreview,
        canSeek: false,
        position: Duration.zero,
        duration: estimatedDuration,
        chunks: [text],
        currentChunkIndex: 0,
        spokenCharOffset: 0,
      );
      try {
        await _systemTtsConfiguration.prepare(
          _flutterTts!,
          isAndroid: Platform.isAndroid,
        );
        if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
        await _applySystemSpeechRate();
        await _systemVoiceApplier.apply(
          _flutterTts!,
          systemVoice ?? SystemVoiceRef.decode(settings.systemTtsVoice),
        );
        if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
        _flutterTts!.setStartHandler(() {
          if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
          _systemSpeakStart = DateTime.now();
          _startSystemProgressTimer(speakGeneration);
        });
        _flutterTts!.setProgressHandler((spokenText, start, end, word) {
          if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
          if (text.isEmpty) return;

          _systemHasNativeProgress = true;
          final safeStart = start.clamp(0, text.length - 1);
          final duration = _systemEstimatedDuration();
          final position = Duration(
            microseconds: (duration.inMicroseconds * (safeStart / text.length))
                .round(),
          );
          state = state.copyWith(
            position: position,
            duration: duration,
            spokenCharOffset: safeStart,
            playingContent: state.playingContent,
          );
        });
        _flutterTts!.setCompletionHandler(() {
          if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
          _resetSystemSeekState();
          state = state.copyWith(
            isSpeaking: false,
            isPaused: false,
            playingContent: null,
            clearPlayingTarget: true,
            resetProgress: true,
            canSeek: false,
            chunks: const [],
            currentChunkIndex: -1,
          );
        });
        _flutterTts!.setErrorHandler((msg) {
          if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
          _resetSystemSeekState();
          state = state.copyWith(
            isSpeaking: false,
            isPaused: false,
            playingContent: null,
            error: msg.toString(),
            clearPlayingTarget: true,
            resetProgress: true,
            canSeek: false,
            chunks: const [],
            currentChunkIndex: -1,
          );
        });
        _flutterTts!.setCancelHandler(() {
          if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
        });
        await _flutterTts!.awaitSpeakCompletion(true);
        if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
        _systemSpeakStart = DateTime.now();
        _startSystemProgressTimer(speakGeneration);
        final result = await _flutterTts!.speak(text);
        if (result == 0 || result == -1) {
          throw StateError('The selected TTS engine could not speak');
        }
      } catch (e) {
        if (_isStopping || speakGeneration != _systemSpeakGeneration) return;
        _resetSystemSeekState();
        state = state.copyWith(
          isSpeaking: false,
          isPaused: false,
          error: 'System TTS unavailable',
          playingContent: null,
          clearPlayingTarget: true,
          resetProgress: true,
          canSeek: false,
          chunks: const [],
          currentChunkIndex: -1,
        );
        rethrow;
      }
      return;
    }

    _resetProgress();
    _chunks = _splitText(text);
    _currentChunkIndex = 0;
    state = state.copyWith(chunks: _chunks, currentChunkIndex: 0);
    _currentVoice = resolvedVoiceId;
    _synthesizedChunks.clear();
    _lastEnqueuedChunk = -1;
    final sessionId = ++_currentSessionId;
    _playbackSessionId = sessionId;

    _isPreview = isPreview;
    _playlistBuffer.clear();
    _nextPlaylistIndexToAdd = 0;
    state = state.copyWith(
      isSpeaking: true,
      isPaused: false,
      isInitializing: true,
      error: null,
      activeEngine: engineId,
      playingContent: text,
      playingMessageId: isPreview ? null : messageId,
      playingConversationId: isPreview ? null : conversationId,
      isPreview: isPreview,
      spokenCharOffset: -1,
    );

    try {
      await _player.stop();
      if (!_isActivePlayback(sessionId)) return;
      await _player.clearAudioSources();
      if (!_isActivePlayback(sessionId)) return;
      unawaited(_configureAudioSessionForSpeech());
      await _initEngine(sessionId, resolvedEngine, voiceId: resolvedVoiceId);
      if (!_isActivePlayback(sessionId)) return;
      await _player.setSpeed(state.playbackSpeed);
      if (!_isActivePlayback(sessionId)) return;
      state = state.copyWith(
        isInitializing: false,
        canSeek: false,
        duration: _estimatedTotalDuration(),
      );
      _enqueueNextChunks();
    } catch (error, stackTrace) {
      await _handlePlaybackFailure(sessionId, error, stackTrace);
    }
  }

  bool _isActivePlayback(int sessionId) =>
      !_isPlayerDisposed &&
      !_isStopping &&
      sessionId == _currentSessionId &&
      sessionId == _playbackSessionId &&
      state.isSpeaking;

  Future<void> _handlePlaybackFailure(
    int sessionId,
    Object error,
    StackTrace stackTrace,
  ) async {
    if (!_isActivePlayback(sessionId)) return;
    Log.warning('TTS playback failed: $error\n$stackTrace');
    await _stopPlayback(error: error.toString());
  }

  Future<void> _playAudio(int sessionId) async {
    try {
      await _player.play();
    } catch (error, stackTrace) {
      await _handlePlaybackFailure(sessionId, error, stackTrace);
    }
  }

  Future<void> _addChunkToPlaylist(
    int sessionId,
    int chunkIndex,
    Uint8List wavBytes,
  ) async {
    if (!_isActivePlayback(sessionId) || chunkIndex >= _chunks.length) return;

    final tempDir = Directory.systemTemp;
    final tempFile = File(
      '${tempDir.path}/tts_chunk_${sessionId}_$chunkIndex.wav',
    );
    try {
      await tempFile.writeAsBytes(wavBytes);
    } finally {
      if (!_isActivePlayback(sessionId)) {
        _deleteChunkFile(sessionId, chunkIndex);
      }
    }
    if (!_isActivePlayback(sessionId)) return;

    final source = AudioSource.file(
      tempFile.path,
      tag: MediaItem(
        id: 'tts_chunk_${sessionId}_$chunkIndex',
        album: _isPreview ? 'Voice Preview' : 'LocalMind TTS',
        title: _chunks[chunkIndex],
        artist: switch (_currentEngine) {
          EngineId.kitten => 'Kitten TTS',
          EngineId.kokoro => 'Kokoro TTS',
          _ => 'Piper TTS',
        },
      ),
    );

    _playlistBuffer[chunkIndex] = source;
    while (_playlistBuffer.containsKey(_nextPlaylistIndexToAdd)) {
      final indexBeingAdded = _nextPlaylistIndexToAdd;
      final src = _playlistBuffer.remove(indexBeingAdded)!;
      if (indexBeingAdded == 0) {
        await _player.setAudioSources([src]);
        if (!_isActivePlayback(sessionId)) return;
        await _player.setSpeed(state.playbackSpeed);
      } else {
        await _player.addAudioSource(src);
      }
      if (!_isActivePlayback(sessionId)) return;

      _nextPlaylistIndexToAdd++;

      if (_nextPlaylistIndexToAdd >= _chunks.length) {
        state = state.copyWith(isInitializing: false, canSeek: true);
        _saveMessageAudioCache();
      } else {
        state = state.copyWith(isInitializing: false);
      }
      if (indexBeingAdded == 0 &&
          _isActivePlayback(sessionId) &&
          !state.isPaused) {
        unawaited(_playAudio(sessionId));
      }
    }
  }

  void _enqueueChunk(int chunkIndex) {
    if (_workerSendPort == null || _currentEngine == null) return;
    if (chunkIndex >= _chunks.length) return;

    final settings = ref.read(settingsProvider);
    final availableVoices = voicesForEngine(_currentEngine!);
    final voiceId =
        _currentVoice ??
        settings.ttsVoiceId ??
        (availableVoices.isNotEmpty ? availableVoices.first.id : null);

    while (_lastEnqueuedChunk < chunkIndex) {
      _lastEnqueuedChunk++;
      final index = _lastEnqueuedChunk;
      Log.debug('Enqueuing synthesis for chunk $index');
      _workerSendPort!.send(
        TtsSynthesizeRequest(
          text: _chunks[index],
          voiceId: voiceId ?? '',
          speed: settings.ttsSpeed,
          chunkIndex: index,
          sessionId: _currentSessionId,
        ),
      );
    }
  }

  Future<void> _ensurePlaylistThrough(int sessionId, int targetIndex) async {
    if (targetIndex < 0 || targetIndex >= _chunks.length) return;
    _enqueueChunk(targetIndex);

    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (_isActivePlayback(sessionId) &&
        _nextPlaylistIndexToAdd <= targetIndex &&
        DateTime.now().isBefore(deadline)) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (!_isActivePlayback(sessionId)) return;
      if (_lastEnqueuedChunk < targetIndex) {
        _enqueueChunk(targetIndex);
      }
    }
  }

  int _chunkIndexForPosition(Duration target) {
    var accumulated = Duration.zero;
    for (var i = 0; i < _chunks.length; i++) {
      final chunkDuration = _chunkDurations[i] ?? _averageChunkDuration();
      if (accumulated + chunkDuration > target) return i;
      accumulated += chunkDuration;
    }
    return _chunks.isEmpty ? 0 : _chunks.length - 1;
  }

  Future<void> seekTo(Duration target) async {
    if (!state.isSpeaking ||
        state.isPreview ||
        state.activeEngine == EngineId.system) {
      return;
    }

    final sessionId = _currentSessionId;
    state = state.copyWith(isSeekPending: true);
    try {
      final maxDuration = _estimatedTotalDuration();
      if (maxDuration <= Duration.zero) return;

      var clamped = target;
      if (clamped.isNegative) clamped = Duration.zero;
      if (clamped > maxDuration) clamped = maxDuration;

      final targetChunk = _chunkIndexForPosition(clamped);
      await _ensurePlaylistThrough(sessionId, targetChunk);
      if (!_isActivePlayback(sessionId)) return;

      var chunkStart = Duration.zero;
      for (var i = 0; i < targetChunk; i++) {
        chunkStart += _chunkDurations[i] ?? _averageChunkDuration();
      }
      final localPosition = clamped - chunkStart;

      if (_player.currentIndex != targetChunk) {
        await _player.seek(Duration.zero, index: targetChunk);
        if (!_isActivePlayback(sessionId)) return;
      }
      if (localPosition > Duration.zero) {
        await _player.seek(localPosition);
      } else {
        await _player.seek(Duration.zero);
      }
      if (!_isActivePlayback(sessionId)) return;
      _currentChunkIndex = targetChunk;
      state = state.copyWith(currentChunkIndex: targetChunk);
      _updateChunkOffset();
      _updatePlaybackProgress();
    } catch (error, stackTrace) {
      await _handlePlaybackFailure(sessionId, error, stackTrace);
    } finally {
      if (_isActivePlayback(sessionId)) {
        state = state.copyWith(isSeekPending: false);
      }
    }
  }

  Future<void> skipForward() async {
    if (state.activeEngine == EngineId.system) return;
    if (!state.isSpeaking && !state.isPaused) return;
    final skip = Duration(seconds: ref.read(settingsProvider).ttsSkipSeconds);
    await seekTo(_computeGlobalPosition() + skip);
  }

  Future<void> skipBackward() async {
    if (state.activeEngine == EngineId.system) return;
    if (!state.isSpeaking && !state.isPaused) return;
    final skip = Duration(seconds: ref.read(settingsProvider).ttsSkipSeconds);
    await seekTo(_computeGlobalPosition() - skip);
  }

  void _enqueueNextChunks() {
    if (_workerSendPort == null || _currentEngine == null) return;

    final settings = ref.read(settingsProvider);
    final availableVoices = voicesForEngine(_currentEngine!);
    final voiceId =
        _currentVoice ??
        settings.ttsVoiceId ??
        (availableVoices.isNotEmpty ? availableVoices.first.id : null);

    while (_lastEnqueuedChunk < _chunks.length - 1 &&
        _lastEnqueuedChunk < _currentChunkIndex + _lookAheadCount) {
      _lastEnqueuedChunk++;
      final chunkIndex = _lastEnqueuedChunk;
      final text = _chunks[chunkIndex];

      Log.debug('Enqueuing synthesis for chunk $chunkIndex');
      _workerSendPort!.send(
        TtsSynthesizeRequest(
          text: text,
          voiceId: voiceId ?? '',
          speed: settings.ttsSpeed,
          chunkIndex: chunkIndex,
          sessionId: _currentSessionId,
        ),
      );
    }
  }

  void pause() {
    if (state.isPaused || !state.isSpeaking) return;
    if (state.activeEngine == EngineId.system) {
      final pausing = _flutterTts?.pause();
      if (pausing != null) {
        unawaited(
          pausing.then<void>((_) {}).catchError((Object error) {
            Log.warning('Could not pause system TTS: $error');
          }),
        );
      }
    } else {
      unawaited(
        _player.pause().catchError((Object error) {
          Log.warning('Could not pause TTS player: $error');
        }),
      );
    }
    state = state.copyWith(isPaused: true);
  }

  void resume() {
    if (!state.isPaused) return;
    if (state.activeEngine == EngineId.system) {
      final speaking = _flutterTts?.speak(
        _systemFullText ?? state.playingContent ?? '',
      );
      if (speaking != null) {
        unawaited(
          speaking.then<void>((_) {}).catchError((Object error) {
            Log.warning('Could not resume system TTS: $error');
            return _stopPlayback(error: 'System TTS unavailable');
          }),
        );
      }
    } else if (_nextPlaylistIndexToAdd > 0 && !_isStopping) {
      unawaited(_playAudio(_currentSessionId));
    }
    state = state.copyWith(isPaused: false);
  }

  void togglePauseResume() {
    if (state.isPaused) {
      resume();
    } else if (state.isSpeaking) {
      pause();
    }
  }

  Future<void> stop() {
    _speakRequestId++;
    return _stopPlayback();
  }

  Future<void> _stopPlayback({String? error}) =>
      _stopFuture ??= _stop(error).whenComplete(() {
        _isStopping = false;
        _stopFuture = null;
      });

  Future<void> _stop(String? error) async {
    _isStopping = true;
    _systemSpeakGeneration++;
    final sessionId = _currentSessionId++;
    if (_isPlayerDisposed) return;
    try {
      await _player.stop();
      await _player.clearAudioSources();
    } catch (_) {}
    try {
      await _flutterTts?.stop();
    } catch (error) {
      Log.warning('Could not stop system TTS: $error');
    }
    _cleanupSessionFiles(sessionId, _chunks.length);
    if (_isPlayerDisposed) return;
    _resetProgress();
    state = state.copyWith(
      isSpeaking: false,
      isPaused: false,
      isInitializing: false,
      error: error,
      playingContent: null,
      isPreview: false,
      clearPlayingTarget: true,
      resetProgress: true,
      chunks: const [],
      currentChunkIndex: -1,
      canSeek: false,
      isSeekPending: false,
    );
    unawaited(_configureAudioSessionForSpeech());
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (!playbackSpeedOptions.contains(speed)) return;
    state = state.copyWith(playbackSpeed: speed);
    if (state.activeEngine == EngineId.system) {
      await _applySystemSpeechRate();
      return;
    }
    if (!state.isSpeaking && !state.isPaused) return;
    try {
      await _player.setSpeed(speed);
    } catch (e) {
      Log.error('Failed to set playback speed: $e');
    }
  }

  void cyclePlaybackSpeed() {
    final options = playbackSpeedOptions;
    final currentIndex = options.indexOf(state.playbackSpeed);
    final nextIndex = currentIndex < 0
        ? 2
        : (currentIndex + 1) % options.length;
    unawaited(setPlaybackSpeed(options[nextIndex]));
  }

  Future<void> _applySystemSpeechRate() async {
    if (_flutterTts == null) return;
    final settings = ref.read(settingsProvider);
    await _flutterTts!.setSpeechRate(
      (settings.ttsSpeed * state.playbackSpeed * 0.5).clamp(0.0, 1.0),
    );
  }

  Future<void> _playFromCache({
    required bool isPreview,
    required String messageId,
    required String? conversationId,
    required EngineId engineId,
    required String text,
  }) async {
    final cache = _messageAudioCache!;
    _resetProgress();
    _chunks = List<String>.from(cache.chunks);
    _currentChunkIndex = 0;
    state = state.copyWith(chunks: _chunks, currentChunkIndex: 0);
    _currentVoice = cache.voice;
    _synthesizedChunks.clear();
    _synthesizedChunks.addAll(cache.synthesizedChunks);
    _chunkDurations.clear();
    _chunkDurations.addAll(cache.chunkDurations);
    _totalDuration = Duration.zero;
    for (final duration in _chunkDurations.values) {
      _totalDuration += duration;
    }
    _lastEnqueuedChunk = _chunks.length - 1;
    final sessionId = ++_currentSessionId;
    _playbackSessionId = sessionId;
    _isPreview = isPreview;
    _playlistBuffer.clear();
    _nextPlaylistIndexToAdd = 0;
    state = state.copyWith(
      isSpeaking: true,
      isPaused: false,
      isInitializing: true,
      error: null,
      activeEngine: engineId,
      playingContent: text,
      playingMessageId: messageId,
      playingConversationId: conversationId,
      isPreview: isPreview,
      duration: _totalDuration,
    );

    try {
      await _player.stop();
      if (!_isActivePlayback(sessionId)) return;
      for (var i = 0; i < _chunks.length; i++) {
        await _addChunkToPlaylist(sessionId, i, cache.synthesizedChunks[i]!);
        if (!_isActivePlayback(sessionId)) return;
      }
    } catch (error, stackTrace) {
      await _handlePlaybackFailure(sessionId, error, stackTrace);
    }
  }

  void _saveMessageAudioCache() {
    final messageId = state.playingMessageId;
    final text = state.playingContent;
    if (state.isPreview || messageId == null || text == null) return;
    if (_chunks.isEmpty) return;

    final settings = ref.read(settingsProvider);
    final availableVoices = voicesForEngine(
      state.activeEngine ?? _currentEngine ?? EngineId.kitten,
    );
    final resolvedVoice =
        _currentVoice ??
        settings.ttsVoiceId ??
        (availableVoices.isNotEmpty ? availableVoices.first.id : null);

    for (var i = 0; i < _chunks.length; i++) {
      final bytes = _synthesizedChunks[i];
      if (bytes == null || bytes.isEmpty) return;
    }

    _messageAudioCache = _MessageAudioCache(
      messageId: messageId,
      text: text,
      engine: state.activeEngine ?? _currentEngine ?? EngineId.kitten,
      voice: resolvedVoice,
      chunks: List<String>.from(_chunks),
      synthesizedChunks: Map<int, Uint8List>.from(_synthesizedChunks),
      chunkDurations: Map<int, Duration>.from(_chunkDurations),
    );
  }

  Future<bool> downloadCurrentAudio() async {
    if (state.activeEngine == EngineId.system || state.isPreview) {
      return false;
    }
    if (!state.isSpeaking && !state.isPaused) return false;

    try {
      final wavFiles = <Uint8List>[];
      for (var i = 0; i < _chunks.length; i++) {
        final cached = _synthesizedChunks[i];
        if (cached != null && cached.isNotEmpty) {
          wavFiles.add(cached);
          continue;
        }
        final tempFile = File(
          '${Directory.systemTemp.path}/tts_chunk_${_currentSessionId}_$i.wav',
        );
        if (tempFile.existsSync()) {
          wavFiles.add(await tempFile.readAsBytes());
        }
      }

      if (wavFiles.isEmpty) return false;

      final merged = mergeWavFiles(wavFiles);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final saved = await SafeFilePicker.saveFile(
        dialogTitle: 'Save TTS audio',
        fileName: 'localmind_tts_$timestamp.wav',
        type: FileType.custom,
        allowedExtensions: const ['wav'],
        bytes: merged,
      );
      return saved != null;
    } catch (e, st) {
      Log.warning('Failed to download TTS audio: $e\n$st');
      return false;
    }
  }

  /// Speaks the preview sample with a device voice from the system picker.
  Future<void> previewSystemVoice(SystemVoiceRef voice) async {
    await speak(
      ttsPreviewSample,
      engineId: EngineId.system,
      systemVoice: voice,
      isPreview: true,
    );
  }

  Future<void> previewVoice(Voice voice) async {
    await speak(
      ttsPreviewSample,
      engineId: voice.engine,
      voiceId: voice.id,
      isPreview: true,
    );
  }
}

const ttsPreviewSample = "Hello, this is a preview of the selected voice";

class _MessageAudioCache {
  const _MessageAudioCache({
    required this.messageId,
    required this.text,
    required this.engine,
    required this.voice,
    required this.chunks,
    required this.synthesizedChunks,
    required this.chunkDurations,
  });

  final String messageId;
  final String text;
  final EngineId engine;
  final String? voice;
  final List<String> chunks;
  final Map<int, Uint8List> synthesizedChunks;
  final Map<int, Duration> chunkDurations;
}
