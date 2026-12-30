// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsRowsTable extends SettingsRows
    with TableInfo<$SettingsRowsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _prayerRemindersMeta = const VerificationMeta(
    'prayerReminders',
  );
  @override
  late final GeneratedColumn<bool> prayerReminders = GeneratedColumn<bool>(
    'prayer_reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prayer_reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _seerahVersionMeta = const VerificationMeta(
    'seerahVersion',
  );
  @override
  late final GeneratedColumn<String> seerahVersion = GeneratedColumn<String>(
    'seerah_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    prayerReminders,
    seerahVersion,
  ];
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('prayer_reminders')) {
      context.handle(
        _prayerRemindersMeta,
        prayerReminders.isAcceptableOrUnknown(
          data['prayer_reminders']!,
          _prayerRemindersMeta,
        ),
      );
    }
    if (data.containsKey('seerah_version')) {
      context.handle(
        _seerahVersionMeta,
        seerahVersion.isAcceptableOrUnknown(
          data['seerah_version']!,
          _seerahVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      prayerReminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prayer_reminders'],
      )!,
      seerahVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seerah_version'],
      )!,
    );
  }

  @override
  $SettingsRowsTable createAlias(String alias) {
    return $SettingsRowsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final String themeMode;
  final bool prayerReminders;

  /// إصدار ملف محتوى السيرة المحمّل، لتحديثه عند تغيّر الملف.
  final String seerahVersion;
  const SettingsRow({
    required this.id,
    required this.themeMode,
    required this.prayerReminders,
    required this.seerahVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_mode'] = Variable<String>(themeMode);
    map['prayer_reminders'] = Variable<bool>(prayerReminders);
    map['seerah_version'] = Variable<String>(seerahVersion);
    return map;
  }

  SettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingsRowsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      prayerReminders: Value(prayerReminders),
      seerahVersion: Value(seerahVersion),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      prayerReminders: serializer.fromJson<bool>(json['prayerReminders']),
      seerahVersion: serializer.fromJson<String>(json['seerahVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(themeMode),
      'prayerReminders': serializer.toJson<bool>(prayerReminders),
      'seerahVersion': serializer.toJson<String>(seerahVersion),
    };
  }

  SettingsRow copyWith({
    int? id,
    String? themeMode,
    bool? prayerReminders,
    String? seerahVersion,
  }) => SettingsRow(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    prayerReminders: prayerReminders ?? this.prayerReminders,
    seerahVersion: seerahVersion ?? this.seerahVersion,
  );
  SettingsRow copyWithCompanion(SettingsRowsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      prayerReminders: data.prayerReminders.present
          ? data.prayerReminders.value
          : this.prayerReminders,
      seerahVersion: data.seerahVersion.present
          ? data.seerahVersion.value
          : this.seerahVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('prayerReminders: $prayerReminders, ')
          ..write('seerahVersion: $seerahVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, themeMode, prayerReminders, seerahVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.prayerReminders == this.prayerReminders &&
          other.seerahVersion == this.seerahVersion);
}

class SettingsRowsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<String> themeMode;
  final Value<bool> prayerReminders;
  final Value<String> seerahVersion;
  const SettingsRowsCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.prayerReminders = const Value.absent(),
    this.seerahVersion = const Value.absent(),
  });
  SettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.prayerReminders = const Value.absent(),
    this.seerahVersion = const Value.absent(),
  });
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<bool>? prayerReminders,
    Expression<String>? seerahVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (prayerReminders != null) 'prayer_reminders': prayerReminders,
      if (seerahVersion != null) 'seerah_version': seerahVersion,
    });
  }

  SettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? themeMode,
    Value<bool>? prayerReminders,
    Value<String>? seerahVersion,
  }) {
    return SettingsRowsCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      prayerReminders: prayerReminders ?? this.prayerReminders,
      seerahVersion: seerahVersion ?? this.seerahVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (prayerReminders.present) {
      map['prayer_reminders'] = Variable<bool>(prayerReminders.value);
    }
    if (seerahVersion.present) {
      map['seerah_version'] = Variable<String>(seerahVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('prayerReminders: $prayerReminders, ')
          ..write('seerahVersion: $seerahVersion')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogsTable extends ActivityLogs
    with TableInfo<$ActivityLogsTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, type, itemId, value, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {type, itemId, day},
  ];
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $ActivityLogsTable createAlias(String alias) {
    return $ActivityLogsTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final int id;
  final String type;
  final String itemId;
  final int value;
  final String day;
  const ActivityRow({
    required this.id,
    required this.type,
    required this.itemId,
    required this.value,
    required this.day,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['item_id'] = Variable<String>(itemId);
    map['value'] = Variable<int>(value);
    map['day'] = Variable<String>(day);
    return map;
  }

  ActivityLogsCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogsCompanion(
      id: Value(id),
      type: Value(type),
      itemId: Value(itemId),
      value: Value(value),
      day: Value(day),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      itemId: serializer.fromJson<String>(json['itemId']),
      value: serializer.fromJson<int>(json['value']),
      day: serializer.fromJson<String>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'itemId': serializer.toJson<String>(itemId),
      'value': serializer.toJson<int>(value),
      'day': serializer.toJson<String>(day),
    };
  }

  ActivityRow copyWith({
    int? id,
    String? type,
    String? itemId,
    int? value,
    String? day,
  }) => ActivityRow(
    id: id ?? this.id,
    type: type ?? this.type,
    itemId: itemId ?? this.itemId,
    value: value ?? this.value,
    day: day ?? this.day,
  );
  ActivityRow copyWithCompanion(ActivityLogsCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      value: data.value.present ? data.value.value : this.value,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('itemId: $itemId, ')
          ..write('value: $value, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, itemId, value, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.itemId == this.itemId &&
          other.value == this.value &&
          other.day == this.day);
}

class ActivityLogsCompanion extends UpdateCompanion<ActivityRow> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> itemId;
  final Value<int> value;
  final Value<String> day;
  const ActivityLogsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.itemId = const Value.absent(),
    this.value = const Value.absent(),
    this.day = const Value.absent(),
  });
  ActivityLogsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String itemId,
    required int value,
    required String day,
  }) : type = Value(type),
       itemId = Value(itemId),
       value = Value(value),
       day = Value(day);
  static Insertable<ActivityRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? itemId,
    Expression<int>? value,
    Expression<String>? day,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (itemId != null) 'item_id': itemId,
      if (value != null) 'value': value,
      if (day != null) 'day': day,
    });
  }

  ActivityLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? itemId,
    Value<int>? value,
    Value<String>? day,
  }) {
    return ActivityLogsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      itemId: itemId ?? this.itemId,
      value: value ?? this.value,
      day: day ?? this.day,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('itemId: $itemId, ')
          ..write('value: $value, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }
}

class $KhatmahsTable extends Khatmahs
    with TableInfo<$KhatmahsTable, KhatmahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startSurahMeta = const VerificationMeta(
    'startSurah',
  );
  @override
  late final GeneratedColumn<int> startSurah = GeneratedColumn<int>(
    'start_surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _startAyahMeta = const VerificationMeta(
    'startAyah',
  );
  @override
  late final GeneratedColumn<int> startAyah = GeneratedColumn<int>(
    'start_ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _pausedDaysMeta = const VerificationMeta(
    'pausedDays',
  );
  @override
  late final GeneratedColumn<int> pausedDays = GeneratedColumn<int>(
    'paused_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    startSurah,
    startAyah,
    createdAt,
    days,
    status,
    pausedDays,
    completedAt,
    pausedAt,
    reminderEnabled,
    reminderMinute,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatmahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('start_surah')) {
      context.handle(
        _startSurahMeta,
        startSurah.isAcceptableOrUnknown(data['start_surah']!, _startSurahMeta),
      );
    }
    if (data.containsKey('start_ayah')) {
      context.handle(
        _startAyahMeta,
        startAyah.isAcceptableOrUnknown(data['start_ayah']!, _startAyahMeta),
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
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('paused_days')) {
      context.handle(
        _pausedDaysMeta,
        pausedDays.isAcceptableOrUnknown(data['paused_days']!, _pausedDaysMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmahRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      startSurah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_surah'],
      )!,
      startAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ayah'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pausedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_days'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
    );
  }

  @override
  $KhatmahsTable createAlias(String alias) {
    return $KhatmahsTable(attachedDatabase, alias);
  }
}

class KhatmahRow extends DataClass implements Insertable<KhatmahRow> {
  final int id;
  final String name;
  final String type;
  final int startSurah;
  final int startAyah;
  final DateTime createdAt;
  final int? days;
  final String status;
  final int pausedDays;
  final DateTime? completedAt;
  final DateTime? pausedAt;
  final bool reminderEnabled;
  final int reminderMinute;
  const KhatmahRow({
    required this.id,
    required this.name,
    required this.type,
    required this.startSurah,
    required this.startAyah,
    required this.createdAt,
    this.days,
    required this.status,
    required this.pausedDays,
    this.completedAt,
    this.pausedAt,
    required this.reminderEnabled,
    required this.reminderMinute,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['start_surah'] = Variable<int>(startSurah);
    map['start_ayah'] = Variable<int>(startAyah);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || days != null) {
      map['days'] = Variable<int>(days);
    }
    map['status'] = Variable<String>(status);
    map['paused_days'] = Variable<int>(pausedDays);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    return map;
  }

  KhatmahsCompanion toCompanion(bool nullToAbsent) {
    return KhatmahsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      startSurah: Value(startSurah),
      startAyah: Value(startAyah),
      createdAt: Value(createdAt),
      days: days == null && nullToAbsent ? const Value.absent() : Value(days),
      status: Value(status),
      pausedDays: Value(pausedDays),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      reminderEnabled: Value(reminderEnabled),
      reminderMinute: Value(reminderMinute),
    );
  }

  factory KhatmahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmahRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      startSurah: serializer.fromJson<int>(json['startSurah']),
      startAyah: serializer.fromJson<int>(json['startAyah']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      days: serializer.fromJson<int?>(json['days']),
      status: serializer.fromJson<String>(json['status']),
      pausedDays: serializer.fromJson<int>(json['pausedDays']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'startSurah': serializer.toJson<int>(startSurah),
      'startAyah': serializer.toJson<int>(startAyah),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'days': serializer.toJson<int?>(days),
      'status': serializer.toJson<String>(status),
      'pausedDays': serializer.toJson<int>(pausedDays),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
    };
  }

  KhatmahRow copyWith({
    int? id,
    String? name,
    String? type,
    int? startSurah,
    int? startAyah,
    DateTime? createdAt,
    Value<int?> days = const Value.absent(),
    String? status,
    int? pausedDays,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> pausedAt = const Value.absent(),
    bool? reminderEnabled,
    int? reminderMinute,
  }) => KhatmahRow(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    startSurah: startSurah ?? this.startSurah,
    startAyah: startAyah ?? this.startAyah,
    createdAt: createdAt ?? this.createdAt,
    days: days.present ? days.value : this.days,
    status: status ?? this.status,
    pausedDays: pausedDays ?? this.pausedDays,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );
  KhatmahRow copyWithCompanion(KhatmahsCompanion data) {
    return KhatmahRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      startSurah: data.startSurah.present
          ? data.startSurah.value
          : this.startSurah,
      startAyah: data.startAyah.present ? data.startAyah.value : this.startAyah,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      days: data.days.present ? data.days.value : this.days,
      status: data.status.present ? data.status.value : this.status,
      pausedDays: data.pausedDays.present
          ? data.pausedDays.value
          : this.pausedDays,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startSurah: $startSurah, ')
          ..write('startAyah: $startAyah, ')
          ..write('createdAt: $createdAt, ')
          ..write('days: $days, ')
          ..write('status: $status, ')
          ..write('pausedDays: $pausedDays, ')
          ..write('completedAt: $completedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderMinute: $reminderMinute')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    startSurah,
    startAyah,
    createdAt,
    days,
    status,
    pausedDays,
    completedAt,
    pausedAt,
    reminderEnabled,
    reminderMinute,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmahRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.startSurah == this.startSurah &&
          other.startAyah == this.startAyah &&
          other.createdAt == this.createdAt &&
          other.days == this.days &&
          other.status == this.status &&
          other.pausedDays == this.pausedDays &&
          other.completedAt == this.completedAt &&
          other.pausedAt == this.pausedAt &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderMinute == this.reminderMinute);
}

