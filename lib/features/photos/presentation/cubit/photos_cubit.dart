import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';

/// How changing the photo of the farmer ended.
enum PhotoResult { saved, closed, noCamera, failed }

/// All photos, by record. The photo of the farmer is under [profilePhoto].
class PhotosCubit extends Cubit<Map<String, List<WorkPhoto>>> {
  PhotosCubit(this._repository, this._camera) : super(const <String, List<WorkPhoto>>{});

  final PhotosRepository _repository;
  final PhotoCamera _camera;
  StreamSubscription<List<WorkPhoto>>? _subscription;

  Future<void> start() async {
    await _subscription?.cancel();
    _subscription = _repository.watchAll().listen((List<WorkPhoto> all) {
      final Map<String, List<WorkPhoto>> byRecord = <String, List<WorkPhoto>>{};
      for (final WorkPhoto p in all) {
        (byRecord[p.recordId] ??= <WorkPhoto>[]).add(p);
      }
      emit(byRecord);
    }, onError: (Object _) {});
  }

  /// Keeps a new photo of the farmer on the phone. Needs no internet.
  Future<PhotoResult> changeProfile({required bool camera}) async {
    final Uint8List? photo;
    try {
      photo = camera ? await _camera.take(self: true) : await _camera.choose();
    } on Object {
      return camera ? PhotoResult.noCamera : PhotoResult.failed;
    }
    return photo == null ? PhotoResult.closed : _setProfile(photo);
  }

  Future<PhotoResult> removeProfile() => _setProfile(null);

  Future<PhotoResult> _setProfile(Uint8List? photo) async {
    try {
      await _repository.setProfile(photo);
      return PhotoResult.saved;
    } on Object {
      return PhotoResult.failed;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
