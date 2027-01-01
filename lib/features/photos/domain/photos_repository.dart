import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A photo of farm work.
class WorkPhoto extends Equatable {
  const WorkPhoto({required this.id, required this.farmId, required this.recordId, this.path});

  final String id;
  final String farmId;
  final String recordId;

  /// The file on this phone. Null while it is still on another phone.
  final String? path;

  @override
  List<Object?> get props => <Object?>[id, farmId, recordId, path];
}

/// Stands where a photo of work has its record: this one shows the farmer.
const String profilePhoto = 'profile';

abstract interface class PhotosRepository {
  /// Oldest first. Emits again after every change.
  Stream<List<WorkPhoto>> watchAll();

  /// Keeps a small copy on the phone. It is sent later.
  Future<void> add({required String farmId, required String recordId, required Uint8List photo});

  /// Replaces the photo of the farmer, or takes it away with null. It is sent
  /// later.
  Future<void> setProfile(Uint8List? photo);
}

/// Opens the camera. Needs no internet.
abstract interface class PhotoCamera {
  /// Null when the farmer closes the camera. [self] starts with the camera on
  /// the side of the screen.
  Future<Uint8List?> take({bool self = false});

  /// A picture that is on the phone already. Null when none was chosen.
  Future<Uint8List?> choose();
}