class KhatmahsCompanion extends UpdateCompanion<KhatmahRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> startSurah;
  final Value<int> startAyah;
  final Value<DateTime> createdAt;
  final Value<int?> days;
  final Value<String> status;
  final Value<int> pausedDays;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> pausedAt;
  final Value<bool> reminderEnabled;
  final Value<int> reminderMinute;
  const KhatmahsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.startSurah = const Value.absent(),
    this.startAyah = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.days = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedDays = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderMinute = const Value.absent(),
  });
  KhatmahsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    this.startSurah = const Value.absent(),
    this.startAyah = const Value.absent(),
    required DateTime createdAt,
    this.days = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedDays = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderMinute = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<KhatmahRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? startSurah,
    Expression<int>? startAyah,
    Expression<DateTime>? createdAt,
    Expression<int>? days,
    Expression<String>? status,
    Expression<int>? pausedDays,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? pausedAt,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderMinute,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (startSurah != null) 'start_surah': startSurah,
      if (startAyah != null) 'start_ayah': startAyah,
      if (createdAt != null) 'created_at': createdAt,
      if (days != null) 'days': days,
      if (status != null) 'status': status,
      if (pausedDays != null) 'paused_days': pausedDays,
      if (completedAt != null) 'completed_at': completedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
    });
  }

  KhatmahsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? startSurah,
    Value<int>? startAyah,
    Value<DateTime>? createdAt,
    Value<int?>? days,
    Value<String>? status,
    Value<int>? pausedDays,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? pausedAt,
    Value<bool>? reminderEnabled,
    Value<int>? reminderMinute,
  }) {
    return KhatmahsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      startSurah: startSurah ?? this.startSurah,
      startAyah: startAyah ?? this.startAyah,
      createdAt: createdAt ?? this.createdAt,
      days: days ?? this.days,
      status: status ?? this.status,
      pausedDays: pausedDays ?? this.pausedDays,
      completedAt: completedAt ?? this.completedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startSurah.present) {
      map['start_surah'] = Variable<int>(startSurah.value);
    }
    if (startAyah.present) {
      map['start_ayah'] = Variable<int>(startAyah.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pausedDays.present) {
      map['paused_days'] = Variable<int>(pausedDays.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startSurah: $startSurah, ')
          ..write('startAyah: $startAyah, ')
          ..write('createdAt: $createdAt, ')
          ..write('days: $days, ')
          ..write('status: $status, ')
          ..write('pausedDays: $pausedDays, ')
          ..write('completedAt: $completedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderMinute: $reminderMinute')
          ..write(')'))
        .toString();
  }
}

