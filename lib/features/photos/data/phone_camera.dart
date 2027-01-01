import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'package:nff_farmer_app/features/photos/data/small_photo.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';

class PhoneCamera implements PhotoCamera {
  const PhoneCamera();

  @override
  Future<Uint8List?> take({bool self = false}) =>
      _pick(ImageSource.camera, self ? CameraDevice.front : CameraDevice.rear);

  @override
  Future<Uint8List?> choose() => _pick(ImageSource.gallery, CameraDevice.rear);

  Future<Uint8List?> _pick(ImageSource from, CameraDevice side) async =>
      (await ImagePicker().pickImage(
        source: from,
        preferredCameraDevice: side,
        maxWidth: photoSide.toDouble(),
        maxHeight: photoSide.toDouble(),
        imageQuality: 85,
        requestFullMetadata: false,
      ))?.readAsBytes();
}
