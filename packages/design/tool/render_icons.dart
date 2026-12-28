// Draws every application's icons from the mark. After changing it, run from
// packages/design:
//   flutter test tool/render_icons.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_design/fonkhana_design.dart';

const apps = '../../apps';

/// The App Store refuses an icon that has an alpha channel, which is all that
/// the engine writes.
Uint8List pngWithoutAlpha(Uint8List rgba, int side) {
  final rows = BytesBuilder();
  for (var y = 0; y < side; y++) {
    rows.addByte(0);
    for (var i = y * side * 4; i < (y + 1) * side * 4; i += 4) {
      rows.add([rgba[i], rgba[i + 1], rgba[i + 2]]);
    }
  }
  int crc(List<int> bytes) {
    var c = 0xFFFFFFFF;
    for (final b in bytes) {
      c ^= b;
      for (var k = 0; k < 8; k++) {
        c = c.isOdd ? 0xEDB88320 ^ (c >> 1) : c >> 1;
      }
    }
    return c ^ 0xFFFFFFFF;
  }

  Uint8List word(int n) => (ByteData(4)..setUint32(0, n)).buffer.asUint8List();
  List<int> chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    return [...word(data.length), ...body, ...word(crc(body))];
  }

  return Uint8List.fromList([
    ...[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
    ...chunk('IHDR', [...word(side), ...word(side), 8, 2, 0, 0, 0]),
    ...chunk('IDAT', zlib.encode(rows.takeBytes())),
    ...chunk('IEND', const []),
  ]);
}

/// The mark takes [scale] of a picture [pixels] wide.
Future<Uint8List> draw(
  int pixels,
  MarkStyle style, {
  double corner = 116,
  bool ground = true,
  double scale = 1,
  bool opaque = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final side = pixels * scale;
  if (opaque) canvas.drawColor(style.ground, BlendMode.src);
  canvas
    ..translate((pixels - side) / 2, (pixels - side) / 2)
    // Its own layer, so that the badge can cut into the phone.
    ..saveLayer(null, Paint());
  FonkhanaMarkPainter(
    style,
    corner: corner,
    ground: ground,
  ).paint(canvas, Size.square(side));
  canvas.restore();
  final image = await recorder.endRecording().toImage(pixels, pixels);
  if (opaque) {
    final rgba = await image.toByteData();
    return pngWithoutAlpha(rgba!.buffer.asUint8List(), pixels);
  }
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void save(String path, List<int> bytes) => File(path)
  ..createSync(recursive: true)
  ..writeAsBytesSync(bytes);

/// A Windows icon holding one PNG for each size.
Uint8List ico(Map<int, Uint8List> pictures) {
  final head = ByteData(6 + 16 * pictures.length)
    ..setUint16(2, 1, Endian.little)
    ..setUint16(4, pictures.length, Endian.little);
  var at = 6, offset = head.lengthInBytes;
  for (final MapEntry(key: size, value: png) in pictures.entries) {
    head
      ..setUint8(at, size == 256 ? 0 : size)
      ..setUint8(at + 1, size == 256 ? 0 : size)
      ..setUint16(at + 4, 1, Endian.little)
      ..setUint16(at + 6, 32, Endian.little)
      ..setUint32(at + 8, png.length, Endian.little)
      ..setUint32(at + 12, offset, Endian.little);
    at += 16;
    offset += png.length;
  }
  return Uint8List.fromList([
    ...head.buffer.asUint8List(),
    for (final png in pictures.values) ...png,
  ]);
}

void main() {
  test('icons', () async {
    for (final (app, style) in [
      ('staff', MarkStyle.staff),
      ('owner', MarkStyle.owner),
      ('license', MarkStyle.license),
    ]) {
      final ios = Directory(
        '$apps/$app/ios/Runner/Assets.xcassets/AppIcon.appiconset',
      );
      for (final file in ios.listSync().whereType<File>()) {
        final name = RegExp(r'-([\d.]+)x[\d.]+@(\d)x\.png$')
            .firstMatch(file.path);
        if (name == null) continue;
        final pixels = (double.parse(name[1]!) * int.parse(name[2]!)).round();
        save(file.path, await draw(pixels, style, corner: 0, opaque: true));
      }
      final res = '$apps/$app/android/app/src/main/res';
      for (final (density, factor) in [
        ('mdpi', 1.0),
        ('hdpi', 1.5),
        ('xhdpi', 2.0),
        ('xxhdpi', 3.0),
        ('xxxhdpi', 4.0),
      ]) {
        save(
          '$res/mipmap-$density/ic_launcher.png',
          await draw((48 * factor).round(), style),
        );
        // The launcher cuts this one, so the mark stays inside its safe circle.
        save(
          '$res/mipmap-$density/ic_launcher_foreground.png',
          await draw((108 * factor).round(), style, ground: false, scale: .62),
        );
      }
      final hex = style.ground.toARGB32().toRadixString(16).toUpperCase();
      save(
        '$res/values/ic_launcher_background.xml',
        '''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#$hex</color>
</resources>
'''
            .codeUnits,
      );
      save(
        '$res/mipmap-anydpi-v26/ic_launcher.xml',
        '''
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'''
            .codeUnits,
      );
    }
    for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
      save(
        '$apps/desktop/macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_$size.png',
        await draw(size, MarkStyle.shop, scale: .82),
      );
    }
    save(
      '$apps/desktop/windows/runner/resources/app_icon.ico',
      ico({
        for (final size in [16, 24, 32, 48, 64, 128, 256])
          size: await draw(size, MarkStyle.shop),
      }),
    );
    for (final style in MarkStyle.values) {
      save('../../brand/icon-${style.name}.png', await draw(512, style));
      if (style == MarkStyle.shop) continue;
      for (final (store, size) in [('app-store', 1024), ('google-play', 512)]) {
        save(
          '../../brand/store/${style.name}-$store-$size.png',
          await draw(size, style, corner: 0, opaque: true),
        );
      }
    }
  });
}
