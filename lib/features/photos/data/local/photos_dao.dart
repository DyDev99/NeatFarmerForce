import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_table.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';

part 'photos_dao.g.dart';

@DriftAccessor(tables: <Type>[PhotoRows])
class PhotosDao extends DatabaseAccessor<AppDatabase> with _$PhotosDaoMixin {
  PhotosDao(super.db);

  Stream<List<PhotoRow>> watchAll() =>
      (select(photoRows)
            ..where(
              ($PhotoRowsTable t) =>
                  t.ownerId.equalsExp(db.settingsDao.ownerNow()) & t.deletedAt.isNull(),
            )
            ..orderBy(<OrderClauseGenerator<$PhotoRowsTable>>[
              ($PhotoRowsTable t) => OrderingTerm.asc(t.takenAt),
            ]))
          .watch();

  Future<void> add(PhotoRowsCompanion row) => transaction(() async {
    await into(photoRows).insert(
      row.copyWith(
        ownerId: Value<String>(await db.settingsDao.owner()),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
    await db.syncDao.enqueue(SyncEntity.photos, row.id.value);
  });

  /// Makes [id] the photo of the farmer, or nothing with null. Its row goes to
  /// the server inside the profile. Gives the photos that it replaces.
  Future<List<String>> setProfile(String? id, DateTime now) => transaction(() async {
    final String owner = await db.settingsDao.owner();
    final List<String> old = await keepOnlyProfile(owner, id, now);
    if (id != null) {
      await into(photoRows).insert(
        PhotoRowsCompanion.insert(
          id: id,
          ownerId: Value<String>(owner),
          farmId: '',
          recordId: profilePhoto,
          takenAt: now,
          updatedAt: Value<DateTime>(now),
        ),
      );
    }
    await db.syncDao.enqueue(SyncEntity.settings, SyncDao.profile);
    return old;
  });

  Future<PhotoRow?> profileOf(String owner) =>
      (select(photoRows)
            ..where(
              ($PhotoRowsTable t) =>
                  t.ownerId.equals(owner) & t.recordId.equals(profilePhoto) & t.deletedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  /// Hides every photo of the farmer but [id], and gives their ids.
  Future<List<String>> keepOnlyProfile(String owner, String? id, DateTime now) async {
    final List<PhotoRow> old =
        await (select(photoRows)..where(
              ($PhotoRowsTable t) =>
                  t.ownerId.equals(owner) &
                  t.recordId.equals(profilePhoto) &
                  t.deletedAt.isNull() &
                  t.id.equals(id ?? '').not(),
            ))
            .get();
    for (final PhotoRow p in old) {
      await change(
        p.id,
        PhotoRowsCompanion(deletedAt: Value<DateTime?>(now), onPhone: const Value<bool>(false)),
      );
    }
    return <String>[for (final PhotoRow p in old) p.id];
  }

  /// The server says that [id] is the photo of the farmer. Empty: there is none.
  Future<void> applyProfile(String owner, String id) async {
    final DateTime now = DateTime.now();
    await keepOnlyProfile(owner, id, now);
    if (id.isEmpty) {
      return;
    }
    await into(photoRows).insert(
      PhotoRowsCompanion.insert(
        id: id,
        ownerId: Value<String>(owner),
        farmId: '',
        recordId: profilePhoto,
        takenAt: now,
        // From another phone: the picture comes later, in its own turn.
        onPhone: const Value<bool>(false),
        uploaded: const Value<bool>(true),
        updatedAt: Value<DateTime>(now),
        syncStatus: const Value<SyncStatus>(SyncStatus.synced),
      ),
      onConflict: DoUpdate<$PhotoRowsTable, PhotoRow>(
        (_) => const PhotoRowsCompanion(
          deletedAt: Value<DateTime?>(null),
          syncStatus: Value<SyncStatus>(SyncStatus.synced),
        ),
        where: ($PhotoRowsTable old) =>
            old.ownerId.equals(owner) & old.recordId.equals(profilePhoto),
      ),
    );
  }

  /// The next picture to send. Its row has to be on the server already.
  Future<PhotoRow?> nextUpload(String owner, DateTime now) =>
      (select(photoRows)
            ..where(
              ($PhotoRowsTable t) =>
                  t.ownerId.equals(owner) &
                  t.deletedAt.isNull() &
                  t.onPhone.equals(true) &
                  t.uploaded.equals(false) &
                  t.syncStatus.equalsValue(SyncStatus.synced) &
                  (t.nextTryAt.isNull() | t.nextTryAt.isSmallerOrEqualValue(now)),
            )
            ..orderBy(<OrderClauseGenerator<$PhotoRowsTable>>[
              ($PhotoRowsTable t) => OrderingTerm.asc(t.takenAt),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// Pictures that another phone took.
  Future<PhotoRow?> nextDownload(String owner, DateTime now) =>
      (select(photoRows)
            ..where(
              ($PhotoRowsTable t) =>
                  t.ownerId.equals(owner) &
                  t.deletedAt.isNull() &
                  t.onPhone.equals(false) &
                  (t.nextTryAt.isNull() | t.nextTryAt.isSmallerOrEqualValue(now)),
            )
            ..orderBy(<OrderClauseGenerator<$PhotoRowsTable>>[
              ($PhotoRowsTable t) => OrderingTerm.desc(t.takenAt),
            ])
            ..limit(1))
          .getSingleOrNull();

  Future<void> change(String id, PhotoRowsCompanion values) =>
      (update(photoRows)..where(($PhotoRowsTable t) => t.id.equals(id))).write(values);

  Stream<int> watchNotUploaded() {
    final Expression<int> count = photoRows.id.count();
    return (selectOnly(photoRows)
          ..addColumns(<Expression<Object>>[count])
          ..where(
            photoRows.ownerId.equalsExp(db.settingsDao.ownerNow()) &
                photoRows.deletedAt.isNull() &
                photoRows.onPhone.equals(true) &
                photoRows.uploaded.equals(false),
          ))
        .map((TypedResult r) => r.read(count) ?? 0)
        .watchSingle();
  }
}
