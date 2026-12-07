import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/providers/app_providers.dart';
import '../data/system_voice.dart';

typedef SystemVoiceLoader = Future<List<SystemVoice>> Function();

/// Reads the device voices straight from the plugin channel. It must not
/// construct a second `FlutterTts`: each instance takes over the shared
/// channel's callback handler, which would silence the playback instance.
final systemVoiceLoaderProvider = Provider<SystemVoiceLoader>((ref) {
  return () async {
    if (!Platform.isAndroid && !Platform.isIOS) return const [];
    const channel = MethodChannel('flutter_tts');
    return SystemVoice.parseList(await channel.invokeMethod('getVoices'));
  };
});

/// Device voices, loaded lazily when a listener (the picker) appears and
/// dropped when it goes. Never read this at app start: on Android the
/// underlying binder call can block the main thread.
/// Call `ref.invalidate` to refresh, e.g. after installing voices.
final systemVoicesProvider = FutureProvider.autoDispose<List<SystemVoice>>((
  ref,
) {
  return ref.watch(systemVoiceLoaderProvider)();
});

/// The saved system voice, or null for the device default.
final selectedSystemVoiceProvider = Provider<SystemVoiceRef?>((ref) {
  return SystemVoiceRef.decode(
    ref.watch(settingsProvider.select((s) => s.systemTtsVoice)),
  );
});

/// Opens the Android system TTS settings. False elsewhere or on failure.
Future<bool> openSystemTtsSettings() async {
  if (!Platform.isAndroid) return false;
  return FlutterTts.openTtsSettings();
}
