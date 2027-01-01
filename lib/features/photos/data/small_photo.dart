import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Longest side and size of a photo that is sent.
const int photoSide = 1280;
const int photoBytes = 200 * 1024;

/// Side of the square photo of the farmer.
const int faceSide = 512;

/// Makes a JPEG of at most [photoSide] pixels and about [photoBytes]. Leaves
/// out what the camera wrote into the file, such as the place. Takes a
/// moment, so run it beside the pages with `compute`.
Uint8List smallPhoto(Uint8List photo) {
  img.Image picture = _upright(photo);
  if (picture.width > photoSide || picture.height > photoSide) {
    picture = picture.width >= picture.height
        ? img.copyResize(picture, width: photoSide, interpolation: img.Interpolation.average)
        : img.copyResize(picture, height: photoSide, interpolation: img.Interpolation.average);
  }
  return _jpeg(picture);
}

/// The same for the photo of the farmer: the square in the middle.
Uint8List smallFace(Uint8List photo) {
  final img.Image picture = _upright(photo);
  final int side = picture.width < picture.height ? picture.width : picture.height;
  return _jpeg(
    img.copyResizeCropSquare(
      picture,
      size: side > faceSide ? faceSide : side,
      interpolation: img.Interpolation.average,
    ),
  );
}

img.Image _upright(Uint8List photo) {
  final img.Image? read = img.decodeImage(photo);
  if (read == null) {
    throw const FormatException('Not a picture');
  }
  return img.bakeOrientation(read);
}

Uint8List _jpeg(img.Image picture) {
  picture.exif = img.ExifData();
  Uint8List small = img.encodeJpg(picture, quality: 80);
  for (final int quality in const <int>[65, 50, 38, 28]) {
    if (small.length <= photoBytes) {
      break;
    }
    small = img.encodeJpg(picture, quality: quality);
  }
  return small;
}
