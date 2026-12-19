import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/stt/utils/stt_locale_resolver.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  test('system default on zh_Hans_CN picks zh-CN over en-US', () {
    final result = resolveSttLocaleId(
      appLocaleCode: null,
      deviceLocale: const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'CN',
      ),
      availableLocales: [
        LocaleName('en-US', 'English (United States)'),
        LocaleName('zh-TW', 'Chinese (Taiwan)'),
        LocaleName('zh-CN', 'Chinese (China)'),
      ],
    );

    expect(result, 'zh-CN');
  });

  test('system default on zh_Hans_CN picks zh-Hans-CN when provided', () {
    final result = resolveSttLocaleId(
      appLocaleCode: null,
      deviceLocale: const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'CN',
      ),
      availableLocales: [
        LocaleName('en-US', 'English (United States)'),
        LocaleName('zh-Hans-CN', 'Chinese (Simplified, China)'),
      ],
    );

    expect(result, 'zh-Hans-CN');
  });

  test('explicit appLocaleCode zh on en_US device picks zh-CN', () {
    final result = resolveSttLocaleId(
      appLocaleCode: 'zh',
      deviceLocale: const Locale('en', 'US'),
      availableLocales: [
        LocaleName('en-US', 'English (United States)'),
        LocaleName('zh-TW', 'Chinese (Taiwan)'),
        LocaleName('zh-HK', 'Chinese (Hong Kong)'),
        LocaleName('zh-CN', 'Chinese (China)'),
      ],
    );

    expect(result, 'zh-CN');
  });

  test('explicit appLocaleCode zh_TW picks zh-TW over zh-CN', () {
    final result = resolveSttLocaleId(
      appLocaleCode: 'zh_TW',
      deviceLocale: const Locale('zh', 'CN'),
      availableLocales: [
        LocaleName('zh-CN', 'Chinese (China)'),
        LocaleName('zh-HK', 'Chinese (Hong Kong)'),
        LocaleName('zh-TW', 'Chinese (Taiwan)'),
      ],
    );

    expect(result, 'zh-TW');
  });

  test('regional matching for English respects device region', () {
    final gb = resolveSttLocaleId(
      appLocaleCode: 'en',
      deviceLocale: const Locale('en', 'GB'),
      availableLocales: [
        LocaleName('en-US', 'English (United States)'),
        LocaleName('en-GB', 'English (United Kingdom)'),
      ],
    );
    expect(gb, 'en-GB');

    final usFallback = resolveSttLocaleId(
      appLocaleCode: 'en',
      deviceLocale: const Locale('zh', 'CN'),
      availableLocales: [
        LocaleName('en-GB', 'English (United Kingdom)'),
        LocaleName('en-US', 'English (United States)'),
      ],
    );
    expect(usFallback, 'en-US');
  });

  test('returns null when availableLocales is empty or has no match', () {
    expect(
      resolveSttLocaleId(
        appLocaleCode: 'zh',
        deviceLocale: const Locale('zh', 'CN'),
        availableLocales: const [],
      ),
      isNull,
    );

    expect(
      resolveSttLocaleId(
        appLocaleCode: 'zh',
        deviceLocale: const Locale('zh', 'CN'),
        availableLocales: [
          LocaleName('en-US', 'English (United States)'),
          LocaleName('ja-JP', 'Japanese (Japan)'),
        ],
      ),
      isNull,
    );
  });
}