class $KhatmahProgressTable extends KhatmahProgress
    with TableInfo<$KhatmahProgressTable, KhatmahProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmahProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _khatmahIdMeta = const VerificationMeta(
    'khatmahId',
  );
  @override
  late final GeneratedColumn<int> khatmahId = GeneratedColumn<int>(
    'khatmah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetMeta = const VerificationMeta('offset');
  @override
  late final GeneratedColumn<int> offset = GeneratedColumn<int>(
    'offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    khatmahId,
    surah,
    ayah,
    offset,
    source,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatmah_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmahProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('khatmah_id')) {
      context.handle(
        _khatmahIdMeta,
        khatmahId.isAcceptableOrUnknown(data['khatmah_id']!, _khatmahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmahIdMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('offset')) {
      context.handle(
        _offsetMeta,
        offset.isAcceptableOrUnknown(data['offset']!, _offsetMeta),
      );
    } else if (isInserting) {
      context.missing(_offsetMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmahProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmahProgressRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      khatmahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}khatmah_id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      offset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KhatmahProgressTable createAlias(String alias) {
    return $KhatmahProgressTable(attachedDatabase, alias);
  }
}

class KhatmahProgressRow extends DataClass
    implements Insertable<KhatmahProgressRow> {
  final int id;
  final int khatmahId;
  final int surah;
  final int ayah;
  final int offset;
  final String source;
  final DateTime updatedAt;
  const KhatmahProgressRow({
    required this.id,
    required this.khatmahId,
    required this.surah,
    required this.ayah,
    required this.offset,
    required this.source,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['khatmah_id'] = Variable<int>(khatmahId);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['offset'] = Variable<int>(offset);
    map['source'] = Variable<String>(source);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KhatmahProgressCompanion toCompanion(bool nullToAbsent) {
    return KhatmahProgressCompanion(
      id: Value(id),
      khatmahId: Value(khatmahId),
      surah: Value(surah),
      ayah: Value(ayah),
      offset: Value(offset),
      source: Value(source),
      updatedAt: Value(updatedAt),
    );
  }

  factory KhatmahProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmahProgressRow(
      id: serializer.fromJson<int>(json['id']),
      khatmahId: serializer.fromJson<int>(json['khatmahId']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      offset: serializer.fromJson<int>(json['offset']),
      source: serializer.fromJson<String>(json['source']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'khatmahId': serializer.toJson<int>(khatmahId),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'offset': serializer.toJson<int>(offset),
      'source': serializer.toJson<String>(source),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  KhatmahProgressRow copyWith({
    int? id,
    int? khatmahId,
    int? surah,
    int? ayah,
    int? offset,
    String? source,
    DateTime? updatedAt,
  }) => KhatmahProgressRow(
    id: id ?? this.id,
    khatmahId: khatmahId ?? this.khatmahId,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    offset: offset ?? this.offset,
    source: source ?? this.source,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  KhatmahProgressRow copyWithCompanion(KhatmahProgressCompanion data) {
    return KhatmahProgressRow(
      id: data.id.present ? data.id.value : this.id,
      khatmahId: data.khatmahId.present ? data.khatmahId.value : this.khatmahId,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      offset: data.offset.present ? data.offset.value : this.offset,
      source: data.source.present ? data.source.value : this.source,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahProgressRow(')
          ..write('id: $id, ')
          ..write('khatmahId: $khatmahId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('offset: $offset, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, khatmahId, surah, ayah, offset, source, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmahProgressRow &&
          other.id == this.id &&
          other.khatmahId == this.khatmahId &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.offset == this.offset &&
          other.source == this.source &&
          other.updatedAt == this.updatedAt);
}

class KhatmahProgressCompanion extends UpdateCompanion<KhatmahProgressRow> {
  final Value<int> id;
  final Value<int> khatmahId;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<int> offset;
  final Value<String> source;
  final Value<DateTime> updatedAt;
  const KhatmahProgressCompanion({
    this.id = const Value.absent(),
    this.khatmahId = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.offset = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  KhatmahProgressCompanion.insert({
    this.id = const Value.absent(),
    required int khatmahId,
    required int surah,
    required int ayah,
    required int offset,
    this.source = const Value.absent(),
    required DateTime updatedAt,
  }) : khatmahId = Value(khatmahId),
       surah = Value(surah),
       ayah = Value(ayah),
       offset = Value(offset),
       updatedAt = Value(updatedAt);
  static Insertable<KhatmahProgressRow> custom({
    Expression<int>? id,
    Expression<int>? khatmahId,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<int>? offset,
    Expression<String>? source,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (khatmahId != null) 'khatmah_id': khatmahId,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (offset != null) 'offset': offset,
      if (source != null) 'source': source,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  KhatmahProgressCompanion copyWith({
    Value<int>? id,
    Value<int>? khatmahId,
    Value<int>? surah,
    Value<int>? ayah,
    Value<int>? offset,
    Value<String>? source,
    Value<DateTime>? updatedAt,
  }) {
    return KhatmahProgressCompanion(
      id: id ?? this.id,
      khatmahId: khatmahId ?? this.khatmahId,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      offset: offset ?? this.offset,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (khatmahId.present) {
      map['khatmah_id'] = Variable<int>(khatmahId.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (offset.present) {
      map['offset'] = Variable<int>(offset.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahProgressCompanion(')
          ..write('id: $id, ')
          ..write('khatmahId: $khatmahId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('offset: $offset, ')
          ..write('source: $source, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $KhatmahScheduleTable extends KhatmahSchedule
    with TableInfo<$KhatmahScheduleTable, KhatmahScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmahScheduleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _khatmahIdMeta = const VerificationMeta(
    'khatmahId',
  );
  @override
  late final GeneratedColumn<int> khatmahId = GeneratedColumn<int>(
    'khatmah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromOffsetMeta = const VerificationMeta(
    'fromOffset',
  );
  @override
  late final GeneratedColumn<int> fromOffset = GeneratedColumn<int>(
    'from_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toOffsetMeta = const VerificationMeta(
    'toOffset',
  );
  @override
  late final GeneratedColumn<int> toOffset = GeneratedColumn<int>(
    'to_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    khatmahId,
    day,
    fromOffset,
    toOffset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatmah_schedule';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmahScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('khatmah_id')) {
      context.handle(
        _khatmahIdMeta,
        khatmahId.isAcceptableOrUnknown(data['khatmah_id']!, _khatmahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmahIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('from_offset')) {
      context.handle(
        _fromOffsetMeta,
        fromOffset.isAcceptableOrUnknown(data['from_offset']!, _fromOffsetMeta),
      );
    } else if (isInserting) {
      context.missing(_fromOffsetMeta);
    }
    if (data.containsKey('to_offset')) {
      context.handle(
        _toOffsetMeta,
        toOffset.isAcceptableOrUnknown(data['to_offset']!, _toOffsetMeta),
      );
    } else if (isInserting) {
      context.missing(_toOffsetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmahScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmahScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      khatmahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}khatmah_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      fromOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_offset'],
      )!,
      toOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_offset'],
      )!,
    );
  }

  @override
  $KhatmahScheduleTable createAlias(String alias) {
    return $KhatmahScheduleTable(attachedDatabase, alias);
  }
}

class KhatmahScheduleRow extends DataClass
    implements Insertable<KhatmahScheduleRow> {
  final int id;
  final int khatmahId;
  final int day;
  final int fromOffset;
  final int toOffset;
  const KhatmahScheduleRow({
    required this.id,
    required this.khatmahId,
    required this.day,
    required this.fromOffset,
    required this.toOffset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['khatmah_id'] = Variable<int>(khatmahId);
    map['day'] = Variable<int>(day);
    map['from_offset'] = Variable<int>(fromOffset);
    map['to_offset'] = Variable<int>(toOffset);
    return map;
  }

  KhatmahScheduleCompanion toCompanion(bool nullToAbsent) {
    return KhatmahScheduleCompanion(
      id: Value(id),
      khatmahId: Value(khatmahId),
      day: Value(day),
      fromOffset: Value(fromOffset),
      toOffset: Value(toOffset),
    );
  }

  factory KhatmahScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmahScheduleRow(
      id: serializer.fromJson<int>(json['id']),
      khatmahId: serializer.fromJson<int>(json['khatmahId']),
      day: serializer.fromJson<int>(json['day']),
      fromOffset: serializer.fromJson<int>(json['fromOffset']),
      toOffset: serializer.fromJson<int>(json['toOffset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'khatmahId': serializer.toJson<int>(khatmahId),
      'day': serializer.toJson<int>(day),
      'fromOffset': serializer.toJson<int>(fromOffset),
      'toOffset': serializer.toJson<int>(toOffset),
    };
  }

  KhatmahScheduleRow copyWith({
    int? id,
    int? khatmahId,
    int? day,
    int? fromOffset,
    int? toOffset,
  }) => KhatmahScheduleRow(
    id: id ?? this.id,
    khatmahId: khatmahId ?? this.khatmahId,
    day: day ?? this.day,
    fromOffset: fromOffset ?? this.fromOffset,
    toOffset: toOffset ?? this.toOffset,
  );
  KhatmahScheduleRow copyWithCompanion(KhatmahScheduleCompanion data) {
    return KhatmahScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      khatmahId: data.khatmahId.present ? data.khatmahId.value : this.khatmahId,
      day: data.day.present ? data.day.value : this.day,
      fromOffset: data.fromOffset.present
          ? data.fromOffset.value
          : this.fromOffset,
      toOffset: data.toOffset.present ? data.toOffset.value : this.toOffset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahScheduleRow(')
          ..write('id: $id, ')
          ..write('khatmahId: $khatmahId, ')
          ..write('day: $day, ')
          ..write('fromOffset: $fromOffset, ')
          ..write('toOffset: $toOffset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, khatmahId, day, fromOffset, toOffset);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmahScheduleRow &&
          other.id == this.id &&
          other.khatmahId == this.khatmahId &&
          other.day == this.day &&
          other.fromOffset == this.fromOffset &&
          other.toOffset == this.toOffset);
}

class KhatmahScheduleCompanion extends UpdateCompanion<KhatmahScheduleRow> {
  final Value<int> id;
  final Value<int> khatmahId;
  final Value<int> day;
  final Value<int> fromOffset;
  final Value<int> toOffset;
  const KhatmahScheduleCompanion({
    this.id = const Value.absent(),
    this.khatmahId = const Value.absent(),
    this.day = const Value.absent(),
    this.fromOffset = const Value.absent(),
    this.toOffset = const Value.absent(),
  });
  KhatmahScheduleCompanion.insert({
    this.id = const Value.absent(),
    required int khatmahId,
    required int day,
    required int fromOffset,
    required int toOffset,
  }) : khatmahId = Value(khatmahId),
       day = Value(day),
       fromOffset = Value(fromOffset),
       toOffset = Value(toOffset);
  static Insertable<KhatmahScheduleRow> custom({
    Expression<int>? id,
    Expression<int>? khatmahId,
    Expression<int>? day,
    Expression<int>? fromOffset,
    Expression<int>? toOffset,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (khatmahId != null) 'khatmah_id': khatmahId,
      if (day != null) 'day': day,
      if (fromOffset != null) 'from_offset': fromOffset,
      if (toOffset != null) 'to_offset': toOffset,
    });
  }

  KhatmahScheduleCompanion copyWith({
    Value<int>? id,
    Value<int>? khatmahId,
    Value<int>? day,
    Value<int>? fromOffset,
    Value<int>? toOffset,
  }) {
    return KhatmahScheduleCompanion(
      id: id ?? this.id,
      khatmahId: khatmahId ?? this.khatmahId,
      day: day ?? this.day,
      fromOffset: fromOffset ?? this.fromOffset,
      toOffset: toOffset ?? this.toOffset,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (khatmahId.present) {
      map['khatmah_id'] = Variable<int>(khatmahId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (fromOffset.present) {
      map['from_offset'] = Variable<int>(fromOffset.value);
    }
    if (toOffset.present) {
      map['to_offset'] = Variable<int>(toOffset.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmahScheduleCompanion(')
          ..write('id: $id, ')
          ..write('khatmahId: $khatmahId, ')
          ..write('day: $day, ')
          ..write('fromOffset: $fromOffset, ')
          ..write('toOffset: $toOffset')
          ..write(')'))
        .toString();
  }
}

class $SeerahCategoriesTable extends SeerahCategories
    with TableInfo<$SeerahCategoriesTable, SeerahCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeerahCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eraMeta = const VerificationMeta('era');
  @override
  late final GeneratedColumn<String> era = GeneratedColumn<String>(
    'era',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, summary, era, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seerah_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeerahCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('era')) {
      context.handle(
        _eraMeta,
        era.isAcceptableOrUnknown(data['era']!, _eraMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeerahCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeerahCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      era: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}era'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SeerahCategoriesTable createAlias(String alias) {
    return $SeerahCategoriesTable(attachedDatabase, alias);
  }
}

class SeerahCategoryRow extends DataClass
    implements Insertable<SeerahCategoryRow> {
  final String id;
  final String title;
  final String? summary;
  final String? era;
  final int position;
  const SeerahCategoryRow({
    required this.id,
    required this.title,
    this.summary,
    this.era,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || era != null) {
      map['era'] = Variable<String>(era);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  SeerahCategoriesCompanion toCompanion(bool nullToAbsent) {
    return SeerahCategoriesCompanion(
      id: Value(id),
      title: Value(title),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      era: era == null && nullToAbsent ? const Value.absent() : Value(era),
      position: Value(position),
    );
  }

  factory SeerahCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeerahCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String?>(json['summary']),
      era: serializer.fromJson<String?>(json['era']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String?>(summary),
      'era': serializer.toJson<String?>(era),
      'position': serializer.toJson<int>(position),
    };
  }

  SeerahCategoryRow copyWith({
    String? id,
    String? title,
    Value<String?> summary = const Value.absent(),
    Value<String?> era = const Value.absent(),
    int? position,
  }) => SeerahCategoryRow(
    id: id ?? this.id,
    title: title ?? this.title,
    summary: summary.present ? summary.value : this.summary,
    era: era.present ? era.value : this.era,
    position: position ?? this.position,
  );
  SeerahCategoryRow copyWithCompanion(SeerahCategoriesCompanion data) {
    return SeerahCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      era: data.era.present ? data.era.value : this.era,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeerahCategoryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('era: $era, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, summary, era, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeerahCategoryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.era == this.era &&
          other.position == this.position);
}

class SeerahCategoriesCompanion extends UpdateCompanion<SeerahCategoryRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> summary;
  final Value<String?> era;
  final Value<int> position;
  final Value<int> rowid;
  const SeerahCategoriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.era = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeerahCategoriesCompanion.insert({
    required String id,
    required String title,
    this.summary = const Value.absent(),
    this.era = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<SeerahCategoryRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? era,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (era != null) 'era': era,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeerahCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? summary,
    Value<String?>? era,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SeerahCategoriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      era: era ?? this.era,
      position: position ?? this.position,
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
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (era.present) {
      map['era'] = Variable<String>(era.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeerahCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('era: $era, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeerahEventsTable extends SeerahEvents
    with TableInfo<$SeerahEventsTable, SeerahEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeerahEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonsMeta = const VerificationMeta(
    'lessons',
  );
  @override
  late final GeneratedColumn<String> lessons = GeneratedColumn<String>(
    'lessons',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateLabelMeta = const VerificationMeta(
    'dateLabel',
  );
  @override
  late final GeneratedColumn<String> dateLabel = GeneratedColumn<String>(
    'date_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _draftMeta = const VerificationMeta('draft');
  @override
  late final GeneratedColumn<bool> draft = GeneratedColumn<bool>(
    'draft',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("draft" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    title,
    body,
    lessons,
    place,
    dateLabel,
    draft,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seerah_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeerahEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('lessons')) {
      context.handle(
        _lessonsMeta,
        lessons.isAcceptableOrUnknown(data['lessons']!, _lessonsMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('date_label')) {
      context.handle(
        _dateLabelMeta,
        dateLabel.isAcceptableOrUnknown(data['date_label']!, _dateLabelMeta),
      );
    }
    if (data.containsKey('draft')) {
      context.handle(
        _draftMeta,
        draft.isAcceptableOrUnknown(data['draft']!, _draftMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeerahEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeerahEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      lessons: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lessons'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      dateLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_label'],
      ),
      draft: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}draft'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SeerahEventsTable createAlias(String alias) {
    return $SeerahEventsTable(attachedDatabase, alias);
  }
}

class SeerahEventRow extends DataClass implements Insertable<SeerahEventRow> {
  final String id;
  final String categoryId;
  final String title;
  final String body;
  final String? lessons;
  final String? place;
  final String? dateLabel;
  final bool draft;
  final int position;
  const SeerahEventRow({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.body,
    this.lessons,
    this.place,
    this.dateLabel,
    required this.draft,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || lessons != null) {
      map['lessons'] = Variable<String>(lessons);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || dateLabel != null) {
      map['date_label'] = Variable<String>(dateLabel);
    }
    map['draft'] = Variable<bool>(draft);
    map['position'] = Variable<int>(position);
    return map;
  }

  SeerahEventsCompanion toCompanion(bool nullToAbsent) {
    return SeerahEventsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      title: Value(title),
      body: Value(body),
      lessons: lessons == null && nullToAbsent
          ? const Value.absent()
          : Value(lessons),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      dateLabel: dateLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(dateLabel),
      draft: Value(draft),
      position: Value(position),
    );
  }

  factory SeerahEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeerahEventRow(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      lessons: serializer.fromJson<String?>(json['lessons']),
      place: serializer.fromJson<String?>(json['place']),
      dateLabel: serializer.fromJson<String?>(json['dateLabel']),
      draft: serializer.fromJson<bool>(json['draft']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'lessons': serializer.toJson<String?>(lessons),
      'place': serializer.toJson<String?>(place),
      'dateLabel': serializer.toJson<String?>(dateLabel),
      'draft': serializer.toJson<bool>(draft),
      'position': serializer.toJson<int>(position),
    };
  }

  SeerahEventRow copyWith({
    String? id,
    String? categoryId,
    String? title,
    String? body,
    Value<String?> lessons = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<String?> dateLabel = const Value.absent(),
    bool? draft,
    int? position,
  }) => SeerahEventRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    title: title ?? this.title,
    body: body ?? this.body,
    lessons: lessons.present ? lessons.value : this.lessons,
    place: place.present ? place.value : this.place,
    dateLabel: dateLabel.present ? dateLabel.value : this.dateLabel,
    draft: draft ?? this.draft,
    position: position ?? this.position,
  );
  SeerahEventRow copyWithCompanion(SeerahEventsCompanion data) {
    return SeerahEventRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      lessons: data.lessons.present ? data.lessons.value : this.lessons,
      place: data.place.present ? data.place.value : this.place,
      dateLabel: data.dateLabel.present ? data.dateLabel.value : this.dateLabel,
      draft: data.draft.present ? data.draft.value : this.draft,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeerahEventRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('lessons: $lessons, ')
          ..write('place: $place, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('draft: $draft, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    title,
    body,
    lessons,
    place,
    dateLabel,
    draft,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeerahEventRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.body == this.body &&
          other.lessons == this.lessons &&
          other.place == this.place &&
          other.dateLabel == this.dateLabel &&
          other.draft == this.draft &&
          other.position == this.position);
}

class SeerahEventsCompanion extends UpdateCompanion<SeerahEventRow> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> lessons;
  final Value<String?> place;
  final Value<String?> dateLabel;
  final Value<bool> draft;
  final Value<int> position;
  final Value<int> rowid;
  const SeerahEventsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.lessons = const Value.absent(),
    this.place = const Value.absent(),
    this.dateLabel = const Value.absent(),
    this.draft = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeerahEventsCompanion.insert({
    required String id,
    required String categoryId,
    required String title,
    required String body,
    this.lessons = const Value.absent(),
    this.place = const Value.absent(),
    this.dateLabel = const Value.absent(),
    this.draft = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       categoryId = Value(categoryId),
       title = Value(title),
       body = Value(body);
  static Insertable<SeerahEventRow> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? lessons,
    Expression<String>? place,
    Expression<String>? dateLabel,
    Expression<bool>? draft,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (lessons != null) 'lessons': lessons,
      if (place != null) 'place': place,
      if (dateLabel != null) 'date_label': dateLabel,
      if (draft != null) 'draft': draft,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeerahEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? lessons,
    Value<String?>? place,
    Value<String?>? dateLabel,
    Value<bool>? draft,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SeerahEventsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      body: body ?? this.body,
      lessons: lessons ?? this.lessons,
      place: place ?? this.place,
      dateLabel: dateLabel ?? this.dateLabel,
      draft: draft ?? this.draft,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (lessons.present) {
      map['lessons'] = Variable<String>(lessons.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (dateLabel.present) {
      map['date_label'] = Variable<String>(dateLabel.value);
    }
    if (draft.present) {
      map['draft'] = Variable<bool>(draft.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeerahEventsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('lessons: $lessons, ')
          ..write('place: $place, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('draft: $draft, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeerahSourcesTable extends SeerahSources
    with TableInfo<$SeerahSourcesTable, SeerahSourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeerahSourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, author, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seerah_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeerahSourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeerahSourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeerahSourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
    );
  }

  @override
  $SeerahSourcesTable createAlias(String alias) {
    return $SeerahSourcesTable(attachedDatabase, alias);
  }
}

class SeerahSourceRow extends DataClass implements Insertable<SeerahSourceRow> {
  final String id;
  final String title;
  final String? author;
  final String? kind;
  const SeerahSourceRow({
    required this.id,
    required this.title,
    this.author,
    this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    return map;
  }

  SeerahSourcesCompanion toCompanion(bool nullToAbsent) {
    return SeerahSourcesCompanion(
      id: Value(id),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
    );
  }

  factory SeerahSourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeerahSourceRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      kind: serializer.fromJson<String?>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'kind': serializer.toJson<String?>(kind),
    };
  }

  SeerahSourceRow copyWith({
    String? id,
    String? title,
    Value<String?> author = const Value.absent(),
    Value<String?> kind = const Value.absent(),
  }) => SeerahSourceRow(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    kind: kind.present ? kind.value : this.kind,
  );
  SeerahSourceRow copyWithCompanion(SeerahSourcesCompanion data) {
    return SeerahSourceRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeerahSourceRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, author, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeerahSourceRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.kind == this.kind);
}

class SeerahSourcesCompanion extends UpdateCompanion<SeerahSourceRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> author;
  final Value<String?> kind;
  final Value<int> rowid;
  const SeerahSourcesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeerahSourcesCompanion.insert({
    required String id,
    required String title,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<SeerahSourceRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeerahSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? author,
    Value<String?>? kind,
    Value<int>? rowid,
  }) {
    return SeerahSourcesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      kind: kind ?? this.kind,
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
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeerahSourcesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeerahEventSourcesTable extends SeerahEventSources
    with TableInfo<$SeerahEventSourcesTable, SeerahEventSourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeerahEventSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, eventId, sourceId, detail];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seerah_event_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeerahEventSourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeerahEventSourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeerahEventSourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
    );
  }

  @override
  $SeerahEventSourcesTable createAlias(String alias) {
    return $SeerahEventSourcesTable(attachedDatabase, alias);
  }
}

class SeerahEventSourceRow extends DataClass
    implements Insertable<SeerahEventSourceRow> {
  final int id;
  final String eventId;
  final String sourceId;
  final String? detail;
  const SeerahEventSourceRow({
    required this.id,
    required this.eventId,
    required this.sourceId,
    this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<String>(eventId);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    return map;
  }

  SeerahEventSourcesCompanion toCompanion(bool nullToAbsent) {
    return SeerahEventSourcesCompanion(
      id: Value(id),
      eventId: Value(eventId),
      sourceId: Value(sourceId),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
    );
  }

  factory SeerahEventSourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeerahEventSourceRow(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      detail: serializer.fromJson<String?>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventId': serializer.toJson<String>(eventId),
      'sourceId': serializer.toJson<String>(sourceId),
      'detail': serializer.toJson<String?>(detail),
    };
  }

  SeerahEventSourceRow copyWith({
    int? id,
    String? eventId,
    String? sourceId,
    Value<String?> detail = const Value.absent(),
  }) => SeerahEventSourceRow(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    sourceId: sourceId ?? this.sourceId,
    detail: detail.present ? detail.value : this.detail,
  );
  SeerahEventSourceRow copyWithCompanion(SeerahEventSourcesCompanion data) {
    return SeerahEventSourceRow(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeerahEventSourceRow(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('sourceId: $sourceId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, sourceId, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeerahEventSourceRow &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.sourceId == this.sourceId &&
          other.detail == this.detail);
}

class SeerahEventSourcesCompanion
    extends UpdateCompanion<SeerahEventSourceRow> {
  final Value<int> id;
  final Value<String> eventId;
  final Value<String> sourceId;
  final Value<String?> detail;
  const SeerahEventSourcesCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.detail = const Value.absent(),
  });
  SeerahEventSourcesCompanion.insert({
    this.id = const Value.absent(),
    required String eventId,
    required String sourceId,
    this.detail = const Value.absent(),
  }) : eventId = Value(eventId),
       sourceId = Value(sourceId);
  static Insertable<SeerahEventSourceRow> custom({
    Expression<int>? id,
    Expression<String>? eventId,
    Expression<String>? sourceId,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (sourceId != null) 'source_id': sourceId,
      if (detail != null) 'detail': detail,
    });
  }

  SeerahEventSourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? eventId,
    Value<String>? sourceId,
    Value<String?>? detail,
  }) {
    return SeerahEventSourcesCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      sourceId: sourceId ?? this.sourceId,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeerahEventSourcesCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('sourceId: $sourceId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $ReferenceCategoriesTable extends ReferenceCategories
    with TableInfo<$ReferenceCategoriesTable, ReferenceCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferenceCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReferenceCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ReferenceCategoriesTable createAlias(String alias) {
    return $ReferenceCategoriesTable(attachedDatabase, alias);
  }
}

class ReferenceCategoryRow extends DataClass
    implements Insertable<ReferenceCategoryRow> {
  final String id;
  final String title;
  final int position;
  const ReferenceCategoryRow({
    required this.id,
    required this.title,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['position'] = Variable<int>(position);
    return map;
  }

  ReferenceCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ReferenceCategoriesCompanion(
      id: Value(id),
      title: Value(title),
      position: Value(position),
    );
  }

  factory ReferenceCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'position': serializer.toJson<int>(position),
    };
  }

  ReferenceCategoryRow copyWith({String? id, String? title, int? position}) =>
      ReferenceCategoryRow(
        id: id ?? this.id,
        title: title ?? this.title,
        position: position ?? this.position,
      );
  ReferenceCategoryRow copyWithCompanion(ReferenceCategoriesCompanion data) {
    return ReferenceCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceCategoryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceCategoryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.position == this.position);
}

class ReferenceCategoriesCompanion
    extends UpdateCompanion<ReferenceCategoryRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> position;
  final Value<int> rowid;
  const ReferenceCategoriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceCategoriesCompanion.insert({
    required String id,
    required String title,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<ReferenceCategoryRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ReferenceCategoriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      position: position ?? this.position,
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
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReferenceBooksTable extends ReferenceBooks
    with TableInfo<$ReferenceBooksTable, ReferenceBookRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferenceBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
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
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    title,
    author,
    note,
    url,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceBookRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReferenceBookRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceBookRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ReferenceBooksTable createAlias(String alias) {
    return $ReferenceBooksTable(attachedDatabase, alias);
  }
}

class ReferenceBookRow extends DataClass
    implements Insertable<ReferenceBookRow> {
  final String id;
  final String categoryId;
  final String title;
  final String? author;
  final String? note;
  final String? url;
  final int position;
  const ReferenceBookRow({
    required this.id,
    required this.categoryId,
    required this.title,
    this.author,
    this.note,
    this.url,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  ReferenceBooksCompanion toCompanion(bool nullToAbsent) {
    return ReferenceBooksCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      position: Value(position),
    );
  }

  factory ReferenceBookRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceBookRow(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      note: serializer.fromJson<String?>(json['note']),
      url: serializer.fromJson<String?>(json['url']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'note': serializer.toJson<String?>(note),
      'url': serializer.toJson<String?>(url),
      'position': serializer.toJson<int>(position),
    };
  }

  ReferenceBookRow copyWith({
    String? id,
    String? categoryId,
    String? title,
    Value<String?> author = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> url = const Value.absent(),
    int? position,
  }) => ReferenceBookRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    note: note.present ? note.value : this.note,
    url: url.present ? url.value : this.url,
    position: position ?? this.position,
  );
  ReferenceBookRow copyWithCompanion(ReferenceBooksCompanion data) {
    return ReferenceBookRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      note: data.note.present ? data.note.value : this.note,
      url: data.url.present ? data.url.value : this.url,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceBookRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('note: $note, ')
          ..write('url: $url, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, title, author, note, url, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceBookRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.author == this.author &&
          other.note == this.note &&
          other.url == this.url &&
          other.position == this.position);
}

class ReferenceBooksCompanion extends UpdateCompanion<ReferenceBookRow> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> title;
  final Value<String?> author;
  final Value<String?> note;
  final Value<String?> url;
  final Value<int> position;
  final Value<int> rowid;
  const ReferenceBooksCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.note = const Value.absent(),
    this.url = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceBooksCompanion.insert({
    required String id,
    required String categoryId,
    required String title,
    this.author = const Value.absent(),
    this.note = const Value.absent(),
    this.url = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       categoryId = Value(categoryId),
       title = Value(title);
  static Insertable<ReferenceBookRow> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? note,
    Expression<String>? url,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (note != null) 'note': note,
      if (url != null) 'url': url,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceBooksCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? title,
    Value<String?>? author,
    Value<String?>? note,
    Value<String?>? url,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ReferenceBooksCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      author: author ?? this.author,
      note: note ?? this.note,
      url: url ?? this.url,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceBooksCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('note: $note, ')
          ..write('url: $url, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsRowsTable settingsRows = $SettingsRowsTable(this);
  late final $ActivityLogsTable activityLogs = $ActivityLogsTable(this);
  late final $KhatmahsTable khatmahs = $KhatmahsTable(this);
  late final $KhatmahProgressTable khatmahProgress = $KhatmahProgressTable(
    this,
  );
  late final $KhatmahScheduleTable khatmahSchedule = $KhatmahScheduleTable(
    this,
  );
  late final $SeerahCategoriesTable seerahCategories = $SeerahCategoriesTable(
    this,
  );
  late final $SeerahEventsTable seerahEvents = $SeerahEventsTable(this);
  late final $SeerahSourcesTable seerahSources = $SeerahSourcesTable(this);
  late final $SeerahEventSourcesTable seerahEventSources =
      $SeerahEventSourcesTable(this);
  late final $ReferenceCategoriesTable referenceCategories =
      $ReferenceCategoriesTable(this);
  late final $ReferenceBooksTable referenceBooks = $ReferenceBooksTable(this);
  late final Index activityTypeDay = Index(
    'activity_type_day',
    'CREATE INDEX activity_type_day ON activity_logs (type, day)',
  );
  late final Index khatmahProgressByKhatmah = Index(
    'khatmah_progress_by_khatmah',
    'CREATE INDEX khatmah_progress_by_khatmah ON khatmah_progress (khatmah_id)',
  );
  late final Index khatmahScheduleByKhatmah = Index(
    'khatmah_schedule_by_khatmah',
    'CREATE INDEX khatmah_schedule_by_khatmah ON khatmah_schedule (khatmah_id)',
  );
  late final Index seerahEventSourcesByEvent = Index(
    'seerah_event_sources_by_event',
    'CREATE INDEX seerah_event_sources_by_event ON seerah_event_sources (event_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsRows,
    activityLogs,
    khatmahs,
    khatmahProgress,
    khatmahSchedule,
    seerahCategories,
    seerahEvents,
    seerahSources,
    seerahEventSources,
    referenceCategories,
    referenceBooks,
    activityTypeDay,
    khatmahProgressByKhatmah,
    khatmahScheduleByKhatmah,
    seerahEventSourcesByEvent,
  ];
}

typedef $$SettingsRowsTableCreateCompanionBuilder =
    SettingsRowsCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<bool> prayerReminders,
      Value<String> seerahVersion,
    });
typedef $$SettingsRowsTableUpdateCompanionBuilder =
    SettingsRowsCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<bool> prayerReminders,
      Value<String> seerahVersion,
    });

class $$SettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get prayerReminders => $composableBuilder(
    column: $table.prayerReminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seerahVersion => $composableBuilder(
    column: $table.seerahVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get prayerReminders => $composableBuilder(
    column: $table.prayerReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seerahVersion => $composableBuilder(
    column: $table.seerahVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get prayerReminders => $composableBuilder(
    column: $table.prayerReminders,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seerahVersion => $composableBuilder(
    column: $table.seerahVersion,
    builder: (column) => column,
  );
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
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsRowsTableTableManager(_$AppDatabase db, $SettingsRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> prayerReminders = const Value.absent(),
                Value<String> seerahVersion = const Value.absent(),
              }) => SettingsRowsCompanion(
                id: id,
                themeMode: themeMode,
                prayerReminders: prayerReminders,
                seerahVersion: seerahVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> prayerReminders = const Value.absent(),
                Value<String> seerahVersion = const Value.absent(),
              }) => SettingsRowsCompanion.insert(
                id: id,
                themeMode: themeMode,
                prayerReminders: prayerReminders,
                seerahVersion: seerahVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$ActivityLogsTableCreateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      required String type,
      required String itemId,
      required int value,
      required String day,
    });
typedef $$ActivityLogsTableUpdateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> itemId,
      Value<int> value,
      Value<String> day,
    });

class $$ActivityLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$ActivityLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogsTable,
          ActivityRow,
          $$ActivityLogsTableFilterComposer,
          $$ActivityLogsTableOrderingComposer,
          $$ActivityLogsTableAnnotationComposer,
          $$ActivityLogsTableCreateCompanionBuilder,
          $$ActivityLogsTableUpdateCompanionBuilder,
          (
            ActivityRow,
            BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityRow>,
          ),
          ActivityRow,
          PrefetchHooks Function()
        > {
  $$ActivityLogsTableTableManager(_$AppDatabase db, $ActivityLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<String> day = const Value.absent(),
              }) => ActivityLogsCompanion(
                id: id,
                type: type,
                itemId: itemId,
                value: value,
                day: day,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String itemId,
                required int value,
                required String day,
              }) => ActivityLogsCompanion.insert(
                id: id,
                type: type,
                itemId: itemId,
                value: value,
                day: day,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogsTable,
      ActivityRow,
      $$ActivityLogsTableFilterComposer,
      $$ActivityLogsTableOrderingComposer,
      $$ActivityLogsTableAnnotationComposer,
      $$ActivityLogsTableCreateCompanionBuilder,
      $$ActivityLogsTableUpdateCompanionBuilder,
      (
        ActivityRow,
        BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityRow>,
      ),
      ActivityRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmahsTableCreateCompanionBuilder =
    KhatmahsCompanion Function({
      Value<int> id,
      required String name,
      required String type,
      Value<int> startSurah,
      Value<int> startAyah,
      required DateTime createdAt,
      Value<int?> days,
      Value<String> status,
      Value<int> pausedDays,
      Value<DateTime?> completedAt,
      Value<DateTime?> pausedAt,
      Value<bool> reminderEnabled,
      Value<int> reminderMinute,
    });
typedef $$KhatmahsTableUpdateCompanionBuilder =
    KhatmahsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> type,
      Value<int> startSurah,
      Value<int> startAyah,
      Value<DateTime> createdAt,
      Value<int?> days,
      Value<String> status,
      Value<int> pausedDays,
      Value<DateTime?> completedAt,
      Value<DateTime?> pausedAt,
      Value<bool> reminderEnabled,
      Value<int> reminderMinute,
    });

class $$KhatmahsTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmahsTable> {
  $$KhatmahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSurah => $composableBuilder(
    column: $table.startSurah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAyah => $composableBuilder(
    column: $table.startAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedDays => $composableBuilder(
    column: $table.pausedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmahsTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmahsTable> {
  $$KhatmahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSurah => $composableBuilder(
    column: $table.startSurah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAyah => $composableBuilder(
    column: $table.startAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedDays => $composableBuilder(
    column: $table.pausedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmahsTable> {
  $$KhatmahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get startSurah => $composableBuilder(
    column: $table.startSurah,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startAyah =>
      $composableBuilder(column: $table.startAyah, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get pausedDays => $composableBuilder(
    column: $table.pausedDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );
}

class $$KhatmahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmahsTable,
          KhatmahRow,
          $$KhatmahsTableFilterComposer,
          $$KhatmahsTableOrderingComposer,
          $$KhatmahsTableAnnotationComposer,
          $$KhatmahsTableCreateCompanionBuilder,
          $$KhatmahsTableUpdateCompanionBuilder,
          (
            KhatmahRow,
            BaseReferences<_$AppDatabase, $KhatmahsTable, KhatmahRow>,
          ),
          KhatmahRow,
          PrefetchHooks Function()
        > {
  $$KhatmahsTableTableManager(_$AppDatabase db, $KhatmahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> startSurah = const Value.absent(),
                Value<int> startAyah = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> days = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> pausedDays = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
              }) => KhatmahsCompanion(
                id: id,
                name: name,
                type: type,
                startSurah: startSurah,
                startAyah: startAyah,
                createdAt: createdAt,
                days: days,
                status: status,
                pausedDays: pausedDays,
                completedAt: completedAt,
                pausedAt: pausedAt,
                reminderEnabled: reminderEnabled,
                reminderMinute: reminderMinute,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String type,
                Value<int> startSurah = const Value.absent(),
                Value<int> startAyah = const Value.absent(),
                required DateTime createdAt,
                Value<int?> days = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> pausedDays = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
              }) => KhatmahsCompanion.insert(
                id: id,
                name: name,
                type: type,
                startSurah: startSurah,
                startAyah: startAyah,
                createdAt: createdAt,
                days: days,
                status: status,
                pausedDays: pausedDays,
                completedAt: completedAt,
                pausedAt: pausedAt,
                reminderEnabled: reminderEnabled,
                reminderMinute: reminderMinute,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmahsTable,
      KhatmahRow,
      $$KhatmahsTableFilterComposer,
      $$KhatmahsTableOrderingComposer,
      $$KhatmahsTableAnnotationComposer,
      $$KhatmahsTableCreateCompanionBuilder,
      $$KhatmahsTableUpdateCompanionBuilder,
      (KhatmahRow, BaseReferences<_$AppDatabase, $KhatmahsTable, KhatmahRow>),
      KhatmahRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmahProgressTableCreateCompanionBuilder =
    KhatmahProgressCompanion Function({
      Value<int> id,
      required int khatmahId,
      required int surah,
      required int ayah,
      required int offset,
      Value<String> source,
      required DateTime updatedAt,
    });
typedef $$KhatmahProgressTableUpdateCompanionBuilder =
    KhatmahProgressCompanion Function({
      Value<int> id,
      Value<int> khatmahId,
      Value<int> surah,
      Value<int> ayah,
      Value<int> offset,
      Value<String> source,
      Value<DateTime> updatedAt,
    });

class $$KhatmahProgressTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmahProgressTable> {
  $$KhatmahProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get khatmahId => $composableBuilder(
    column: $table.khatmahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmahProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmahProgressTable> {
  $$KhatmahProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get khatmahId => $composableBuilder(
    column: $table.khatmahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmahProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmahProgressTable> {
  $$KhatmahProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get khatmahId =>
      $composableBuilder(column: $table.khatmahId, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<int> get offset =>
      $composableBuilder(column: $table.offset, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KhatmahProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmahProgressTable,
          KhatmahProgressRow,
          $$KhatmahProgressTableFilterComposer,
          $$KhatmahProgressTableOrderingComposer,
          $$KhatmahProgressTableAnnotationComposer,
          $$KhatmahProgressTableCreateCompanionBuilder,
          $$KhatmahProgressTableUpdateCompanionBuilder,
          (
            KhatmahProgressRow,
            BaseReferences<
              _$AppDatabase,
              $KhatmahProgressTable,
              KhatmahProgressRow
            >,
          ),
          KhatmahProgressRow,
          PrefetchHooks Function()
        > {
  $$KhatmahProgressTableTableManager(
    _$AppDatabase db,
    $KhatmahProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmahProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmahProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmahProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> khatmahId = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<int> offset = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => KhatmahProgressCompanion(
                id: id,
                khatmahId: khatmahId,
                surah: surah,
                ayah: ayah,
                offset: offset,
                source: source,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int khatmahId,
                required int surah,
                required int ayah,
                required int offset,
                Value<String> source = const Value.absent(),
                required DateTime updatedAt,
              }) => KhatmahProgressCompanion.insert(
                id: id,
                khatmahId: khatmahId,
                surah: surah,
                ayah: ayah,
                offset: offset,
                source: source,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmahProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmahProgressTable,
      KhatmahProgressRow,
      $$KhatmahProgressTableFilterComposer,
      $$KhatmahProgressTableOrderingComposer,
      $$KhatmahProgressTableAnnotationComposer,
      $$KhatmahProgressTableCreateCompanionBuilder,
      $$KhatmahProgressTableUpdateCompanionBuilder,
      (
        KhatmahProgressRow,
        BaseReferences<
          _$AppDatabase,
          $KhatmahProgressTable,
          KhatmahProgressRow
        >,
      ),
      KhatmahProgressRow,
      PrefetchHooks Function()
    >;
typedef $$KhatmahScheduleTableCreateCompanionBuilder =
    KhatmahScheduleCompanion Function({
      Value<int> id,
      required int khatmahId,
      required int day,
      required int fromOffset,
      required int toOffset,
    });
typedef $$KhatmahScheduleTableUpdateCompanionBuilder =
    KhatmahScheduleCompanion Function({
      Value<int> id,
      Value<int> khatmahId,
      Value<int> day,
      Value<int> fromOffset,
      Value<int> toOffset,
    });

class $$KhatmahScheduleTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmahScheduleTable> {
  $$KhatmahScheduleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get khatmahId => $composableBuilder(
    column: $table.khatmahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromOffset => $composableBuilder(
    column: $table.fromOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toOffset => $composableBuilder(
    column: $table.toOffset,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KhatmahScheduleTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmahScheduleTable> {
  $$KhatmahScheduleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get khatmahId => $composableBuilder(
    column: $table.khatmahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromOffset => $composableBuilder(
    column: $table.fromOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toOffset => $composableBuilder(
    column: $table.toOffset,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmahScheduleTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmahScheduleTable> {
  $$KhatmahScheduleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get khatmahId =>
      $composableBuilder(column: $table.khatmahId, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get fromOffset => $composableBuilder(
    column: $table.fromOffset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toOffset =>
      $composableBuilder(column: $table.toOffset, builder: (column) => column);
}

class $$KhatmahScheduleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmahScheduleTable,
          KhatmahScheduleRow,
          $$KhatmahScheduleTableFilterComposer,
          $$KhatmahScheduleTableOrderingComposer,
          $$KhatmahScheduleTableAnnotationComposer,
          $$KhatmahScheduleTableCreateCompanionBuilder,
          $$KhatmahScheduleTableUpdateCompanionBuilder,
          (
            KhatmahScheduleRow,
            BaseReferences<
              _$AppDatabase,
              $KhatmahScheduleTable,
              KhatmahScheduleRow
            >,
          ),
          KhatmahScheduleRow,
          PrefetchHooks Function()
        > {
  $$KhatmahScheduleTableTableManager(
    _$AppDatabase db,
    $KhatmahScheduleTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmahScheduleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmahScheduleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmahScheduleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> khatmahId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> fromOffset = const Value.absent(),
                Value<int> toOffset = const Value.absent(),
              }) => KhatmahScheduleCompanion(
                id: id,
                khatmahId: khatmahId,
                day: day,
                fromOffset: fromOffset,
                toOffset: toOffset,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int khatmahId,
                required int day,
                required int fromOffset,
                required int toOffset,
              }) => KhatmahScheduleCompanion.insert(
                id: id,
                khatmahId: khatmahId,
                day: day,
                fromOffset: fromOffset,
                toOffset: toOffset,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KhatmahScheduleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmahScheduleTable,
      KhatmahScheduleRow,
      $$KhatmahScheduleTableFilterComposer,
      $$KhatmahScheduleTableOrderingComposer,
      $$KhatmahScheduleTableAnnotationComposer,
      $$KhatmahScheduleTableCreateCompanionBuilder,
      $$KhatmahScheduleTableUpdateCompanionBuilder,
      (
        KhatmahScheduleRow,
        BaseReferences<
          _$AppDatabase,
          $KhatmahScheduleTable,
          KhatmahScheduleRow
        >,
      ),
      KhatmahScheduleRow,
      PrefetchHooks Function()
    >;
typedef $$SeerahCategoriesTableCreateCompanionBuilder =
    SeerahCategoriesCompanion Function({
      required String id,
      required String title,
      Value<String?> summary,
      Value<String?> era,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$SeerahCategoriesTableUpdateCompanionBuilder =
    SeerahCategoriesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> summary,
      Value<String?> era,
      Value<int> position,
      Value<int> rowid,
    });

class $$SeerahCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $SeerahCategoriesTable> {
  $$SeerahCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get era => $composableBuilder(
    column: $table.era,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeerahCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeerahCategoriesTable> {
  $$SeerahCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get era => $composableBuilder(
    column: $table.era,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeerahCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeerahCategoriesTable> {
  $$SeerahCategoriesTableAnnotationComposer({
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

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get era =>
      $composableBuilder(column: $table.era, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SeerahCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeerahCategoriesTable,
          SeerahCategoryRow,
          $$SeerahCategoriesTableFilterComposer,
          $$SeerahCategoriesTableOrderingComposer,
          $$SeerahCategoriesTableAnnotationComposer,
          $$SeerahCategoriesTableCreateCompanionBuilder,
          $$SeerahCategoriesTableUpdateCompanionBuilder,
          (
            SeerahCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $SeerahCategoriesTable,
              SeerahCategoryRow
            >,
          ),
          SeerahCategoryRow,
          PrefetchHooks Function()
        > {
  $$SeerahCategoriesTableTableManager(
    _$AppDatabase db,
    $SeerahCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeerahCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeerahCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeerahCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> era = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahCategoriesCompanion(
                id: id,
                title: title,
                summary: summary,
                era: era,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> summary = const Value.absent(),
                Value<String?> era = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahCategoriesCompanion.insert(
                id: id,
                title: title,
                summary: summary,
                era: era,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeerahCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeerahCategoriesTable,
      SeerahCategoryRow,
      $$SeerahCategoriesTableFilterComposer,
      $$SeerahCategoriesTableOrderingComposer,
      $$SeerahCategoriesTableAnnotationComposer,
      $$SeerahCategoriesTableCreateCompanionBuilder,
      $$SeerahCategoriesTableUpdateCompanionBuilder,
      (
        SeerahCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $SeerahCategoriesTable,
          SeerahCategoryRow
        >,
      ),
      SeerahCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$SeerahEventsTableCreateCompanionBuilder =
    SeerahEventsCompanion Function({
      required String id,
      required String categoryId,
      required String title,
      required String body,
      Value<String?> lessons,
      Value<String?> place,
      Value<String?> dateLabel,
      Value<bool> draft,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$SeerahEventsTableUpdateCompanionBuilder =
    SeerahEventsCompanion Function({
      Value<String> id,
      Value<String> categoryId,
      Value<String> title,
      Value<String> body,
      Value<String?> lessons,
      Value<String?> place,
      Value<String?> dateLabel,
      Value<bool> draft,
      Value<int> position,
      Value<int> rowid,
    });

class $$SeerahEventsTableFilterComposer
    extends Composer<_$AppDatabase, $SeerahEventsTable> {
  $$SeerahEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeerahEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $SeerahEventsTable> {
  $$SeerahEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeerahEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeerahEventsTable> {
  $$SeerahEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get lessons =>
      $composableBuilder(column: $table.lessons, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get dateLabel =>
      $composableBuilder(column: $table.dateLabel, builder: (column) => column);

  GeneratedColumn<bool> get draft =>
      $composableBuilder(column: $table.draft, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SeerahEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeerahEventsTable,
          SeerahEventRow,
          $$SeerahEventsTableFilterComposer,
          $$SeerahEventsTableOrderingComposer,
          $$SeerahEventsTableAnnotationComposer,
          $$SeerahEventsTableCreateCompanionBuilder,
          $$SeerahEventsTableUpdateCompanionBuilder,
          (
            SeerahEventRow,
            BaseReferences<_$AppDatabase, $SeerahEventsTable, SeerahEventRow>,
          ),
          SeerahEventRow,
          PrefetchHooks Function()
        > {
  $$SeerahEventsTableTableManager(_$AppDatabase db, $SeerahEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeerahEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeerahEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeerahEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> lessons = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> dateLabel = const Value.absent(),
                Value<bool> draft = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahEventsCompanion(
                id: id,
                categoryId: categoryId,
                title: title,
                body: body,
                lessons: lessons,
                place: place,
                dateLabel: dateLabel,
                draft: draft,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String categoryId,
                required String title,
                required String body,
                Value<String?> lessons = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> dateLabel = const Value.absent(),
                Value<bool> draft = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahEventsCompanion.insert(
                id: id,
                categoryId: categoryId,
                title: title,
                body: body,
                lessons: lessons,
                place: place,
                dateLabel: dateLabel,
                draft: draft,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeerahEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeerahEventsTable,
      SeerahEventRow,
      $$SeerahEventsTableFilterComposer,
      $$SeerahEventsTableOrderingComposer,
      $$SeerahEventsTableAnnotationComposer,
      $$SeerahEventsTableCreateCompanionBuilder,
      $$SeerahEventsTableUpdateCompanionBuilder,
      (
        SeerahEventRow,
        BaseReferences<_$AppDatabase, $SeerahEventsTable, SeerahEventRow>,
      ),
      SeerahEventRow,
      PrefetchHooks Function()
    >;
typedef $$SeerahSourcesTableCreateCompanionBuilder =
    SeerahSourcesCompanion Function({
      required String id,
      required String title,
      Value<String?> author,
      Value<String?> kind,
      Value<int> rowid,
    });
typedef $$SeerahSourcesTableUpdateCompanionBuilder =
    SeerahSourcesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> author,
      Value<String?> kind,
      Value<int> rowid,
    });

class $$SeerahSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SeerahSourcesTable> {
  $$SeerahSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeerahSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeerahSourcesTable> {
  $$SeerahSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeerahSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeerahSourcesTable> {
  $$SeerahSourcesTableAnnotationComposer({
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

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$SeerahSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeerahSourcesTable,
          SeerahSourceRow,
          $$SeerahSourcesTableFilterComposer,
          $$SeerahSourcesTableOrderingComposer,
          $$SeerahSourcesTableAnnotationComposer,
          $$SeerahSourcesTableCreateCompanionBuilder,
          $$SeerahSourcesTableUpdateCompanionBuilder,
          (
            SeerahSourceRow,
            BaseReferences<_$AppDatabase, $SeerahSourcesTable, SeerahSourceRow>,
          ),
          SeerahSourceRow,
          PrefetchHooks Function()
        > {
  $$SeerahSourcesTableTableManager(_$AppDatabase db, $SeerahSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeerahSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeerahSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeerahSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahSourcesCompanion(
                id: id,
                title: title,
                author: author,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeerahSourcesCompanion.insert(
                id: id,
                title: title,
                author: author,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeerahSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeerahSourcesTable,
      SeerahSourceRow,
      $$SeerahSourcesTableFilterComposer,
      $$SeerahSourcesTableOrderingComposer,
      $$SeerahSourcesTableAnnotationComposer,
      $$SeerahSourcesTableCreateCompanionBuilder,
      $$SeerahSourcesTableUpdateCompanionBuilder,
      (
        SeerahSourceRow,
        BaseReferences<_$AppDatabase, $SeerahSourcesTable, SeerahSourceRow>,
      ),
      SeerahSourceRow,
      PrefetchHooks Function()
    >;
typedef $$SeerahEventSourcesTableCreateCompanionBuilder =
    SeerahEventSourcesCompanion Function({
      Value<int> id,
      required String eventId,
      required String sourceId,
      Value<String?> detail,
    });
typedef $$SeerahEventSourcesTableUpdateCompanionBuilder =
    SeerahEventSourcesCompanion Function({
      Value<int> id,
      Value<String> eventId,
      Value<String> sourceId,
      Value<String?> detail,
    });

class $$SeerahEventSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SeerahEventSourcesTable> {
  $$SeerahEventSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeerahEventSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeerahEventSourcesTable> {
  $$SeerahEventSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeerahEventSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeerahEventSourcesTable> {
  $$SeerahEventSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$SeerahEventSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeerahEventSourcesTable,
          SeerahEventSourceRow,
          $$SeerahEventSourcesTableFilterComposer,
          $$SeerahEventSourcesTableOrderingComposer,
          $$SeerahEventSourcesTableAnnotationComposer,
          $$SeerahEventSourcesTableCreateCompanionBuilder,
          $$SeerahEventSourcesTableUpdateCompanionBuilder,
          (
            SeerahEventSourceRow,
            BaseReferences<
              _$AppDatabase,
              $SeerahEventSourcesTable,
              SeerahEventSourceRow
            >,
          ),
          SeerahEventSourceRow,
          PrefetchHooks Function()
        > {
  $$SeerahEventSourcesTableTableManager(
    _$AppDatabase db,
    $SeerahEventSourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeerahEventSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeerahEventSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeerahEventSourcesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> detail = const Value.absent(),
              }) => SeerahEventSourcesCompanion(
                id: id,
                eventId: eventId,
                sourceId: sourceId,
                detail: detail,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventId,
                required String sourceId,
                Value<String?> detail = const Value.absent(),
              }) => SeerahEventSourcesCompanion.insert(
                id: id,
                eventId: eventId,
                sourceId: sourceId,
                detail: detail,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeerahEventSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeerahEventSourcesTable,
      SeerahEventSourceRow,
      $$SeerahEventSourcesTableFilterComposer,
      $$SeerahEventSourcesTableOrderingComposer,
      $$SeerahEventSourcesTableAnnotationComposer,
      $$SeerahEventSourcesTableCreateCompanionBuilder,
      $$SeerahEventSourcesTableUpdateCompanionBuilder,
      (
        SeerahEventSourceRow,
        BaseReferences<
          _$AppDatabase,
          $SeerahEventSourcesTable,
          SeerahEventSourceRow
        >,
      ),
      SeerahEventSourceRow,
      PrefetchHooks Function()
    >;
typedef $$ReferenceCategoriesTableCreateCompanionBuilder =
    ReferenceCategoriesCompanion Function({
      required String id,
      required String title,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$ReferenceCategoriesTableUpdateCompanionBuilder =
    ReferenceCategoriesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> position,
      Value<int> rowid,
    });

class $$ReferenceCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ReferenceCategoriesTable> {
  $$ReferenceCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReferenceCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferenceCategoriesTable> {
  $$ReferenceCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReferenceCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferenceCategoriesTable> {
  $$ReferenceCategoriesTableAnnotationComposer({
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

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ReferenceCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferenceCategoriesTable,
          ReferenceCategoryRow,
          $$ReferenceCategoriesTableFilterComposer,
          $$ReferenceCategoriesTableOrderingComposer,
          $$ReferenceCategoriesTableAnnotationComposer,
          $$ReferenceCategoriesTableCreateCompanionBuilder,
          $$ReferenceCategoriesTableUpdateCompanionBuilder,
          (
            ReferenceCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $ReferenceCategoriesTable,
              ReferenceCategoryRow
            >,
          ),
          ReferenceCategoryRow,
          PrefetchHooks Function()
        > {
  $$ReferenceCategoriesTableTableManager(
    _$AppDatabase db,
    $ReferenceCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferenceCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferenceCategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReferenceCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceCategoriesCompanion(
                id: id,
                title: title,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceCategoriesCompanion.insert(
                id: id,
                title: title,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReferenceCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferenceCategoriesTable,
      ReferenceCategoryRow,
      $$ReferenceCategoriesTableFilterComposer,
      $$ReferenceCategoriesTableOrderingComposer,
      $$ReferenceCategoriesTableAnnotationComposer,
      $$ReferenceCategoriesTableCreateCompanionBuilder,
      $$ReferenceCategoriesTableUpdateCompanionBuilder,
      (
        ReferenceCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $ReferenceCategoriesTable,
          ReferenceCategoryRow
        >,
      ),
      ReferenceCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$ReferenceBooksTableCreateCompanionBuilder =
    ReferenceBooksCompanion Function({
      required String id,
      required String categoryId,
      required String title,
      Value<String?> author,
      Value<String?> note,
      Value<String?> url,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$ReferenceBooksTableUpdateCompanionBuilder =
    ReferenceBooksCompanion Function({
      Value<String> id,
      Value<String> categoryId,
      Value<String> title,
      Value<String?> author,
      Value<String?> note,
      Value<String?> url,
      Value<int> position,
      Value<int> rowid,
    });

class $$ReferenceBooksTableFilterComposer
    extends Composer<_$AppDatabase, $ReferenceBooksTable> {
  $$ReferenceBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReferenceBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferenceBooksTable> {
  $$ReferenceBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReferenceBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferenceBooksTable> {
  $$ReferenceBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ReferenceBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferenceBooksTable,
          ReferenceBookRow,
          $$ReferenceBooksTableFilterComposer,
          $$ReferenceBooksTableOrderingComposer,
          $$ReferenceBooksTableAnnotationComposer,
          $$ReferenceBooksTableCreateCompanionBuilder,
          $$ReferenceBooksTableUpdateCompanionBuilder,
          (
            ReferenceBookRow,
            BaseReferences<
              _$AppDatabase,
              $ReferenceBooksTable,
              ReferenceBookRow
            >,
          ),
          ReferenceBookRow,
          PrefetchHooks Function()
        > {
  $$ReferenceBooksTableTableManager(
    _$AppDatabase db,
    $ReferenceBooksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferenceBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferenceBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferenceBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceBooksCompanion(
                id: id,
                categoryId: categoryId,
                title: title,
                author: author,
                note: note,
                url: url,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String categoryId,
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceBooksCompanion.insert(
                id: id,
                categoryId: categoryId,
                title: title,
                author: author,
                note: note,
                url: url,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReferenceBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferenceBooksTable,
      ReferenceBookRow,
      $$ReferenceBooksTableFilterComposer,
      $$ReferenceBooksTableOrderingComposer,
      $$ReferenceBooksTableAnnotationComposer,
      $$ReferenceBooksTableCreateCompanionBuilder,
      $$ReferenceBooksTableUpdateCompanionBuilder,
      (
        ReferenceBookRow,
        BaseReferences<_$AppDatabase, $ReferenceBooksTable, ReferenceBookRow>,
      ),
      ReferenceBookRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsRowsTableTableManager get settingsRows =>
      $$SettingsRowsTableTableManager(_db, _db.settingsRows);
  $$ActivityLogsTableTableManager get activityLogs =>
      $$ActivityLogsTableTableManager(_db, _db.activityLogs);
  $$KhatmahsTableTableManager get khatmahs =>
      $$KhatmahsTableTableManager(_db, _db.khatmahs);
  $$KhatmahProgressTableTableManager get khatmahProgress =>
      $$KhatmahProgressTableTableManager(_db, _db.khatmahProgress);
  $$KhatmahScheduleTableTableManager get khatmahSchedule =>
      $$KhatmahScheduleTableTableManager(_db, _db.khatmahSchedule);
  $$SeerahCategoriesTableTableManager get seerahCategories =>
      $$SeerahCategoriesTableTableManager(_db, _db.seerahCategories);
  $$SeerahEventsTableTableManager get seerahEvents =>
      $$SeerahEventsTableTableManager(_db, _db.seerahEvents);
  $$SeerahSourcesTableTableManager get seerahSources =>
      $$SeerahSourcesTableTableManager(_db, _db.seerahSources);
  $$SeerahEventSourcesTableTableManager get seerahEventSources =>
      $$SeerahEventSourcesTableTableManager(_db, _db.seerahEventSources);
  $$ReferenceCategoriesTableTableManager get referenceCategories =>
      $$ReferenceCategoriesTableTableManager(_db, _db.referenceCategories);
  $$ReferenceBooksTableTableManager get referenceBooks =>
      $$ReferenceBooksTableTableManager(_db, _db.referenceBooks);
}
