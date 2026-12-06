import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/utils/locale_utils.dart';
import 'package:localmind/l10n/app_localizations.dart';

void main() {
  group('parseLocaleCode', () {
    test('parses language only locales', () {
      expect(parseLocaleCode('zh'), const Locale('zh'));
    });

    test('parses locales with country codes', () {
      expect(parseLocaleCode('zh_TW'), const Locale('zh', 'TW'));
      expect(parseLocaleCode('zh-TW'), const Locale('zh', 'TW'));
      expect(parseLocaleCode('tr_TR'), const Locale('tr', 'TR'));
    });
  });

  group('findSupportedLocale', () {
    test('matches Turkish locale exactly', () {
      expect(
        findSupportedLocale('tr', AppLocalizations.supportedLocales),
        const Locale('tr'),
      );
      expect(
        findSupportedLocale('tr_TR', AppLocalizations.supportedLocales),
        const Locale('tr'),
      );
    });

    test('matches French locale exactly', () {
      expect(
        findSupportedLocale('fr', AppLocalizations.supportedLocales),
        const Locale('fr'),
      );
      expect(
        findSupportedLocale('fr_FR', AppLocalizations.supportedLocales),
        const Locale('fr'),
      );
    });

    test('matches Traditional Chinese exactly', () {
      expect(
        findSupportedLocale('zh_TW', AppLocalizations.supportedLocales),
        const Locale('zh', 'TW'),
      );
    });

    test('falls back to language-only locale when region is unsupported', () {
      expect(
        findSupportedLocale('zh_HK', AppLocalizations.supportedLocales),
        const Locale('zh'),
      );
    });
  });

  group('matchLocaleCode', () {
    const codes = ['en', 'ar', 'zh', 'zh_TW'];

    test('matches the system language (#165)', () {
      expect(matchLocaleCode(const Locale('ar'), codes), 'ar');
      expect(matchLocaleCode(const Locale('ar', 'EG'), codes), 'ar');
    });

    test('prefers language and country when both are listed', () {
      expect(matchLocaleCode(const Locale('zh', 'TW'), codes), 'zh_TW');
      expect(matchLocaleCode(const Locale('zh', 'CN'), codes), 'zh');
    });

    test('returns null for an unlisted language', () {
      expect(matchLocaleCode(const Locale('sw'), codes), isNull);
    });
  });
}
