import 'dart:async';
import 'dart:typed_data';

import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';

/// Photos in memory, and a camera that nobody uses. For tests and the browser.
class MockPhotosRepository implements PhotosRepository {
  final List<WorkPhoto> photos = <WorkPhoto>[];
  final StreamController<List<WorkPhoto>> _changes = StreamController<List<WorkPhoto>>.broadcast();

  @override
  Stream<List<WorkPhoto>> watchAll() async* {
    yield List<WorkPhoto>.of(photos);
    yield* _changes.stream;
  }

  @override
  Future<void> add({
    required String farmId,
    required String recordId,
    required Uint8List photo,
  }) async {
    photos.add(WorkPhoto(id: 'photo-${photos.length}', farmId: farmId, recordId: recordId));
    _changes.add(List<WorkPhoto>.of(photos));
  }

  @override
  Future<void> setProfile(Uint8List? photo) async {
    photos.removeWhere((WorkPhoto p) => p.recordId == profilePhoto);
    if (photo != null) {
      photos.add(WorkPhoto(id: 'face-${photo.length}', farmId: '', recordId: profilePhoto));
    }
    _changes.add(List<WorkPhoto>.of(photos));
  }
}

class NoCamera implements PhotoCamera {
  const NoCamera();

  @override
  Future<Uint8List?> take({bool self = false}) async => null;

  @override
  Future<Uint8List?> choose() async => null;
}
