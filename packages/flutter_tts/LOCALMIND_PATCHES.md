# LocalMind dependency patch

Baseline: flutter_tts 4.2.5, published pub.dev archive. Original LICENSE
retained. Not vendored: `example/`, `test/`.

Local Android-only change (`FlutterTtsPlugin.kt`, both `OnInitListener`s):
both init listeners no longer read `tts.defaultVoice` to re-apply the engine's
default language. The plugin creates its `TextToSpeech` when the Flutter engine
attaches, so this ran at every app start, and on older Android builds
`getDefaultVoice()` performs a full `getVoices()` binder call on the main
thread. Play vitals on 1.11.1+99 showed an ANR there (Lenovo Tab M8, API 28).
The engine already starts in its default language, so behavior is unchanged.

Local Android addition (`FlutterTtsPlugin.kt`, `lib/flutter_tts.dart`): a new
`openTtsSettings` method call (Dart: `FlutterTts.openTtsSettings()` -> bool).
It starts `Intent("com.android.settings.TTS_SETTINGS")` with
`FLAG_ACTIVITY_NEW_TASK` on the application context, falling back to
`TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA`, and returns whether either
opened. Used by the system voice picker's "get better voices" link. Dart
returns false on platforms without the method (iOS has no public deep link
to Spoken Content).

Do not patch the global pub cache. Remove the override only after equivalent
upstream behavior is verified.
