// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_dao.dart';

// ignore_for_file: type=lint
mixin _$WeatherDaoMixin on DatabaseAccessor<AppDatabase> {
  $WeatherRowsTable get weatherRows => attachedDatabase.weatherRows;
  WeatherDaoManager get managers => WeatherDaoManager(this);
}

class WeatherDaoManager {
  final _$WeatherDaoMixin _db;
  WeatherDaoManager(this._db);
  $$WeatherRowsTableTableManager get weatherRows =>
      $$WeatherRowsTableTableManager(_db.attachedDatabase, _db.weatherRows);
}
