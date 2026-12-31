import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_dao.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_dao.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';
import 'package:nff_farmer_app/features/records/data/local/records_dao.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_table.dart';

part 'app_database.g.dart';

/// The one database of the app.
///
/// Tables and DAOs live in their feature. This class only lists them.
///
/// After a change to any table: raise [schemaVersion], add a step to
/// [migration], then run `dart run build_runner build`.
@DriftDatabase(
  tables: <Type>[SettingsRows, FarmRows, BorderPointRows, RecordRows, JobRows],
  daos: <Type>[SettingsDao, FarmsDao, RecordsDao, JobsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: AppConstants.databaseName));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      // Example for version 2:
      // if (from < 2) await m.addColumn(recordRows, recordRows.photoPath);
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
