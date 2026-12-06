import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/services/share_service.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory temp;
  late List<MethodCall> shares;
  String? sharedFileContent;

  Future<String> captureShare(MethodCall call) async {
    shares.add(call);
    final paths = call.arguments['paths'] as List?;
    if (paths != null) {
      sharedFileContent = await File(paths.single as String).readAsString();
    }
    return 'share-target';
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('localmind-share-test-');
    shares = [];
    sharedFileContent = null;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(pathChannel, (call) async {
      expect(call.method, 'getTemporaryDirectory');
      return temp.path;
    });
    messenger.setMockMethodCallHandler(shareChannel, captureShare);
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(shareChannel, null);
    messenger.setMockMethodCallHandler(pathChannel, null);
    await temp.delete(recursive: true);
  });

  test('short Android text stays inline', () async {
    await ShareService.shareText('Hello', subject: 'LocalMind');

    final share = shares.single;
    expect(share.method, 'share');
    expect(share.arguments, {'text': 'Hello', 'subject': 'LocalMind'});
  });

  test('large Android JSON export shares the intact file by path', () async {
    final content = jsonEncode({'message': 'Québec 💬 ' * 120000});

    await ShareService.shareText(
      content,
      subject: 'Conversation export',
      format: ShareTextFormat.json,
    );

    final share = shares.single;
    expect(share.arguments['text'], isNull);
    expect(share.arguments['subject'], 'Conversation export');
    expect(share.arguments['mimeTypes'], ['application/json']);
    final path = (share.arguments['paths'] as List).single as String;
    expect(path, endsWith('/localmind-export.json'));
    expect(sharedFileContent, content);
    expect(await File(path).exists(), isFalse);
  });

  test('Android retries a Binder size failure with an attachment', () async {
    messenger.setMockMethodCallHandler(shareChannel, (call) async {
      final result = await captureShare(call);
      if (call.arguments['text'] != null) {
        throw PlatformException(
          code: 'Share failed',
          details: 'Caused by: android.os.TransactionTooLargeException',
        );
      }
      return result;
    });

    const text = '# Chat\n\nHello';
    await ShareService.shareText(text, format: ShareTextFormat.markdown);

    expect(shares, hasLength(2));
    expect(shares.first.arguments['text'], text);
    final attachment = shares.last.arguments;
    expect(attachment['text'], isNull);
    expect(attachment['mimeTypes'], ['text/markdown']);
    final path = (attachment['paths'] as List).single as String;
    expect(path, endsWith('/localmind-export.md'));
    expect(sharedFileContent, text);
  });

  test('large iOS text stays inline', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final content = 'Message ' * 20000;

    await ShareService.shareText(content);

    expect(shares.single.arguments, {'text': content});
  });
}
