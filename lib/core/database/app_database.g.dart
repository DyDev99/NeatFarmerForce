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

class $AccountRowsTable extends AccountRows with TableInfo<$AccountRowsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountRowsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _placeCodeMeta = const VerificationMeta('placeCode');
  @override
  late final GeneratedColumn<String> placeCode = GeneratedColumn<String>(
    'place_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _sharedWithMeta = const VerificationMeta('sharedWith');
  @override
  late final GeneratedColumn<String> sharedWith = GeneratedColumn<String>(
    'shared_with',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, phone, email, placeCode, sharedWith, remoteId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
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
    if (data.containsKey('phone')) {
      context.handle(_phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(_emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('place_code')) {
      context.handle(
        _placeCodeMeta,
        placeCode.isAcceptableOrUnknown(data['place_code']!, _placeCodeMeta),
      );
    }
    if (data.containsKey('shared_with')) {
      context.handle(
        _sharedWithMeta,
        sharedWith.isAcceptableOrUnknown(data['shared_with']!, _sharedWithMeta),
      );
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      placeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_code'],
      )!,
      sharedWith: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_with'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
    );
  }

  @override
  $AccountRowsTable createAlias(String alias) {
    return $AccountRowsTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String placeCode;

  /// Names of `FarmGuest`, with commas between.
  final String sharedWith;

  /// The user on the server. Empty until the server knows this person.
  final String? remoteId;
  const AccountRow({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.placeCode,
    required this.sharedWith,
    this.remoteId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['email'] = Variable<String>(email);
    map['place_code'] = Variable<String>(placeCode);
    map['shared_with'] = Variable<String>(sharedWith);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    return map;
  }

  AccountRowsCompanion toCompanion(bool nullToAbsent) {
    return AccountRowsCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      email: Value(email),
      placeCode: Value(placeCode),
      sharedWith: Value(sharedWith),
      remoteId: remoteId == null && nullToAbsent ? const Value.absent() : Value(remoteId),
    );
  }

  factory AccountRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      email: serializer.fromJson<String>(json['email']),
      placeCode: serializer.fromJson<String>(json['placeCode']),
      sharedWith: serializer.fromJson<String>(json['sharedWith']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'email': serializer.toJson<String>(email),
      'placeCode': serializer.toJson<String>(placeCode),
      'sharedWith': serializer.toJson<String>(sharedWith),
      'remoteId': serializer.toJson<String?>(remoteId),
    };
  }

  AccountRow copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? placeCode,
    String? sharedWith,
    Value<String?> remoteId = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    placeCode: placeCode ?? this.placeCode,
    sharedWith: sharedWith ?? this.sharedWith,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
  );
  AccountRow copyWithCompanion(AccountRowsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      placeCode: data.placeCode.present ? data.placeCode.value : this.placeCode,
      sharedWith: data.sharedWith.present ? data.sharedWith.value : this.sharedWith,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('placeCode: $placeCode, ')
          ..write('sharedWith: $sharedWith, ')
          ..write('remoteId: $remoteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, email, placeCode, sharedWith, remoteId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.placeCode == this.placeCode &&
          other.sharedWith == this.sharedWith &&
          other.remoteId == this.remoteId);
}

class AccountRowsCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> email;
  final Value<String> placeCode;
  final Value<String> sharedWith;
  final Value<String?> remoteId;
  final Value<int> rowid;
  const AccountRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.placeCode = const Value.absent(),
    this.sharedWith = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountRowsCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.placeCode = const Value.absent(),
    this.sharedWith = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? placeCode,
    Expression<String>? sharedWith,
    Expression<String>? remoteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (placeCode != null) 'place_code': placeCode,
      if (sharedWith != null) 'shared_with': sharedWith,
      if (remoteId != null) 'remote_id': remoteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? email,
    Value<String>? placeCode,
    Value<String>? sharedWith,
    Value<String?>? remoteId,
    Value<int>? rowid,
  }) {
    return AccountRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      placeCode: placeCode ?? this.placeCode,
      sharedWith: sharedWith ?? this.sharedWith,
      remoteId: remoteId ?? this.remoteId,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (placeCode.present) {
      map['place_code'] = Variable<String>(placeCode.value);
    }
    if (sharedWith.present) {
      map['shared_with'] = Variable<String>(sharedWith.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('placeCode: $placeCode, ')
          ..write('sharedWith: $sharedWith, ')
          ..write('remoteId: $remoteId, ')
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
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(guestOwner),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: Constant<DateTime>(DateTime.fromMillisecondsSinceEpoch(0)),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant<String>(SyncStatus.pending.name),
      ).withConverter<SyncStatus>($FarmRowsTable.$convertersyncStatus);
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
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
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
    latitude,
    longitude,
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
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncStatus: $FarmRowsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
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
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
    );
  }

  @override
  $FarmRowsTable createAlias(String alias) {
    return $FarmRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
  static JsonTypeConverter2<Crop, String, String> $convertercrop = const EnumNameConverter<Crop>(
    Crop.values,
  );
  static JsonTypeConverter2<LandKind, String, String> $converterland =
      const EnumNameConverter<LandKind>(LandKind.values);
  static JsonTypeConverter2<FarmStatus, String, String> $converterstatus =
      const EnumNameConverter<FarmStatus>(FarmStatus.values);
}

class FarmRow extends DataClass implements Insertable<FarmRow> {
  /// An account of this phone, or [guestOwner].
  final String ownerId;
  final DateTime updatedAt;

  /// Set instead of removing the row, so that other phones hear about it.
  final DateTime? deletedAt;
  final SyncStatus syncStatus;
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

  /// Where the farm is, for the weather. Both or none. A border says more.
  final double? latitude;
  final double? longitude;
  const FarmRow({
    required this.ownerId,
    required this.updatedAt,
    this.deletedAt,
    required this.syncStatus,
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
    this.latitude,
    this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['sync_status'] = Variable<String>($FarmRowsTable.$convertersyncStatus.toSql(syncStatus));
    }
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
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    return map;
  }

  FarmRowsCompanion toCompanion(bool nullToAbsent) {
    return FarmRowsCompanion(
      ownerId: Value(ownerId),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      syncStatus: Value(syncStatus),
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
      latitude: latitude == null && nullToAbsent ? const Value.absent() : Value(latitude),
      longitude: longitude == null && nullToAbsent ? const Value.absent() : Value(longitude),
    );
  }

