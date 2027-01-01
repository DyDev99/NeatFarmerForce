import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_dao.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/photos/data/small_photo.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';

class LocalPhotosRepository implements PhotosRepository {
  const LocalPhotosRepository(this._dao, this._files);

  final PhotosDao _dao;
  final PhotoFiles _files;

  @override
  Stream<List<WorkPhoto>> watchAll() => _dao.watchAll().asyncMap(
    (List<PhotoRow> rows) async => <WorkPhoto>[
      for (final PhotoRow r in rows)
        WorkPhoto(
          id: r.id,
          farmId: r.farmId,
          recordId: r.recordId,
          path: r.onPhone ? await _path(r.id) : null,
        ),
    ],
  );

  Future<String?> _path(String id) async {
    final File file = await _files.file(id);
    return file.existsSync() ? file.path : null;
  }

  @override
  Future<void> add({
    required String farmId,
    required String recordId,
    required Uint8List photo,
  }) async {
    final String id = newId();
    // First the file: a row without its picture would be a broken promise.
    await _files.write(id, await compute(smallPhoto, photo));
    await _dao.add(
      PhotoRowsCompanion.insert(
        id: id,
        farmId: farmId,
        recordId: recordId,
        takenAt: AppClock.now(),
      ),
    );
  }

  @override
  Future<void> setProfile(Uint8List? photo) async {
    String? id;
    if (photo != null) {
      id = newId();
      await _files.write(id, await compute(smallFace, photo));
    }
    for (final String old in await _dao.setProfile(id, AppClock.now())) {
      await _files.remove(old);
    }
  }
}
