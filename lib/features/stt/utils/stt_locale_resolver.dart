import 'dart:ui' show Locale;

import 'package:speech_to_text/speech_to_text.dart';

/// Resolves the best matching platform speech recognizer locale ID for the
/// user's configured app language (or the device locale when set to System
/// Default).
///
/// Returns `null` when [availableLocales] is empty or contains no locale for
/// the target language so the platform falls back to its own default.
String? resolveSttLocaleId({
  required String? appLocaleCode,
  required Locale deviceLocale,
  required List<LocaleName> availableLocales,
}) {
  if (availableLocales.isEmpty) return null;

  final target = _resolveTargetLocale(
    appLocaleCode: appLocaleCode,
    deviceLocale: deviceLocale,
  );
  if (target.language.isEmpty) return null;

  String? bestId;
  int bestScore = -1000;

  for (final candidate in availableLocales) {
    final parsed = _parseLocaleTag(candidate.localeId);
    if (parsed.language != target.language) continue;

    final candidateScript = _inferScript(
      language: parsed.language,
      script: parsed.script,
      country: parsed.country,
    );

    var score = 0;
    if (target.country != null &&
        target.country!.isNotEmpty &&
        parsed.country == target.country) {
      score += 8;
    }

    if (target.script != null &&
        target.script!.isNotEmpty &&
        candidateScript != null) {
      if (candidateScript == target.script) {
        score += 4;
      } else {
        score -= 4;
      }
    }

    if (target.language == 'zh') {
      if (target.script == 'hant' && parsed.country == 'tw') {
        score += 2;
      } else if (target.script != 'hant' && parsed.country == 'cn') {
        score += 2;
      }
    } else if (target.language == 'en' && parsed.country == 'us') {
      score += 1;
    }

    if (score > bestScore) {
      bestScore = score;
      bestId = candidate.localeId;
    }
  }

  return bestId;
}

class _ParsedLocale {
  const _ParsedLocale({required this.language, this.script, this.country});

  final String language;
  final String? script;
  final String? country;
}

_ParsedLocale _resolveTargetLocale({
  required String? appLocaleCode,
  required Locale deviceLocale,
}) {
  final trimmed = appLocaleCode?.trim();
  if (trimmed != null && trimmed.isNotEmpty) {
    final parsed = _parseLocaleTag(trimmed);
    var script = parsed.script;
    var country = parsed.country;

    if (parsed.language == 'zh') {
      script ??= _isTraditionalChineseCountry(country) ? 'hant' : 'hans';
      country ??= script == 'hant' ? 'tw' : 'cn';
    } else if (country == null || country.isEmpty) {
      if (deviceLocale.languageCode.toLowerCase() == parsed.language) {
        country = _nonEmptyLower(deviceLocale.countryCode);
      } else if (parsed.language == 'en') {
        country = 'us';
      }
    }

    return _ParsedLocale(
      language: parsed.language,
      script: script,
      country: country,
    );
  }

  final lang = deviceLocale.languageCode.toLowerCase();
  final country = _nonEmptyLower(deviceLocale.countryCode);
  final script = _inferScript(
    language: lang,
    script: _nonEmptyLower(deviceLocale.scriptCode),
    country: country,
  );
  return _ParsedLocale(language: lang, script: script, country: country);
}

_ParsedLocale _parseLocaleTag(String raw) {
  final parts = raw
      .trim()
      .split(RegExp(r'[-_]'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return const _ParsedLocale(language: '');

  final language = parts.first.toLowerCase();
  String? script;
  String? country;

  for (final part in parts.skip(1)) {
    final lower = part.toLowerCase();
    if (lower.length == 4 && _isAsciiLetters(lower)) {
      script ??= lower;
    } else if ((lower.length == 2 && _isAsciiLetters(lower)) ||
        (lower.length == 3 && _isAsciiDigits(lower))) {
      country ??= lower;
    }
  }

  return _ParsedLocale(language: language, script: script, country: country);
}

String? _inferScript({
  required String language,
  required String? script,
  required String? country,
}) {
  if (script != null && script.isNotEmpty) return script;
  if (language != 'zh') return null;
  if (country == 'cn' || country == 'sg') return 'hans';
  if (_isTraditionalChineseCountry(country)) return 'hant';
  return null;
}

bool _isTraditionalChineseCountry(String? country) =>
    country == 'tw' || country == 'hk' || country == 'mo';

String? _nonEmptyLower(String? value) {
  if (value == null) return null;
  final trimmed = value.trim().toLowerCase();
  return trimmed.isEmpty ? null : trimmed;
}

bool _isAsciiLetters(String s) => RegExp(r'^[a-z]+$').hasMatch(s);
bool _isAsciiDigits(String s) => RegExp(r'^[0-9]+$').hasMatch(s);