  factory FarmRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncStatus: $FarmRowsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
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
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncStatus': serializer.toJson<String>(
        $FarmRowsTable.$convertersyncStatus.toJson(syncStatus),
      ),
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
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
    };
  }

  FarmRow copyWith({
    String? ownerId,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    SyncStatus? syncStatus,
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
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
  }) => FarmRow(
    ownerId: ownerId ?? this.ownerId,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncStatus: syncStatus ?? this.syncStatus,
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
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
  );
  FarmRow copyWithCompanion(FarmRowsCompanion data) {
    return FarmRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncStatus: data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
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
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmRow(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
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
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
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
    latitude,
    longitude,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmRow &&
          other.ownerId == this.ownerId &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncStatus == this.syncStatus &&
          other.id == this.id &&
          other.name == this.name &&
          other.crop == this.crop &&
          other.land == this.land &&
          other.hectares == this.hectares &&
          other.plantedOn == this.plantedOn &&
          other.plants == this.plants &&
          other.plantsWithFruit == this.plantsWithFruit &&
          other.status == this.status &&
          other.addedAt == this.addedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class FarmRowsCompanion extends UpdateCompanion<FarmRow> {
  final Value<String> ownerId;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<SyncStatus> syncStatus;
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
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int> rowid;
  const FarmRowsCompanion({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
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
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmRowsCompanion.insert({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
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
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       crop = Value(crop),
       land = Value(land),
       hectares = Value(hectares),
       status = Value(status),
       addedAt = Value(addedAt);
  static Insertable<FarmRow> custom({
    Expression<String>? ownerId,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? syncStatus,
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
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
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
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmRowsCompanion copyWith({
    Value<String>? ownerId,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<SyncStatus>? syncStatus,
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
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int>? rowid,
  }) {
    return FarmRowsCompanion(
      ownerId: ownerId ?? this.ownerId,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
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
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $FarmRowsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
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
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmRowsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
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
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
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
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(guestOwner),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: Constant<DateTime>(DateTime.fromMillisecondsSinceEpoch(0)),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant<String>(SyncStatus.pending.name),
      ).withConverter<SyncStatus>($RecordRowsTable.$convertersyncStatus);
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
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    farmId,
    kind,
    amount,
    at,
    cost,
    income,
    title,
  ];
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
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncStatus: $RecordRowsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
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
    );
  }

  @override
  $RecordRowsTable createAlias(String alias) {
    return $RecordRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
  static JsonTypeConverter2<WorkKind, String, String> $converterkind =
      const EnumNameConverter<WorkKind>(WorkKind.values);
}

class RecordRow extends DataClass implements Insertable<RecordRow> {
  /// An account of this phone, or [guestOwner].
  final String ownerId;
  final DateTime updatedAt;

  /// Set instead of removing the row, so that other phones hear about it.
  final DateTime? deletedAt;
  final SyncStatus syncStatus;
  final String id;
  final String farmId;
  final WorkKind kind;
  final int amount;
  final DateTime at;

  /// Riel, always whole numbers.
  final int cost;
  final int income;
  final String? title;
  const RecordRow({
    required this.ownerId,
    required this.updatedAt,
    this.deletedAt,
    required this.syncStatus,
    required this.id,
    required this.farmId,
    required this.kind,
    required this.amount,
    required this.at,
    required this.cost,
    required this.income,
    this.title,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['sync_status'] = Variable<String>(
        $RecordRowsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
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
    return map;
  }

  RecordRowsCompanion toCompanion(bool nullToAbsent) {
    return RecordRowsCompanion(
      ownerId: Value(ownerId),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      syncStatus: Value(syncStatus),
      id: Value(id),
      farmId: Value(farmId),
      kind: Value(kind),
      amount: Value(amount),
      at: Value(at),
      cost: Value(cost),
      income: Value(income),
      title: title == null && nullToAbsent ? const Value.absent() : Value(title),
    );
  }

  factory RecordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncStatus: $RecordRowsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      kind: $RecordRowsTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      amount: serializer.fromJson<int>(json['amount']),
      at: serializer.fromJson<DateTime>(json['at']),
      cost: serializer.fromJson<int>(json['cost']),
      income: serializer.fromJson<int>(json['income']),
      title: serializer.fromJson<String?>(json['title']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncStatus': serializer.toJson<String>(
        $RecordRowsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'kind': serializer.toJson<String>($RecordRowsTable.$converterkind.toJson(kind)),
      'amount': serializer.toJson<int>(amount),
      'at': serializer.toJson<DateTime>(at),
      'cost': serializer.toJson<int>(cost),
      'income': serializer.toJson<int>(income),
      'title': serializer.toJson<String?>(title),
    };
  }

  RecordRow copyWith({
    String? ownerId,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    SyncStatus? syncStatus,
    String? id,
    String? farmId,
    WorkKind? kind,
    int? amount,
    DateTime? at,
    int? cost,
    int? income,
    Value<String?> title = const Value.absent(),
  }) => RecordRow(
    ownerId: ownerId ?? this.ownerId,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    at: at ?? this.at,
    cost: cost ?? this.cost,
    income: income ?? this.income,
    title: title.present ? title.value : this.title,
  );
  RecordRow copyWithCompanion(RecordRowsCompanion data) {
    return RecordRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncStatus: data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      at: data.at.present ? data.at.value : this.at,
      cost: data.cost.present ? data.cost.value : this.cost,
      income: data.income.present ? data.income.value : this.income,
      title: data.title.present ? data.title.value : this.title,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordRow(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('cost: $cost, ')
          ..write('income: $income, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    farmId,
    kind,
    amount,
    at,
    cost,
    income,
    title,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordRow &&
          other.ownerId == this.ownerId &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncStatus == this.syncStatus &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.at == this.at &&
          other.cost == this.cost &&
          other.income == this.income &&
          other.title == this.title);
}

class RecordRowsCompanion extends UpdateCompanion<RecordRow> {
  final Value<String> ownerId;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<SyncStatus> syncStatus;
  final Value<String> id;
  final Value<String> farmId;
  final Value<WorkKind> kind;
  final Value<int> amount;
  final Value<DateTime> at;
  final Value<int> cost;
  final Value<int> income;
  final Value<String?> title;
  final Value<int> rowid;
  const RecordRowsCompanion({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.cost = const Value.absent(),
    this.income = const Value.absent(),
    this.title = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordRowsCompanion.insert({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required String id,
    required String farmId,
    required WorkKind kind,
    required int amount,
    required DateTime at,
    this.cost = const Value.absent(),
    this.income = const Value.absent(),
    this.title = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       kind = Value(kind),
       amount = Value(amount),
       at = Value(at);
  static Insertable<RecordRow> custom({
    Expression<String>? ownerId,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? syncStatus,
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<DateTime>? at,
    Expression<int>? cost,
    Expression<int>? income,
    Expression<String>? title,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (at != null) 'at': at,
      if (cost != null) 'cost': cost,
      if (income != null) 'income': income,
      if (title != null) 'title': title,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordRowsCompanion copyWith({
    Value<String>? ownerId,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<SyncStatus>? syncStatus,
    Value<String>? id,
    Value<String>? farmId,
    Value<WorkKind>? kind,
    Value<int>? amount,
    Value<DateTime>? at,
    Value<int>? cost,
    Value<int>? income,
    Value<String?>? title,
    Value<int>? rowid,
  }) {
    return RecordRowsCompanion(
      ownerId: ownerId ?? this.ownerId,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      at: at ?? this.at,
      cost: cost ?? this.cost,
      income: income ?? this.income,
      title: title ?? this.title,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $RecordRowsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordRowsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('cost: $cost, ')
          ..write('income: $income, ')
          ..write('title: $title, ')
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
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(guestOwner),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: Constant<DateTime>(DateTime.fromMillisecondsSinceEpoch(0)),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant<String>(SyncStatus.pending.name),
      ).withConverter<SyncStatus>($JobRowsTable.$convertersyncStatus);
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
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FarmNeed?, String> need = GeneratedColumn<String>(
    'need',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<FarmNeed?>($JobRowsTable.$converterneedn);
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    title,
    farmName,
    due,
    day,
    done,
    farmId,
    need,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'job_rows';
  @override
  VerificationContext validateIntegrity(Insertable<JobRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    if (data.containsKey('farm_id')) {
      context.handle(_farmIdMeta, farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncStatus: $JobRowsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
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
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      ),
      need: $JobRowsTable.$converterneedn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}need']),
      ),
    );
  }

  @override
  $JobRowsTable createAlias(String alias) {
    return $JobRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
  static JsonTypeConverter2<FarmNeed, String, String> $converterneed =
      const EnumNameConverter<FarmNeed>(FarmNeed.values);
  static JsonTypeConverter2<FarmNeed?, String?, String?> $converterneedn =
      JsonTypeConverter2.asNullable($converterneed);
}

class JobRow extends DataClass implements Insertable<JobRow> {
  /// An account of this phone, or [guestOwner].
  final String ownerId;
  final DateTime updatedAt;

  /// Set instead of removing the row, so that other phones hear about it.
  final DateTime? deletedAt;
  final SyncStatus syncStatus;
  final String id;
  final String title;
  final String farmName;
  final String due;
  final DateTime day;
  final bool done;

  /// Empty for jobs of version 1, which are kept but not shown.
  final String? farmId;
  final FarmNeed? need;
  const JobRow({
    required this.ownerId,
    required this.updatedAt,
    this.deletedAt,
    required this.syncStatus,
    required this.id,
    required this.title,
    required this.farmName,
    required this.due,
    required this.day,
    required this.done,
    this.farmId,
    this.need,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['sync_status'] = Variable<String>($JobRowsTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['farm_name'] = Variable<String>(farmName);
    map['due'] = Variable<String>(due);
    map['day'] = Variable<DateTime>(day);
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || farmId != null) {
      map['farm_id'] = Variable<String>(farmId);
    }
    if (!nullToAbsent || need != null) {
      map['need'] = Variable<String>($JobRowsTable.$converterneedn.toSql(need));
    }
    return map;
  }

  JobRowsCompanion toCompanion(bool nullToAbsent) {
    return JobRowsCompanion(
      ownerId: Value(ownerId),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      syncStatus: Value(syncStatus),
      id: Value(id),
      title: Value(title),
      farmName: Value(farmName),
      due: Value(due),
      day: Value(day),
      done: Value(done),
      farmId: farmId == null && nullToAbsent ? const Value.absent() : Value(farmId),
      need: need == null && nullToAbsent ? const Value.absent() : Value(need),
    );
  }

  factory JobRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncStatus: $JobRowsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      farmName: serializer.fromJson<String>(json['farmName']),
      due: serializer.fromJson<String>(json['due']),
      day: serializer.fromJson<DateTime>(json['day']),
      done: serializer.fromJson<bool>(json['done']),
      farmId: serializer.fromJson<String?>(json['farmId']),
      need: $JobRowsTable.$converterneedn.fromJson(serializer.fromJson<String?>(json['need'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncStatus': serializer.toJson<String>(
        $JobRowsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'farmName': serializer.toJson<String>(farmName),
      'due': serializer.toJson<String>(due),
      'day': serializer.toJson<DateTime>(day),
      'done': serializer.toJson<bool>(done),
      'farmId': serializer.toJson<String?>(farmId),
      'need': serializer.toJson<String?>($JobRowsTable.$converterneedn.toJson(need)),
    };
  }

  JobRow copyWith({
    String? ownerId,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    SyncStatus? syncStatus,
    String? id,
    String? title,
    String? farmName,
    String? due,
    DateTime? day,
    bool? done,
    Value<String?> farmId = const Value.absent(),
    Value<FarmNeed?> need = const Value.absent(),
  }) => JobRow(
    ownerId: ownerId ?? this.ownerId,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    id: id ?? this.id,
    title: title ?? this.title,
    farmName: farmName ?? this.farmName,
    due: due ?? this.due,
    day: day ?? this.day,
    done: done ?? this.done,
    farmId: farmId.present ? farmId.value : this.farmId,
    need: need.present ? need.value : this.need,
  );
  JobRow copyWithCompanion(JobRowsCompanion data) {
    return JobRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncStatus: data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      farmName: data.farmName.present ? data.farmName.value : this.farmName,
      due: data.due.present ? data.due.value : this.due,
      day: data.day.present ? data.day.value : this.day,
      done: data.done.present ? data.done.value : this.done,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      need: data.need.present ? data.need.value : this.need,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRow(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('farmName: $farmName, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('done: $done, ')
          ..write('farmId: $farmId, ')
          ..write('need: $need')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    title,
    farmName,
    due,
    day,
    done,
    farmId,
    need,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRow &&
          other.ownerId == this.ownerId &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncStatus == this.syncStatus &&
          other.id == this.id &&
          other.title == this.title &&
          other.farmName == this.farmName &&
          other.due == this.due &&
          other.day == this.day &&
          other.done == this.done &&
          other.farmId == this.farmId &&
          other.need == this.need);
}

class JobRowsCompanion extends UpdateCompanion<JobRow> {
  final Value<String> ownerId;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<SyncStatus> syncStatus;
  final Value<String> id;
  final Value<String> title;
  final Value<String> farmName;
  final Value<String> due;
  final Value<DateTime> day;
  final Value<bool> done;
  final Value<String?> farmId;
  final Value<FarmNeed?> need;
  final Value<int> rowid;
  const JobRowsCompanion({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.farmName = const Value.absent(),
    this.due = const Value.absent(),
    this.day = const Value.absent(),
    this.done = const Value.absent(),
    this.farmId = const Value.absent(),
    this.need = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobRowsCompanion.insert({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required String id,
    required String title,
    required String farmName,
    required String due,
    required DateTime day,
    this.done = const Value.absent(),
    this.farmId = const Value.absent(),
    this.need = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       farmName = Value(farmName),
       due = Value(due),
       day = Value(day);
  static Insertable<JobRow> custom({
    Expression<String>? ownerId,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? syncStatus,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? farmName,
    Expression<String>? due,
    Expression<DateTime>? day,
    Expression<bool>? done,
    Expression<String>? farmId,
    Expression<String>? need,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (farmName != null) 'farm_name': farmName,
      if (due != null) 'due': due,
      if (day != null) 'day': day,
      if (done != null) 'done': done,
      if (farmId != null) 'farm_id': farmId,
      if (need != null) 'need': need,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobRowsCompanion copyWith({
    Value<String>? ownerId,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<SyncStatus>? syncStatus,
    Value<String>? id,
    Value<String>? title,
    Value<String>? farmName,
    Value<String>? due,
    Value<DateTime>? day,
    Value<bool>? done,
    Value<String?>? farmId,
    Value<FarmNeed?>? need,
    Value<int>? rowid,
  }) {
    return JobRowsCompanion(
      ownerId: ownerId ?? this.ownerId,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      id: id ?? this.id,
      title: title ?? this.title,
      farmName: farmName ?? this.farmName,
      due: due ?? this.due,
      day: day ?? this.day,
      done: done ?? this.done,
      farmId: farmId ?? this.farmId,
      need: need ?? this.need,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $JobRowsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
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
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (need.present) {
      map['need'] = Variable<String>($JobRowsTable.$converterneedn.toSql(need.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobRowsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('farmName: $farmName, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('done: $done, ')
          ..write('farmId: $farmId, ')
          ..write('need: $need, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotoRowsTable extends PhotoRows with TableInfo<$PhotoRowsTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(guestOwner),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: Constant<DateTime>(DateTime.fromMillisecondsSinceEpoch(0)),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant<String>(SyncStatus.pending.name),
      ).withConverter<SyncStatus>($PhotoRowsTable.$convertersyncStatus);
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
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta('recordId');
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onPhoneMeta = const VerificationMeta('onPhone');
  @override
  late final GeneratedColumn<bool> onPhone = GeneratedColumn<bool>(
    'on_phone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("on_phone" IN (0, 1))'),
    defaultValue: const Constant<bool>(true),
  );
  static const VerificationMeta _uploadedMeta = const VerificationMeta('uploaded');
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("uploaded" IN (0, 1))'),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _triesMeta = const VerificationMeta('tries');
  @override
  late final GeneratedColumn<int> tries = GeneratedColumn<int>(
    'tries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta('nextTryAt');
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    farmId,
    recordId,
    takenAt,
    onPhone,
    uploaded,
    tries,
    nextTryAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_rows';
  @override
  VerificationContext validateIntegrity(Insertable<PhotoRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta, takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('on_phone')) {
      context.handle(_onPhoneMeta, onPhone.isAcceptableOrUnknown(data['on_phone']!, _onPhoneMeta));
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    if (data.containsKey('tries')) {
      context.handle(_triesMeta, tries.isAcceptableOrUnknown(data['tries']!, _triesMeta));
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncStatus: $PhotoRowsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      onPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_phone'],
      )!,
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
      tries: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}tries'])!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      ),
    );
  }

  @override
  $PhotoRowsTable createAlias(String alias) {
    return $PhotoRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  /// An account of this phone, or [guestOwner].
  final String ownerId;
  final DateTime updatedAt;

  /// Set instead of removing the row, so that other phones hear about it.
  final DateTime? deletedAt;
  final SyncStatus syncStatus;
  final String id;
  final String farmId;
  final String recordId;
  final DateTime takenAt;

  /// The picture is on this phone.
  final bool onPhone;

  /// The picture, not only its row, is on the server.
  final bool uploaded;
  final int tries;
  final DateTime? nextTryAt;
  const PhotoRow({
    required this.ownerId,
    required this.updatedAt,
    this.deletedAt,
    required this.syncStatus,
    required this.id,
    required this.farmId,
    required this.recordId,
    required this.takenAt,
    required this.onPhone,
    required this.uploaded,
    required this.tries,
    this.nextTryAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['sync_status'] = Variable<String>($PhotoRowsTable.$convertersyncStatus.toSql(syncStatus));
    }
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['record_id'] = Variable<String>(recordId);
    map['taken_at'] = Variable<DateTime>(takenAt);
    map['on_phone'] = Variable<bool>(onPhone);
    map['uploaded'] = Variable<bool>(uploaded);
    map['tries'] = Variable<int>(tries);
    if (!nullToAbsent || nextTryAt != null) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt);
    }
    return map;
  }

  PhotoRowsCompanion toCompanion(bool nullToAbsent) {
    return PhotoRowsCompanion(
      ownerId: Value(ownerId),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      syncStatus: Value(syncStatus),
      id: Value(id),
      farmId: Value(farmId),
      recordId: Value(recordId),
      takenAt: Value(takenAt),
      onPhone: Value(onPhone),
      uploaded: Value(uploaded),
      tries: Value(tries),
      nextTryAt: nextTryAt == null && nullToAbsent ? const Value.absent() : Value(nextTryAt),
    );
  }

  factory PhotoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncStatus: $PhotoRowsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      recordId: serializer.fromJson<String>(json['recordId']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      onPhone: serializer.fromJson<bool>(json['onPhone']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
      tries: serializer.fromJson<int>(json['tries']),
      nextTryAt: serializer.fromJson<DateTime?>(json['nextTryAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncStatus': serializer.toJson<String>(
        $PhotoRowsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'recordId': serializer.toJson<String>(recordId),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'onPhone': serializer.toJson<bool>(onPhone),
      'uploaded': serializer.toJson<bool>(uploaded),
      'tries': serializer.toJson<int>(tries),
      'nextTryAt': serializer.toJson<DateTime?>(nextTryAt),
    };
  }

  PhotoRow copyWith({
    String? ownerId,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    SyncStatus? syncStatus,
    String? id,
    String? farmId,
    String? recordId,
    DateTime? takenAt,
    bool? onPhone,
    bool? uploaded,
    int? tries,
    Value<DateTime?> nextTryAt = const Value.absent(),
  }) => PhotoRow(
    ownerId: ownerId ?? this.ownerId,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    recordId: recordId ?? this.recordId,
    takenAt: takenAt ?? this.takenAt,
    onPhone: onPhone ?? this.onPhone,
    uploaded: uploaded ?? this.uploaded,
    tries: tries ?? this.tries,
    nextTryAt: nextTryAt.present ? nextTryAt.value : this.nextTryAt,
  );
  PhotoRow copyWithCompanion(PhotoRowsCompanion data) {
    return PhotoRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncStatus: data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      onPhone: data.onPhone.present ? data.onPhone.value : this.onPhone,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
      tries: data.tries.present ? data.tries.value : this.tries,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('recordId: $recordId, ')
          ..write('takenAt: $takenAt, ')
          ..write('onPhone: $onPhone, ')
          ..write('uploaded: $uploaded, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    updatedAt,
    deletedAt,
    syncStatus,
    id,
    farmId,
    recordId,
    takenAt,
    onPhone,
    uploaded,
    tries,
    nextTryAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.ownerId == this.ownerId &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncStatus == this.syncStatus &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.recordId == this.recordId &&
          other.takenAt == this.takenAt &&
          other.onPhone == this.onPhone &&
          other.uploaded == this.uploaded &&
          other.tries == this.tries &&
          other.nextTryAt == this.nextTryAt);
}

class PhotoRowsCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> ownerId;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<SyncStatus> syncStatus;
  final Value<String> id;
  final Value<String> farmId;
  final Value<String> recordId;
  final Value<DateTime> takenAt;
  final Value<bool> onPhone;
  final Value<bool> uploaded;
  final Value<int> tries;
  final Value<DateTime?> nextTryAt;
  final Value<int> rowid;
  const PhotoRowsCompanion({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.recordId = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.onPhone = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoRowsCompanion.insert({
    this.ownerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required String id,
    required String farmId,
    required String recordId,
    required DateTime takenAt,
    this.onPhone = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       recordId = Value(recordId),
       takenAt = Value(takenAt);
  static Insertable<PhotoRow> custom({
    Expression<String>? ownerId,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? syncStatus,
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<String>? recordId,
    Expression<DateTime>? takenAt,
    Expression<bool>? onPhone,
    Expression<bool>? uploaded,
    Expression<int>? tries,
    Expression<DateTime>? nextTryAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (recordId != null) 'record_id': recordId,
      if (takenAt != null) 'taken_at': takenAt,
      if (onPhone != null) 'on_phone': onPhone,
      if (uploaded != null) 'uploaded': uploaded,
      if (tries != null) 'tries': tries,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoRowsCompanion copyWith({
    Value<String>? ownerId,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<SyncStatus>? syncStatus,
    Value<String>? id,
    Value<String>? farmId,
    Value<String>? recordId,
    Value<DateTime>? takenAt,
    Value<bool>? onPhone,
    Value<bool>? uploaded,
    Value<int>? tries,
    Value<DateTime?>? nextTryAt,
    Value<int>? rowid,
  }) {
    return PhotoRowsCompanion(
      ownerId: ownerId ?? this.ownerId,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      recordId: recordId ?? this.recordId,
      takenAt: takenAt ?? this.takenAt,
      onPhone: onPhone ?? this.onPhone,
      uploaded: uploaded ?? this.uploaded,
      tries: tries ?? this.tries,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $PhotoRowsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (onPhone.present) {
      map['on_phone'] = Variable<bool>(onPhone.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (tries.present) {
      map['tries'] = Variable<int>(tries.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRowsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('recordId: $recordId, ')
          ..write('takenAt: $takenAt, ')
          ..write('onPhone: $onPhone, ')
          ..write('uploaded: $uploaded, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeatherRowsTable extends WeatherRows with TableInfo<$WeatherRowsTable, WeatherRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeatherRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadedAtMeta = const VerificationMeta('loadedAt');
  @override
  late final GeneratedColumn<DateTime> loadedAt = GeneratedColumn<DateTime>(
    'loaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outlookMeta = const VerificationMeta('outlook');
  @override
  late final GeneratedColumn<String> outlook = GeneratedColumn<String>(
    'outlook',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outlookAtMeta = const VerificationMeta('outlookAt');
  @override
  late final GeneratedColumn<DateTime> outlookAt = GeneratedColumn<DateTime>(
    'outlook_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [place, answer, loadedAt, outlook, outlookAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weather_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('place')) {
      context.handle(_placeMeta, place.isAcceptableOrUnknown(data['place']!, _placeMeta));
    } else if (isInserting) {
      context.missing(_placeMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(_answerMeta, answer.isAcceptableOrUnknown(data['answer']!, _answerMeta));
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('loaded_at')) {
      context.handle(
        _loadedAtMeta,
        loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loadedAtMeta);
    }
    if (data.containsKey('outlook')) {
      context.handle(_outlookMeta, outlook.isAcceptableOrUnknown(data['outlook']!, _outlookMeta));
    }
    if (data.containsKey('outlook_at')) {
      context.handle(
        _outlookAtMeta,
        outlookAt.isAcceptableOrUnknown(data['outlook_at']!, _outlookAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {place};
  @override
  WeatherRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherRow(
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      loadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loaded_at'],
      )!,
      outlook: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outlook'],
      ),
      outlookAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}outlook_at'],
      ),
    );
  }

  @override
  $WeatherRowsTable createAlias(String alias) {
    return $WeatherRowsTable(attachedDatabase, alias);
  }
}

class WeatherRow extends DataClass implements Insertable<WeatherRow> {
  final String place;
  final String answer;
  final DateTime loadedAt;

  /// The weekly outlook, which is asked for once a day.
  final String? outlook;
  final DateTime? outlookAt;
  const WeatherRow({
    required this.place,
    required this.answer,
    required this.loadedAt,
    this.outlook,
    this.outlookAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['place'] = Variable<String>(place);
    map['answer'] = Variable<String>(answer);
    map['loaded_at'] = Variable<DateTime>(loadedAt);
    if (!nullToAbsent || outlook != null) {
      map['outlook'] = Variable<String>(outlook);
    }
    if (!nullToAbsent || outlookAt != null) {
      map['outlook_at'] = Variable<DateTime>(outlookAt);
    }
    return map;
  }

  WeatherRowsCompanion toCompanion(bool nullToAbsent) {
    return WeatherRowsCompanion(
      place: Value(place),
      answer: Value(answer),
      loadedAt: Value(loadedAt),
      outlook: outlook == null && nullToAbsent ? const Value.absent() : Value(outlook),
      outlookAt: outlookAt == null && nullToAbsent ? const Value.absent() : Value(outlookAt),
    );
  }

  factory WeatherRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherRow(
      place: serializer.fromJson<String>(json['place']),
      answer: serializer.fromJson<String>(json['answer']),
      loadedAt: serializer.fromJson<DateTime>(json['loadedAt']),
      outlook: serializer.fromJson<String?>(json['outlook']),
      outlookAt: serializer.fromJson<DateTime?>(json['outlookAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'place': serializer.toJson<String>(place),
      'answer': serializer.toJson<String>(answer),
      'loadedAt': serializer.toJson<DateTime>(loadedAt),
      'outlook': serializer.toJson<String?>(outlook),
      'outlookAt': serializer.toJson<DateTime?>(outlookAt),
    };
  }

  WeatherRow copyWith({
    String? place,
    String? answer,
    DateTime? loadedAt,
    Value<String?> outlook = const Value.absent(),
    Value<DateTime?> outlookAt = const Value.absent(),
  }) => WeatherRow(
    place: place ?? this.place,
    answer: answer ?? this.answer,
    loadedAt: loadedAt ?? this.loadedAt,
    outlook: outlook.present ? outlook.value : this.outlook,
    outlookAt: outlookAt.present ? outlookAt.value : this.outlookAt,
  );
  WeatherRow copyWithCompanion(WeatherRowsCompanion data) {
    return WeatherRow(
      place: data.place.present ? data.place.value : this.place,
      answer: data.answer.present ? data.answer.value : this.answer,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
      outlook: data.outlook.present ? data.outlook.value : this.outlook,
      outlookAt: data.outlookAt.present ? data.outlookAt.value : this.outlookAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherRow(')
          ..write('place: $place, ')
          ..write('answer: $answer, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('outlook: $outlook, ')
          ..write('outlookAt: $outlookAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(place, answer, loadedAt, outlook, outlookAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherRow &&
          other.place == this.place &&
          other.answer == this.answer &&
          other.loadedAt == this.loadedAt &&
          other.outlook == this.outlook &&
          other.outlookAt == this.outlookAt);
}

class WeatherRowsCompanion extends UpdateCompanion<WeatherRow> {
  final Value<String> place;
  final Value<String> answer;
  final Value<DateTime> loadedAt;
  final Value<String?> outlook;
  final Value<DateTime?> outlookAt;
  final Value<int> rowid;
  const WeatherRowsCompanion({
    this.place = const Value.absent(),
    this.answer = const Value.absent(),
    this.loadedAt = const Value.absent(),
    this.outlook = const Value.absent(),
    this.outlookAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeatherRowsCompanion.insert({
    required String place,
    required String answer,
    required DateTime loadedAt,
    this.outlook = const Value.absent(),
    this.outlookAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : place = Value(place),
       answer = Value(answer),
       loadedAt = Value(loadedAt);
  static Insertable<WeatherRow> custom({
    Expression<String>? place,
    Expression<String>? answer,
    Expression<DateTime>? loadedAt,
    Expression<String>? outlook,
    Expression<DateTime>? outlookAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (place != null) 'place': place,
      if (answer != null) 'answer': answer,
      if (loadedAt != null) 'loaded_at': loadedAt,
      if (outlook != null) 'outlook': outlook,
      if (outlookAt != null) 'outlook_at': outlookAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeatherRowsCompanion copyWith({
    Value<String>? place,
    Value<String>? answer,
    Value<DateTime>? loadedAt,
    Value<String?>? outlook,
    Value<DateTime?>? outlookAt,
    Value<int>? rowid,
  }) {
    return WeatherRowsCompanion(
      place: place ?? this.place,
      answer: answer ?? this.answer,
      loadedAt: loadedAt ?? this.loadedAt,
      outlook: outlook ?? this.outlook,
      outlookAt: outlookAt ?? this.outlookAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<DateTime>(loadedAt.value);
    }
    if (outlook.present) {
      map['outlook'] = Variable<String>(outlook.value);
    }
    if (outlookAt.present) {
      map['outlook_at'] = Variable<DateTime>(outlookAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeatherRowsCompanion(')
          ..write('place: $place, ')
          ..write('answer: $answer, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('outlook: $outlook, ')
          ..write('outlookAt: $outlookAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxRowsTable extends OutboxRows with TableInfo<$OutboxRowsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(guestOwner),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncEntity, String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SyncEntity>($OutboxRowsTable.$converterentity);
  static const VerificationMeta _entityIdMeta = const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncAction, String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SyncAction>($OutboxRowsTable.$converteraction);
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triesMeta = const VerificationMeta('tries');
  @override
  late final GeneratedColumn<int> tries = GeneratedColumn<int>(
    'tries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta('nextTryAt');
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    entity,
    entityId,
    action,
    payload,
    tries,
    nextTryAt,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('tries')) {
      context.handle(_triesMeta, tries.isAcceptableOrUnknown(data['tries']!, _triesMeta));
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      entity: $OutboxRowsTable.$converterentity.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      action: $OutboxRowsTable.$converteraction.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      tries: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}tries'])!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxRowsTable createAlias(String alias) {
    return $OutboxRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncEntity, String, String> $converterentity =
      const EnumNameConverter<SyncEntity>(SyncEntity.values);
  static JsonTypeConverter2<SyncAction, String, String> $converteraction =
      const EnumNameConverter<SyncAction>(SyncAction.values);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  /// Also the order of sending.
  final int id;
  final String ownerId;
  final SyncEntity entity;
  final String entityId;
  final SyncAction action;

  /// The row as JSON, as it was at [createdAt].
  final String payload;
  final int tries;
  final DateTime? nextTryAt;

  /// A short code. Never the data of the farmer.
  final String? lastError;
  final DateTime createdAt;
  const OutboxRow({
    required this.id,
    required this.ownerId,
    required this.entity,
    required this.entityId,
    required this.action,
    required this.payload,
    required this.tries,
    this.nextTryAt,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_id'] = Variable<String>(ownerId);
    {
      map['entity'] = Variable<String>($OutboxRowsTable.$converterentity.toSql(entity));
    }
    map['entity_id'] = Variable<String>(entityId);
    {
      map['action'] = Variable<String>($OutboxRowsTable.$converteraction.toSql(action));
    }
    map['payload'] = Variable<String>(payload);
    map['tries'] = Variable<int>(tries);
    if (!nullToAbsent || nextTryAt != null) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxRowsCompanion toCompanion(bool nullToAbsent) {
    return OutboxRowsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      entity: Value(entity),
      entityId: Value(entityId),
      action: Value(action),
      payload: Value(payload),
      tries: Value(tries),
      nextTryAt: nextTryAt == null && nullToAbsent ? const Value.absent() : Value(nextTryAt),
      lastError: lastError == null && nullToAbsent ? const Value.absent() : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      entity: $OutboxRowsTable.$converterentity.fromJson(
        serializer.fromJson<String>(json['entity']),
      ),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: $OutboxRowsTable.$converteraction.fromJson(
        serializer.fromJson<String>(json['action']),
      ),
      payload: serializer.fromJson<String>(json['payload']),
      tries: serializer.fromJson<int>(json['tries']),
      nextTryAt: serializer.fromJson<DateTime?>(json['nextTryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'entity': serializer.toJson<String>($OutboxRowsTable.$converterentity.toJson(entity)),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>($OutboxRowsTable.$converteraction.toJson(action)),
      'payload': serializer.toJson<String>(payload),
      'tries': serializer.toJson<int>(tries),
      'nextTryAt': serializer.toJson<DateTime?>(nextTryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxRow copyWith({
    int? id,
    String? ownerId,
    SyncEntity? entity,
    String? entityId,
    SyncAction? action,
    String? payload,
    int? tries,
    Value<DateTime?> nextTryAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => OutboxRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    action: action ?? this.action,
    payload: payload ?? this.payload,
    tries: tries ?? this.tries,
    nextTryAt: nextTryAt.present ? nextTryAt.value : this.nextTryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxRow copyWithCompanion(OutboxRowsCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      payload: data.payload.present ? data.payload.value : this.payload,
      tries: data.tries.present ? data.tries.value : this.tries,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payload: $payload, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    entity,
    entityId,
    action,
    payload,
    tries,
    nextTryAt,
    lastError,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.payload == this.payload &&
          other.tries == this.tries &&
          other.nextTryAt == this.nextTryAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class OutboxRowsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<String> ownerId;
  final Value<SyncEntity> entity;
  final Value<String> entityId;
  final Value<SyncAction> action;
  final Value<String> payload;
  final Value<int> tries;
  final Value<DateTime?> nextTryAt;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const OutboxRowsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.payload = const Value.absent(),
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxRowsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    required SyncEntity entity,
    required String entityId,
    required SyncAction action,
    required String payload,
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
  }) : entity = Value(entity),
       entityId = Value(entityId),
       action = Value(action),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<String>? ownerId,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<String>? payload,
    Expression<int>? tries,
    Expression<DateTime>? nextTryAt,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (payload != null) 'payload': payload,
      if (tries != null) 'tries': tries,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerId,
    Value<SyncEntity>? entity,
    Value<String>? entityId,
    Value<SyncAction>? action,
    Value<String>? payload,
    Value<int>? tries,
    Value<DateTime?>? nextTryAt,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return OutboxRowsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      payload: payload ?? this.payload,
      tries: tries ?? this.tries,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>($OutboxRowsTable.$converterentity.toSql(entity.value));
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>($OutboxRowsTable.$converteraction.toSql(action.value));
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (tries.present) {
      map['tries'] = Variable<int>(tries.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRowsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payload: $payload, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncNotesTable extends SyncNotes with TableInfo<$SyncNotesTable, SyncNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncNotesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'sync_notes';
  @override
  VerificationContext validateIntegrity(Insertable<SyncNote> instance, {bool isInserting = false}) {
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
  SyncNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncNote(
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncNotesTable createAlias(String alias) {
    return $SyncNotesTable(attachedDatabase, alias);
  }
}

class SyncNote extends DataClass implements Insertable<SyncNote> {
  final String name;
  final String value;
  const SyncNote({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncNotesCompanion toCompanion(bool nullToAbsent) {
    return SyncNotesCompanion(name: Value(name), value: Value(value));
  }

  factory SyncNote.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncNote(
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

  SyncNote copyWith({String? name, String? value}) =>
      SyncNote(name: name ?? this.name, value: value ?? this.value);
  SyncNote copyWithCompanion(SyncNotesCompanion data) {
    return SyncNote(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncNote(')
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
      (other is SyncNote && other.name == this.name && other.value == this.value);
}

class SyncNotesCompanion extends UpdateCompanion<SyncNote> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SyncNotesCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncNotesCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SyncNote> custom({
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

  SyncNotesCompanion copyWith({Value<String>? name, Value<String>? value, Value<int>? rowid}) {
    return SyncNotesCompanion(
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
    return (StringBuffer('SyncNotesCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsRowsTable settingsRows = $SettingsRowsTable(this);
  late final $AccountRowsTable accountRows = $AccountRowsTable(this);
  late final $FarmRowsTable farmRows = $FarmRowsTable(this);
  late final $BorderPointRowsTable borderPointRows = $BorderPointRowsTable(this);
  late final $RecordRowsTable recordRows = $RecordRowsTable(this);
  late final $JobRowsTable jobRows = $JobRowsTable(this);
  late final $PhotoRowsTable photoRows = $PhotoRowsTable(this);
  late final $WeatherRowsTable weatherRows = $WeatherRowsTable(this);
  late final $OutboxRowsTable outboxRows = $OutboxRowsTable(this);
  late final $SyncNotesTable syncNotes = $SyncNotesTable(this);
  late final Index farmsByOwner = Index(
    'farms_by_owner',
    'CREATE INDEX farms_by_owner ON farm_rows (owner_id, added_at)',
  );
  late final Index recordsByFarm = Index(
    'records_by_farm',
    'CREATE INDEX records_by_farm ON record_rows (farm_id, at)',
  );
  late final Index recordsByOwner = Index(
    'records_by_owner',
    'CREATE INDEX records_by_owner ON record_rows (owner_id, at)',
  );
  late final Index jobsByOwner = Index(
    'jobs_by_owner',
    'CREATE INDEX jobs_by_owner ON job_rows (owner_id, day)',
  );
  late final Index photosByRecord = Index(
    'photos_by_record',
    'CREATE INDEX photos_by_record ON photo_rows (owner_id, record_id)',
  );
  late final Index outboxByEntity = Index(
    'outbox_by_entity',
    'CREATE INDEX outbox_by_entity ON outbox_rows (owner_id, entity, entity_id)',
  );
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final FarmsDao farmsDao = FarmsDao(this as AppDatabase);
  late final RecordsDao recordsDao = RecordsDao(this as AppDatabase);
  late final JobsDao jobsDao = JobsDao(this as AppDatabase);
  late final PhotosDao photosDao = PhotosDao(this as AppDatabase);
  late final WeatherDao weatherDao = WeatherDao(this as AppDatabase);
  late final SyncDao syncDao = SyncDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsRows,
    accountRows,
    farmRows,
    borderPointRows,
    recordRows,
    jobRows,
    photoRows,
    weatherRows,
    outboxRows,
    syncNotes,
    farmsByOwner,
    recordsByFarm,
    recordsByOwner,
    jobsByOwner,
    photosByRecord,
    outboxByEntity,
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
typedef $$AccountRowsTableCreateCompanionBuilder = AccountRowsCompanion Function({
  required String id,
  required String name,
  Value<String> phone,
  Value<String> email,
  Value<String> placeCode,
  Value<String> sharedWith,
  Value<String?> remoteId,
  Value<int> rowid,
});
typedef $$AccountRowsTableUpdateCompanionBuilder = AccountRowsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> phone,
  Value<String> email,
  Value<String> placeCode,
  Value<String> sharedWith,
  Value<String?> remoteId,
  Value<int> rowid,
});

class $$AccountRowsTableFilterComposer extends Composer<_$AppDatabase, $AccountRowsTable> {
  $$AccountRowsTableFilterComposer({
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

  ColumnFilters<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get placeCode =>
      $composableBuilder(column: $table.placeCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedWith =>
      $composableBuilder(column: $table.sharedWith, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => ColumnFilters(column));
}

class $$AccountRowsTableOrderingComposer extends Composer<_$AppDatabase, $AccountRowsTable> {
  $$AccountRowsTableOrderingComposer({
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

  ColumnOrderings<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get placeCode =>
      $composableBuilder(column: $table.placeCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedWith =>
      $composableBuilder(column: $table.sharedWith, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => ColumnOrderings(column));
}

class $$AccountRowsTableAnnotationComposer extends Composer<_$AppDatabase, $AccountRowsTable> {
  $$AccountRowsTableAnnotationComposer({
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

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get placeCode =>
      $composableBuilder(column: $table.placeCode, builder: (column) => column);

  GeneratedColumn<String> get sharedWith =>
      $composableBuilder(column: $table.sharedWith, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);
}

class $$AccountRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountRowsTable,
          AccountRow,
          $$AccountRowsTableFilterComposer,
          $$AccountRowsTableOrderingComposer,
          $$AccountRowsTableAnnotationComposer,
          $$AccountRowsTableCreateCompanionBuilder,
          $$AccountRowsTableUpdateCompanionBuilder,
          (AccountRow, BaseReferences<_$AppDatabase, $AccountRowsTable, AccountRow>),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountRowsTableTableManager(_$AppDatabase db, $AccountRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AccountRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AccountRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> placeCode = const Value.absent(),
                Value<String> sharedWith = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountRowsCompanion(
                id: id,
                name: name,
                phone: phone,
                email: email,
                placeCode: placeCode,
                sharedWith: sharedWith,
                remoteId: remoteId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> placeCode = const Value.absent(),
                Value<String> sharedWith = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountRowsCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                email: email,
                placeCode: placeCode,
                sharedWith: sharedWith,
                remoteId: remoteId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountRowsTable, AccountRow>(table),
                  BaseReferences<_$AppDatabase, $AccountRowsTable, AccountRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountRowsTable,
      AccountRow,
      $$AccountRowsTableFilterComposer,
      $$AccountRowsTableOrderingComposer,
      $$AccountRowsTableAnnotationComposer,
      $$AccountRowsTableCreateCompanionBuilder,
      $$AccountRowsTableUpdateCompanionBuilder,
      (AccountRow, BaseReferences<_$AppDatabase, $AccountRowsTable, AccountRow>),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$FarmRowsTableCreateCompanionBuilder = FarmRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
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
  Value<double?> latitude,
  Value<double?> longitude,
  Value<int> rowid,
});
typedef $$FarmRowsTableUpdateCompanionBuilder = FarmRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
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
  Value<double?> latitude,
  Value<double?> longitude,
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
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

  ColumnFilters<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnFilters(column));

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
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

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

  ColumnOrderings<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnOrderings(column));
}

class $$FarmRowsTableAnnotationComposer extends Composer<_$AppDatabase, $FarmRowsTable> {
  $$FarmRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => column);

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

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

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
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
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
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmRowsCompanion(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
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
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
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
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmRowsCompanion.insert(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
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
                latitude: latitude,
                longitude: longitude,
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
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  required String id,
  required String farmId,
  required WorkKind kind,
  required int amount,
  required DateTime at,
  Value<int> cost,
  Value<int> income,
  Value<String?> title,
  Value<int> rowid,
});
typedef $$RecordRowsTableUpdateCompanionBuilder = RecordRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  Value<String> id,
  Value<String> farmId,
  Value<WorkKind> kind,
  Value<int> amount,
  Value<DateTime> at,
  Value<int> cost,
  Value<int> income,
  Value<String?> title,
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
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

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
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => column);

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
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<WorkKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> cost = const Value.absent(),
                Value<int> income = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordRowsCompanion(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                farmId: farmId,
                kind: kind,
                amount: amount,
                at: at,
                cost: cost,
                income: income,
                title: title,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                required String id,
                required String farmId,
                required WorkKind kind,
                required int amount,
                required DateTime at,
                Value<int> cost = const Value.absent(),
                Value<int> income = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordRowsCompanion.insert(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                farmId: farmId,
                kind: kind,
                amount: amount,
                at: at,
                cost: cost,
                income: income,
                title: title,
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
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  required String id,
  required String title,
  required String farmName,
  required String due,
  required DateTime day,
  Value<bool> done,
  Value<String?> farmId,
  Value<FarmNeed?> need,
  Value<int> rowid,
});
typedef $$JobRowsTableUpdateCompanionBuilder = JobRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  Value<String> id,
  Value<String> title,
  Value<String> farmName,
  Value<String> due,
  Value<DateTime> day,
  Value<bool> done,
  Value<String?> farmId,
  Value<FarmNeed?> need,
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
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

  ColumnFilters<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<FarmNeed?, FarmNeed, String> get need => $composableBuilder(
    column: $table.need,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$JobRowsTableOrderingComposer extends Composer<_$AppDatabase, $JobRowsTable> {
  $$JobRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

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

  ColumnOrderings<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get need =>
      $composableBuilder(column: $table.need, builder: (column) => ColumnOrderings(column));
}

class $$JobRowsTableAnnotationComposer extends Composer<_$AppDatabase, $JobRowsTable> {
  $$JobRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => column);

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

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FarmNeed?, String> get need =>
      $composableBuilder(column: $table.need, builder: (column) => column);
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
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> farmName = const Value.absent(),
                Value<String> due = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<String?> farmId = const Value.absent(),
                Value<FarmNeed?> need = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRowsCompanion(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                title: title,
                farmName: farmName,
                due: due,
                day: day,
                done: done,
                farmId: farmId,
                need: need,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                required String id,
                required String title,
                required String farmName,
                required String due,
                required DateTime day,
                Value<bool> done = const Value.absent(),
                Value<String?> farmId = const Value.absent(),
                Value<FarmNeed?> need = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRowsCompanion.insert(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                title: title,
                farmName: farmName,
                due: due,
                day: day,
                done: done,
                farmId: farmId,
                need: need,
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
typedef $$PhotoRowsTableCreateCompanionBuilder = PhotoRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  required String id,
  required String farmId,
  required String recordId,
  required DateTime takenAt,
  Value<bool> onPhone,
  Value<bool> uploaded,
  Value<int> tries,
  Value<DateTime?> nextTryAt,
  Value<int> rowid,
});
typedef $$PhotoRowsTableUpdateCompanionBuilder = PhotoRowsCompanion Function({
  Value<String> ownerId,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<SyncStatus> syncStatus,
  Value<String> id,
  Value<String> farmId,
  Value<String> recordId,
  Value<DateTime> takenAt,
  Value<bool> onPhone,
  Value<bool> uploaded,
  Value<int> tries,
  Value<DateTime?> nextTryAt,
  Value<int> rowid,
});

class $$PhotoRowsTableFilterComposer extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onPhone =>
      $composableBuilder(column: $table.onPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => ColumnFilters(column));
}

class $$PhotoRowsTableOrderingComposer extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onPhone =>
      $composableBuilder(column: $table.onPhone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => ColumnOrderings(column));
}

class $$PhotoRowsTableAnnotationComposer extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<bool> get onPhone =>
      $composableBuilder(column: $table.onPhone, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);

  GeneratedColumn<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);
}

class $$PhotoRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotoRowsTable,
          PhotoRow,
          $$PhotoRowsTableFilterComposer,
          $$PhotoRowsTableOrderingComposer,
          $$PhotoRowsTableAnnotationComposer,
          $$PhotoRowsTableCreateCompanionBuilder,
          $$PhotoRowsTableUpdateCompanionBuilder,
          (PhotoRow, BaseReferences<_$AppDatabase, $PhotoRowsTable, PhotoRow>),
          PhotoRow,
          PrefetchHooks Function()
        > {
  $$PhotoRowsTableTableManager(_$AppDatabase db, $PhotoRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PhotoRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PhotoRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<bool> onPhone = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> tries = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoRowsCompanion(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                farmId: farmId,
                recordId: recordId,
                takenAt: takenAt,
                onPhone: onPhone,
                uploaded: uploaded,
                tries: tries,
                nextTryAt: nextTryAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                required String id,
                required String farmId,
                required String recordId,
                required DateTime takenAt,
                Value<bool> onPhone = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> tries = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoRowsCompanion.insert(
                ownerId: ownerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncStatus: syncStatus,
                id: id,
                farmId: farmId,
                recordId: recordId,
                takenAt: takenAt,
                onPhone: onPhone,
                uploaded: uploaded,
                tries: tries,
                nextTryAt: nextTryAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoRowsTable, PhotoRow>(table),
                  BaseReferences<_$AppDatabase, $PhotoRowsTable, PhotoRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhotoRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotoRowsTable,
      PhotoRow,
      $$PhotoRowsTableFilterComposer,
      $$PhotoRowsTableOrderingComposer,
      $$PhotoRowsTableAnnotationComposer,
      $$PhotoRowsTableCreateCompanionBuilder,
      $$PhotoRowsTableUpdateCompanionBuilder,
      (PhotoRow, BaseReferences<_$AppDatabase, $PhotoRowsTable, PhotoRow>),
      PhotoRow,
      PrefetchHooks Function()
    >;
typedef $$WeatherRowsTableCreateCompanionBuilder = WeatherRowsCompanion Function({
  required String place,
  required String answer,
  required DateTime loadedAt,
  Value<String?> outlook,
  Value<DateTime?> outlookAt,
  Value<int> rowid,
});
typedef $$WeatherRowsTableUpdateCompanionBuilder = WeatherRowsCompanion Function({
  Value<String> place,
  Value<String> answer,
  Value<DateTime> loadedAt,
  Value<String?> outlook,
  Value<DateTime?> outlookAt,
  Value<int> rowid,
});

class $$WeatherRowsTableFilterComposer extends Composer<_$AppDatabase, $WeatherRowsTable> {
  $$WeatherRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outlook =>
      $composableBuilder(column: $table.outlook, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get outlookAt =>
      $composableBuilder(column: $table.outlookAt, builder: (column) => ColumnFilters(column));
}

class $$WeatherRowsTableOrderingComposer extends Composer<_$AppDatabase, $WeatherRowsTable> {
  $$WeatherRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outlook =>
      $composableBuilder(column: $table.outlook, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get outlookAt =>
      $composableBuilder(column: $table.outlookAt, builder: (column) => ColumnOrderings(column));
}

class $$WeatherRowsTableAnnotationComposer extends Composer<_$AppDatabase, $WeatherRowsTable> {
  $$WeatherRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => column);

  GeneratedColumn<String> get outlook =>
      $composableBuilder(column: $table.outlook, builder: (column) => column);

  GeneratedColumn<DateTime> get outlookAt =>
      $composableBuilder(column: $table.outlookAt, builder: (column) => column);
}

class $$WeatherRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeatherRowsTable,
          WeatherRow,
          $$WeatherRowsTableFilterComposer,
          $$WeatherRowsTableOrderingComposer,
          $$WeatherRowsTableAnnotationComposer,
          $$WeatherRowsTableCreateCompanionBuilder,
          $$WeatherRowsTableUpdateCompanionBuilder,
          (WeatherRow, BaseReferences<_$AppDatabase, $WeatherRowsTable, WeatherRow>),
          WeatherRow,
          PrefetchHooks Function()
        > {
  $$WeatherRowsTableTableManager(_$AppDatabase db, $WeatherRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WeatherRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WeatherRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeatherRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> place = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<DateTime> loadedAt = const Value.absent(),
                Value<String?> outlook = const Value.absent(),
                Value<DateTime?> outlookAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeatherRowsCompanion(
                place: place,
                answer: answer,
                loadedAt: loadedAt,
                outlook: outlook,
                outlookAt: outlookAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String place,
                required String answer,
                required DateTime loadedAt,
                Value<String?> outlook = const Value.absent(),
                Value<DateTime?> outlookAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeatherRowsCompanion.insert(
                place: place,
                answer: answer,
                loadedAt: loadedAt,
                outlook: outlook,
                outlookAt: outlookAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeatherRowsTable, WeatherRow>(table),
                  BaseReferences<_$AppDatabase, $WeatherRowsTable, WeatherRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeatherRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeatherRowsTable,
      WeatherRow,
      $$WeatherRowsTableFilterComposer,
      $$WeatherRowsTableOrderingComposer,
      $$WeatherRowsTableAnnotationComposer,
      $$WeatherRowsTableCreateCompanionBuilder,
      $$WeatherRowsTableUpdateCompanionBuilder,
      (WeatherRow, BaseReferences<_$AppDatabase, $WeatherRowsTable, WeatherRow>),
      WeatherRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxRowsTableCreateCompanionBuilder = OutboxRowsCompanion Function({
  Value<int> id,
  Value<String> ownerId,
  required SyncEntity entity,
  required String entityId,
  required SyncAction action,
  required String payload,
  Value<int> tries,
  Value<DateTime?> nextTryAt,
  Value<String?> lastError,
  required DateTime createdAt,
});
typedef $$OutboxRowsTableUpdateCompanionBuilder = OutboxRowsCompanion Function({
  Value<int> id,
  Value<String> ownerId,
  Value<SyncEntity> entity,
  Value<String> entityId,
  Value<SyncAction> action,
  Value<String> payload,
  Value<int> tries,
  Value<DateTime?> nextTryAt,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});

class $$OutboxRowsTableFilterComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncEntity, SyncEntity, String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SyncAction, SyncAction, String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OutboxRowsTableOrderingComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxRowsTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncEntity, String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncAction, String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxRowsTable,
          OutboxRow,
          $$OutboxRowsTableFilterComposer,
          $$OutboxRowsTableOrderingComposer,
          $$OutboxRowsTableAnnotationComposer,
          $$OutboxRowsTableCreateCompanionBuilder,
          $$OutboxRowsTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxRowsTableTableManager(_$AppDatabase db, $OutboxRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<SyncEntity> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<SyncAction> action = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> tries = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxRowsCompanion(
                id: id,
                ownerId: ownerId,
                entity: entity,
                entityId: entityId,
                action: action,
                payload: payload,
                tries: tries,
                nextTryAt: nextTryAt,
                lastError: lastError,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                required SyncEntity entity,
                required String entityId,
                required SyncAction action,
                required String payload,
                Value<int> tries = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
              }) => OutboxRowsCompanion.insert(
                id: id,
                ownerId: ownerId,
                entity: entity,
                entityId: entityId,
                action: action,
                payload: payload,
                tries: tries,
                nextTryAt: nextTryAt,
                lastError: lastError,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxRowsTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxRowsTable,
      OutboxRow,
      $$OutboxRowsTableFilterComposer,
      $$OutboxRowsTableOrderingComposer,
      $$OutboxRowsTableAnnotationComposer,
      $$OutboxRowsTableCreateCompanionBuilder,
      $$OutboxRowsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncNotesTableCreateCompanionBuilder = SyncNotesCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SyncNotesTableUpdateCompanionBuilder = SyncNotesCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncNotesTableFilterComposer extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableFilterComposer({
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

class $$SyncNotesTableOrderingComposer extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableOrderingComposer({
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

class $$SyncNotesTableAnnotationComposer extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableAnnotationComposer({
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

class $$SyncNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncNotesTable,
          SyncNote,
          $$SyncNotesTableFilterComposer,
          $$SyncNotesTableOrderingComposer,
          $$SyncNotesTableAnnotationComposer,
          $$SyncNotesTableCreateCompanionBuilder,
          $$SyncNotesTableUpdateCompanionBuilder,
          (SyncNote, BaseReferences<_$AppDatabase, $SyncNotesTable, SyncNote>),
          SyncNote,
          PrefetchHooks Function()
        > {
  $$SyncNotesTableTableManager(_$AppDatabase db, $SyncNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncNotesCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String name,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SyncNotesCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncNotesTable, SyncNote>(table),
                  BaseReferences<_$AppDatabase, $SyncNotesTable, SyncNote>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncNotesTable,
      SyncNote,
      $$SyncNotesTableFilterComposer,
      $$SyncNotesTableOrderingComposer,
      $$SyncNotesTableAnnotationComposer,
      $$SyncNotesTableCreateCompanionBuilder,
      $$SyncNotesTableUpdateCompanionBuilder,
      (SyncNote, BaseReferences<_$AppDatabase, $SyncNotesTable, SyncNote>),
      SyncNote,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsRowsTableTableManager get settingsRows =>
      $$SettingsRowsTableTableManager(_db, _db.settingsRows);
  $$AccountRowsTableTableManager get accountRows =>
      $$AccountRowsTableTableManager(_db, _db.accountRows);
  $$FarmRowsTableTableManager get farmRows => $$FarmRowsTableTableManager(_db, _db.farmRows);
  $$BorderPointRowsTableTableManager get borderPointRows =>
      $$BorderPointRowsTableTableManager(_db, _db.borderPointRows);
  $$RecordRowsTableTableManager get recordRows =>
      $$RecordRowsTableTableManager(_db, _db.recordRows);
  $$JobRowsTableTableManager get jobRows => $$JobRowsTableTableManager(_db, _db.jobRows);
  $$PhotoRowsTableTableManager get photoRows => $$PhotoRowsTableTableManager(_db, _db.photoRows);
  $$WeatherRowsTableTableManager get weatherRows =>
      $$WeatherRowsTableTableManager(_db, _db.weatherRows);
  $$OutboxRowsTableTableManager get outboxRows =>
      $$OutboxRowsTableTableManager(_db, _db.outboxRows);
  $$SyncNotesTableTableManager get syncNotes => $$SyncNotesTableTableManager(_db, _db.syncNotes);
}
