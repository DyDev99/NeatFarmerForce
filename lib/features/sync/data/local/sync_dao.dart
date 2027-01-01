import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/account/data/local/accounts_table.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_table.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_notes_table.dart';

part 'sync_dao.g.dart';

typedef JsonRow = Map<String, Object?>;

/// The outbox of the person who uses the app now. [waiting] counts farms,
/// records and jobs, not every change of them.
typedef OutboxCount = ({String owner, int lastId, int waiting, bool failed});

/// The outbox, and the two ways between a row here and a row on the server.
@DriftAccessor(
  tables: <Type>[
    OutboxRows,
    AccountRows,
    SettingsRows,
    FarmRows,
    BorderPointRows,
    RecordRows,
    JobRows,
    PhotoRows,
    SyncNotes,
  ],
)
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  /// The two rows of [SyncEntity.settings].
  static const String appSettings = 'app';
  static const String profile = 'profile';

  /// Settings that follow the farmer to another phone.
  static const Set<String> settingNames = <String>{
    'look',
    'letterSize',
    'language',
    'voice',
    'reminderTime',
    'reminders',
    'photosOnWifiOnly',
  };

  // ------------------------------------------------------------- the outbox

  /// Writes down that a row changed. Call it in the transaction of the change.
  Future<void> enqueue(
    SyncEntity entity,
    String entityId, {
    SyncAction action = SyncAction.save,
    String? owner,
  }) async {
    final String of = owner ?? await db.settingsDao.owner();
    await into(outboxRows).insert(
      OutboxRowsCompanion.insert(
        ownerId: Value<String>(of),
        entity: entity,
        entityId: entityId,
        action: action,
        payload: jsonEncode(
          action == SyncAction.remove
              ? const <String, Object?>{}
              : await _snapshot(entity, entityId, of),
        ),
        createdAt: DateTime.now(),
      ),
    );
  }

  /// The oldest changes that may be sent now. A change waits behind an earlier
  /// one of the same row or of its farm.
  Future<List<OutboxRow>> due(String owner, DateTime now, {required int limit}) async {
    final List<OutboxRow> all =
        await (select(outboxRows)
              ..where(($OutboxRowsTable t) => t.ownerId.equals(owner))
              ..orderBy(<OrderClauseGenerator<$OutboxRowsTable>>[
                ($OutboxRowsTable t) => OrderingTerm.asc(t.id),
              ])
              ..limit(500))
            .get();
    final Set<String> blocked = <String>{};
    final List<OutboxRow> ready = <OutboxRow>[];
    for (final OutboxRow row in all) {
      final Object? farmId = (jsonDecode(row.payload) as JsonRow)['farm_id'];
      final String key = '${row.entity.name}/${row.entityId}';
      final bool waits = row.nextTryAt != null && row.nextTryAt!.isAfter(now);
      if (waits || blocked.contains(key) || blocked.contains('farms/$farmId')) {
        blocked.add(key);
      } else {
        ready.add(row);
        if (ready.length == limit) {
          break;
        }
      }
    }
    return ready;
  }

  /// When the next waiting change may be tried. Null without one.
  Future<DateTime?> nextTry(String owner) async {
    final Expression<DateTime> first = outboxRows.nextTryAt.min();
    return (selectOnly(outboxRows)
          ..addColumns(<Expression<Object>>[first])
          ..where(outboxRows.ownerId.equals(owner)))
        .map((TypedResult r) => r.read(first))
        .getSingle();
  }

  Future<void> forget(SyncEntity entity, Iterable<String> ids) => (delete(
    outboxRows,
  )..where(($OutboxRowsTable t) => t.entity.equalsValue(entity) & t.entityId.isIn(ids))).go();

  Future<void> retryNow(String owner) async {
    await (update(outboxRows)..where(($OutboxRowsTable t) => t.ownerId.equals(owner))).write(
      const OutboxRowsCompanion(nextTryAt: Value<DateTime?>(null)),
    );
    await (update(photoRows)..where(($PhotoRowsTable t) => t.ownerId.equals(owner))).write(
      const PhotoRowsCompanion(nextTryAt: Value<DateTime?>(null)),
    );
  }

  Future<void> putOff(OutboxRow row, {required DateTime until, required String error}) =>
      transaction(() async {
        await (update(outboxRows)..where(($OutboxRowsTable t) => t.id.equals(row.id))).write(
          OutboxRowsCompanion(
            tries: Value<int>(row.tries + 1),
            nextTryAt: Value<DateTime?>(until),
            lastError: Value<String?>(error),
          ),
        );
        await _mark(row.entity, row.entityId, SyncStatus.failed);
      });

  /// The server has [row]. [result] is how the row looks there now.
  Future<void> confirm(OutboxRow row, JsonRow? result) => transaction(() async {
    await (delete(outboxRows)..where(($OutboxRowsTable t) => t.id.equals(row.id))).go();
    if (await _isWaiting(row.ownerId, row.entity, row.entityId)) {
      return;
    }
    if (result == null) {
      await _mark(row.entity, row.entityId, SyncStatus.synced);
    } else {
      await apply(row.ownerId, row.entity, result);
    }
  });

  /// Photos are counted by their pictures, and settings are not worth a word.
  Stream<OutboxCount> watchWaiting() =>
      customSelect(
        'SELECT o.owner AS owner, COALESCE(MAX(b.id), 0) AS last, '
        "COUNT(DISTINCT CASE WHEN b.entity NOT IN ('settings', 'photos') "
        "THEN b.entity || '/' || b.entity_id END) AS waiting, COALESCE(MAX(b.tries), 0) AS tries "
        'FROM (SELECT COALESCE((SELECT value FROM settings_rows '
        "WHERE name = 'owner.current'), '$guestOwner') AS owner) o "
        'LEFT JOIN outbox_rows b ON b.owner_id = o.owner',
        readsFrom: <ResultSetImplementation<Table, Object?>>{outboxRows, settingsRows},
      ).watchSingle().map(
        (QueryRow r) => (
          owner: r.read<String>('owner'),
          lastId: r.read<int>('last'),
          waiting: r.read<int>('waiting'),
          failed: r.read<int>('tries') > 0,
        ),
      );

  Future<bool> _isWaiting(String owner, SyncEntity entity, String id) async =>
      (await (select(outboxRows)
                ..where(
                  ($OutboxRowsTable t) =>
                      t.ownerId.equals(owner) &
                      t.entity.equalsValue(entity) &
                      t.entityId.equals(id),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<void> _mark(SyncEntity entity, String id, SyncStatus status) async {
    final Value<SyncStatus> value = Value<SyncStatus>(status);
    switch (entity) {
      case SyncEntity.settings:
        return;
      case SyncEntity.farms:
        await (update(farmRows)..where(($FarmRowsTable t) => t.id.equals(id))).write(
          FarmRowsCompanion(syncStatus: value),
        );
      case SyncEntity.records:
        await (update(recordRows)..where(($RecordRowsTable t) => t.id.equals(id))).write(
          RecordRowsCompanion(syncStatus: value),
        );
      case SyncEntity.jobs:
        await (update(
          jobRows,
        )..where(($JobRowsTable t) => t.id.equals(id))).write(JobRowsCompanion(syncStatus: value));
      case SyncEntity.photos:
        await (update(photoRows)..where(($PhotoRowsTable t) => t.id.equals(id))).write(
          PhotoRowsCompanion(syncStatus: value),
        );
    }
  }

  // --------------------------------------------------- from phone to server

  static String _time(DateTime t) => t.toUtc().toIso8601String();

  Future<JsonRow> _snapshot(SyncEntity entity, String id, String owner) async {
    switch (entity) {
      case SyncEntity.settings:
        return <String, Object?>{'data': await _settingsData(id, owner)};
      case SyncEntity.farms:
        final FarmRow f = await (select(
          farmRows,
        )..where(($FarmRowsTable t) => t.id.equals(id))).getSingle();
        final List<BorderPointRow> corners =
            await (select(borderPointRows)
                  ..where(($BorderPointRowsTable t) => t.farmId.equals(id))
                  ..orderBy(<OrderClauseGenerator<$BorderPointRowsTable>>[
                    ($BorderPointRowsTable t) => OrderingTerm.asc(t.position),
                  ]))
                .get();
        return <String, Object?>{
          'name': f.name,
          'crop': f.crop.name,
          'land': f.land.name,
          'hectares': f.hectares,
          'planted_on': f.plantedOn == null ? null : _time(f.plantedOn!),
          'plants': f.plants,
          'plants_with_fruit': f.plantsWithFruit,
          'status': f.status.name,
          'added_at': _time(f.addedAt),
          'latitude': f.latitude,
          'longitude': f.longitude,
          'border': <List<double>>[
            for (final BorderPointRow p in corners) <double>[p.y, p.x],
          ],
        };
      case SyncEntity.records:
        final RecordRow r = await (select(
          recordRows,
        )..where(($RecordRowsTable t) => t.id.equals(id))).getSingle();
        return <String, Object?>{
          'farm_id': r.farmId,
          'kind': r.kind.name,
          'amount': r.amount,
          'at': _time(r.at),
          'cost': r.cost,
          'income': r.income,
          'title': r.title,
        };
      case SyncEntity.jobs:
        final JobRow j = await (select(
          jobRows,
        )..where(($JobRowsTable t) => t.id.equals(id))).getSingle();
        return <String, Object?>{
          'farm_id': j.farmId,
          'need': j.need?.name,
          'title': j.title,
          'day': _time(j.day),
          'done': j.done,
        };
      case SyncEntity.photos:
        final PhotoRow p = await (select(
          photoRows,
        )..where(($PhotoRowsTable t) => t.id.equals(id))).getSingle();
        return <String, Object?>{
          'farm_id': p.farmId,
          'record_id': p.recordId,
          'taken_at': _time(p.takenAt),
        };
    }
  }

  Future<JsonRow> _settingsData(String id, String owner) async {
    if (id == appSettings) {
      final Map<String, String> all = await db.settingsDao.readAll();
      return <String, Object?>{
        for (final String name in settingNames)
          if (all[name] != null) name: all[name],
      };
    }
    final AccountRow? a = await (select(
      accountRows,
    )..where(($AccountRowsTable t) => t.id.equals(owner))).getSingleOrNull();
    return a == null
        ? const <String, Object?>{}
        : <String, Object?>{
            'name': a.name,
            'placeCode': a.placeCode,
            'sharedWith': a.sharedWith,
            'photo': (await db.photosDao.profileOf(owner))?.id ?? '',
          };
  }

  // --------------------------------------------------- from server to phone

  /// Writes a row of the server on the phone. Returns false when it has to
  /// wait, because its farm is not here yet.
  ///
  /// A row with a change that still waits in the outbox stays as it is: the
  /// server compares the two when it gets the change.
  Future<bool> apply(String owner, SyncEntity entity, JsonRow row) => transaction(() async {
    final String id = row['id']! as String;
    if (await _isWaiting(owner, entity, id)) {
      return true;
    }
    DateTime? time(String name) => switch (row[name]) {
      final String text => DateTime.parse(text).toLocal(),
      _ => null,
    };
    final Value<String> ownerId = Value<String>(owner);
    final Value<DateTime> updatedAt = Value<DateTime>(time('changed_at') ?? DateTime.now());
    final Value<DateTime?> deletedAt = Value<DateTime?>(time('deleted_at'));
    const Value<SyncStatus> synced = Value<SyncStatus>(SyncStatus.synced);

    if (entity == SyncEntity.settings) {
      await _applySettings(owner, id, (row['data'] as JsonRow?) ?? const <String, Object?>{});
      return true;
    }
    // Ids are made by chance and cannot meet, but never write over the row of
    // someone else.
    if (!await _mayWrite(entity, id, owner)) {
      return true;
    }
    if (entity != SyncEntity.farms && !await _hasFarm(row['farm_id'])) {
      return false;
    }
    switch (entity) {
      case SyncEntity.settings:
        break;
      case SyncEntity.farms:
        final Crop? crop = Crop.values.asNameMap()[row['crop']];
        final LandKind? land = LandKind.values.asNameMap()[row['land']];
        if (crop == null || land == null) {
          // From a newer app. This one cannot show it.
          return true;
        }
        final FarmRow? before = await (select(
          farmRows,
        )..where(($FarmRowsTable t) => t.id.equals(id))).getSingleOrNull();
        final List<Object?> border = row['border'] as List<Object?>? ?? const <Object?>[];
        await db.farmsDao.write(
          FarmRowsCompanion.insert(
            id: id,
            ownerId: ownerId,
            name: row['name']! as String,
            crop: crop,
            land: land,
            hectares: (row['hectares']! as num).toDouble(),
            plantedOn: Value<DateTime?>(time('planted_on')),
            plants: Value<int?>(row['plants'] as int?),
            plantsWithFruit: Value<int?>(row['plants_with_fruit'] as int?),
            status: FarmStatus.values.asNameMap()[row['status']] ?? FarmStatus.justAdded,
            addedAt: time('added_at') ?? DateTime.now(),
            // A server without these columns must not erase the place here.
            latitude: row.containsKey('latitude')
                ? Value<double?>((row['latitude'] as num?)?.toDouble())
                : const Value<double?>.absent(),
            longitude: row.containsKey('longitude')
                ? Value<double?>((row['longitude'] as num?)?.toDouble())
                : const Value<double?>.absent(),
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            syncStatus: synced,
          ),
          <BorderPointRowsCompanion>[
            for (final (int i, Object? p) in border.indexed)
              if (p case <Object?>[final num latitude, final num longitude])
                BorderPointRowsCompanion.insert(
                  farmId: id,
                  position: i,
                  x: longitude.toDouble(),
                  y: latitude.toDouble(),
                ),
          ],
        );
        if (deletedAt.value != null) {
          await db.farmsDao.hideChildren(id, deletedAt.value!);
        } else if (before?.deletedAt != null) {
          await db.farmsDao.showChildren(id, before!.deletedAt!);
        }
      case SyncEntity.records:
        final WorkKind? kind = WorkKind.values.asNameMap()[row['kind']];
        if (kind == null) {
          return true;
        }
        await into(recordRows).insertOnConflictUpdate(
          RecordRowsCompanion.insert(
            id: id,
            ownerId: ownerId,
            farmId: row['farm_id']! as String,
            kind: kind,
            amount: row['amount']! as int,
            at: time('at')!,
            cost: Value<int>(row['cost']! as int),
            income: Value<int>(row['income']! as int),
            title: Value<String?>(row['title'] as String?),
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            syncStatus: synced,
          ),
        );
      case SyncEntity.jobs:
        await into(jobRows).insertOnConflictUpdate(
          JobRowsCompanion.insert(
            id: id,
            ownerId: ownerId,
            title: row['title'] as String? ?? '',
            farmName: '',
            due: '',
            day: time('day')!,
            done: Value<bool>(row['done']! as bool),
            farmId: Value<String?>(row['farm_id'] as String?),
            need: Value<FarmNeed?>(FarmNeed.values.asNameMap()[row['need']]),
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            syncStatus: synced,
          ),
        );
      case SyncEntity.photos:
        await into(photoRows).insert(
          PhotoRowsCompanion.insert(
            id: id,
            ownerId: ownerId,
            farmId: row['farm_id']! as String,
            recordId: row['record_id']! as String,
            takenAt: time('taken_at')!,
            // The picture comes later, in its own turn.
            onPhone: const Value<bool>(false),
            uploaded: const Value<bool>(true),
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            syncStatus: synced,
          ),
          onConflict: DoUpdate<$PhotoRowsTable, PhotoRow>(
            (_) =>
                PhotoRowsCompanion(updatedAt: updatedAt, deletedAt: deletedAt, syncStatus: synced),
          ),
        );
    }
    return true;
  });

  /// Gives back the rows that have to wait for their farm.
  Future<List<JsonRow>> applyAll(String owner, SyncEntity entity, List<JsonRow> rows) =>
      transaction(
        () async => <JsonRow>[
          for (final JsonRow row in rows)
            if (!await apply(owner, entity, row)) row,
        ],
      );

  Future<bool> _hasFarm(Object? id) async =>
      id is String &&
      await (select(farmRows)..where(($FarmRowsTable t) => t.id.equals(id))).getSingleOrNull() !=
          null;

  Future<bool> _mayWrite(SyncEntity entity, String id, String owner) async {
    final String table = switch (entity) {
      SyncEntity.settings => 'settings_rows',
      SyncEntity.farms => 'farm_rows',
      SyncEntity.records => 'record_rows',
      SyncEntity.jobs => 'job_rows',
      SyncEntity.photos => 'photo_rows',
    };
    final QueryRow? there = await customSelect(
      'SELECT owner_id FROM $table WHERE id = ?',
      variables: <Variable<Object>>[Variable<String>(id)],
    ).getSingleOrNull();
    return there == null || there.read<String>('owner_id') == owner;
  }

  Future<void> _applySettings(String owner, String id, JsonRow data) async {
    if (id == appSettings) {
      // Another person may use the phone by now.
      if (await db.settingsDao.owner() == owner) {
        await db.settingsDao.writeAll(<String, String>{
          for (final MapEntry<String, Object?> e in data.entries)
            if (settingNames.contains(e.key) && e.value is String) e.key: e.value! as String,
        });
      }
      return;
    }
    final String name = data['name'] as String? ?? '';
    await (update(accountRows)..where(($AccountRowsTable t) => t.id.equals(owner))).write(
      AccountRowsCompanion(
        name: name.isEmpty ? const Value<String>.absent() : Value<String>(name),
        placeCode: Value<String>(data['placeCode'] as String? ?? ''),
        sharedWith: Value<String>(data['sharedWith'] as String? ?? ''),
      ),
    );
    // An older profile says nothing about a photo.
    if (data['photo'] case final String photo) {
      await db.photosDao.applyProfile(owner, photo);
    }
  }

  // ------------------------------------------------------------------ notes

  Future<String?> noted(String name) async => (await (select(
    syncNotes,
  )..where(($SyncNotesTable t) => t.name.equals(name))).getSingleOrNull())?.value;

  Future<void> note(String name, String value) =>
      into(syncNotes).insertOnConflictUpdate(SyncNotesCompanion.insert(name: name, value: value));

  /// Names this copy of the app. Made once.
  Future<String> deviceId() => transaction(() async {
    final String? kept = await noted('device');
    if (kept != null) {
      return kept;
    }
    final String made = newId();
    await note('device', made);
    return made;
  });

  /// Only one sync at a time, also between the app and its background work.
  /// True when [holder] has the lock now. It ends by itself at [until].
  Future<bool> lock(String holder, DateTime until) async =>
      await customUpdate(
        "INSERT INTO sync_notes (name, value) VALUES ('lock', ?1 || '|' || ?2) "
        'ON CONFLICT (name) DO UPDATE SET value = excluded.value '
        "WHERE CAST(value AS INTEGER) < ?3 OR value LIKE '%|' || ?2",
        variables: <Variable<Object>>[
          Variable<String>('${until.millisecondsSinceEpoch}'),
          Variable<String>(holder),
          Variable<int>(DateTime.now().millisecondsSinceEpoch),
        ],
      ) >
      0;

  Future<void> unlock(String holder) => customUpdate(
    "DELETE FROM sync_notes WHERE name = 'lock' AND value LIKE '%|' || ?",
    variables: <Variable<Object>>[Variable<String>(holder)],
  );

  // --------------------------------------------------------------- accounts

  /// Everything that was made before signing in now belongs to [account].
  /// Call it in a transaction.
  Future<void> giveGuestDataTo(String account) async {
    // The look of this phone must not replace the settings that the farmer
    // already has on the server.
    await (delete(outboxRows)..where(
          ($OutboxRowsTable t) =>
              t.ownerId.equals(guestOwner) & t.entity.equalsValue(SyncEntity.settings),
        ))
        .go();
    for (final TableInfo<Table, Object?> table in <TableInfo<Table, Object?>>[
      farmRows,
      recordRows,
      jobRows,
      photoRows,
      outboxRows,
    ]) {
      await customUpdate(
        'UPDATE ${table.actualTableName} SET owner_id = ? WHERE owner_id = ?',
        variables: <Variable<Object>>[
          Variable<String>(account),
          const Variable<String>(guestOwner),
        ],
        updates: <TableInfo<Table, Object?>>{table},
      );
    }
  }

  /// Ties [account] to its [user] on the server, once and for all. False when
  /// it belongs to another one already.
  Future<bool> rememberUser(String account, String user) async {
    final AccountRow? row = await (select(
      accountRows,
    )..where(($AccountRowsTable t) => t.id.equals(account))).getSingleOrNull();
    if (row == null || (row.remoteId != null && row.remoteId != user)) {
      return false;
    }
    if (row.remoteId == null) {
      await (update(accountRows)..where(($AccountRowsTable t) => t.id.equals(account))).write(
        AccountRowsCompanion(remoteId: Value<String?>(user)),
      );
    }
    return true;
  }
}
