import 'dart:convert';

/// Normalized quality of a device voice, lowest to highest.
///
/// iOS reports `default`/`enhanced`/`premium`; Android reports
/// `very low`..`very high`. Android's "very high" maps to [enhanced].
enum SystemVoiceQuality {
  low,
  normal,
  high,
  enhanced,
  premium;

  static SystemVoiceQuality parse(Object? raw) {
    switch (raw?.toString().trim().toLowerCase()) {
      case 'premium':
        return premium;
      case 'enhanced':
      case 'very high':
      case 'very_high':
      case 'veryhigh':
        return enhanced;
      case 'high':
        return high;
      case 'low':
      case 'very low':
      case 'very_low':
      case 'verylow':
        return low;
      default:
        return normal;
    }
  }
}

/// A saved reference to a device voice. Persisted as one encoded string so
/// the engine-switch reset of `ttsVoiceId` never touches it.
class SystemVoiceRef {
  const SystemVoiceRef({required this.name, this.locale, this.identifier});

  final String name;
  final String? locale;

  /// iOS voice identifier; the most reliable key when present.
  final String? identifier;

  String encode() =>
      jsonEncode({'name': name, 'locale': ?locale, 'identifier': ?identifier});

  /// Returns null for missing or malformed values (= device default).
  static SystemVoiceRef? decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final name = map['name'];
      if (name is! String || name.trim().isEmpty) return null;
      final locale = map['locale'];
      final identifier = map['identifier'];
      return SystemVoiceRef(
        name: name,
        locale: locale is String && locale.isNotEmpty ? locale : null,
        identifier: identifier is String && identifier.isNotEmpty
            ? identifier
            : null,
      );
    } on FormatException {
      return null;
    }
  }

  /// The argument map `FlutterTts.setVoice` expects.
  Map<String, String> toSetVoiceArgs() => {
    'name': name,
    'locale': ?locale,
    'identifier': ?identifier,
  };

  @override
  bool operator ==(Object other) =>
      other is SystemVoiceRef &&
      other.name == name &&
      other.locale == locale &&
      other.identifier == identifier;

  @override
  int get hashCode => Object.hash(name, locale, identifier);
}

/// One voice installed on (or offered by) the device.
class SystemVoice {
  const SystemVoice({
    required this.name,
    required this.locale,
    this.identifier,
    this.quality = SystemVoiceQuality.normal,
    this.requiresNetwork = false,
    this.notInstalled = false,
    this.gender,
  });

  final String name;

  /// Language tag as reported, e.g. `en-US`.
  final String locale;
  final String? identifier;
  final SystemVoiceQuality quality;
  final bool requiresNetwork;

  /// Android voice whose data has not been downloaded; not usable yet.
  final bool notInstalled;

  /// `male`, `female`, or null when unknown.
  final String? gender;

  /// Parses one raw platform map. Returns null when it has no usable name.
  static SystemVoice? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    if (name is! String || name.trim().isEmpty) return null;
    final localeRaw = raw['locale'];
    final locale = localeRaw is String ? localeRaw.trim() : '';
    final identifier = raw['identifier'];
    final features = raw['features'];
    final gender = raw['gender']?.toString().trim().toLowerCase();
    return SystemVoice(
      name: name.trim(),
      locale: locale,
      identifier: identifier is String && identifier.isNotEmpty
          ? identifier
          : null,
      quality: SystemVoiceQuality.parse(raw['quality']),
      requiresNetwork: raw['network_required']?.toString() == '1',
      notInstalled:
          features is String &&
          features.split(RegExp(r'[\t,]')).contains('notInstalled'),
      gender: gender == 'male' || gender == 'female' ? gender : null,
    );
  }

  /// Parses a platform response defensively: skips garbage entries and
  /// duplicates (same identifier, or same name and locale).
  static List<SystemVoice> parseList(Object? raw) {
    if (raw is! List) return const [];
    final seen = <String>{};
    final voices = <SystemVoice>[];
    for (final item in raw) {
      final voice = SystemVoice.tryParse(item);
      if (voice != null && seen.add(voice.key)) voices.add(voice);
    }
    return voices;
  }

  String get key => identifier ?? '$name|$locale';

  /// Lowercase language subtag (`en` for `en-US` or `en_US`), or empty.
  String get language => languageOf(locale);

  static String languageOf(String locale) {
    final parts = locale.split(RegExp(r'[-_]'));
    return parts.first.trim().toLowerCase();
  }

  /// iOS joke/novelty voices (Bells, Bad News, Eloquence...).
  bool get isNovelty {
    final id = identifier;
    if (id != null &&
        (id.startsWith('com.apple.speech.synthesis.voice.') ||
            id.contains('.eloquence.'))) {
      return true;
    }
    return _noveltyNames.contains(name.toLowerCase());
  }

  /// Offline and high quality: nothing better worth pointing the user to.
  bool get isHighQualityOffline =>
      !notInstalled && !requiresNetwork && quality.index >= 2;

  bool get isSelectable => !notInstalled;

  /// Friendly name. Android names look like `en-us-x-tpf-local`.
  String get displayName {
    final match = RegExp(
      r'^[a-z]{2,3}(?:-[a-z]{2,4})?-x-([a-z0-9]+)(?:-[a-z]+)*$',
      caseSensitive: false,
    ).firstMatch(name);
    if (match != null) {
      return '${locale.isEmpty ? '' : '$locale · '}${match.group(1)}';
    }
    return name;
  }

  SystemVoiceRef toRef() =>
      SystemVoiceRef(name: name, locale: locale, identifier: identifier);

  bool matches(SystemVoiceRef ref) {
    if (ref.identifier != null && identifier != null) {
      return ref.identifier == identifier;
    }
    return ref.name == name && (ref.locale == null || ref.locale == locale);
  }

  static const _noveltyNames = {
    'albert',
    'bad news',
    'bahh',
    'bells',
    'boing',
    'bubbles',
    'cellos',
    'deranged',
    'good news',
    'hysterical',
    'jester',
    'organ',
    'pipe organ',
    'superstar',
    'trinoids',
    'whisper',
    'wobble',
    'zarvox',
    'fred',
    'junior',
    'kathy',
    'ralph',
    'princess',
    'eddy',
    'flo',
    'grandma',
    'grandpa',
    'reed',
    'rocko',
    'sandy',
    'shelley',
  };
}
