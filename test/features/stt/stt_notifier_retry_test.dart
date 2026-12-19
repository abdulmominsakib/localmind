import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/stt/providers/stt_providers.dart';
import 'package:localmind/features/stt/utils/stt_error_messages.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeSpeechPlatform platform;
  late SpeechToTextPlatform original;
  late ProviderContainer container;

  setUp(() {
    original = SpeechToTextPlatform.instance;
    platform = _FakeSpeechPlatform();
    SpeechToTextPlatform.instance = platform;
    container = ProviderContainer(
      overrides: [
        sttProvider.overrideWith(
          () => SttNotifier(speechFactory: SpeechToText.withMethodChannel),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    SpeechToTextPlatform.instance = original;
    debugDefaultTargetPlatformOverride = null;
  });

  Future<void> startListening() =>
      container.read(sttProvider.notifier).startListening(onResult: (_) {});

  Future<void> waitForRetry() => Future<void>.delayed(
    SttNotifier.recognizerRetryDelay + const Duration(milliseconds: 50),
  );

  test('retries once on error_client with the on-device recognizer', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await startListening();
    expect(platform.onDeviceFlags, [false]);

    platform.emitError('error_client');
    await waitForRetry();

    expect(platform.onDeviceFlags, [false, true]);
    expect(container.read(sttProvider).error, isNull);
  });

  test('surfaces error_client when the retry fails too', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await startListening();
    platform.emitError('error_client');
    await waitForRetry();
    platform.emitError('error_client');
    await Future<void>.delayed(Duration.zero);

    expect(platform.onDeviceFlags, [false, true]);
    expect(container.read(sttProvider).error, 'error_client');

    // Neither recognizer worked, so the next attempt uses the default one.
    await startListening();
    expect(platform.onDeviceFlags.last, isFalse);
  });

  for (final code in ['error_permission', 'error_insufficient_permissions']) {
    test('retries $code once with the on-device recognizer on Android '
        '(#155)', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await startListening();
      platform.emitError(code);
      await waitForRetry();

      expect(platform.onDeviceFlags, [false, true]);
      expect(container.read(sttProvider).error, isNull);
    });
  }

  test('surfaces a permission error when the on-device retry fails', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await startListening();
    platform.emitError('error_insufficient_permissions');
    await waitForRetry();
    platform.emitError('error_insufficient_permissions');
    await Future<void>.delayed(Duration.zero);

    expect(platform.onDeviceFlags, [false, true]);
    expect(container.read(sttProvider).error, 'error_insufficient_permissions');
  });

  test('does not retry permission errors outside Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await startListening();
    platform.emitError('error_permission');
    await waitForRetry();

    expect(platform.onDeviceFlags, [false]);
    expect(container.read(sttProvider).error, 'error_permission');
  });

  test('does not retry after the caller stopped listening', () async {
    await startListening();
    platform.emitError('error_client');
    await container.read(sttProvider.notifier).cancelListening();
    await waitForRetry();

    expect(platform.onDeviceFlags, hasLength(1));
  });

  test('reports a missing recognizer as stt_unavailable', () async {
    platform.initError = PlatformException(code: 'recognizerNotAvailable');
    final available = await container.read(sttProvider.notifier).initSpeech();

    expect(available, isFalse);
    expect(container.read(sttProvider).error, sttUnavailableCode);
  });

  test(
    'passes resolved Chinese localeId on iOS and keeps it on retry',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      platform.availableLocales = [
        'en-US:English (United States)',
        'zh-TW:Chinese (Taiwan)',
        'zh-CN:Chinese (China)',
      ];
      final localizedContainer = ProviderContainer(
        overrides: [
          sttProvider.overrideWith(
            () => SttNotifier(
              speechFactory: SpeechToText.withMethodChannel,
              deviceLocaleReader: () => const Locale.fromSubtags(
                languageCode: 'zh',
                scriptCode: 'Hans',
                countryCode: 'CN',
              ),
              appLocaleCodeReader: () => null,
            ),
          ),
        ],
      );
      addTearDown(localizedContainer.dispose);

      await localizedContainer
          .read(sttProvider.notifier)
          .startListening(onResult: (_) {});
      expect(platform.localeIds, ['zh-CN']);

      platform.emitError('error_client');
      await waitForRetry();
      expect(platform.localeIds, ['zh-CN', 'zh-CN']);
    },
  );

  test(
    'aborts listen when cancelled while locales lookup is pending',
    () async {
      platform.localesCompleter = Completer<List<dynamic>>();

      final listenFuture = startListening();
      await Future<void>.delayed(Duration.zero);
      await container.read(sttProvider.notifier).cancelListening();
      platform.localesCompleter!.complete(['zh-CN:Chinese (China)']);
      await listenFuture;

      expect(platform.onDeviceFlags, isEmpty);
    },
  );
}

class _FakeSpeechPlatform extends SpeechToTextPlatform {
  final List<bool> onDeviceFlags = [];
  final List<String?> localeIds = [];
  List<String> availableLocales = const [];
  Completer<List<dynamic>>? localesCompleter;
  PlatformException? initError;

  void emitError(String code) {
    onError?.call(jsonEncode({'errorMsg': code, 'permanent': true}));
  }

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> initialize({
    debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async {
    final error = initError;
    if (error != null) throw error;
    return true;
  }

  @override
  Future<bool> listen({
    String? localeId,
    partialResults = true,
    onDevice = false,
    int listenMode = 0,
    sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    onDeviceFlags.add(options?.onDevice ?? onDevice as bool);
    localeIds.add(options?.localeId ?? localeId);
    return true;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}

  @override
  Future<List<dynamic>> locales() async {
    final completer = localesCompleter;
    if (completer != null) return completer.future;
    return availableLocales;
  }
}
