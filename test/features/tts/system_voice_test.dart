import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:localmind/features/tts/data/system_voice.dart';
import 'package:localmind/features/tts/data/system_voice_catalog.dart';

SystemVoice v(
  String name,
  String locale, {
  SystemVoiceQuality quality = SystemVoiceQuality.normal,
  bool network = false,
  bool notInstalled = false,
  String? identifier,
}) => SystemVoice(
  name: name,
  locale: locale,
  quality: quality,
  requiresNetwork: network,
  notInstalled: notInstalled,
  identifier: identifier,
);

void main() {
  group('parsing', () {
    test('iOS map shape', () {
      final voice = SystemVoice.tryParse({
        'name': 'Samantha',
        'locale': 'en-US',
        'quality': 'enhanced',
        'gender': 'female',
        'identifier': 'com.apple.voice.enhanced.en-US.Samantha',
      })!;
      expect(voice.quality, SystemVoiceQuality.enhanced);
      expect(voice.gender, 'female');
      expect(voice.identifier, contains('Samantha'));
      expect(voice.language, 'en');
      expect(voice.isNovelty, isFalse);
    });

    test('iOS quality strings map to tiers', () {
      expect(SystemVoiceQuality.parse('default'), SystemVoiceQuality.normal);
      expect(SystemVoiceQuality.parse('enhanced'), SystemVoiceQuality.enhanced);
      expect(SystemVoiceQuality.parse('premium'), SystemVoiceQuality.premium);
    });

    test('Android map shape', () {
      final voice = SystemVoice.tryParse({
        'name': 'en-us-x-tpf-local',
        'locale': 'en-US',
        'quality': 'very high',
        'latency': 'normal',
        'network_required': '0',
        'features': 'networkTimeoutMs\tretryCount',
      })!;
      expect(voice.quality, SystemVoiceQuality.enhanced);
      expect(voice.requiresNetwork, isFalse);
      expect(voice.notInstalled, isFalse);
      expect(voice.displayName, 'en-US · tpf');
    });

    test('Android network and notInstalled flags', () {
      final voice = SystemVoice.tryParse({
        'name': 'en-gb-x-gba-network',
        'locale': 'en-GB',
        'quality': 'high',
        'network_required': '1',
        'features': 'notInstalled\tnetworkTimeoutMs',
      })!;
      expect(voice.requiresNetwork, isTrue);
      expect(voice.notInstalled, isTrue);
      expect(voice.isSelectable, isFalse);
    });

    test('Android quality strings', () {
      expect(
        SystemVoiceQuality.parse('very high'),
        SystemVoiceQuality.enhanced,
      );
      expect(SystemVoiceQuality.parse('high'), SystemVoiceQuality.high);
      expect(SystemVoiceQuality.parse('normal'), SystemVoiceQuality.normal);
      expect(SystemVoiceQuality.parse('low'), SystemVoiceQuality.low);
      expect(SystemVoiceQuality.parse('very low'), SystemVoiceQuality.low);
      expect(SystemVoiceQuality.parse('unknown'), SystemVoiceQuality.normal);
    });

    test('garbage is skipped or defaulted', () {
      expect(SystemVoice.tryParse(null), isNull);
      expect(SystemVoice.tryParse('x'), isNull);
      expect(SystemVoice.tryParse({'locale': 'en'}), isNull);
      expect(SystemVoice.tryParse({'name': '  '}), isNull);
      final lenient = SystemVoice.tryParse({
        'name': 'X',
        'locale': 5,
        'quality': 7,
        'features': 3,
        'gender': 'robot',
      })!;
      expect(lenient.locale, '');
      expect(lenient.quality, SystemVoiceQuality.normal);
      expect(lenient.notInstalled, isFalse);
      expect(lenient.gender, isNull);
      expect(SystemVoice.parseList('nope'), isEmpty);
      expect(SystemVoice.parseList(null), isEmpty);
    });

    test('parseList drops garbage entries and duplicates', () {
      final list = SystemVoice.parseList([
        {'name': 'A', 'locale': 'en-US'},
        {'name': 'A', 'locale': 'en-US'},
        42,
        {'name': 'A', 'locale': 'en-GB'},
      ]);
      expect(list.map((e) => e.locale), ['en-US', 'en-GB']);
    });

    test('novelty detection', () {
      expect(v('Bells', 'en-US').isNovelty, isTrue);
      expect(
        v(
          'Whatever',
          'en-US',
          identifier: 'com.apple.speech.synthesis.voice.BadNews',
        ).isNovelty,
        isTrue,
      );
      expect(v('Samantha', 'en-US').isNovelty, isFalse);
    });
  });

  group('ranking and filtering', () {
    final voices = [
      v('Zed', 'en-US'),
      v('Anna', 'en-US', quality: SystemVoiceQuality.premium),
      v('Bob', 'en-US', quality: SystemVoiceQuality.enhanced),
      v('Net', 'en-US', quality: SystemVoiceQuality.enhanced, network: true),
      v('Bells', 'en-US', quality: SystemVoiceQuality.premium),
      v('Hans', 'de-DE', quality: SystemVoiceQuality.enhanced),
      v('Gone', 'en-US', notInstalled: true, quality: SystemVoiceQuality.high),
      v('Low', 'en-US', quality: SystemVoiceQuality.low),
    ];

    test('orders by tier, offline first, novelty last, name', () {
      final ranked = SystemVoiceCatalog.rank(voices);
      expect(ranked.map((e) => e.name).take(6), [
        'Anna',
        'Bob',
        'Hans',
        'Net',
        'Gone',
        'Zed',
      ]);
      expect(ranked.last.name, 'Bells');
    });

    test('forLanguage filters by language and hides notInstalled', () {
      final en = SystemVoiceCatalog.forLanguage(voices, appLanguage: 'en');
      expect(en.every((e) => e.language == 'en'), isTrue);
      expect(en.any((e) => e.name == 'Gone'), isFalse);
      expect(en.first.name, 'Anna');
    });

    test('falls back to device language then to everything', () {
      final de = SystemVoiceCatalog.forLanguage(
        voices,
        appLanguage: 'bn',
        deviceLanguage: 'de',
      );
      expect(de.map((e) => e.name), ['Hans']);
      final all = SystemVoiceCatalog.forLanguage(voices, appLanguage: 'bn');
      expect(all.length, voices.length - 1);
    });

    test('remaining lists the rest', () {
      final shown = SystemVoiceCatalog.forLanguage(voices, appLanguage: 'de');
      final rest = SystemVoiceCatalog.remaining(voices, shown);
      expect(rest.any((e) => e.name == 'Hans'), isFalse);
      expect(rest.any((e) => e.name == 'Anna'), isTrue);
    });

    test('needsBetterVoices', () {
      expect(SystemVoiceCatalog.needsBetterVoices([v('A', 'en')]), isTrue);
      expect(
        SystemVoiceCatalog.needsBetterVoices([
          v('A', 'en', quality: SystemVoiceQuality.enhanced, network: true),
        ]),
        isTrue,
      );
      expect(
        SystemVoiceCatalog.needsBetterVoices([
          v('A', 'en', quality: SystemVoiceQuality.high),
        ]),
        isFalse,
      );
    });
  });

  group('saved voice', () {
    test('ref round-trips and tolerates garbage', () {
      const ref = SystemVoiceRef(
        name: 'Samantha',
        locale: 'en-US',
        identifier: 'id.1',
      );
      expect(SystemVoiceRef.decode(ref.encode()), ref);
      expect(SystemVoiceRef.decode(null), isNull);
      expect(SystemVoiceRef.decode('not json'), isNull);
      expect(SystemVoiceRef.decode('[1]'), isNull);
      expect(SystemVoiceRef.decode('{"name":""}'), isNull);
    });

    test('resolve finds by identifier or name+locale, not missing', () {
      final list = [
        v('A', 'en-US', identifier: 'id.a'),
        v('B', 'en-US', notInstalled: true),
      ];
      expect(
        SystemVoiceCatalog.resolve(
          list,
          const SystemVoiceRef(name: 'x', identifier: 'id.a'),
        )?.name,
        'A',
      );
      expect(
        SystemVoiceCatalog.resolve(
          list,
          const SystemVoiceRef(name: 'B', locale: 'en-US'),
        ),
        isNull,
      );
      expect(
        SystemVoiceCatalog.resolve(
          list,
          const SystemVoiceRef(name: 'Nope', locale: 'en-US'),
        ),
        isNull,
      );
      expect(SystemVoiceCatalog.resolve(list, null), isNull);
    });
  });

  group('SystemVoiceApplier', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('flutter_tts');
    final calls = <MethodCall>[];
    Object? setVoiceResult;

    setUp(() {
      calls.clear();
      setVoiceResult = 1;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method == 'setVoice') {
              if (setVoiceResult is Exception) throw setVoiceResult!;
              return setVoiceResult;
            }
            return 1;
          });
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('sets the saved voice', () async {
      await SystemVoiceApplier().apply(
        FlutterTts(),
        const SystemVoiceRef(name: 'A', locale: 'en-US', identifier: 'id'),
      );
      expect(calls.single.method, 'setVoice');
      expect(calls.single.arguments, {
        'name': 'A',
        'locale': 'en-US',
        'identifier': 'id',
      });
    });

    test('null voice does nothing if none was applied', () async {
      await SystemVoiceApplier().apply(FlutterTts(), null);
      expect(calls, isEmpty);
    });

    test('missing voice falls back to default after one was applied', () async {
      final applier = SystemVoiceApplier();
      final tts = FlutterTts();
      await applier.apply(tts, const SystemVoiceRef(name: 'A'));
      setVoiceResult = 0;
      await applier.apply(tts, const SystemVoiceRef(name: 'Gone'));
      expect(calls.map((c) => c.method), [
        'setVoice',
        'setVoice',
        'clearVoice',
      ]);
    });

    test('platform errors are swallowed', () async {
      setVoiceResult = PlatformException(code: 'x');
      await SystemVoiceApplier().apply(
        FlutterTts(),
        const SystemVoiceRef(name: 'A'),
      );
    });
  });
}
