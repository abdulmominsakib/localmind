import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/utils/image_upload_utils.dart';

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF336699), ui.BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

Future<(int, int)> _size(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  final size = (image.width, image.height);
  image.dispose();
  codec.dispose();
  return size;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('img_cap_'));
  tearDown(() async => dir.delete(recursive: true));

  Future<File> write(Uint8List bytes) =>
      File('${dir.path}/image.png').writeAsBytes(bytes);

  test('downsizes a large image keeping its aspect ratio', () async {
    for (final (width, height, expected) in [
      (2048, 1536, (1024, 768)),
      (1000, 4000, (256, 1024)),
    ]) {
      final file = await write(await _png(width, height));
      final result = await ImageUploadUtils.prepareOnDeviceImageBytes(file);
      expect(await _size(result), expected);
    }
  });

  test('leaves an image within the cap byte-identical', () async {
    final original = await _png(1024, 600);
    final file = await write(original);
    final result = await ImageUploadUtils.prepareOnDeviceImageBytes(
      file,
      compressionEnabled: true,
    );
    expect(result, original);
  });

  test('compression does not enlarge a small heavy image', () async {
    final random = math.Random(1);
    final pixels = Uint8List.fromList(
      List.generate(
        600 * 600 * 4,
        (i) => i % 4 == 3 ? 255 : random.nextInt(256),
      ),
    );
    final decoded = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      600,
      600,
      ui.PixelFormat.rgba8888,
      decoded.complete,
    );
    final image = await decoded.future;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final original = data!.buffer.asUint8List();
    expect(original.length, greaterThan(ImageUploadUtils.maxPayloadBytes));

    final result = await ImageUploadUtils.prepareOnDeviceImageBytes(
      await write(original),
      compressionEnabled: true,
    );
    final (width, height) = await _size(result);
    expect(width, lessThanOrEqualTo(600));
    expect(height, lessThanOrEqualTo(600));
  });

  test('throws for bytes that are not an image', () async {
    final file = await write(Uint8List.fromList([1, 2, 3]));
    await expectLater(
      ImageUploadUtils.prepareOnDeviceImageBytes(file),
      throwsA(anything),
    );
  });
}
