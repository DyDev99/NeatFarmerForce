import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:nff_farmer_app/features/photos/data/small_photo.dart';

/// A busy picture, which is hard to make small.
img.Image _busy(int width, int height) {
  final math.Random random = math.Random(1);
  final img.Image picture = img.Image(width: width, height: height);
  for (final img.Pixel p in picture) {
    p.setRgb((p.x ~/ 8 * 7 + random.nextInt(40)) % 256, (p.y ~/ 6 * 5) % 256, random.nextInt(90));
  }
  return picture;
}

void main() {
  test('a big photo becomes at most 1280 px and about 200 KB, upright or not', () {
    for (final (int w, int h) in const <(int, int)>[(2400, 1800), (1500, 2000)]) {
      final Uint8List small = smallPhoto(img.encodeJpg(_busy(w, h)));
      final img.Image read = img.decodeJpg(small)!;
      expect(math.max(read.width, read.height), photoSide);
      expect(read.width > read.height, w > h);
      expect(small.length, lessThanOrEqualTo(photoBytes));
    }
  });

  test('a small photo keeps its size, and the place of the camera is left out', () {
    final img.Image picture = _busy(300, 200);
    picture.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(13, 1);
    final img.Image read = img.decodeJpg(smallPhoto(img.encodeJpg(picture)))!;
    expect((read.width, read.height), (300, 200));
    expect(read.exif.gpsIfd.isEmpty, isTrue);
  });

  test('the photo of the farmer is a small square without a place', () {
    for (final (int w, int h, int side) in const <(int, int, int)>[
      (1280, 960, faceSide),
      (600, 1000, faceSide),
      (300, 200, 200),
    ]) {
      final img.Image picture = _busy(w, h);
      picture.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(13, 1);
      final Uint8List small = smallFace(img.encodeJpg(picture));
      final img.Image read = img.decodeJpg(small)!;
      expect((read.width, read.height), (side, side));
      expect(read.exif.gpsIfd.isEmpty, isTrue);
      expect(small.length, lessThanOrEqualTo(photoBytes));
    }
  });

  test('a file that is no picture is refused', () {
    expect(() => smallPhoto(Uint8List.fromList(<int>[1, 2, 3])), throwsA(anything));
    expect(() => smallFace(Uint8List.fromList(<int>[1, 2, 3])), throwsA(anything));
  });
}
