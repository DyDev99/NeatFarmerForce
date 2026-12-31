// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsRowsTable extends SettingsRows with TableInfo<$SettingsRowsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsRowsTable createAlias(String alias) {
    return $SettingsRowsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final String name;
  final String value;
  const SettingsRow({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingsRowsCompanion(name: Value(name), value: Value(value));
  }

  factory SettingsRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingsRow copyWith({String? name, String? value}) =>
      SettingsRow(name: name ?? this.name, value: value ?? this.value);
  SettingsRow copyWithCompanion(SettingsRowsCompanion data) {
    return SettingsRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow && other.name == this.name && other.value == this.value);
}

class SettingsRowsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsRowsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsRowsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SettingsRow> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsRowsCompanion copyWith({Value<String>? name, Value<String>? value, Value<int>? rowid}) {
    return SettingsRowsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRowsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FarmRowsTable extends FarmRows with TableInfo<$FarmRowsTable, FarmRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Crop, String> crop = GeneratedColumn<String>(
    'crop',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Crop>($FarmRowsTable.$convertercrop);
  @override
  late final GeneratedColumnWithTypeConverter<LandKind, String> land = GeneratedColumn<String>(
    'land',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<LandKind>($FarmRowsTable.$converterland);
  static const VerificationMeta _hectaresMeta = const VerificationMeta('hectares');
  @override
  late final GeneratedColumn<double> hectares = GeneratedColumn<double>(
    'hectares',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plantedOnMeta = const VerificationMeta('plantedOn');
  @override
  late final GeneratedColumn<DateTime> plantedOn = GeneratedColumn<DateTime>(
    'planted_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plantsMeta = const VerificationMeta('plants');
  @override
  late final GeneratedColumn<int> plants = GeneratedColumn<int>(
    'plants',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plantsWithFruitMeta = const VerificationMeta('plantsWithFruit');
  @override
  late final GeneratedColumn<int> plantsWithFruit = GeneratedColumn<int>(
    'plants_with_fruit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FarmStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<FarmStatus>($FarmRowsTable.$converterstatus);
  static const VerificationMeta _addedAtMeta = const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    crop,
    land,
    hectares,
    plantedOn,
    plants,
    plantsWithFruit,
    status,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farm_rows';
  @override
  VerificationContext validateIntegrity(Insertable<FarmRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('hectares')) {
      context.handle(
        _hectaresMeta,
        hectares.isAcceptableOrUnknown(data['hectares']!, _hectaresMeta),
      );
    } else if (isInserting) {
      context.missing(_hectaresMeta);
    }
    if (data.containsKey('planted_on')) {
      context.handle(
        _plantedOnMeta,
        plantedOn.isAcceptableOrUnknown(data['planted_on']!, _plantedOnMeta),
      );
    }
    if (data.containsKey('plants')) {
      context.handle(_plantsMeta, plants.isAcceptableOrUnknown(data['plants']!, _plantsMeta));
    }
    if (data.containsKey('plants_with_fruit')) {
      context.handle(
        _plantsWithFruitMeta,
        plantsWithFruit.isAcceptableOrUnknown(data['plants_with_fruit']!, _plantsWithFruitMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta, addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      crop: $FarmRowsTable.$convertercrop.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}crop'])!,
      ),
      land: $FarmRowsTable.$converterland.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}land'])!,
      ),
      hectares: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hectares'],
      )!,
      plantedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}planted_on'],
      ),
      plants: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}plants']),
      plantsWithFruit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plants_with_fruit'],
      ),
      status: $FarmRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $FarmRowsTable createAlias(String alias) {
    return $FarmRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Crop, String, String> $convertercrop = const EnumNameConverter<Crop>(
    Crop.values,
  );
  static JsonTypeConverter2<LandKind, String, String> $converterland =
      const EnumNameConverter<LandKind>(LandKind.values);
  static JsonTypeConverter2<FarmStatus, String, String> $converterstatus =
      const EnumNameConverter<FarmStatus>(FarmStatus.values);
}

class FarmRow extends DataClass implements Insertable<FarmRow> {
  final String id;
  final String name;
  final Crop crop;
  final LandKind land;
  final double hectares;
  final DateTime? plantedOn;
  final int? plants;
  final int? plantsWithFruit;
  final FarmStatus status;
  final DateTime addedAt;
  const FarmRow({
    required this.id,
    required this.name,
    required this.crop,
    required this.land,
    required this.hectares,
    this.plantedOn,
    this.plants,
    this.plantsWithFruit,
    required this.status,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['crop'] = Variable<String>($FarmRowsTable.$convertercrop.toSql(crop));
    }
    {
      map['land'] = Variable<String>($FarmRowsTable.$converterland.toSql(land));
    }
    map['hectares'] = Variable<double>(hectares);
    if (!nullToAbsent || plantedOn != null) {
      map['planted_on'] = Variable<DateTime>(plantedOn);
    }
    if (!nullToAbsent || plants != null) {
      map['plants'] = Variable<int>(plants);
    }
    if (!nullToAbsent || plantsWithFruit != null) {
      map['plants_with_fruit'] = Variable<int>(plantsWithFruit);
    }
    {
      map['status'] = Variable<String>($FarmRowsTable.$converterstatus.toSql(status));
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  FarmRowsCompanion toCompanion(bool nullToAbsent) {
    return FarmRowsCompanion(
      id: Value(id),
      name: Value(name),
      crop: Value(crop),
      land: Value(land),
      hectares: Value(hectares),
      plantedOn: plantedOn == null && nullToAbsent ? const Value.absent() : Value(plantedOn),
      plants: plants == null && nullToAbsent ? const Value.absent() : Value(plants),
      plantsWithFruit: plantsWithFruit == null && nullToAbsent
          ? const Value.absent()
          : Value(plantsWithFruit),
      status: Value(status),
      addedAt: Value(addedAt),
    );
  }

  factory FarmRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      crop: $FarmRowsTable.$convertercrop.fromJson(serializer.fromJson<String>(json['crop'])),
      land: $FarmRowsTable.$converterland.fromJson(serializer.fromJson<String>(json['land'])),
      hectares: serializer.fromJson<double>(json['hectares']),
      plantedOn: serializer.fromJson<DateTime?>(json['plantedOn']),
      plants: serializer.fromJson<int?>(json['plants']),
      plantsWithFruit: serializer.fromJson<int?>(json['plantsWithFruit']),
      status: $FarmRowsTable.$converterstatus.fromJson(serializer.fromJson<String>(json['status'])),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'crop': serializer.toJson<String>($FarmRowsTable.$convertercrop.toJson(crop)),
      'land': serializer.toJson<String>($FarmRowsTable.$converterland.toJson(land)),
      'hectares': serializer.toJson<double>(hectares),
      'plantedOn': serializer.toJson<DateTime?>(plantedOn),
      'plants': serializer.toJson<int?>(plants),
      'plantsWithFruit': serializer.toJson<int?>(plantsWithFruit),
      'status': serializer.toJson<String>($FarmRowsTable.$converterstatus.toJson(status)),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  FarmRow copyWith({
    String? id,
    String? name,
    Crop? crop,
    LandKind? land,
    double? hectares,
    Value<DateTime?> plantedOn = const Value.absent(),
    Value<int?> plants = const Value.absent(),
    Value<int?> plantsWithFruit = const Value.absent(),
    FarmStatus? status,
    DateTime? addedAt,
  }) => FarmRow(
    id: id ?? this.id,
    name: name ?? this.name,
    crop: crop ?? this.crop,
    land: land ?? this.land,
    hectares: hectares ?? this.hectares,
    plantedOn: plantedOn.present ? plantedOn.value : this.plantedOn,
    plants: plants.present ? plants.value : this.plants,
    plantsWithFruit: plantsWithFruit.present ? plantsWithFruit.value : this.plantsWithFruit,
    status: status ?? this.status,
    addedAt: addedAt ?? this.addedAt,
  );
  FarmRow copyWithCompanion(FarmRowsCompanion data) {
    return FarmRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      crop: data.crop.present ? data.crop.value : this.crop,
      land: data.land.present ? data.land.value : this.land,
      hectares: data.hectares.present ? data.hectares.value : this.hectares,
      plantedOn: data.plantedOn.present ? data.plantedOn.value : this.plantedOn,
      plants: data.plants.present ? data.plants.value : this.plants,
      plantsWithFruit: data.plantsWithFruit.present
          ? data.plantsWithFruit.value
          : this.plantsWithFruit,
      status: data.status.present ? data.status.value : this.status,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('crop: $crop, ')
          ..write('land: $land, ')
          ..write('hectares: $hectares, ')
          ..write('plantedOn: $plantedOn, ')
          ..write('plants: $plants, ')
          ..write('plantsWithFruit: $plantsWithFruit, ')
          ..write('status: $status, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    crop,
    land,
    hectares,
    plantedOn,
    plants,
    plantsWithFruit,
    status,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.crop == this.crop &&
          other.land == this.land &&
          other.hectares == this.hectares &&
          other.plantedOn == this.plantedOn &&
          other.plants == this.plants &&
          other.plantsWithFruit == this.plantsWithFruit &&
          other.status == this.status &&
          other.addedAt == this.addedAt);
}

class FarmRowsCompanion extends UpdateCompanion<FarmRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<Crop> crop;
  final Value<LandKind> land;
  final Value<double> hectares;
  final Value<DateTime?> plantedOn;
  final Value<int?> plants;
  final Value<int?> plantsWithFruit;
  final Value<FarmStatus> status;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const FarmRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.crop = const Value.absent(),
    this.land = const Value.absent(),
    this.hectares = const Value.absent(),
    this.plantedOn = const Value.absent(),
    this.plants = const Value.absent(),
    this.plantsWithFruit = const Value.absent(),
    this.status = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmRowsCompanion.insert({
    required String id,
    required String name,
    required Crop crop,
    required LandKind land,
    required double hectares,
    this.plantedOn = const Value.absent(),
    this.plants = const Value.absent(),
    this.plantsWithFruit = const Value.absent(),
    required FarmStatus status,
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       crop = Value(crop),
       land = Value(land),
       hectares = Value(hectares),
       status = Value(status),
       addedAt = Value(addedAt);
  static Insertable<FarmRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? crop,
    Expression<String>? land,
    Expression<double>? hectares,
    Expression<DateTime>? plantedOn,
    Expression<int>? plants,
    Expression<int>? plantsWithFruit,
    Expression<String>? status,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (crop != null) 'crop': crop,
      if (land != null) 'land': land,
      if (hectares != null) 'hectares': hectares,
      if (plantedOn != null) 'planted_on': plantedOn,
      if (plants != null) 'plants': plants,
      if (plantsWithFruit != null) 'plants_with_fruit': plantsWithFruit,
      if (status != null) 'status': status,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<Crop>? crop,
    Value<LandKind>? land,
    Value<double>? hectares,
    Value<DateTime?>? plantedOn,
    Value<int?>? plants,
    Value<int?>? plantsWithFruit,
    Value<FarmStatus>? status,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return FarmRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      crop: crop ?? this.crop,
      land: land ?? this.land,
      hectares: hectares ?? this.hectares,
      plantedOn: plantedOn ?? this.plantedOn,
      plants: plants ?? this.plants,
      plantsWithFruit: plantsWithFruit ?? this.plantsWithFruit,
      status: status ?? this.status,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (crop.present) {
      map['crop'] = Variable<String>($FarmRowsTable.$convertercrop.toSql(crop.value));
    }
    if (land.present) {
      map['land'] = Variable<String>($FarmRowsTable.$converterland.toSql(land.value));
    }
    if (hectares.present) {
      map['hectares'] = Variable<double>(hectares.value);
    }
    if (plantedOn.present) {
      map['planted_on'] = Variable<DateTime>(plantedOn.value);
    }
    if (plants.present) {
      map['plants'] = Variable<int>(plants.value);
    }
    if (plantsWithFruit.present) {
      map['plants_with_fruit'] = Variable<int>(plantsWithFruit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($FarmRowsTable.$converterstatus.toSql(status.value));
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('crop: $crop, ')
          ..write('land: $land, ')
          ..write('hectares: $hectares, ')
          ..write('plantedOn: $plantedOn, ')
          ..write('plants: $plants, ')
          ..write('plantsWithFruit: $plantsWithFruit, ')
          ..write('status: $status, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BorderPointRowsTable extends BorderPointRows
    with TableInfo<$BorderPointRowsTable, BorderPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorderPointRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm_rows (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [farmId, position, x, y];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'border_point_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BorderPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('farm_id')) {
      context.handle(_farmIdMeta, farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta));
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {farmId, position};
  @override
  BorderPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BorderPointRow(
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      x: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}x'])!,
      y: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}y'])!,
    );
  }

  @override
  $BorderPointRowsTable createAlias(String alias) {
    return $BorderPointRowsTable(attachedDatabase, alias);
  }
}

class BorderPointRow extends DataClass implements Insertable<BorderPointRow> {
  final String farmId;
  final int position;
  final double x;
  final double y;
  const BorderPointRow({
    required this.farmId,
    required this.position,
    required this.x,
    required this.y,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['farm_id'] = Variable<String>(farmId);
    map['position'] = Variable<int>(position);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    return map;
  }

  BorderPointRowsCompanion toCompanion(bool nullToAbsent) {
    return BorderPointRowsCompanion(
      farmId: Value(farmId),
      position: Value(position),
      x: Value(x),
      y: Value(y),
    );
  }

  factory BorderPointRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BorderPointRow(
      farmId: serializer.fromJson<String>(json['farmId']),
      position: serializer.fromJson<int>(json['position']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'farmId': serializer.toJson<String>(farmId),
      'position': serializer.toJson<int>(position),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
    };
  }

  BorderPointRow copyWith({String? farmId, int? position, double? x, double? y}) => BorderPointRow(
    farmId: farmId ?? this.farmId,
    position: position ?? this.position,
    x: x ?? this.x,
    y: y ?? this.y,
  );
  BorderPointRow copyWithCompanion(BorderPointRowsCompanion data) {
    return BorderPointRow(
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      position: data.position.present ? data.position.value : this.position,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BorderPointRow(')
          ..write('farmId: $farmId, ')
          ..write('position: $position, ')
          ..write('x: $x, ')
          ..write('y: $y')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(farmId, position, x, y);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BorderPointRow &&
          other.farmId == this.farmId &&
          other.position == this.position &&
          other.x == this.x &&
          other.y == this.y);
}

class BorderPointRowsCompanion extends UpdateCompanion<BorderPointRow> {
  final Value<String> farmId;
  final Value<int> position;
  final Value<double> x;
  final Value<double> y;
  final Value<int> rowid;
  const BorderPointRowsCompanion({
    this.farmId = const Value.absent(),
    this.position = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BorderPointRowsCompanion.insert({
    required String farmId,
    required int position,
    required double x,
    required double y,
    this.rowid = const Value.absent(),
  }) : farmId = Value(farmId),
       position = Value(position),
       x = Value(x),
       y = Value(y);
  static Insertable<BorderPointRow> custom({
    Expression<String>? farmId,
    Expression<int>? position,
    Expression<double>? x,
    Expression<double>? y,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (farmId != null) 'farm_id': farmId,
      if (position != null) 'position': position,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BorderPointRowsCompanion copyWith({
    Value<String>? farmId,
    Value<int>? position,
    Value<double>? x,
    Value<double>? y,
    Value<int>? rowid,
  }) {
    return BorderPointRowsCompanion(
      farmId: farmId ?? this.farmId,
      position: position ?? this.position,
      x: x ?? this.x,
      y: y ?? this.y,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorderPointRowsCompanion(')
          ..write('farmId: $farmId, ')
          ..write('position: $position, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordRowsTable extends RecordRows with TableInfo<$RecordRowsTable, RecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm_rows (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WorkKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<WorkKind>($RecordRowsTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _incomeMeta = const VerificationMeta('income');
  @override
  late final GeneratedColumn<int> income = GeneratedColumn<int>(
    'income',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentMeta = const VerificationMeta('sent');
  @override
  late final GeneratedColumn<bool> sent = GeneratedColumn<bool>(
    'sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("sent" IN (0, 1))'),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, farmId, kind, amount, at, cost, income, title, sent];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(_farmIdMeta, farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta));
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(_costMeta, cost.isAcceptableOrUnknown(data['cost']!, _costMeta));
    }
    if (data.containsKey('income')) {
      context.handle(_incomeMeta, income.isAcceptableOrUnknown(data['income']!, _incomeMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('sent')) {
      context.handle(_sentMeta, sent.isAcceptableOrUnknown(data['sent']!, _sentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      kind: $RecordRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      cost: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cost'])!,
      income: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}income'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      sent: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}sent'])!,
    );
  }

  @override
  $RecordRowsTable createAlias(String alias) {
    return $RecordRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WorkKind, String, String> $converterkind =
      const EnumNameConverter<WorkKind>(WorkKind.values);
}

class RecordRow extends DataClass implements Insertable<RecordRow> {
  final String id;
  final String farmId;
  final WorkKind kind;
  final int amount;
  final DateTime at;

  /// Riel, always whole numbers.
  final int cost;
  final int income;
  final String? title;

  /// Set when a server has the record. Prepared for sending later.
  final bool sent;
  const RecordRow({
    required this.id,
    required this.farmId,
    required this.kind,
    required this.amount,
    required this.at,
    required this.cost,
    required this.income,
    this.title,
    required this.sent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    {
      map['kind'] = Variable<String>($RecordRowsTable.$converterkind.toSql(kind));
    }
    map['amount'] = Variable<int>(amount);
    map['at'] = Variable<DateTime>(at);
    map['cost'] = Variable<int>(cost);
    map['income'] = Variable<int>(income);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['sent'] = Variable<bool>(sent);
    return map;
  }

  RecordRowsCompanion toCompanion(bool nullToAbsent) {
    return RecordRowsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      kind: Value(kind),
      amount: Value(amount),
      at: Value(at),
      cost: Value(cost),
      income: Value(income),
      title: title == null && nullToAbsent ? const Value.absent() : Value(title),
      sent: Value(sent),
    );
  }

  factory RecordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordRow(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      kind: $RecordRowsTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      amount: serializer.fromJson<int>(json['amount']),
      at: serializer.fromJson<DateTime>(json['at']),
      cost: serializer.fromJson<int>(json['cost']),
      income: serializer.fromJson<int>(json['income']),
      title: serializer.fromJson<String?>(json['title']),
      sent: serializer.fromJson<bool>(json['sent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'kind': serializer.toJson<String>($RecordRowsTable.$converterkind.toJson(kind)),
      'amount': serializer.toJson<int>(amount),
      'at': serializer.toJson<DateTime>(at),
      'cost': serializer.toJson<int>(cost),
      'income': serializer.toJson<int>(income),
      'title': serializer.toJson<String?>(title),
      'sent': serializer.toJson<bool>(sent),
    };
  }

  RecordRow copyWith({
    String? id,
    String? farmId,
    WorkKind? kind,
    int? amount,
    DateTime? at,
    int? cost,
    int? income,
    Value<String?> title = const Value.absent(),
    bool? sent,
  }) => RecordRow(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    at: at ?? this.at,
    cost: cost ?? this.cost,
    income: income ?? this.income,
    title: title.present ? title.value : this.title,
    sent: sent ?? this.sent,
  );
  RecordRow copyWithCompanion(RecordRowsCompanion data) {
    return RecordRow(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      at: data.at.present ? data.at.value : this.at,
      cost: data.cost.present ? data.cost.value : this.cost,
      income: data.income.present ? data.income.value : this.income,
      title: data.title.present ? data.title.value : this.title,
      sent: data.sent.present ? data.sent.value : this.sent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordRow(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('cost: $cost, ')
          ..write('income: $income, ')
          ..write('title: $title, ')
          ..write('sent: $sent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, farmId, kind, amount, at, cost, income, title, sent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordRow &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.at == this.at &&
          other.cost == this.cost &&
          other.income == this.income &&
          other.title == this.title &&
          other.sent == this.sent);
}

class RecordRowsCompanion extends UpdateCompanion<RecordRow> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<WorkKind> kind;
  final Value<int> amount;
  final Value<DateTime> at;
  final Value<int> cost;
  final Value<int> income;
  final Value<String?> title;
  final Value<bool> sent;
  final Value<int> rowid;
  const RecordRowsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.cost = const Value.absent(),
    this.income = const Value.absent(),
    this.title = const Value.absent(),
    this.sent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordRowsCompanion.insert({
    required String id,
    required String farmId,
    required WorkKind kind,
    required int amount,
    required DateTime at,
    this.cost = const Value.absent(),
    this.income = const Value.absent(),
    this.title = const Value.absent(),
    this.sent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       kind = Value(kind),
       amount = Value(amount),
       at = Value(at);
  static Insertable<RecordRow> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<DateTime>? at,
    Expression<int>? cost,
    Expression<int>? income,
    Expression<String>? title,
    Expression<bool>? sent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (at != null) 'at': at,
      if (cost != null) 'cost': cost,
      if (income != null) 'income': income,
      if (title != null) 'title': title,
      if (sent != null) 'sent': sent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<WorkKind>? kind,
    Value<int>? amount,
    Value<DateTime>? at,
    Value<int>? cost,
    Value<int>? income,
    Value<String?>? title,
    Value<bool>? sent,
    Value<int>? rowid,
  }) {
    return RecordRowsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      at: at ?? this.at,
      cost: cost ?? this.cost,
      income: income ?? this.income,
      title: title ?? this.title,
      sent: sent ?? this.sent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($RecordRowsTable.$converterkind.toSql(kind.value));
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (income.present) {
      map['income'] = Variable<int>(income.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sent.present) {
      map['sent'] = Variable<bool>(sent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordRowsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('cost: $cost, ')
          ..write('income: $income, ')
          ..write('title: $title, ')
          ..write('sent: $sent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobRowsTable extends JobRows with TableInfo<$JobRowsTable, JobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmNameMeta = const VerificationMeta('farmName');
  @override
  late final GeneratedColumn<String> farmName = GeneratedColumn<String>(
    'farm_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("done" IN (0, 1))'),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, farmName, due, day, done];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'job_rows';
  @override
  VerificationContext validateIntegrity(Insertable<JobRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('farm_name')) {
      context.handle(
        _farmNameMeta,
        farmName.isAcceptableOrUnknown(data['farm_name']!, _farmNameMeta),
      );
    } else if (isInserting) {
      context.missing(_farmNameMeta);
    }
    if (data.containsKey('due')) {
      context.handle(_dueMeta, due.isAcceptableOrUnknown(data['due']!, _dueMeta));
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('done')) {
      context.handle(_doneMeta, done.isAcceptableOrUnknown(data['done']!, _doneMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      farmName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_name'],
      )!,
      due: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}due'])!,
      day: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}day'])!,
      done: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}done'])!,
    );
  }

  @override
  $JobRowsTable createAlias(String alias) {
    return $JobRowsTable(attachedDatabase, alias);
  }
}

class JobRow extends DataClass implements Insertable<JobRow> {
  final String id;
  final String title;
  final String farmName;
  final String due;
  final DateTime day;
  final bool done;
  const JobRow({
    required this.id,
    required this.title,
    required this.farmName,
    required this.due,
    required this.day,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['farm_name'] = Variable<String>(farmName);
    map['due'] = Variable<String>(due);
    map['day'] = Variable<DateTime>(day);
    map['done'] = Variable<bool>(done);
    return map;
  }

  JobRowsCompanion toCompanion(bool nullToAbsent) {
    return JobRowsCompanion(
      id: Value(id),
      title: Value(title),
      farmName: Value(farmName),
      due: Value(due),
      day: Value(day),
      done: Value(done),
    );
  }

  factory JobRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      farmName: serializer.fromJson<String>(json['farmName']),
      due: serializer.fromJson<String>(json['due']),
      day: serializer.fromJson<DateTime>(json['day']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'farmName': serializer.toJson<String>(farmName),
      'due': serializer.toJson<String>(due),
      'day': serializer.toJson<DateTime>(day),
      'done': serializer.toJson<bool>(done),
    };
  }

  JobRow copyWith({
    String? id,
    String? title,
    String? farmName,
    String? due,
    DateTime? day,
    bool? done,
  }) => JobRow(
    id: id ?? this.id,
    title: title ?? this.title,
    farmName: farmName ?? this.farmName,
    due: due ?? this.due,
    day: day ?? this.day,
    done: done ?? this.done,
  );
  JobRow copyWithCompanion(JobRowsCompanion data) {
    return JobRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      farmName: data.farmName.present ? data.farmName.value : this.farmName,
      due: data.due.present ? data.due.value : this.due,
      day: data.day.present ? data.day.value : this.day,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('farmName: $farmName, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, farmName, due, day, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.farmName == this.farmName &&
          other.due == this.due &&
          other.day == this.day &&
          other.done == this.done);
}

class JobRowsCompanion extends UpdateCompanion<JobRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> farmName;
  final Value<String> due;
  final Value<DateTime> day;
  final Value<bool> done;
  final Value<int> rowid;
  const JobRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.farmName = const Value.absent(),
    this.due = const Value.absent(),
    this.day = const Value.absent(),
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobRowsCompanion.insert({
    required String id,
    required String title,
    required String farmName,
    required String due,
    required DateTime day,
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       farmName = Value(farmName),
       due = Value(due),
       day = Value(day);
  static Insertable<JobRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? farmName,
    Expression<String>? due,
    Expression<DateTime>? day,
    Expression<bool>? done,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (farmName != null) 'farm_name': farmName,
      if (due != null) 'due': due,
      if (day != null) 'day': day,
      if (done != null) 'done': done,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? farmName,
    Value<String>? due,
    Value<DateTime>? day,
    Value<bool>? done,
    Value<int>? rowid,
  }) {
    return JobRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      farmName: farmName ?? this.farmName,
      due: due ?? this.due,
      day: day ?? this.day,
      done: done ?? this.done,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (farmName.present) {
      map['farm_name'] = Variable<String>(farmName.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('farmName: $farmName, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('done: $done, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsRowsTable settingsRows = $SettingsRowsTable(this);
  late final $FarmRowsTable farmRows = $FarmRowsTable(this);
  late final $BorderPointRowsTable borderPointRows = $BorderPointRowsTable(this);
  late final $RecordRowsTable recordRows = $RecordRowsTable(this);
  late final $JobRowsTable jobRows = $JobRowsTable(this);
  late final Index recordsByFarm = Index(
    'records_by_farm',
    'CREATE INDEX records_by_farm ON record_rows (farm_id, at)',
  );
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final FarmsDao farmsDao = FarmsDao(this as AppDatabase);
  late final RecordsDao recordsDao = RecordsDao(this as AppDatabase);
  late final JobsDao jobsDao = JobsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsRows,
    farmRows,
    borderPointRows,
    recordRows,
    jobRows,
    recordsByFarm,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('farm_rows', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('border_point_rows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('farm_rows', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('record_rows', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SettingsRowsTableCreateCompanionBuilder = SettingsRowsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsRowsTableUpdateCompanionBuilder = SettingsRowsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsRowsTableFilterComposer extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsRowsTableOrderingComposer extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsRowsTable,
          SettingsRow,
          $$SettingsRowsTableFilterComposer,
          $$SettingsRowsTableOrderingComposer,
          $$SettingsRowsTableAnnotationComposer,
          $$SettingsRowsTableCreateCompanionBuilder,
          $$SettingsRowsTableUpdateCompanionBuilder,
          (SettingsRow, BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsRowsTableTableManager(_$AppDatabase db, $SettingsRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsRowsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String name,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsRowsCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsRowsTable, SettingsRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsRowsTable,
      SettingsRow,
      $$SettingsRowsTableFilterComposer,
      $$SettingsRowsTableOrderingComposer,
      $$SettingsRowsTableAnnotationComposer,
      $$SettingsRowsTableCreateCompanionBuilder,
      $$SettingsRowsTableUpdateCompanionBuilder,
      (SettingsRow, BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$FarmRowsTableCreateCompanionBuilder = FarmRowsCompanion Function({
  required String id,
  required String name,
  required Crop crop,
  required LandKind land,
  required double hectares,
  Value<DateTime?> plantedOn,
  Value<int?> plants,
  Value<int?> plantsWithFruit,
  required FarmStatus status,
  required DateTime addedAt,
  Value<int> rowid,
});
typedef $$FarmRowsTableUpdateCompanionBuilder = FarmRowsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<Crop> crop,
  Value<LandKind> land,
  Value<double> hectares,
  Value<DateTime?> plantedOn,
  Value<int?> plants,
  Value<int?> plantsWithFruit,
  Value<FarmStatus> status,
  Value<DateTime> addedAt,
  Value<int> rowid,
});

final class $$FarmRowsTableReferences
    extends BaseReferences<_$AppDatabase, $FarmRowsTable, FarmRow> {
  $$FarmRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BorderPointRowsTable, List<BorderPointRow>> _borderPointRowsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.borderPointRows,
    aliasName: 'farm_rows__id__border_point_rows__farm_id',
  );

  $$BorderPointRowsTableProcessedTableManager get borderPointRowsRefs {
    final manager = $$BorderPointRowsTableTableManager(
      $_db,
      $_db.borderPointRows,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_borderPointRowsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RecordRowsTable, List<RecordRow>> _recordRowsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.recordRows,
    aliasName: 'farm_rows__id__record_rows__farm_id',
  );

  $$RecordRowsTableProcessedTableManager get recordRowsRefs {
    final manager = $$RecordRowsTableTableManager(
      $_db,
      $_db.recordRows,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordRowsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$FarmRowsTableFilterComposer extends Composer<_$AppDatabase, $FarmRowsTable> {
  $$FarmRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Crop, Crop, String> get crop => $composableBuilder(
    column: $table.crop,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LandKind, LandKind, String> get land => $composableBuilder(
    column: $table.land,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get hectares =>
      $composableBuilder(column: $table.hectares, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get plantedOn =>
      $composableBuilder(column: $table.plantedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plants =>
      $composableBuilder(column: $table.plants, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plantsWithFruit => $composableBuilder(
    column: $table.plantsWithFruit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FarmStatus, FarmStatus, String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> borderPointRowsRefs(
    Expression<bool> Function($$BorderPointRowsTableFilterComposer f) f,
  ) {
    final $$BorderPointRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borderPointRows,
      getReferencedColumn: (t) => t.farmId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BorderPointRowsTableFilterComposer(
            $db: $db,
            $table: $db.borderPointRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordRowsRefs(Expression<bool> Function($$RecordRowsTableFilterComposer f) f) {
    final $$RecordRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordRows,
      getReferencedColumn: (t) => t.farmId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RecordRowsTableFilterComposer(
            $db: $db,
            $table: $db.recordRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FarmRowsTableOrderingComposer extends Composer<_$AppDatabase, $FarmRowsTable> {
  $$FarmRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get crop =>
      $composableBuilder(column: $table.crop, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get land =>
      $composableBuilder(column: $table.land, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get hectares =>
      $composableBuilder(column: $table.hectares, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get plantedOn =>
      $composableBuilder(column: $table.plantedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plants =>
      $composableBuilder(column: $table.plants, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plantsWithFruit => $composableBuilder(
    column: $table.plantsWithFruit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnOrderings(column));
}

class $$FarmRowsTableAnnotationComposer extends Composer<_$AppDatabase, $FarmRowsTable> {
  $$FarmRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Crop, String> get crop =>
      $composableBuilder(column: $table.crop, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LandKind, String> get land =>
      $composableBuilder(column: $table.land, builder: (column) => column);

  GeneratedColumn<double> get hectares =>
      $composableBuilder(column: $table.hectares, builder: (column) => column);

  GeneratedColumn<DateTime> get plantedOn =>
      $composableBuilder(column: $table.plantedOn, builder: (column) => column);

  GeneratedColumn<int> get plants =>
      $composableBuilder(column: $table.plants, builder: (column) => column);

  GeneratedColumn<int> get plantsWithFruit =>
      $composableBuilder(column: $table.plantsWithFruit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FarmStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  Expression<T> borderPointRowsRefs<T extends Object>(
    Expression<T> Function($$BorderPointRowsTableAnnotationComposer a) f,
  ) {
    final $$BorderPointRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borderPointRows,
      getReferencedColumn: (t) => t.farmId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BorderPointRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.borderPointRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordRowsRefs<T extends Object>(
    Expression<T> Function($$RecordRowsTableAnnotationComposer a) f,
  ) {
    final $$RecordRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordRows,
      getReferencedColumn: (t) => t.farmId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RecordRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FarmRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmRowsTable,
          FarmRow,
          $$FarmRowsTableFilterComposer,
          $$FarmRowsTableOrderingComposer,
          $$FarmRowsTableAnnotationComposer,
          $$FarmRowsTableCreateCompanionBuilder,
          $$FarmRowsTableUpdateCompanionBuilder,
          (FarmRow, $$FarmRowsTableReferences),
          FarmRow,
          PrefetchHooks Function({bool borderPointRowsRefs, bool recordRowsRefs})
        > {
  $$FarmRowsTableTableManager(_$AppDatabase db, $FarmRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FarmRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FarmRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Crop> crop = const Value.absent(),
                Value<LandKind> land = const Value.absent(),
                Value<double> hectares = const Value.absent(),
                Value<DateTime?> plantedOn = const Value.absent(),
                Value<int?> plants = const Value.absent(),
                Value<int?> plantsWithFruit = const Value.absent(),
                Value<FarmStatus> status = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmRowsCompanion(
                id: id,
                name: name,
                crop: crop,
                land: land,
                hectares: hectares,
                plantedOn: plantedOn,
                plants: plants,
                plantsWithFruit: plantsWithFruit,
                status: status,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required Crop crop,
                required LandKind land,
                required double hectares,
                Value<DateTime?> plantedOn = const Value.absent(),
                Value<int?> plants = const Value.absent(),
                Value<int?> plantsWithFruit = const Value.absent(),
                required FarmStatus status,
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => FarmRowsCompanion.insert(
                id: id,
                name: name,
                crop: crop,
                land: land,
                hectares: hectares,
                plantedOn: plantedOn,
                plants: plants,
                plantsWithFruit: plantsWithFruit,
                status: status,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FarmRowsTable, FarmRow>(table),
                  $$FarmRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({borderPointRowsRefs = false, recordRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (borderPointRowsRefs) db.borderPointRows,
                if (recordRowsRefs) db.recordRows,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (borderPointRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      FarmRow,
                      $FarmRowsTable,
                      BorderPointRow,
                      $BorderPointRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FarmRowsTableReferences._borderPointRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FarmRowsTableReferences(db, table, p0).borderPointRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'farm_id',
                      typedResults: items,
                    ),
                  if (recordRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      FarmRow,
                      $FarmRowsTable,
                      RecordRow,
                      $RecordRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FarmRowsTableReferences._recordRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FarmRowsTableReferences(db, table, p0).recordRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'farm_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FarmRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmRowsTable,
      FarmRow,
      $$FarmRowsTableFilterComposer,
      $$FarmRowsTableOrderingComposer,
      $$FarmRowsTableAnnotationComposer,
      $$FarmRowsTableCreateCompanionBuilder,
      $$FarmRowsTableUpdateCompanionBuilder,
      (FarmRow, $$FarmRowsTableReferences),
      FarmRow,
      PrefetchHooks Function({bool borderPointRowsRefs, bool recordRowsRefs})
    >;
typedef $$BorderPointRowsTableCreateCompanionBuilder = BorderPointRowsCompanion Function({
  required String farmId,
  required int position,
  required double x,
  required double y,
  Value<int> rowid,
});
typedef $$BorderPointRowsTableUpdateCompanionBuilder = BorderPointRowsCompanion Function({
  Value<String> farmId,
  Value<int> position,
  Value<double> x,
  Value<double> y,
  Value<int> rowid,
});

final class $$BorderPointRowsTableReferences
    extends BaseReferences<_$AppDatabase, $BorderPointRowsTable, BorderPointRow> {
  $$BorderPointRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmRowsTable _farmIdTable(_$AppDatabase db) =>
      db.farmRows.createAlias('border_point_rows__farm_id__farm_rows__id');

  $$FarmRowsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmRowsTableTableManager(
      $_db,
      $_db.farmRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BorderPointRowsTableFilterComposer extends Composer<_$AppDatabase, $BorderPointRowsTable> {
  $$BorderPointRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => ColumnFilters(column));

  $$FarmRowsTableFilterComposer get farmId {
    final $$FarmRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableFilterComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorderPointRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BorderPointRowsTable> {
  $$BorderPointRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => ColumnOrderings(column));

  $$FarmRowsTableOrderingComposer get farmId {
    final $$FarmRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableOrderingComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorderPointRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BorderPointRowsTable> {
  $$BorderPointRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  $$FarmRowsTableAnnotationComposer get farmId {
    final $$FarmRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorderPointRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BorderPointRowsTable,
          BorderPointRow,
          $$BorderPointRowsTableFilterComposer,
          $$BorderPointRowsTableOrderingComposer,
          $$BorderPointRowsTableAnnotationComposer,
          $$BorderPointRowsTableCreateCompanionBuilder,
          $$BorderPointRowsTableUpdateCompanionBuilder,
          (BorderPointRow, $$BorderPointRowsTableReferences),
          BorderPointRow,
          PrefetchHooks Function({bool farmId})
        > {
  $$BorderPointRowsTableTableManager(_$AppDatabase db, $BorderPointRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorderPointRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorderPointRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorderPointRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> farmId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BorderPointRowsCompanion(
                farmId: farmId,
                position: position,
                x: x,
                y: y,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String farmId,
                required int position,
                required double x,
                required double y,
                Value<int> rowid = const Value.absent(),
              }) => BorderPointRowsCompanion.insert(
                farmId: farmId,
                position: position,
                x: x,
                y: y,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorderPointRowsTable, BorderPointRow>(table),
                  $$BorderPointRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$BorderPointRowsTableReferences._farmIdTable(db),
                        referencedColumn: $$BorderPointRowsTableReferences._farmIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BorderPointRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BorderPointRowsTable,
      BorderPointRow,
      $$BorderPointRowsTableFilterComposer,
      $$BorderPointRowsTableOrderingComposer,
      $$BorderPointRowsTableAnnotationComposer,
      $$BorderPointRowsTableCreateCompanionBuilder,
      $$BorderPointRowsTableUpdateCompanionBuilder,
      (BorderPointRow, $$BorderPointRowsTableReferences),
      BorderPointRow,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$RecordRowsTableCreateCompanionBuilder = RecordRowsCompanion Function({
  required String id,
  required String farmId,
  required WorkKind kind,
  required int amount,
  required DateTime at,
  Value<int> cost,
  Value<int> income,
  Value<String?> title,
  Value<bool> sent,
  Value<int> rowid,
});
typedef $$RecordRowsTableUpdateCompanionBuilder = RecordRowsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<WorkKind> kind,
  Value<int> amount,
  Value<DateTime> at,
  Value<int> cost,
  Value<int> income,
  Value<String?> title,
  Value<bool> sent,
  Value<int> rowid,
});

final class $$RecordRowsTableReferences
    extends BaseReferences<_$AppDatabase, $RecordRowsTable, RecordRow> {
  $$RecordRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmRowsTable _farmIdTable(_$AppDatabase db) =>
      db.farmRows.createAlias('record_rows__farm_id__farm_rows__id');

  $$FarmRowsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmRowsTableTableManager(
      $_db,
      $_db.farmRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RecordRowsTableFilterComposer extends Composer<_$AppDatabase, $RecordRowsTable> {
  $$RecordRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<WorkKind, WorkKind, String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get income =>
      $composableBuilder(column: $table.income, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sent =>
      $composableBuilder(column: $table.sent, builder: (column) => ColumnFilters(column));

  $$FarmRowsTableFilterComposer get farmId {
    final $$FarmRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableFilterComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordRowsTableOrderingComposer extends Composer<_$AppDatabase, $RecordRowsTable> {
  $$RecordRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get income =>
      $composableBuilder(column: $table.income, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sent =>
      $composableBuilder(column: $table.sent, builder: (column) => ColumnOrderings(column));

  $$FarmRowsTableOrderingComposer get farmId {
    final $$FarmRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableOrderingComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RecordRowsTable> {
  $$RecordRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WorkKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<int> get income =>
      $composableBuilder(column: $table.income, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get sent =>
      $composableBuilder(column: $table.sent, builder: (column) => column);

  $$FarmRowsTableAnnotationComposer get farmId {
    final $$FarmRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farmRows,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FarmRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.farmRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordRowsTable,
          RecordRow,
          $$RecordRowsTableFilterComposer,
          $$RecordRowsTableOrderingComposer,
          $$RecordRowsTableAnnotationComposer,
          $$RecordRowsTableCreateCompanionBuilder,
          $$RecordRowsTableUpdateCompanionBuilder,
          (RecordRow, $$RecordRowsTableReferences),
          RecordRow,
          PrefetchHooks Function({bool farmId})
        > {
  $$RecordRowsTableTableManager(_$AppDatabase db, $RecordRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RecordRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RecordRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<WorkKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> cost = const Value.absent(),
                Value<int> income = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<bool> sent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordRowsCompanion(
                id: id,
                farmId: farmId,
                kind: kind,
                amount: amount,
                at: at,
                cost: cost,
                income: income,
                title: title,
                sent: sent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required WorkKind kind,
                required int amount,
                required DateTime at,
                Value<int> cost = const Value.absent(),
                Value<int> income = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<bool> sent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordRowsCompanion.insert(
                id: id,
                farmId: farmId,
                kind: kind,
                amount: amount,
                at: at,
                cost: cost,
                income: income,
                title: title,
                sent: sent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordRowsTable, RecordRow>(table),
                  $$RecordRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$RecordRowsTableReferences._farmIdTable(db),
                        referencedColumn: $$RecordRowsTableReferences._farmIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecordRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordRowsTable,
      RecordRow,
      $$RecordRowsTableFilterComposer,
      $$RecordRowsTableOrderingComposer,
      $$RecordRowsTableAnnotationComposer,
      $$RecordRowsTableCreateCompanionBuilder,
      $$RecordRowsTableUpdateCompanionBuilder,
      (RecordRow, $$RecordRowsTableReferences),
      RecordRow,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$JobRowsTableCreateCompanionBuilder = JobRowsCompanion Function({
  required String id,
  required String title,
  required String farmName,
  required String due,
  required DateTime day,
  Value<bool> done,
  Value<int> rowid,
});
typedef $$JobRowsTableUpdateCompanionBuilder = JobRowsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> farmName,
  Value<String> due,
  Value<DateTime> day,
  Value<bool> done,
  Value<int> rowid,
});

class $$JobRowsTableFilterComposer extends Composer<_$AppDatabase, $JobRowsTable> {
  $$JobRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get farmName =>
      $composableBuilder(column: $table.farmName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => ColumnFilters(column));
}

class $$JobRowsTableOrderingComposer extends Composer<_$AppDatabase, $JobRowsTable> {
  $$JobRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get farmName =>
      $composableBuilder(column: $table.farmName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => ColumnOrderings(column));
}

class $$JobRowsTableAnnotationComposer extends Composer<_$AppDatabase, $JobRowsTable> {
  $$JobRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get farmName =>
      $composableBuilder(column: $table.farmName, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);
}

class $$JobRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobRowsTable,
          JobRow,
          $$JobRowsTableFilterComposer,
          $$JobRowsTableOrderingComposer,
          $$JobRowsTableAnnotationComposer,
          $$JobRowsTableCreateCompanionBuilder,
          $$JobRowsTableUpdateCompanionBuilder,
          (JobRow, BaseReferences<_$AppDatabase, $JobRowsTable, JobRow>),
          JobRow,
          PrefetchHooks Function()
        > {
  $$JobRowsTableTableManager(_$AppDatabase db, $JobRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$JobRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$JobRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> farmName = const Value.absent(),
                Value<String> due = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRowsCompanion(
                id: id,
                title: title,
                farmName: farmName,
                due: due,
                day: day,
                done: done,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String farmName,
                required String due,
                required DateTime day,
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRowsCompanion.insert(
                id: id,
                title: title,
                farmName: farmName,
                due: due,
                day: day,
                done: done,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobRowsTable, JobRow>(table),
                  BaseReferences<_$AppDatabase, $JobRowsTable, JobRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JobRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobRowsTable,
      JobRow,
      $$JobRowsTableFilterComposer,
      $$JobRowsTableOrderingComposer,
      $$JobRowsTableAnnotationComposer,
      $$JobRowsTableCreateCompanionBuilder,
      $$JobRowsTableUpdateCompanionBuilder,
      (JobRow, BaseReferences<_$AppDatabase, $JobRowsTable, JobRow>),
      JobRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsRowsTableTableManager get settingsRows =>
      $$SettingsRowsTableTableManager(_db, _db.settingsRows);
  $$FarmRowsTableTableManager get farmRows => $$FarmRowsTableTableManager(_db, _db.farmRows);
  $$BorderPointRowsTableTableManager get borderPointRows =>
      $$BorderPointRowsTableTableManager(_db, _db.borderPointRows);
  $$RecordRowsTableTableManager get recordRows =>
      $$RecordRowsTableTableManager(_db, _db.recordRows);
  $$JobRowsTableTableManager get jobRows => $$JobRowsTableTableManager(_db, _db.jobRows);
}
