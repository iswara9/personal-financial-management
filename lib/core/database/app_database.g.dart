// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingKeyMeta =
      const VerificationMeta('settingKey');
  @override
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
      'setting_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _settingValueMeta =
      const VerificationMeta('settingValue');
  @override
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
      'setting_value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<SettingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_key')) {
      context.handle(
          _settingKeyMeta,
          settingKey.isAcceptableOrUnknown(
              data['setting_key']!, _settingKeyMeta));
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('setting_value')) {
      context.handle(
          _settingValueMeta,
          settingValue.isAcceptableOrUnknown(
              data['setting_value']!, _settingValueMeta));
    } else if (isInserting) {
      context.missing(_settingValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  SettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsTableData(
      settingKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}setting_key'])!,
      settingValue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}setting_value'])!,
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingsTableData extends DataClass
    implements Insertable<SettingsTableData> {
  final String settingKey;
  final String settingValue;
  const SettingsTableData(
      {required this.settingKey, required this.settingValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_key'] = Variable<String>(settingKey);
    map['setting_value'] = Variable<String>(settingValue);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      settingKey: Value(settingKey),
      settingValue: Value(settingValue),
    );
  }

  factory SettingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsTableData(
      settingKey: serializer.fromJson<String>(json['settingKey']),
      settingValue: serializer.fromJson<String>(json['settingValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingKey': serializer.toJson<String>(settingKey),
      'settingValue': serializer.toJson<String>(settingValue),
    };
  }

  SettingsTableData copyWith({String? settingKey, String? settingValue}) =>
      SettingsTableData(
        settingKey: settingKey ?? this.settingKey,
        settingValue: settingValue ?? this.settingValue,
      );
  SettingsTableData copyWithCompanion(SettingsTableCompanion data) {
    return SettingsTableData(
      settingKey:
          data.settingKey.present ? data.settingKey.value : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableData(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsTableData &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsTableData> {
  final Value<String> settingKey;
  final Value<String> settingValue;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String settingKey,
    required String settingValue,
    this.rowid = const Value.absent(),
  })  : settingKey = Value(settingKey),
        settingValue = Value(settingValue);
  static Insertable<SettingsTableData> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'setting_key': settingKey,
      if (settingValue != null) 'setting_value': settingValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsTableCompanion copyWith(
      {Value<String>? settingKey,
      Value<String>? settingValue,
      Value<int>? rowid}) {
    return SettingsTableCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (settingValue.present) {
      map['setting_value'] = Variable<String>(settingValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeriodConfigHistoryTableTable extends PeriodConfigHistoryTable
    with
        TableInfo<$PeriodConfigHistoryTableTable,
            PeriodConfigHistoryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodConfigHistoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _cutoffDayMeta =
      const VerificationMeta('cutoffDay');
  @override
  late final GeneratedColumn<int> cutoffDay = GeneratedColumn<int>(
      'cutoff_day', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _effectiveFromMeta =
      const VerificationMeta('effectiveFrom');
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
      'effective_from', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, cutoffDay, effectiveFrom];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'period_config_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<PeriodConfigHistoryTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cutoff_day')) {
      context.handle(_cutoffDayMeta,
          cutoffDay.isAcceptableOrUnknown(data['cutoff_day']!, _cutoffDayMeta));
    } else if (isInserting) {
      context.missing(_cutoffDayMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
          _effectiveFromMeta,
          effectiveFrom.isAcceptableOrUnknown(
              data['effective_from']!, _effectiveFromMeta));
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeriodConfigHistoryTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodConfigHistoryTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cutoffDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cutoff_day'])!,
      effectiveFrom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_from'])!,
    );
  }

  @override
  $PeriodConfigHistoryTableTable createAlias(String alias) {
    return $PeriodConfigHistoryTableTable(attachedDatabase, alias);
  }
}

class PeriodConfigHistoryTableData extends DataClass
    implements Insertable<PeriodConfigHistoryTableData> {
  final int id;
  final int cutoffDay;
  final String effectiveFrom;
  const PeriodConfigHistoryTableData(
      {required this.id, required this.cutoffDay, required this.effectiveFrom});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cutoff_day'] = Variable<int>(cutoffDay);
    map['effective_from'] = Variable<String>(effectiveFrom);
    return map;
  }

  PeriodConfigHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return PeriodConfigHistoryTableCompanion(
      id: Value(id),
      cutoffDay: Value(cutoffDay),
      effectiveFrom: Value(effectiveFrom),
    );
  }

  factory PeriodConfigHistoryTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodConfigHistoryTableData(
      id: serializer.fromJson<int>(json['id']),
      cutoffDay: serializer.fromJson<int>(json['cutoffDay']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cutoffDay': serializer.toJson<int>(cutoffDay),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
    };
  }

  PeriodConfigHistoryTableData copyWith(
          {int? id, int? cutoffDay, String? effectiveFrom}) =>
      PeriodConfigHistoryTableData(
        id: id ?? this.id,
        cutoffDay: cutoffDay ?? this.cutoffDay,
        effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      );
  PeriodConfigHistoryTableData copyWithCompanion(
      PeriodConfigHistoryTableCompanion data) {
    return PeriodConfigHistoryTableData(
      id: data.id.present ? data.id.value : this.id,
      cutoffDay: data.cutoffDay.present ? data.cutoffDay.value : this.cutoffDay,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodConfigHistoryTableData(')
          ..write('id: $id, ')
          ..write('cutoffDay: $cutoffDay, ')
          ..write('effectiveFrom: $effectiveFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cutoffDay, effectiveFrom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodConfigHistoryTableData &&
          other.id == this.id &&
          other.cutoffDay == this.cutoffDay &&
          other.effectiveFrom == this.effectiveFrom);
}

class PeriodConfigHistoryTableCompanion
    extends UpdateCompanion<PeriodConfigHistoryTableData> {
  final Value<int> id;
  final Value<int> cutoffDay;
  final Value<String> effectiveFrom;
  const PeriodConfigHistoryTableCompanion({
    this.id = const Value.absent(),
    this.cutoffDay = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
  });
  PeriodConfigHistoryTableCompanion.insert({
    this.id = const Value.absent(),
    required int cutoffDay,
    required String effectiveFrom,
  })  : cutoffDay = Value(cutoffDay),
        effectiveFrom = Value(effectiveFrom);
  static Insertable<PeriodConfigHistoryTableData> custom({
    Expression<int>? id,
    Expression<int>? cutoffDay,
    Expression<String>? effectiveFrom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cutoffDay != null) 'cutoff_day': cutoffDay,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
    });
  }

  PeriodConfigHistoryTableCompanion copyWith(
      {Value<int>? id, Value<int>? cutoffDay, Value<String>? effectiveFrom}) {
    return PeriodConfigHistoryTableCompanion(
      id: id ?? this.id,
      cutoffDay: cutoffDay ?? this.cutoffDay,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cutoffDay.present) {
      map['cutoff_day'] = Variable<int>(cutoffDay.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodConfigHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('cutoffDay: $cutoffDay, ')
          ..write('effectiveFrom: $effectiveFrom')
          ..write(')'))
        .toString();
  }
}

class $FinancialPeriodsTableTable extends FinancialPeriodsTable
    with TableInfo<$FinancialPeriodsTableTable, FinancialPeriodsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialPeriodsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _periodCodeMeta =
      const VerificationMeta('periodCode');
  @override
  late final GeneratedColumn<String> periodCode = GeneratedColumn<String>(
      'period_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _financialYearMeta =
      const VerificationMeta('financialYear');
  @override
  late final GeneratedColumn<int> financialYear = GeneratedColumn<int>(
      'financial_year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _cutoffDayMeta =
      const VerificationMeta('cutoffDay');
  @override
  late final GeneratedColumn<int> cutoffDay = GeneratedColumn<int>(
      'cutoff_day', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [periodCode, startDate, endDate, financialYear, cutoffDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_periods';
  @override
  VerificationContext validateIntegrity(
      Insertable<FinancialPeriodsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('period_code')) {
      context.handle(
          _periodCodeMeta,
          periodCode.isAcceptableOrUnknown(
              data['period_code']!, _periodCodeMeta));
    } else if (isInserting) {
      context.missing(_periodCodeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('financial_year')) {
      context.handle(
          _financialYearMeta,
          financialYear.isAcceptableOrUnknown(
              data['financial_year']!, _financialYearMeta));
    } else if (isInserting) {
      context.missing(_financialYearMeta);
    }
    if (data.containsKey('cutoff_day')) {
      context.handle(_cutoffDayMeta,
          cutoffDay.isAcceptableOrUnknown(data['cutoff_day']!, _cutoffDayMeta));
    } else if (isInserting) {
      context.missing(_cutoffDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {periodCode};
  @override
  FinancialPeriodsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialPeriodsTableData(
      periodCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period_code'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date'])!,
      financialYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}financial_year'])!,
      cutoffDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cutoff_day'])!,
    );
  }

  @override
  $FinancialPeriodsTableTable createAlias(String alias) {
    return $FinancialPeriodsTableTable(attachedDatabase, alias);
  }
}

class FinancialPeriodsTableData extends DataClass
    implements Insertable<FinancialPeriodsTableData> {
  final String periodCode;
  final String startDate;
  final String endDate;
  final int financialYear;
  final int cutoffDay;
  const FinancialPeriodsTableData(
      {required this.periodCode,
      required this.startDate,
      required this.endDate,
      required this.financialYear,
      required this.cutoffDay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['period_code'] = Variable<String>(periodCode);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['financial_year'] = Variable<int>(financialYear);
    map['cutoff_day'] = Variable<int>(cutoffDay);
    return map;
  }

  FinancialPeriodsTableCompanion toCompanion(bool nullToAbsent) {
    return FinancialPeriodsTableCompanion(
      periodCode: Value(periodCode),
      startDate: Value(startDate),
      endDate: Value(endDate),
      financialYear: Value(financialYear),
      cutoffDay: Value(cutoffDay),
    );
  }

  factory FinancialPeriodsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialPeriodsTableData(
      periodCode: serializer.fromJson<String>(json['periodCode']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      financialYear: serializer.fromJson<int>(json['financialYear']),
      cutoffDay: serializer.fromJson<int>(json['cutoffDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'periodCode': serializer.toJson<String>(periodCode),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'financialYear': serializer.toJson<int>(financialYear),
      'cutoffDay': serializer.toJson<int>(cutoffDay),
    };
  }

  FinancialPeriodsTableData copyWith(
          {String? periodCode,
          String? startDate,
          String? endDate,
          int? financialYear,
          int? cutoffDay}) =>
      FinancialPeriodsTableData(
        periodCode: periodCode ?? this.periodCode,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        financialYear: financialYear ?? this.financialYear,
        cutoffDay: cutoffDay ?? this.cutoffDay,
      );
  FinancialPeriodsTableData copyWithCompanion(
      FinancialPeriodsTableCompanion data) {
    return FinancialPeriodsTableData(
      periodCode:
          data.periodCode.present ? data.periodCode.value : this.periodCode,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      cutoffDay: data.cutoffDay.present ? data.cutoffDay.value : this.cutoffDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialPeriodsTableData(')
          ..write('periodCode: $periodCode, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('financialYear: $financialYear, ')
          ..write('cutoffDay: $cutoffDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(periodCode, startDate, endDate, financialYear, cutoffDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialPeriodsTableData &&
          other.periodCode == this.periodCode &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.financialYear == this.financialYear &&
          other.cutoffDay == this.cutoffDay);
}

class FinancialPeriodsTableCompanion
    extends UpdateCompanion<FinancialPeriodsTableData> {
  final Value<String> periodCode;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<int> financialYear;
  final Value<int> cutoffDay;
  final Value<int> rowid;
  const FinancialPeriodsTableCompanion({
    this.periodCode = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.cutoffDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialPeriodsTableCompanion.insert({
    required String periodCode,
    required String startDate,
    required String endDate,
    required int financialYear,
    required int cutoffDay,
    this.rowid = const Value.absent(),
  })  : periodCode = Value(periodCode),
        startDate = Value(startDate),
        endDate = Value(endDate),
        financialYear = Value(financialYear),
        cutoffDay = Value(cutoffDay);
  static Insertable<FinancialPeriodsTableData> custom({
    Expression<String>? periodCode,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? financialYear,
    Expression<int>? cutoffDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (periodCode != null) 'period_code': periodCode,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (financialYear != null) 'financial_year': financialYear,
      if (cutoffDay != null) 'cutoff_day': cutoffDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialPeriodsTableCompanion copyWith(
      {Value<String>? periodCode,
      Value<String>? startDate,
      Value<String>? endDate,
      Value<int>? financialYear,
      Value<int>? cutoffDay,
      Value<int>? rowid}) {
    return FinancialPeriodsTableCompanion(
      periodCode: periodCode ?? this.periodCode,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      financialYear: financialYear ?? this.financialYear,
      cutoffDay: cutoffDay ?? this.cutoffDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (periodCode.present) {
      map['period_code'] = Variable<String>(periodCode.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<int>(financialYear.value);
    }
    if (cutoffDay.present) {
      map['cutoff_day'] = Variable<int>(cutoffDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialPeriodsTableCompanion(')
          ..write('periodCode: $periodCode, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('financialYear: $financialYear, ')
          ..write('cutoffDay: $cutoffDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTableTable extends CategoriesTable
    with TableInfo<$CategoriesTableTable, CategoriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
      'is_active', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _spendingBucketMeta =
      const VerificationMeta('spendingBucket');
  @override
  late final GeneratedColumn<String> spendingBucket = GeneratedColumn<String>(
      'spending_bucket', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [categoryId, name, type, isActive, spendingBucket];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
      Insertable<CategoriesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('spending_bucket')) {
      context.handle(
          _spendingBucketMeta,
          spendingBucket.isAcceptableOrUnknown(
              data['spending_bucket']!, _spendingBucketMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryId};
  @override
  CategoriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoriesTableData(
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_active'])!,
      spendingBucket: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spending_bucket']),
    );
  }

  @override
  $CategoriesTableTable createAlias(String alias) {
    return $CategoriesTableTable(attachedDatabase, alias);
  }
}

class CategoriesTableData extends DataClass
    implements Insertable<CategoriesTableData> {
  final String categoryId;
  final String name;
  final String type;
  final int isActive;

  /// Spending bucket: 'NEEDS' | 'WANTS', or null for unclassified.
  ///
  /// Only meaningful on EXPENSE categories. Income is never bucketed, and the
  /// investment portion is derived from the transaction type rather than from
  /// any category.
  ///
  /// This is the *fallback*: a transaction's subcategory bucket wins when it
  /// has one, because a single category routinely spans both buckets
  /// (Groceries vs Dining Out both sit under Food & Beverages).
  final String? spendingBucket;
  const CategoriesTableData(
      {required this.categoryId,
      required this.name,
      required this.type,
      required this.isActive,
      this.spendingBucket});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_id'] = Variable<String>(categoryId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['is_active'] = Variable<int>(isActive);
    if (!nullToAbsent || spendingBucket != null) {
      map['spending_bucket'] = Variable<String>(spendingBucket);
    }
    return map;
  }

  CategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return CategoriesTableCompanion(
      categoryId: Value(categoryId),
      name: Value(name),
      type: Value(type),
      isActive: Value(isActive),
      spendingBucket: spendingBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(spendingBucket),
    );
  }

  factory CategoriesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoriesTableData(
      categoryId: serializer.fromJson<String>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      isActive: serializer.fromJson<int>(json['isActive']),
      spendingBucket: serializer.fromJson<String?>(json['spendingBucket']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryId': serializer.toJson<String>(categoryId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'isActive': serializer.toJson<int>(isActive),
      'spendingBucket': serializer.toJson<String?>(spendingBucket),
    };
  }

  CategoriesTableData copyWith(
          {String? categoryId,
          String? name,
          String? type,
          int? isActive,
          Value<String?> spendingBucket = const Value.absent()}) =>
      CategoriesTableData(
        categoryId: categoryId ?? this.categoryId,
        name: name ?? this.name,
        type: type ?? this.type,
        isActive: isActive ?? this.isActive,
        spendingBucket:
            spendingBucket.present ? spendingBucket.value : this.spendingBucket,
      );
  CategoriesTableData copyWithCompanion(CategoriesTableCompanion data) {
    return CategoriesTableData(
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      spendingBucket: data.spendingBucket.present
          ? data.spendingBucket.value
          : this.spendingBucket,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableData(')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('isActive: $isActive, ')
          ..write('spendingBucket: $spendingBucket')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(categoryId, name, type, isActive, spendingBucket);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoriesTableData &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.type == this.type &&
          other.isActive == this.isActive &&
          other.spendingBucket == this.spendingBucket);
}

class CategoriesTableCompanion extends UpdateCompanion<CategoriesTableData> {
  final Value<String> categoryId;
  final Value<String> name;
  final Value<String> type;
  final Value<int> isActive;
  final Value<String?> spendingBucket;
  final Value<int> rowid;
  const CategoriesTableCompanion({
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.isActive = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesTableCompanion.insert({
    required String categoryId,
    required String name,
    required String type,
    this.isActive = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : categoryId = Value(categoryId),
        name = Value(name),
        type = Value(type);
  static Insertable<CategoriesTableData> custom({
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? isActive,
    Expression<String>? spendingBucket,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (isActive != null) 'is_active': isActive,
      if (spendingBucket != null) 'spending_bucket': spendingBucket,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesTableCompanion copyWith(
      {Value<String>? categoryId,
      Value<String>? name,
      Value<String>? type,
      Value<int>? isActive,
      Value<String?>? spendingBucket,
      Value<int>? rowid}) {
    return CategoriesTableCompanion(
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      spendingBucket: spendingBucket ?? this.spendingBucket,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (spendingBucket.present) {
      map['spending_bucket'] = Variable<String>(spendingBucket.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableCompanion(')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('isActive: $isActive, ')
          ..write('spendingBucket: $spendingBucket, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubcategoriesTableTable extends SubcategoriesTable
    with TableInfo<$SubcategoriesTableTable, SubcategoriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubcategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _subcategoryIdMeta =
      const VerificationMeta('subcategoryId');
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
      'subcategory_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
      'is_active', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _spendingBucketMeta =
      const VerificationMeta('spendingBucket');
  @override
  late final GeneratedColumn<String> spendingBucket = GeneratedColumn<String>(
      'spending_bucket', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [subcategoryId, categoryId, name, isActive, spendingBucket];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subcategories';
  @override
  VerificationContext validateIntegrity(
      Insertable<SubcategoriesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('subcategory_id')) {
      context.handle(
          _subcategoryIdMeta,
          subcategoryId.isAcceptableOrUnknown(
              data['subcategory_id']!, _subcategoryIdMeta));
    } else if (isInserting) {
      context.missing(_subcategoryIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('spending_bucket')) {
      context.handle(
          _spendingBucketMeta,
          spendingBucket.isAcceptableOrUnknown(
              data['spending_bucket']!, _spendingBucketMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {subcategoryId};
  @override
  SubcategoriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubcategoriesTableData(
      subcategoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subcategory_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_active'])!,
      spendingBucket: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spending_bucket']),
    );
  }

  @override
  $SubcategoriesTableTable createAlias(String alias) {
    return $SubcategoriesTableTable(attachedDatabase, alias);
  }
}

class SubcategoriesTableData extends DataClass
    implements Insertable<SubcategoriesTableData> {
  final String subcategoryId;
  final String categoryId;
  final String name;
  final int isActive;

  /// Spending bucket: 'NEEDS' | 'WANTS', or null to inherit the category's.
  /// This is where the real classification lives — see
  /// [CategoriesTable.spendingBucket].
  final String? spendingBucket;
  const SubcategoriesTableData(
      {required this.subcategoryId,
      required this.categoryId,
      required this.name,
      required this.isActive,
      this.spendingBucket});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['subcategory_id'] = Variable<String>(subcategoryId);
    map['category_id'] = Variable<String>(categoryId);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<int>(isActive);
    if (!nullToAbsent || spendingBucket != null) {
      map['spending_bucket'] = Variable<String>(spendingBucket);
    }
    return map;
  }

  SubcategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return SubcategoriesTableCompanion(
      subcategoryId: Value(subcategoryId),
      categoryId: Value(categoryId),
      name: Value(name),
      isActive: Value(isActive),
      spendingBucket: spendingBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(spendingBucket),
    );
  }

  factory SubcategoriesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubcategoriesTableData(
      subcategoryId: serializer.fromJson<String>(json['subcategoryId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<int>(json['isActive']),
      spendingBucket: serializer.fromJson<String?>(json['spendingBucket']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'subcategoryId': serializer.toJson<String>(subcategoryId),
      'categoryId': serializer.toJson<String>(categoryId),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<int>(isActive),
      'spendingBucket': serializer.toJson<String?>(spendingBucket),
    };
  }

  SubcategoriesTableData copyWith(
          {String? subcategoryId,
          String? categoryId,
          String? name,
          int? isActive,
          Value<String?> spendingBucket = const Value.absent()}) =>
      SubcategoriesTableData(
        subcategoryId: subcategoryId ?? this.subcategoryId,
        categoryId: categoryId ?? this.categoryId,
        name: name ?? this.name,
        isActive: isActive ?? this.isActive,
        spendingBucket:
            spendingBucket.present ? spendingBucket.value : this.spendingBucket,
      );
  SubcategoriesTableData copyWithCompanion(SubcategoriesTableCompanion data) {
    return SubcategoriesTableData(
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      spendingBucket: data.spendingBucket.present
          ? data.spendingBucket.value
          : this.spendingBucket,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubcategoriesTableData(')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('spendingBucket: $spendingBucket')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(subcategoryId, categoryId, name, isActive, spendingBucket);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubcategoriesTableData &&
          other.subcategoryId == this.subcategoryId &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.spendingBucket == this.spendingBucket);
}

class SubcategoriesTableCompanion
    extends UpdateCompanion<SubcategoriesTableData> {
  final Value<String> subcategoryId;
  final Value<String> categoryId;
  final Value<String> name;
  final Value<int> isActive;
  final Value<String?> spendingBucket;
  final Value<int> rowid;
  const SubcategoriesTableCompanion({
    this.subcategoryId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubcategoriesTableCompanion.insert({
    required String subcategoryId,
    required String categoryId,
    required String name,
    this.isActive = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : subcategoryId = Value(subcategoryId),
        categoryId = Value(categoryId),
        name = Value(name);
  static Insertable<SubcategoriesTableData> custom({
    Expression<String>? subcategoryId,
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<int>? isActive,
    Expression<String>? spendingBucket,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (spendingBucket != null) 'spending_bucket': spendingBucket,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubcategoriesTableCompanion copyWith(
      {Value<String>? subcategoryId,
      Value<String>? categoryId,
      Value<String>? name,
      Value<int>? isActive,
      Value<String?>? spendingBucket,
      Value<int>? rowid}) {
    return SubcategoriesTableCompanion(
      subcategoryId: subcategoryId ?? this.subcategoryId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      spendingBucket: spendingBucket ?? this.spendingBucket,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (spendingBucket.present) {
      map['spending_bucket'] = Variable<String>(spendingBucket.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubcategoriesTableCompanion(')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('spendingBucket: $spendingBucket, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTableTable extends GoalsTable
    with TableInfo<$GoalsTableTable, GoalsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalNameMeta =
      const VerificationMeta('goalName');
  @override
  late final GeneratedColumn<String> goalName = GeneratedColumn<String>(
      'goal_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalCategoryMeta =
      const VerificationMeta('goalCategory');
  @override
  late final GeneratedColumn<String> goalCategory = GeneratedColumn<String>(
      'goal_category', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _targetAmountMeta =
      const VerificationMeta('targetAmount');
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
      'target_amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetDateMeta =
      const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
      'target_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('IN_PROGRESS'));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<String> completedAt = GeneratedColumn<String>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _autoCompleteSuspendedMeta =
      const VerificationMeta('autoCompleteSuspended');
  @override
  late final GeneratedColumn<int> autoCompleteSuspended = GeneratedColumn<int>(
      'auto_complete_suspended', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        goalId,
        goalName,
        goalCategory,
        targetAmount,
        startDate,
        targetDate,
        status,
        completedAt,
        autoCompleteSuspended,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(Insertable<GoalsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('goal_name')) {
      context.handle(_goalNameMeta,
          goalName.isAcceptableOrUnknown(data['goal_name']!, _goalNameMeta));
    } else if (isInserting) {
      context.missing(_goalNameMeta);
    }
    if (data.containsKey('goal_category')) {
      context.handle(
          _goalCategoryMeta,
          goalCategory.isAcceptableOrUnknown(
              data['goal_category']!, _goalCategoryMeta));
    }
    if (data.containsKey('target_amount')) {
      context.handle(
          _targetAmountMeta,
          targetAmount.isAcceptableOrUnknown(
              data['target_amount']!, _targetAmountMeta));
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
          _targetDateMeta,
          targetDate.isAcceptableOrUnknown(
              data['target_date']!, _targetDateMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('auto_complete_suspended')) {
      context.handle(
          _autoCompleteSuspendedMeta,
          autoCompleteSuspended.isAcceptableOrUnknown(
              data['auto_complete_suspended']!, _autoCompleteSuspendedMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {goalId};
  @override
  GoalsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalsTableData(
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id'])!,
      goalName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_name'])!,
      goalCategory: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_category']),
      targetAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_amount'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      targetDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_date']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}completed_at']),
      autoCompleteSuspended: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}auto_complete_suspended'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $GoalsTableTable createAlias(String alias) {
    return $GoalsTableTable(attachedDatabase, alias);
  }
}

class GoalsTableData extends DataClass implements Insertable<GoalsTableData> {
  final String goalId;
  final String goalName;
  final String? goalCategory;
  final int targetAmount;
  final String startDate;
  final String? targetDate;
  final String status;
  final String? completedAt;
  final int autoCompleteSuspended;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const GoalsTableData(
      {required this.goalId,
      required this.goalName,
      this.goalCategory,
      required this.targetAmount,
      required this.startDate,
      this.targetDate,
      required this.status,
      this.completedAt,
      required this.autoCompleteSuspended,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['goal_id'] = Variable<String>(goalId);
    map['goal_name'] = Variable<String>(goalName);
    if (!nullToAbsent || goalCategory != null) {
      map['goal_category'] = Variable<String>(goalCategory);
    }
    map['target_amount'] = Variable<int>(targetAmount);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<String>(completedAt);
    }
    map['auto_complete_suspended'] = Variable<int>(autoCompleteSuspended);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  GoalsTableCompanion toCompanion(bool nullToAbsent) {
    return GoalsTableCompanion(
      goalId: Value(goalId),
      goalName: Value(goalName),
      goalCategory: goalCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(goalCategory),
      targetAmount: Value(targetAmount),
      startDate: Value(startDate),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      autoCompleteSuspended: Value(autoCompleteSuspended),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory GoalsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalsTableData(
      goalId: serializer.fromJson<String>(json['goalId']),
      goalName: serializer.fromJson<String>(json['goalName']),
      goalCategory: serializer.fromJson<String?>(json['goalCategory']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      startDate: serializer.fromJson<String>(json['startDate']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<String?>(json['completedAt']),
      autoCompleteSuspended:
          serializer.fromJson<int>(json['autoCompleteSuspended']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'goalId': serializer.toJson<String>(goalId),
      'goalName': serializer.toJson<String>(goalName),
      'goalCategory': serializer.toJson<String?>(goalCategory),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'startDate': serializer.toJson<String>(startDate),
      'targetDate': serializer.toJson<String?>(targetDate),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<String?>(completedAt),
      'autoCompleteSuspended': serializer.toJson<int>(autoCompleteSuspended),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  GoalsTableData copyWith(
          {String? goalId,
          String? goalName,
          Value<String?> goalCategory = const Value.absent(),
          int? targetAmount,
          String? startDate,
          Value<String?> targetDate = const Value.absent(),
          String? status,
          Value<String?> completedAt = const Value.absent(),
          int? autoCompleteSuspended,
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      GoalsTableData(
        goalId: goalId ?? this.goalId,
        goalName: goalName ?? this.goalName,
        goalCategory:
            goalCategory.present ? goalCategory.value : this.goalCategory,
        targetAmount: targetAmount ?? this.targetAmount,
        startDate: startDate ?? this.startDate,
        targetDate: targetDate.present ? targetDate.value : this.targetDate,
        status: status ?? this.status,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        autoCompleteSuspended:
            autoCompleteSuspended ?? this.autoCompleteSuspended,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  GoalsTableData copyWithCompanion(GoalsTableCompanion data) {
    return GoalsTableData(
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      goalName: data.goalName.present ? data.goalName.value : this.goalName,
      goalCategory: data.goalCategory.present
          ? data.goalCategory.value
          : this.goalCategory,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      targetDate:
          data.targetDate.present ? data.targetDate.value : this.targetDate,
      status: data.status.present ? data.status.value : this.status,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      autoCompleteSuspended: data.autoCompleteSuspended.present
          ? data.autoCompleteSuspended.value
          : this.autoCompleteSuspended,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalsTableData(')
          ..write('goalId: $goalId, ')
          ..write('goalName: $goalName, ')
          ..write('goalCategory: $goalCategory, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('autoCompleteSuspended: $autoCompleteSuspended, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      goalId,
      goalName,
      goalCategory,
      targetAmount,
      startDate,
      targetDate,
      status,
      completedAt,
      autoCompleteSuspended,
      notes,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalsTableData &&
          other.goalId == this.goalId &&
          other.goalName == this.goalName &&
          other.goalCategory == this.goalCategory &&
          other.targetAmount == this.targetAmount &&
          other.startDate == this.startDate &&
          other.targetDate == this.targetDate &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.autoCompleteSuspended == this.autoCompleteSuspended &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GoalsTableCompanion extends UpdateCompanion<GoalsTableData> {
  final Value<String> goalId;
  final Value<String> goalName;
  final Value<String?> goalCategory;
  final Value<int> targetAmount;
  final Value<String> startDate;
  final Value<String?> targetDate;
  final Value<String> status;
  final Value<String?> completedAt;
  final Value<int> autoCompleteSuspended;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const GoalsTableCompanion({
    this.goalId = const Value.absent(),
    this.goalName = const Value.absent(),
    this.goalCategory = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.startDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.autoCompleteSuspended = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsTableCompanion.insert({
    required String goalId,
    required String goalName,
    this.goalCategory = const Value.absent(),
    required int targetAmount,
    required String startDate,
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.autoCompleteSuspended = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : goalId = Value(goalId),
        goalName = Value(goalName),
        targetAmount = Value(targetAmount),
        startDate = Value(startDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<GoalsTableData> custom({
    Expression<String>? goalId,
    Expression<String>? goalName,
    Expression<String>? goalCategory,
    Expression<int>? targetAmount,
    Expression<String>? startDate,
    Expression<String>? targetDate,
    Expression<String>? status,
    Expression<String>? completedAt,
    Expression<int>? autoCompleteSuspended,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (goalId != null) 'goal_id': goalId,
      if (goalName != null) 'goal_name': goalName,
      if (goalCategory != null) 'goal_category': goalCategory,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (startDate != null) 'start_date': startDate,
      if (targetDate != null) 'target_date': targetDate,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (autoCompleteSuspended != null)
        'auto_complete_suspended': autoCompleteSuspended,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsTableCompanion copyWith(
      {Value<String>? goalId,
      Value<String>? goalName,
      Value<String?>? goalCategory,
      Value<int>? targetAmount,
      Value<String>? startDate,
      Value<String?>? targetDate,
      Value<String>? status,
      Value<String?>? completedAt,
      Value<int>? autoCompleteSuspended,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return GoalsTableCompanion(
      goalId: goalId ?? this.goalId,
      goalName: goalName ?? this.goalName,
      goalCategory: goalCategory ?? this.goalCategory,
      targetAmount: targetAmount ?? this.targetAmount,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      autoCompleteSuspended:
          autoCompleteSuspended ?? this.autoCompleteSuspended,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (goalName.present) {
      map['goal_name'] = Variable<String>(goalName.value);
    }
    if (goalCategory.present) {
      map['goal_category'] = Variable<String>(goalCategory.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(completedAt.value);
    }
    if (autoCompleteSuspended.present) {
      map['auto_complete_suspended'] =
          Variable<int>(autoCompleteSuspended.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsTableCompanion(')
          ..write('goalId: $goalId, ')
          ..write('goalName: $goalName, ')
          ..write('goalCategory: $goalCategory, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('startDate: $startDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('autoCompleteSuspended: $autoCompleteSuspended, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentsTableTable extends InvestmentsTable
    with TableInfo<$InvestmentsTableTable, InvestmentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _investmentIdMeta =
      const VerificationMeta('investmentId');
  @override
  late final GeneratedColumn<String> investmentId = GeneratedColumn<String>(
      'investment_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _investmentNameMeta =
      const VerificationMeta('investmentName');
  @override
  late final GeneratedColumn<String> investmentName = GeneratedColumn<String>(
      'investment_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _investmentTypeMeta =
      const VerificationMeta('investmentType');
  @override
  late final GeneratedColumn<String> investmentType = GeneratedColumn<String>(
      'investment_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        investmentId,
        investmentName,
        investmentType,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investments';
  @override
  VerificationContext validateIntegrity(
      Insertable<InvestmentsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('investment_id')) {
      context.handle(
          _investmentIdMeta,
          investmentId.isAcceptableOrUnknown(
              data['investment_id']!, _investmentIdMeta));
    } else if (isInserting) {
      context.missing(_investmentIdMeta);
    }
    if (data.containsKey('investment_name')) {
      context.handle(
          _investmentNameMeta,
          investmentName.isAcceptableOrUnknown(
              data['investment_name']!, _investmentNameMeta));
    } else if (isInserting) {
      context.missing(_investmentNameMeta);
    }
    if (data.containsKey('investment_type')) {
      context.handle(
          _investmentTypeMeta,
          investmentType.isAcceptableOrUnknown(
              data['investment_type']!, _investmentTypeMeta));
    } else if (isInserting) {
      context.missing(_investmentTypeMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {investmentId};
  @override
  InvestmentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentsTableData(
      investmentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}investment_id'])!,
      investmentName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}investment_name'])!,
      investmentType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}investment_type'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InvestmentsTableTable createAlias(String alias) {
    return $InvestmentsTableTable(attachedDatabase, alias);
  }
}

class InvestmentsTableData extends DataClass
    implements Insertable<InvestmentsTableData> {
  final String investmentId;
  final String investmentName;
  final String investmentType;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const InvestmentsTableData(
      {required this.investmentId,
      required this.investmentName,
      required this.investmentType,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['investment_id'] = Variable<String>(investmentId);
    map['investment_name'] = Variable<String>(investmentName);
    map['investment_type'] = Variable<String>(investmentType);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  InvestmentsTableCompanion toCompanion(bool nullToAbsent) {
    return InvestmentsTableCompanion(
      investmentId: Value(investmentId),
      investmentName: Value(investmentName),
      investmentType: Value(investmentType),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InvestmentsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentsTableData(
      investmentId: serializer.fromJson<String>(json['investmentId']),
      investmentName: serializer.fromJson<String>(json['investmentName']),
      investmentType: serializer.fromJson<String>(json['investmentType']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'investmentId': serializer.toJson<String>(investmentId),
      'investmentName': serializer.toJson<String>(investmentName),
      'investmentType': serializer.toJson<String>(investmentType),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  InvestmentsTableData copyWith(
          {String? investmentId,
          String? investmentName,
          String? investmentType,
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      InvestmentsTableData(
        investmentId: investmentId ?? this.investmentId,
        investmentName: investmentName ?? this.investmentName,
        investmentType: investmentType ?? this.investmentType,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InvestmentsTableData copyWithCompanion(InvestmentsTableCompanion data) {
    return InvestmentsTableData(
      investmentId: data.investmentId.present
          ? data.investmentId.value
          : this.investmentId,
      investmentName: data.investmentName.present
          ? data.investmentName.value
          : this.investmentName,
      investmentType: data.investmentType.present
          ? data.investmentType.value
          : this.investmentType,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentsTableData(')
          ..write('investmentId: $investmentId, ')
          ..write('investmentName: $investmentName, ')
          ..write('investmentType: $investmentType, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(investmentId, investmentName, investmentType,
      notes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentsTableData &&
          other.investmentId == this.investmentId &&
          other.investmentName == this.investmentName &&
          other.investmentType == this.investmentType &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InvestmentsTableCompanion extends UpdateCompanion<InvestmentsTableData> {
  final Value<String> investmentId;
  final Value<String> investmentName;
  final Value<String> investmentType;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const InvestmentsTableCompanion({
    this.investmentId = const Value.absent(),
    this.investmentName = const Value.absent(),
    this.investmentType = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestmentsTableCompanion.insert({
    required String investmentId,
    required String investmentName,
    required String investmentType,
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : investmentId = Value(investmentId),
        investmentName = Value(investmentName),
        investmentType = Value(investmentType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<InvestmentsTableData> custom({
    Expression<String>? investmentId,
    Expression<String>? investmentName,
    Expression<String>? investmentType,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (investmentId != null) 'investment_id': investmentId,
      if (investmentName != null) 'investment_name': investmentName,
      if (investmentType != null) 'investment_type': investmentType,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestmentsTableCompanion copyWith(
      {Value<String>? investmentId,
      Value<String>? investmentName,
      Value<String>? investmentType,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return InvestmentsTableCompanion(
      investmentId: investmentId ?? this.investmentId,
      investmentName: investmentName ?? this.investmentName,
      investmentType: investmentType ?? this.investmentType,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (investmentId.present) {
      map['investment_id'] = Variable<String>(investmentId.value);
    }
    if (investmentName.present) {
      map['investment_name'] = Variable<String>(investmentName.value);
    }
    if (investmentType.present) {
      map['investment_type'] = Variable<String>(investmentType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentsTableCompanion(')
          ..write('investmentId: $investmentId, ')
          ..write('investmentName: $investmentName, ')
          ..write('investmentType: $investmentType, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringTransactionsTableTable extends RecurringTransactionsTable
    with
        TableInfo<$RecurringTransactionsTableTable,
            RecurringTransactionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTransactionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recurringIdMeta =
      const VerificationMeta('recurringId');
  @override
  late final GeneratedColumn<String> recurringId = GeneratedColumn<String>(
      'recurring_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_id)'));
  static const VerificationMeta _subcategoryIdMeta =
      const VerificationMeta('subcategoryId');
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
      'subcategory_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES subcategories (subcategory_id)'));
  static const VerificationMeta _investmentIdMeta =
      const VerificationMeta('investmentId');
  @override
  late final GeneratedColumn<String> investmentId = GeneratedColumn<String>(
      'investment_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES investments (investment_id)'));
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES goals (goal_id)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nextRunDateMeta =
      const VerificationMeta('nextRunDate');
  @override
  late final GeneratedColumn<String> nextRunDate = GeneratedColumn<String>(
      'next_run_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
      'is_active', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        recurringId,
        description,
        type,
        categoryId,
        subcategoryId,
        investmentId,
        goalId,
        amount,
        frequency,
        startDate,
        endDate,
        nextRunDate,
        isActive,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecurringTransactionsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recurring_id')) {
      context.handle(
          _recurringIdMeta,
          recurringId.isAcceptableOrUnknown(
              data['recurring_id']!, _recurringIdMeta));
    } else if (isInserting) {
      context.missing(_recurringIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
          _subcategoryIdMeta,
          subcategoryId.isAcceptableOrUnknown(
              data['subcategory_id']!, _subcategoryIdMeta));
    }
    if (data.containsKey('investment_id')) {
      context.handle(
          _investmentIdMeta,
          investmentId.isAcceptableOrUnknown(
              data['investment_id']!, _investmentIdMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('next_run_date')) {
      context.handle(
          _nextRunDateMeta,
          nextRunDate.isAcceptableOrUnknown(
              data['next_run_date']!, _nextRunDateMeta));
    } else if (isInserting) {
      context.missing(_nextRunDateMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recurringId};
  @override
  RecurringTransactionsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTransactionsTableData(
      recurringId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurring_id'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      subcategoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subcategory_id']),
      investmentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}investment_id']),
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date']),
      nextRunDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}next_run_date'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RecurringTransactionsTableTable createAlias(String alias) {
    return $RecurringTransactionsTableTable(attachedDatabase, alias);
  }
}

class RecurringTransactionsTableData extends DataClass
    implements Insertable<RecurringTransactionsTableData> {
  final String recurringId;
  final String description;
  final String type;
  final String? categoryId;
  final String? subcategoryId;
  final String? investmentId;
  final String? goalId;
  final int amount;
  final String frequency;
  final String startDate;
  final String? endDate;
  final String nextRunDate;
  final int isActive;
  final String createdAt;
  final String updatedAt;
  const RecurringTransactionsTableData(
      {required this.recurringId,
      required this.description,
      required this.type,
      this.categoryId,
      this.subcategoryId,
      this.investmentId,
      this.goalId,
      required this.amount,
      required this.frequency,
      required this.startDate,
      this.endDate,
      required this.nextRunDate,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recurring_id'] = Variable<String>(recurringId);
    map['description'] = Variable<String>(description);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    if (!nullToAbsent || investmentId != null) {
      map['investment_id'] = Variable<String>(investmentId);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    map['amount'] = Variable<int>(amount);
    map['frequency'] = Variable<String>(frequency);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['next_run_date'] = Variable<String>(nextRunDate);
    map['is_active'] = Variable<int>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  RecurringTransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return RecurringTransactionsTableCompanion(
      recurringId: Value(recurringId),
      description: Value(description),
      type: Value(type),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      investmentId: investmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(investmentId),
      goalId:
          goalId == null && nullToAbsent ? const Value.absent() : Value(goalId),
      amount: Value(amount),
      frequency: Value(frequency),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      nextRunDate: Value(nextRunDate),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RecurringTransactionsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTransactionsTableData(
      recurringId: serializer.fromJson<String>(json['recurringId']),
      description: serializer.fromJson<String>(json['description']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      subcategoryId: serializer.fromJson<String?>(json['subcategoryId']),
      investmentId: serializer.fromJson<String?>(json['investmentId']),
      goalId: serializer.fromJson<String?>(json['goalId']),
      amount: serializer.fromJson<int>(json['amount']),
      frequency: serializer.fromJson<String>(json['frequency']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      nextRunDate: serializer.fromJson<String>(json['nextRunDate']),
      isActive: serializer.fromJson<int>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recurringId': serializer.toJson<String>(recurringId),
      'description': serializer.toJson<String>(description),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<String?>(categoryId),
      'subcategoryId': serializer.toJson<String?>(subcategoryId),
      'investmentId': serializer.toJson<String?>(investmentId),
      'goalId': serializer.toJson<String?>(goalId),
      'amount': serializer.toJson<int>(amount),
      'frequency': serializer.toJson<String>(frequency),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'nextRunDate': serializer.toJson<String>(nextRunDate),
      'isActive': serializer.toJson<int>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  RecurringTransactionsTableData copyWith(
          {String? recurringId,
          String? description,
          String? type,
          Value<String?> categoryId = const Value.absent(),
          Value<String?> subcategoryId = const Value.absent(),
          Value<String?> investmentId = const Value.absent(),
          Value<String?> goalId = const Value.absent(),
          int? amount,
          String? frequency,
          String? startDate,
          Value<String?> endDate = const Value.absent(),
          String? nextRunDate,
          int? isActive,
          String? createdAt,
          String? updatedAt}) =>
      RecurringTransactionsTableData(
        recurringId: recurringId ?? this.recurringId,
        description: description ?? this.description,
        type: type ?? this.type,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        subcategoryId:
            subcategoryId.present ? subcategoryId.value : this.subcategoryId,
        investmentId:
            investmentId.present ? investmentId.value : this.investmentId,
        goalId: goalId.present ? goalId.value : this.goalId,
        amount: amount ?? this.amount,
        frequency: frequency ?? this.frequency,
        startDate: startDate ?? this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        nextRunDate: nextRunDate ?? this.nextRunDate,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RecurringTransactionsTableData copyWithCompanion(
      RecurringTransactionsTableCompanion data) {
    return RecurringTransactionsTableData(
      recurringId:
          data.recurringId.present ? data.recurringId.value : this.recurringId,
      description:
          data.description.present ? data.description.value : this.description,
      type: data.type.present ? data.type.value : this.type,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      investmentId: data.investmentId.present
          ? data.investmentId.value
          : this.investmentId,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      amount: data.amount.present ? data.amount.value : this.amount,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      nextRunDate:
          data.nextRunDate.present ? data.nextRunDate.value : this.nextRunDate,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransactionsTableData(')
          ..write('recurringId: $recurringId, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('investmentId: $investmentId, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextRunDate: $nextRunDate, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      recurringId,
      description,
      type,
      categoryId,
      subcategoryId,
      investmentId,
      goalId,
      amount,
      frequency,
      startDate,
      endDate,
      nextRunDate,
      isActive,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTransactionsTableData &&
          other.recurringId == this.recurringId &&
          other.description == this.description &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.subcategoryId == this.subcategoryId &&
          other.investmentId == this.investmentId &&
          other.goalId == this.goalId &&
          other.amount == this.amount &&
          other.frequency == this.frequency &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.nextRunDate == this.nextRunDate &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RecurringTransactionsTableCompanion
    extends UpdateCompanion<RecurringTransactionsTableData> {
  final Value<String> recurringId;
  final Value<String> description;
  final Value<String> type;
  final Value<String?> categoryId;
  final Value<String?> subcategoryId;
  final Value<String?> investmentId;
  final Value<String?> goalId;
  final Value<int> amount;
  final Value<String> frequency;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String> nextRunDate;
  final Value<int> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const RecurringTransactionsTableCompanion({
    this.recurringId = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.goalId = const Value.absent(),
    this.amount = const Value.absent(),
    this.frequency = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.nextRunDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringTransactionsTableCompanion.insert({
    required String recurringId,
    required String description,
    required String type,
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.goalId = const Value.absent(),
    required int amount,
    required String frequency,
    required String startDate,
    this.endDate = const Value.absent(),
    required String nextRunDate,
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : recurringId = Value(recurringId),
        description = Value(description),
        type = Value(type),
        amount = Value(amount),
        frequency = Value(frequency),
        startDate = Value(startDate),
        nextRunDate = Value(nextRunDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<RecurringTransactionsTableData> custom({
    Expression<String>? recurringId,
    Expression<String>? description,
    Expression<String>? type,
    Expression<String>? categoryId,
    Expression<String>? subcategoryId,
    Expression<String>? investmentId,
    Expression<String>? goalId,
    Expression<int>? amount,
    Expression<String>? frequency,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? nextRunDate,
    Expression<int>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recurringId != null) 'recurring_id': recurringId,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (investmentId != null) 'investment_id': investmentId,
      if (goalId != null) 'goal_id': goalId,
      if (amount != null) 'amount': amount,
      if (frequency != null) 'frequency': frequency,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (nextRunDate != null) 'next_run_date': nextRunDate,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringTransactionsTableCompanion copyWith(
      {Value<String>? recurringId,
      Value<String>? description,
      Value<String>? type,
      Value<String?>? categoryId,
      Value<String?>? subcategoryId,
      Value<String?>? investmentId,
      Value<String?>? goalId,
      Value<int>? amount,
      Value<String>? frequency,
      Value<String>? startDate,
      Value<String?>? endDate,
      Value<String>? nextRunDate,
      Value<int>? isActive,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return RecurringTransactionsTableCompanion(
      recurringId: recurringId ?? this.recurringId,
      description: description ?? this.description,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      investmentId: investmentId ?? this.investmentId,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextRunDate: nextRunDate ?? this.nextRunDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recurringId.present) {
      map['recurring_id'] = Variable<String>(recurringId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (investmentId.present) {
      map['investment_id'] = Variable<String>(investmentId.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (nextRunDate.present) {
      map['next_run_date'] = Variable<String>(nextRunDate.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransactionsTableCompanion(')
          ..write('recurringId: $recurringId, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('investmentId: $investmentId, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextRunDate: $nextRunDate, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BucketListsTableTable extends BucketListsTable
    with TableInfo<$BucketListsTableTable, BucketListsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BucketListsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bucketListIdMeta =
      const VerificationMeta('bucketListId');
  @override
  late final GeneratedColumn<String> bucketListId = GeneratedColumn<String>(
      'bucket_list_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bucketTypeMeta =
      const VerificationMeta('bucketType');
  @override
  late final GeneratedColumn<String> bucketType = GeneratedColumn<String>(
      'bucket_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _targetDateMeta =
      const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
      'target_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _budgetAmountMeta =
      const VerificationMeta('budgetAmount');
  @override
  late final GeneratedColumn<int> budgetAmount = GeneratedColumn<int>(
      'budget_amount', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES goals (goal_id)'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ACTIVE'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        bucketListId,
        name,
        bucketType,
        targetDate,
        budgetAmount,
        goalId,
        status,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bucket_lists';
  @override
  VerificationContext validateIntegrity(
      Insertable<BucketListsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bucket_list_id')) {
      context.handle(
          _bucketListIdMeta,
          bucketListId.isAcceptableOrUnknown(
              data['bucket_list_id']!, _bucketListIdMeta));
    } else if (isInserting) {
      context.missing(_bucketListIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bucket_type')) {
      context.handle(
          _bucketTypeMeta,
          bucketType.isAcceptableOrUnknown(
              data['bucket_type']!, _bucketTypeMeta));
    }
    if (data.containsKey('target_date')) {
      context.handle(
          _targetDateMeta,
          targetDate.isAcceptableOrUnknown(
              data['target_date']!, _targetDateMeta));
    }
    if (data.containsKey('budget_amount')) {
      context.handle(
          _budgetAmountMeta,
          budgetAmount.isAcceptableOrUnknown(
              data['budget_amount']!, _budgetAmountMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bucketListId};
  @override
  BucketListsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BucketListsTableData(
      bucketListId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket_list_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      bucketType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket_type']),
      targetDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_date']),
      budgetAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}budget_amount']),
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BucketListsTableTable createAlias(String alias) {
    return $BucketListsTableTable(attachedDatabase, alias);
  }
}

class BucketListsTableData extends DataClass
    implements Insertable<BucketListsTableData> {
  final String bucketListId;
  final String name;

  /// Free text, e.g. 'Holiday', 'Wedding', 'Home'. Drives the card icon and
  /// the suggestion chips on the form; existing values are offered back.
  final String? bucketType;
  final String? targetDate;

  /// The lump sum set for the whole purpose, in rupiah.
  ///
  /// Null (or 0) means the plan has no ceiling of its own and the sum of its
  /// items' estimates stands in as the plan — which is how every list behaved
  /// before this column existed. When it IS set, it is the number the plan is
  /// judged against, and the gap between it and the itemised total is money
  /// deliberately not spoken for yet.
  final int? budgetAmount;

  /// Optional link to the savings goal funding this list.
  final String? goalId;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const BucketListsTableData(
      {required this.bucketListId,
      required this.name,
      this.bucketType,
      this.targetDate,
      this.budgetAmount,
      this.goalId,
      required this.status,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bucket_list_id'] = Variable<String>(bucketListId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || bucketType != null) {
      map['bucket_type'] = Variable<String>(bucketType);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || budgetAmount != null) {
      map['budget_amount'] = Variable<int>(budgetAmount);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  BucketListsTableCompanion toCompanion(bool nullToAbsent) {
    return BucketListsTableCompanion(
      bucketListId: Value(bucketListId),
      name: Value(name),
      bucketType: bucketType == null && nullToAbsent
          ? const Value.absent()
          : Value(bucketType),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      budgetAmount: budgetAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(budgetAmount),
      goalId:
          goalId == null && nullToAbsent ? const Value.absent() : Value(goalId),
      status: Value(status),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BucketListsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BucketListsTableData(
      bucketListId: serializer.fromJson<String>(json['bucketListId']),
      name: serializer.fromJson<String>(json['name']),
      bucketType: serializer.fromJson<String?>(json['bucketType']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      budgetAmount: serializer.fromJson<int?>(json['budgetAmount']),
      goalId: serializer.fromJson<String?>(json['goalId']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bucketListId': serializer.toJson<String>(bucketListId),
      'name': serializer.toJson<String>(name),
      'bucketType': serializer.toJson<String?>(bucketType),
      'targetDate': serializer.toJson<String?>(targetDate),
      'budgetAmount': serializer.toJson<int?>(budgetAmount),
      'goalId': serializer.toJson<String?>(goalId),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  BucketListsTableData copyWith(
          {String? bucketListId,
          String? name,
          Value<String?> bucketType = const Value.absent(),
          Value<String?> targetDate = const Value.absent(),
          Value<int?> budgetAmount = const Value.absent(),
          Value<String?> goalId = const Value.absent(),
          String? status,
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      BucketListsTableData(
        bucketListId: bucketListId ?? this.bucketListId,
        name: name ?? this.name,
        bucketType: bucketType.present ? bucketType.value : this.bucketType,
        targetDate: targetDate.present ? targetDate.value : this.targetDate,
        budgetAmount:
            budgetAmount.present ? budgetAmount.value : this.budgetAmount,
        goalId: goalId.present ? goalId.value : this.goalId,
        status: status ?? this.status,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  BucketListsTableData copyWithCompanion(BucketListsTableCompanion data) {
    return BucketListsTableData(
      bucketListId: data.bucketListId.present
          ? data.bucketListId.value
          : this.bucketListId,
      name: data.name.present ? data.name.value : this.name,
      bucketType:
          data.bucketType.present ? data.bucketType.value : this.bucketType,
      targetDate:
          data.targetDate.present ? data.targetDate.value : this.targetDate,
      budgetAmount: data.budgetAmount.present
          ? data.budgetAmount.value
          : this.budgetAmount,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BucketListsTableData(')
          ..write('bucketListId: $bucketListId, ')
          ..write('name: $name, ')
          ..write('bucketType: $bucketType, ')
          ..write('targetDate: $targetDate, ')
          ..write('budgetAmount: $budgetAmount, ')
          ..write('goalId: $goalId, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bucketListId, name, bucketType, targetDate,
      budgetAmount, goalId, status, notes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BucketListsTableData &&
          other.bucketListId == this.bucketListId &&
          other.name == this.name &&
          other.bucketType == this.bucketType &&
          other.targetDate == this.targetDate &&
          other.budgetAmount == this.budgetAmount &&
          other.goalId == this.goalId &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BucketListsTableCompanion extends UpdateCompanion<BucketListsTableData> {
  final Value<String> bucketListId;
  final Value<String> name;
  final Value<String?> bucketType;
  final Value<String?> targetDate;
  final Value<int?> budgetAmount;
  final Value<String?> goalId;
  final Value<String> status;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const BucketListsTableCompanion({
    this.bucketListId = const Value.absent(),
    this.name = const Value.absent(),
    this.bucketType = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.budgetAmount = const Value.absent(),
    this.goalId = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BucketListsTableCompanion.insert({
    required String bucketListId,
    required String name,
    this.bucketType = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.budgetAmount = const Value.absent(),
    this.goalId = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : bucketListId = Value(bucketListId),
        name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BucketListsTableData> custom({
    Expression<String>? bucketListId,
    Expression<String>? name,
    Expression<String>? bucketType,
    Expression<String>? targetDate,
    Expression<int>? budgetAmount,
    Expression<String>? goalId,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bucketListId != null) 'bucket_list_id': bucketListId,
      if (name != null) 'name': name,
      if (bucketType != null) 'bucket_type': bucketType,
      if (targetDate != null) 'target_date': targetDate,
      if (budgetAmount != null) 'budget_amount': budgetAmount,
      if (goalId != null) 'goal_id': goalId,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BucketListsTableCompanion copyWith(
      {Value<String>? bucketListId,
      Value<String>? name,
      Value<String?>? bucketType,
      Value<String?>? targetDate,
      Value<int?>? budgetAmount,
      Value<String?>? goalId,
      Value<String>? status,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return BucketListsTableCompanion(
      bucketListId: bucketListId ?? this.bucketListId,
      name: name ?? this.name,
      bucketType: bucketType ?? this.bucketType,
      targetDate: targetDate ?? this.targetDate,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      goalId: goalId ?? this.goalId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bucketListId.present) {
      map['bucket_list_id'] = Variable<String>(bucketListId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bucketType.present) {
      map['bucket_type'] = Variable<String>(bucketType.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (budgetAmount.present) {
      map['budget_amount'] = Variable<int>(budgetAmount.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BucketListsTableCompanion(')
          ..write('bucketListId: $bucketListId, ')
          ..write('name: $name, ')
          ..write('bucketType: $bucketType, ')
          ..write('targetDate: $targetDate, ')
          ..write('budgetAmount: $budgetAmount, ')
          ..write('goalId: $goalId, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTableTable extends TransactionsTable
    with TableInfo<$TransactionsTableTable, TransactionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionDateMeta =
      const VerificationMeta('transactionDate');
  @override
  late final GeneratedColumn<String> transactionDate = GeneratedColumn<String>(
      'transaction_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES categories (category_id)'));
  static const VerificationMeta _subcategoryIdMeta =
      const VerificationMeta('subcategoryId');
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
      'subcategory_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES subcategories (subcategory_id)'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _periodCodeMeta =
      const VerificationMeta('periodCode');
  @override
  late final GeneratedColumn<String> periodCode = GeneratedColumn<String>(
      'period_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES financial_periods (period_code)'));
  static const VerificationMeta _recurringIdMeta =
      const VerificationMeta('recurringId');
  @override
  late final GeneratedColumn<String> recurringId = GeneratedColumn<String>(
      'recurring_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES recurring_transactions (recurring_id)'));
  static const VerificationMeta _bucketListIdMeta =
      const VerificationMeta('bucketListId');
  @override
  late final GeneratedColumn<String> bucketListId = GeneratedColumn<String>(
      'bucket_list_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bucket_lists (bucket_list_id)'));
  static const VerificationMeta _spendingBucketMeta =
      const VerificationMeta('spendingBucket');
  @override
  late final GeneratedColumn<String> spendingBucket = GeneratedColumn<String>(
      'spending_bucket', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        transactionId,
        transactionDate,
        type,
        categoryId,
        subcategoryId,
        description,
        amount,
        periodCode,
        recurringId,
        bucketListId,
        spendingBucket,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
          _transactionDateMeta,
          transactionDate.isAcceptableOrUnknown(
              data['transaction_date']!, _transactionDateMeta));
    } else if (isInserting) {
      context.missing(_transactionDateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
          _subcategoryIdMeta,
          subcategoryId.isAcceptableOrUnknown(
              data['subcategory_id']!, _subcategoryIdMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('period_code')) {
      context.handle(
          _periodCodeMeta,
          periodCode.isAcceptableOrUnknown(
              data['period_code']!, _periodCodeMeta));
    } else if (isInserting) {
      context.missing(_periodCodeMeta);
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
          _recurringIdMeta,
          recurringId.isAcceptableOrUnknown(
              data['recurring_id']!, _recurringIdMeta));
    }
    if (data.containsKey('bucket_list_id')) {
      context.handle(
          _bucketListIdMeta,
          bucketListId.isAcceptableOrUnknown(
              data['bucket_list_id']!, _bucketListIdMeta));
    }
    if (data.containsKey('spending_bucket')) {
      context.handle(
          _spendingBucketMeta,
          spendingBucket.isAcceptableOrUnknown(
              data['spending_bucket']!, _spendingBucketMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  TransactionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionsTableData(
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      transactionDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transaction_date'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      subcategoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subcategory_id']),
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      periodCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period_code'])!,
      recurringId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurring_id']),
      bucketListId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket_list_id']),
      spendingBucket: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spending_bucket']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $TransactionsTableTable createAlias(String alias) {
    return $TransactionsTableTable(attachedDatabase, alias);
  }
}

class TransactionsTableData extends DataClass
    implements Insertable<TransactionsTableData> {
  final String transactionId;
  final String transactionDate;
  final String type;
  final String? categoryId;
  final String? subcategoryId;
  final String? description;
  final int amount;
  final String periodCode;
  final String? recurringId;

  /// Optional tag grouping this transaction under a spending project.
  ///
  /// A tag rather than a category: the flight to Bali stays "Transportation"
  /// in every normal report, and additionally rolls up under "Bali Trip".
  /// Making it a category instead would distort the category breakdown every
  /// time the user travels.
  final String? bucketListId;

  /// Per-transaction needs/wants override, or null to inherit.
  ///
  /// Highest priority in the chain: transaction → subcategory → category.
  /// Only ever set when the category chain resolves to nothing — the form
  /// hides the control otherwise, because a category that needs overriding
  /// row by row has the wrong default and should be fixed in Settings.
  ///
  /// Never 'INVEST': that is a transaction *type*, not a label. Tagging an
  /// expense as an investment would show money in the Invest slice while net
  /// worth fell by the same amount.
  final String? spendingBucket;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const TransactionsTableData(
      {required this.transactionId,
      required this.transactionDate,
      required this.type,
      this.categoryId,
      this.subcategoryId,
      this.description,
      required this.amount,
      required this.periodCode,
      this.recurringId,
      this.bucketListId,
      this.spendingBucket,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<String>(transactionId);
    map['transaction_date'] = Variable<String>(transactionDate);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['amount'] = Variable<int>(amount);
    map['period_code'] = Variable<String>(periodCode);
    if (!nullToAbsent || recurringId != null) {
      map['recurring_id'] = Variable<String>(recurringId);
    }
    if (!nullToAbsent || bucketListId != null) {
      map['bucket_list_id'] = Variable<String>(bucketListId);
    }
    if (!nullToAbsent || spendingBucket != null) {
      map['spending_bucket'] = Variable<String>(spendingBucket);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  TransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionsTableCompanion(
      transactionId: Value(transactionId),
      transactionDate: Value(transactionDate),
      type: Value(type),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      amount: Value(amount),
      periodCode: Value(periodCode),
      recurringId: recurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringId),
      bucketListId: bucketListId == null && nullToAbsent
          ? const Value.absent()
          : Value(bucketListId),
      spendingBucket: spendingBucket == null && nullToAbsent
          ? const Value.absent()
          : Value(spendingBucket),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TransactionsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionsTableData(
      transactionId: serializer.fromJson<String>(json['transactionId']),
      transactionDate: serializer.fromJson<String>(json['transactionDate']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      subcategoryId: serializer.fromJson<String?>(json['subcategoryId']),
      description: serializer.fromJson<String?>(json['description']),
      amount: serializer.fromJson<int>(json['amount']),
      periodCode: serializer.fromJson<String>(json['periodCode']),
      recurringId: serializer.fromJson<String?>(json['recurringId']),
      bucketListId: serializer.fromJson<String?>(json['bucketListId']),
      spendingBucket: serializer.fromJson<String?>(json['spendingBucket']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<String>(transactionId),
      'transactionDate': serializer.toJson<String>(transactionDate),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<String?>(categoryId),
      'subcategoryId': serializer.toJson<String?>(subcategoryId),
      'description': serializer.toJson<String?>(description),
      'amount': serializer.toJson<int>(amount),
      'periodCode': serializer.toJson<String>(periodCode),
      'recurringId': serializer.toJson<String?>(recurringId),
      'bucketListId': serializer.toJson<String?>(bucketListId),
      'spendingBucket': serializer.toJson<String?>(spendingBucket),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  TransactionsTableData copyWith(
          {String? transactionId,
          String? transactionDate,
          String? type,
          Value<String?> categoryId = const Value.absent(),
          Value<String?> subcategoryId = const Value.absent(),
          Value<String?> description = const Value.absent(),
          int? amount,
          String? periodCode,
          Value<String?> recurringId = const Value.absent(),
          Value<String?> bucketListId = const Value.absent(),
          Value<String?> spendingBucket = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      TransactionsTableData(
        transactionId: transactionId ?? this.transactionId,
        transactionDate: transactionDate ?? this.transactionDate,
        type: type ?? this.type,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        subcategoryId:
            subcategoryId.present ? subcategoryId.value : this.subcategoryId,
        description: description.present ? description.value : this.description,
        amount: amount ?? this.amount,
        periodCode: periodCode ?? this.periodCode,
        recurringId: recurringId.present ? recurringId.value : this.recurringId,
        bucketListId:
            bucketListId.present ? bucketListId.value : this.bucketListId,
        spendingBucket:
            spendingBucket.present ? spendingBucket.value : this.spendingBucket,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  TransactionsTableData copyWithCompanion(TransactionsTableCompanion data) {
    return TransactionsTableData(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      transactionDate: data.transactionDate.present
          ? data.transactionDate.value
          : this.transactionDate,
      type: data.type.present ? data.type.value : this.type,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      description:
          data.description.present ? data.description.value : this.description,
      amount: data.amount.present ? data.amount.value : this.amount,
      periodCode:
          data.periodCode.present ? data.periodCode.value : this.periodCode,
      recurringId:
          data.recurringId.present ? data.recurringId.value : this.recurringId,
      bucketListId: data.bucketListId.present
          ? data.bucketListId.value
          : this.bucketListId,
      spendingBucket: data.spendingBucket.present
          ? data.spendingBucket.value
          : this.spendingBucket,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableData(')
          ..write('transactionId: $transactionId, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('periodCode: $periodCode, ')
          ..write('recurringId: $recurringId, ')
          ..write('bucketListId: $bucketListId, ')
          ..write('spendingBucket: $spendingBucket, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      transactionId,
      transactionDate,
      type,
      categoryId,
      subcategoryId,
      description,
      amount,
      periodCode,
      recurringId,
      bucketListId,
      spendingBucket,
      notes,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionsTableData &&
          other.transactionId == this.transactionId &&
          other.transactionDate == this.transactionDate &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.subcategoryId == this.subcategoryId &&
          other.description == this.description &&
          other.amount == this.amount &&
          other.periodCode == this.periodCode &&
          other.recurringId == this.recurringId &&
          other.bucketListId == this.bucketListId &&
          other.spendingBucket == this.spendingBucket &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsTableCompanion
    extends UpdateCompanion<TransactionsTableData> {
  final Value<String> transactionId;
  final Value<String> transactionDate;
  final Value<String> type;
  final Value<String?> categoryId;
  final Value<String?> subcategoryId;
  final Value<String?> description;
  final Value<int> amount;
  final Value<String> periodCode;
  final Value<String?> recurringId;
  final Value<String?> bucketListId;
  final Value<String?> spendingBucket;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const TransactionsTableCompanion({
    this.transactionId = const Value.absent(),
    this.transactionDate = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.description = const Value.absent(),
    this.amount = const Value.absent(),
    this.periodCode = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.bucketListId = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsTableCompanion.insert({
    required String transactionId,
    required String transactionDate,
    required String type,
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.description = const Value.absent(),
    required int amount,
    required String periodCode,
    this.recurringId = const Value.absent(),
    this.bucketListId = const Value.absent(),
    this.spendingBucket = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : transactionId = Value(transactionId),
        transactionDate = Value(transactionDate),
        type = Value(type),
        amount = Value(amount),
        periodCode = Value(periodCode),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TransactionsTableData> custom({
    Expression<String>? transactionId,
    Expression<String>? transactionDate,
    Expression<String>? type,
    Expression<String>? categoryId,
    Expression<String>? subcategoryId,
    Expression<String>? description,
    Expression<int>? amount,
    Expression<String>? periodCode,
    Expression<String>? recurringId,
    Expression<String>? bucketListId,
    Expression<String>? spendingBucket,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (transactionDate != null) 'transaction_date': transactionDate,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (description != null) 'description': description,
      if (amount != null) 'amount': amount,
      if (periodCode != null) 'period_code': periodCode,
      if (recurringId != null) 'recurring_id': recurringId,
      if (bucketListId != null) 'bucket_list_id': bucketListId,
      if (spendingBucket != null) 'spending_bucket': spendingBucket,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsTableCompanion copyWith(
      {Value<String>? transactionId,
      Value<String>? transactionDate,
      Value<String>? type,
      Value<String?>? categoryId,
      Value<String?>? subcategoryId,
      Value<String?>? description,
      Value<int>? amount,
      Value<String>? periodCode,
      Value<String?>? recurringId,
      Value<String?>? bucketListId,
      Value<String?>? spendingBucket,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return TransactionsTableCompanion(
      transactionId: transactionId ?? this.transactionId,
      transactionDate: transactionDate ?? this.transactionDate,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      periodCode: periodCode ?? this.periodCode,
      recurringId: recurringId ?? this.recurringId,
      bucketListId: bucketListId ?? this.bucketListId,
      spendingBucket: spendingBucket ?? this.spendingBucket,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<String>(transactionDate.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (periodCode.present) {
      map['period_code'] = Variable<String>(periodCode.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<String>(recurringId.value);
    }
    if (bucketListId.present) {
      map['bucket_list_id'] = Variable<String>(bucketListId.value);
    }
    if (spendingBucket.present) {
      map['spending_bucket'] = Variable<String>(spendingBucket.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('periodCode: $periodCode, ')
          ..write('recurringId: $recurringId, ')
          ..write('bucketListId: $bucketListId, ')
          ..write('spendingBucket: $spendingBucket, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentRecordsTableTable extends InvestmentRecordsTable
    with TableInfo<$InvestmentRecordsTableTable, InvestmentRecordsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentRecordsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _investmentRecordIdMeta =
      const VerificationMeta('investmentRecordId');
  @override
  late final GeneratedColumn<String> investmentRecordId =
      GeneratedColumn<String>('investment_record_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _investmentIdMeta =
      const VerificationMeta('investmentId');
  @override
  late final GeneratedColumn<String> investmentId = GeneratedColumn<String>(
      'investment_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES investments (investment_id)'));
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (transaction_id)'));
  static const VerificationMeta _recordTypeMeta =
      const VerificationMeta('recordType');
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
      'record_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _investmentDateMeta =
      const VerificationMeta('investmentDate');
  @override
  late final GeneratedColumn<String> investmentDate = GeneratedColumn<String>(
      'investment_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES goals (goal_id)'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        investmentRecordId,
        investmentId,
        transactionId,
        recordType,
        investmentDate,
        amount,
        goalId,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_records';
  @override
  VerificationContext validateIntegrity(
      Insertable<InvestmentRecordsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('investment_record_id')) {
      context.handle(
          _investmentRecordIdMeta,
          investmentRecordId.isAcceptableOrUnknown(
              data['investment_record_id']!, _investmentRecordIdMeta));
    } else if (isInserting) {
      context.missing(_investmentRecordIdMeta);
    }
    if (data.containsKey('investment_id')) {
      context.handle(
          _investmentIdMeta,
          investmentId.isAcceptableOrUnknown(
              data['investment_id']!, _investmentIdMeta));
    } else if (isInserting) {
      context.missing(_investmentIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('record_type')) {
      context.handle(
          _recordTypeMeta,
          recordType.isAcceptableOrUnknown(
              data['record_type']!, _recordTypeMeta));
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('investment_date')) {
      context.handle(
          _investmentDateMeta,
          investmentDate.isAcceptableOrUnknown(
              data['investment_date']!, _investmentDateMeta));
    } else if (isInserting) {
      context.missing(_investmentDateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {investmentRecordId};
  @override
  InvestmentRecordsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentRecordsTableData(
      investmentRecordId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}investment_record_id'])!,
      investmentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}investment_id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id']),
      recordType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_type'])!,
      investmentDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}investment_date'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InvestmentRecordsTableTable createAlias(String alias) {
    return $InvestmentRecordsTableTable(attachedDatabase, alias);
  }
}

class InvestmentRecordsTableData extends DataClass
    implements Insertable<InvestmentRecordsTableData> {
  final String investmentRecordId;
  final String investmentId;
  final String? transactionId;
  final String recordType;
  final String investmentDate;
  final int amount;
  final String? goalId;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const InvestmentRecordsTableData(
      {required this.investmentRecordId,
      required this.investmentId,
      this.transactionId,
      required this.recordType,
      required this.investmentDate,
      required this.amount,
      this.goalId,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['investment_record_id'] = Variable<String>(investmentRecordId);
    map['investment_id'] = Variable<String>(investmentId);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    map['record_type'] = Variable<String>(recordType);
    map['investment_date'] = Variable<String>(investmentDate);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  InvestmentRecordsTableCompanion toCompanion(bool nullToAbsent) {
    return InvestmentRecordsTableCompanion(
      investmentRecordId: Value(investmentRecordId),
      investmentId: Value(investmentId),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      recordType: Value(recordType),
      investmentDate: Value(investmentDate),
      amount: Value(amount),
      goalId:
          goalId == null && nullToAbsent ? const Value.absent() : Value(goalId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InvestmentRecordsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentRecordsTableData(
      investmentRecordId:
          serializer.fromJson<String>(json['investmentRecordId']),
      investmentId: serializer.fromJson<String>(json['investmentId']),
      transactionId: serializer.fromJson<String?>(json['transactionId']),
      recordType: serializer.fromJson<String>(json['recordType']),
      investmentDate: serializer.fromJson<String>(json['investmentDate']),
      amount: serializer.fromJson<int>(json['amount']),
      goalId: serializer.fromJson<String?>(json['goalId']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'investmentRecordId': serializer.toJson<String>(investmentRecordId),
      'investmentId': serializer.toJson<String>(investmentId),
      'transactionId': serializer.toJson<String?>(transactionId),
      'recordType': serializer.toJson<String>(recordType),
      'investmentDate': serializer.toJson<String>(investmentDate),
      'amount': serializer.toJson<int>(amount),
      'goalId': serializer.toJson<String?>(goalId),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  InvestmentRecordsTableData copyWith(
          {String? investmentRecordId,
          String? investmentId,
          Value<String?> transactionId = const Value.absent(),
          String? recordType,
          String? investmentDate,
          int? amount,
          Value<String?> goalId = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      InvestmentRecordsTableData(
        investmentRecordId: investmentRecordId ?? this.investmentRecordId,
        investmentId: investmentId ?? this.investmentId,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        recordType: recordType ?? this.recordType,
        investmentDate: investmentDate ?? this.investmentDate,
        amount: amount ?? this.amount,
        goalId: goalId.present ? goalId.value : this.goalId,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InvestmentRecordsTableData copyWithCompanion(
      InvestmentRecordsTableCompanion data) {
    return InvestmentRecordsTableData(
      investmentRecordId: data.investmentRecordId.present
          ? data.investmentRecordId.value
          : this.investmentRecordId,
      investmentId: data.investmentId.present
          ? data.investmentId.value
          : this.investmentId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      recordType:
          data.recordType.present ? data.recordType.value : this.recordType,
      investmentDate: data.investmentDate.present
          ? data.investmentDate.value
          : this.investmentDate,
      amount: data.amount.present ? data.amount.value : this.amount,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentRecordsTableData(')
          ..write('investmentRecordId: $investmentRecordId, ')
          ..write('investmentId: $investmentId, ')
          ..write('transactionId: $transactionId, ')
          ..write('recordType: $recordType, ')
          ..write('investmentDate: $investmentDate, ')
          ..write('amount: $amount, ')
          ..write('goalId: $goalId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      investmentRecordId,
      investmentId,
      transactionId,
      recordType,
      investmentDate,
      amount,
      goalId,
      notes,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentRecordsTableData &&
          other.investmentRecordId == this.investmentRecordId &&
          other.investmentId == this.investmentId &&
          other.transactionId == this.transactionId &&
          other.recordType == this.recordType &&
          other.investmentDate == this.investmentDate &&
          other.amount == this.amount &&
          other.goalId == this.goalId &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InvestmentRecordsTableCompanion
    extends UpdateCompanion<InvestmentRecordsTableData> {
  final Value<String> investmentRecordId;
  final Value<String> investmentId;
  final Value<String?> transactionId;
  final Value<String> recordType;
  final Value<String> investmentDate;
  final Value<int> amount;
  final Value<String?> goalId;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const InvestmentRecordsTableCompanion({
    this.investmentRecordId = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.investmentDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.goalId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestmentRecordsTableCompanion.insert({
    required String investmentRecordId,
    required String investmentId,
    this.transactionId = const Value.absent(),
    required String recordType,
    required String investmentDate,
    required int amount,
    this.goalId = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : investmentRecordId = Value(investmentRecordId),
        investmentId = Value(investmentId),
        recordType = Value(recordType),
        investmentDate = Value(investmentDate),
        amount = Value(amount),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<InvestmentRecordsTableData> custom({
    Expression<String>? investmentRecordId,
    Expression<String>? investmentId,
    Expression<String>? transactionId,
    Expression<String>? recordType,
    Expression<String>? investmentDate,
    Expression<int>? amount,
    Expression<String>? goalId,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (investmentRecordId != null)
        'investment_record_id': investmentRecordId,
      if (investmentId != null) 'investment_id': investmentId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (recordType != null) 'record_type': recordType,
      if (investmentDate != null) 'investment_date': investmentDate,
      if (amount != null) 'amount': amount,
      if (goalId != null) 'goal_id': goalId,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestmentRecordsTableCompanion copyWith(
      {Value<String>? investmentRecordId,
      Value<String>? investmentId,
      Value<String?>? transactionId,
      Value<String>? recordType,
      Value<String>? investmentDate,
      Value<int>? amount,
      Value<String?>? goalId,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return InvestmentRecordsTableCompanion(
      investmentRecordId: investmentRecordId ?? this.investmentRecordId,
      investmentId: investmentId ?? this.investmentId,
      transactionId: transactionId ?? this.transactionId,
      recordType: recordType ?? this.recordType,
      investmentDate: investmentDate ?? this.investmentDate,
      amount: amount ?? this.amount,
      goalId: goalId ?? this.goalId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (investmentRecordId.present) {
      map['investment_record_id'] = Variable<String>(investmentRecordId.value);
    }
    if (investmentId.present) {
      map['investment_id'] = Variable<String>(investmentId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (investmentDate.present) {
      map['investment_date'] = Variable<String>(investmentDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentRecordsTableCompanion(')
          ..write('investmentRecordId: $investmentRecordId, ')
          ..write('investmentId: $investmentId, ')
          ..write('transactionId: $transactionId, ')
          ..write('recordType: $recordType, ')
          ..write('investmentDate: $investmentDate, ')
          ..write('amount: $amount, ')
          ..write('goalId: $goalId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTableTable extends BudgetsTable
    with TableInfo<$BudgetsTableTable, BudgetsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _budgetIdMeta =
      const VerificationMeta('budgetId');
  @override
  late final GeneratedColumn<String> budgetId = GeneratedColumn<String>(
      'budget_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _subcategoryIdMeta =
      const VerificationMeta('subcategoryId');
  @override
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
      'subcategory_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _targetAmountMeta =
      const VerificationMeta('targetAmount');
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
      'target_amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _periodTypeMeta =
      const VerificationMeta('periodType');
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
      'period_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
      'is_active', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        budgetId,
        name,
        categoryId,
        subcategoryId,
        targetAmount,
        periodType,
        startDate,
        isActive,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('budget_id')) {
      context.handle(_budgetIdMeta,
          budgetId.isAcceptableOrUnknown(data['budget_id']!, _budgetIdMeta));
    } else if (isInserting) {
      context.missing(_budgetIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
          _subcategoryIdMeta,
          subcategoryId.isAcceptableOrUnknown(
              data['subcategory_id']!, _subcategoryIdMeta));
    }
    if (data.containsKey('target_amount')) {
      context.handle(
          _targetAmountMeta,
          targetAmount.isAcceptableOrUnknown(
              data['target_amount']!, _targetAmountMeta));
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
          _periodTypeMeta,
          periodType.isAcceptableOrUnknown(
              data['period_type']!, _periodTypeMeta));
    } else if (isInserting) {
      context.missing(_periodTypeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {budgetId};
  @override
  BudgetsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetsTableData(
      budgetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}budget_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      subcategoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subcategory_id']),
      targetAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_amount'])!,
      periodType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period_type'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_active'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BudgetsTableTable createAlias(String alias) {
    return $BudgetsTableTable(attachedDatabase, alias);
  }
}

class BudgetsTableData extends DataClass
    implements Insertable<BudgetsTableData> {
  final String budgetId;
  final String name;
  final String? categoryId;
  final String? subcategoryId;
  final int targetAmount;
  final String periodType;
  final String startDate;
  final int isActive;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const BudgetsTableData(
      {required this.budgetId,
      required this.name,
      this.categoryId,
      this.subcategoryId,
      required this.targetAmount,
      required this.periodType,
      required this.startDate,
      required this.isActive,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['budget_id'] = Variable<String>(budgetId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    map['target_amount'] = Variable<int>(targetAmount);
    map['period_type'] = Variable<String>(periodType);
    map['start_date'] = Variable<String>(startDate);
    map['is_active'] = Variable<int>(isActive);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  BudgetsTableCompanion toCompanion(bool nullToAbsent) {
    return BudgetsTableCompanion(
      budgetId: Value(budgetId),
      name: Value(name),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      targetAmount: Value(targetAmount),
      periodType: Value(periodType),
      startDate: Value(startDate),
      isActive: Value(isActive),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BudgetsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetsTableData(
      budgetId: serializer.fromJson<String>(json['budgetId']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      subcategoryId: serializer.fromJson<String?>(json['subcategoryId']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      periodType: serializer.fromJson<String>(json['periodType']),
      startDate: serializer.fromJson<String>(json['startDate']),
      isActive: serializer.fromJson<int>(json['isActive']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'budgetId': serializer.toJson<String>(budgetId),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String?>(categoryId),
      'subcategoryId': serializer.toJson<String?>(subcategoryId),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'periodType': serializer.toJson<String>(periodType),
      'startDate': serializer.toJson<String>(startDate),
      'isActive': serializer.toJson<int>(isActive),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  BudgetsTableData copyWith(
          {String? budgetId,
          String? name,
          Value<String?> categoryId = const Value.absent(),
          Value<String?> subcategoryId = const Value.absent(),
          int? targetAmount,
          String? periodType,
          String? startDate,
          int? isActive,
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      BudgetsTableData(
        budgetId: budgetId ?? this.budgetId,
        name: name ?? this.name,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        subcategoryId:
            subcategoryId.present ? subcategoryId.value : this.subcategoryId,
        targetAmount: targetAmount ?? this.targetAmount,
        periodType: periodType ?? this.periodType,
        startDate: startDate ?? this.startDate,
        isActive: isActive ?? this.isActive,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  BudgetsTableData copyWithCompanion(BudgetsTableCompanion data) {
    return BudgetsTableData(
      budgetId: data.budgetId.present ? data.budgetId.value : this.budgetId,
      name: data.name.present ? data.name.value : this.name,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      periodType:
          data.periodType.present ? data.periodType.value : this.periodType,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsTableData(')
          ..write('budgetId: $budgetId, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('isActive: $isActive, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      budgetId,
      name,
      categoryId,
      subcategoryId,
      targetAmount,
      periodType,
      startDate,
      isActive,
      notes,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetsTableData &&
          other.budgetId == this.budgetId &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.subcategoryId == this.subcategoryId &&
          other.targetAmount == this.targetAmount &&
          other.periodType == this.periodType &&
          other.startDate == this.startDate &&
          other.isActive == this.isActive &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BudgetsTableCompanion extends UpdateCompanion<BudgetsTableData> {
  final Value<String> budgetId;
  final Value<String> name;
  final Value<String?> categoryId;
  final Value<String?> subcategoryId;
  final Value<int> targetAmount;
  final Value<String> periodType;
  final Value<String> startDate;
  final Value<int> isActive;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const BudgetsTableCompanion({
    this.budgetId = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.periodType = const Value.absent(),
    this.startDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsTableCompanion.insert({
    required String budgetId,
    required String name,
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    required int targetAmount,
    required String periodType,
    required String startDate,
    this.isActive = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : budgetId = Value(budgetId),
        name = Value(name),
        targetAmount = Value(targetAmount),
        periodType = Value(periodType),
        startDate = Value(startDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BudgetsTableData> custom({
    Expression<String>? budgetId,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? subcategoryId,
    Expression<int>? targetAmount,
    Expression<String>? periodType,
    Expression<String>? startDate,
    Expression<int>? isActive,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (budgetId != null) 'budget_id': budgetId,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (periodType != null) 'period_type': periodType,
      if (startDate != null) 'start_date': startDate,
      if (isActive != null) 'is_active': isActive,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsTableCompanion copyWith(
      {Value<String>? budgetId,
      Value<String>? name,
      Value<String?>? categoryId,
      Value<String?>? subcategoryId,
      Value<int>? targetAmount,
      Value<String>? periodType,
      Value<String>? startDate,
      Value<int>? isActive,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return BudgetsTableCompanion(
      budgetId: budgetId ?? this.budgetId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      targetAmount: targetAmount ?? this.targetAmount,
      periodType: periodType ?? this.periodType,
      startDate: startDate ?? this.startDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (budgetId.present) {
      map['budget_id'] = Variable<String>(budgetId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsTableCompanion(')
          ..write('budgetId: $budgetId, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('isActive: $isActive, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroceryItemsTableTable extends GroceryItemsTable
    with TableInfo<$GroceryItemsTableTable, GroceryItemsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroceryItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groceryItemIdMeta =
      const VerificationMeta('groceryItemId');
  @override
  late final GeneratedColumn<String> groceryItemId = GeneratedColumn<String>(
      'grocery_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unitPriceMeta =
      const VerificationMeta('unitPrice');
  @override
  late final GeneratedColumn<int> unitPrice = GeneratedColumn<int>(
      'unit_price', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<String> purchaseDate = GeneratedColumn<String>(
      'purchase_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _expiryDateMeta =
      const VerificationMeta('expiryDate');
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
      'expiry_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        groceryItemId,
        name,
        category,
        quantity,
        unit,
        unitPrice,
        purchaseDate,
        expiryDate,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grocery_items';
  @override
  VerificationContext validateIntegrity(
      Insertable<GroceryItemsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('grocery_item_id')) {
      context.handle(
          _groceryItemIdMeta,
          groceryItemId.isAcceptableOrUnknown(
              data['grocery_item_id']!, _groceryItemIdMeta));
    } else if (isInserting) {
      context.missing(_groceryItemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(_unitPriceMeta,
          unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta));
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchase_date']!, _purchaseDateMeta));
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
          _expiryDateMeta,
          expiryDate.isAcceptableOrUnknown(
              data['expiry_date']!, _expiryDateMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groceryItemId};
  @override
  GroceryItemsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroceryItemsTableData(
      groceryItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}grocery_item_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category']),
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      unitPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_price']),
      purchaseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purchase_date']),
      expiryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expiry_date']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $GroceryItemsTableTable createAlias(String alias) {
    return $GroceryItemsTableTable(attachedDatabase, alias);
  }
}

class GroceryItemsTableData extends DataClass
    implements Insertable<GroceryItemsTableData> {
  final String groceryItemId;
  final String name;
  final String? category;
  final double quantity;
  final String unit;
  final int? unitPrice;
  final String? purchaseDate;
  final String? expiryDate;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const GroceryItemsTableData(
      {required this.groceryItemId,
      required this.name,
      this.category,
      required this.quantity,
      required this.unit,
      this.unitPrice,
      this.purchaseDate,
      this.expiryDate,
      this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['grocery_item_id'] = Variable<String>(groceryItemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['quantity'] = Variable<double>(quantity);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || unitPrice != null) {
      map['unit_price'] = Variable<int>(unitPrice);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<String>(purchaseDate);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  GroceryItemsTableCompanion toCompanion(bool nullToAbsent) {
    return GroceryItemsTableCompanion(
      groceryItemId: Value(groceryItemId),
      name: Value(name),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      quantity: Value(quantity),
      unit: Value(unit),
      unitPrice: unitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPrice),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory GroceryItemsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroceryItemsTableData(
      groceryItemId: serializer.fromJson<String>(json['groceryItemId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String?>(json['category']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      unitPrice: serializer.fromJson<int?>(json['unitPrice']),
      purchaseDate: serializer.fromJson<String?>(json['purchaseDate']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groceryItemId': serializer.toJson<String>(groceryItemId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String?>(category),
      'quantity': serializer.toJson<double>(quantity),
      'unit': serializer.toJson<String>(unit),
      'unitPrice': serializer.toJson<int?>(unitPrice),
      'purchaseDate': serializer.toJson<String?>(purchaseDate),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  GroceryItemsTableData copyWith(
          {String? groceryItemId,
          String? name,
          Value<String?> category = const Value.absent(),
          double? quantity,
          String? unit,
          Value<int?> unitPrice = const Value.absent(),
          Value<String?> purchaseDate = const Value.absent(),
          Value<String?> expiryDate = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      GroceryItemsTableData(
        groceryItemId: groceryItemId ?? this.groceryItemId,
        name: name ?? this.name,
        category: category.present ? category.value : this.category,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        unitPrice: unitPrice.present ? unitPrice.value : this.unitPrice,
        purchaseDate:
            purchaseDate.present ? purchaseDate.value : this.purchaseDate,
        expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  GroceryItemsTableData copyWithCompanion(GroceryItemsTableCompanion data) {
    return GroceryItemsTableData(
      groceryItemId: data.groceryItemId.present
          ? data.groceryItemId.value
          : this.groceryItemId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      expiryDate:
          data.expiryDate.present ? data.expiryDate.value : this.expiryDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroceryItemsTableData(')
          ..write('groceryItemId: $groceryItemId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groceryItemId, name, category, quantity, unit,
      unitPrice, purchaseDate, expiryDate, notes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroceryItemsTableData &&
          other.groceryItemId == this.groceryItemId &&
          other.name == this.name &&
          other.category == this.category &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.unitPrice == this.unitPrice &&
          other.purchaseDate == this.purchaseDate &&
          other.expiryDate == this.expiryDate &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GroceryItemsTableCompanion
    extends UpdateCompanion<GroceryItemsTableData> {
  final Value<String> groceryItemId;
  final Value<String> name;
  final Value<String?> category;
  final Value<double> quantity;
  final Value<String> unit;
  final Value<int?> unitPrice;
  final Value<String?> purchaseDate;
  final Value<String?> expiryDate;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const GroceryItemsTableCompanion({
    this.groceryItemId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroceryItemsTableCompanion.insert({
    required String groceryItemId,
    required String name,
    this.category = const Value.absent(),
    required double quantity,
    required String unit,
    this.unitPrice = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : groceryItemId = Value(groceryItemId),
        name = Value(name),
        quantity = Value(quantity),
        unit = Value(unit),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<GroceryItemsTableData> custom({
    Expression<String>? groceryItemId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<int>? unitPrice,
    Expression<String>? purchaseDate,
    Expression<String>? expiryDate,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groceryItemId != null) 'grocery_item_id': groceryItemId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroceryItemsTableCompanion copyWith(
      {Value<String>? groceryItemId,
      Value<String>? name,
      Value<String?>? category,
      Value<double>? quantity,
      Value<String>? unit,
      Value<int?>? unitPrice,
      Value<String?>? purchaseDate,
      Value<String?>? expiryDate,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return GroceryItemsTableCompanion(
      groceryItemId: groceryItemId ?? this.groceryItemId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groceryItemId.present) {
      map['grocery_item_id'] = Variable<String>(groceryItemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(unitPrice.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<String>(purchaseDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroceryItemsTableCompanion(')
          ..write('groceryItemId: $groceryItemId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BucketListItemsTableTable extends BucketListItemsTable
    with TableInfo<$BucketListItemsTableTable, BucketListItemsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BucketListItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bucketListItemIdMeta =
      const VerificationMeta('bucketListItemId');
  @override
  late final GeneratedColumn<String> bucketListItemId = GeneratedColumn<String>(
      'bucket_list_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bucketListIdMeta =
      const VerificationMeta('bucketListId');
  @override
  late final GeneratedColumn<String> bucketListId = GeneratedColumn<String>(
      'bucket_list_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES bucket_lists (bucket_list_id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _estimatedCostMeta =
      const VerificationMeta('estimatedCost');
  @override
  late final GeneratedColumn<int> estimatedCost = GeneratedColumn<int>(
      'estimated_cost', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isPurchasedMeta =
      const VerificationMeta('isPurchased');
  @override
  late final GeneratedColumn<int> isPurchased = GeneratedColumn<int>(
      'is_purchased', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (transaction_id)'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        bucketListItemId,
        bucketListId,
        name,
        estimatedCost,
        isPurchased,
        transactionId,
        notes,
        sortOrder,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bucket_list_items';
  @override
  VerificationContext validateIntegrity(
      Insertable<BucketListItemsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bucket_list_item_id')) {
      context.handle(
          _bucketListItemIdMeta,
          bucketListItemId.isAcceptableOrUnknown(
              data['bucket_list_item_id']!, _bucketListItemIdMeta));
    } else if (isInserting) {
      context.missing(_bucketListItemIdMeta);
    }
    if (data.containsKey('bucket_list_id')) {
      context.handle(
          _bucketListIdMeta,
          bucketListId.isAcceptableOrUnknown(
              data['bucket_list_id']!, _bucketListIdMeta));
    } else if (isInserting) {
      context.missing(_bucketListIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('estimated_cost')) {
      context.handle(
          _estimatedCostMeta,
          estimatedCost.isAcceptableOrUnknown(
              data['estimated_cost']!, _estimatedCostMeta));
    }
    if (data.containsKey('is_purchased')) {
      context.handle(
          _isPurchasedMeta,
          isPurchased.isAcceptableOrUnknown(
              data['is_purchased']!, _isPurchasedMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bucketListItemId};
  @override
  BucketListItemsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BucketListItemsTableData(
      bucketListItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}bucket_list_item_id'])!,
      bucketListId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket_list_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      estimatedCost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}estimated_cost'])!,
      isPurchased: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_purchased'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BucketListItemsTableTable createAlias(String alias) {
    return $BucketListItemsTableTable(attachedDatabase, alias);
  }
}

class BucketListItemsTableData extends DataClass
    implements Insertable<BucketListItemsTableData> {
  final String bucketListItemId;
  final String bucketListId;
  final String name;

  /// Rupiah. 0 means "not estimated yet" rather than "free".
  final int estimatedCost;
  final int isPurchased;

  /// The expense that fulfilled this item, once one has been recorded.
  final String? transactionId;
  final String? notes;
  final int sortOrder;
  final String createdAt;
  final String updatedAt;
  const BucketListItemsTableData(
      {required this.bucketListItemId,
      required this.bucketListId,
      required this.name,
      required this.estimatedCost,
      required this.isPurchased,
      this.transactionId,
      this.notes,
      required this.sortOrder,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bucket_list_item_id'] = Variable<String>(bucketListItemId);
    map['bucket_list_id'] = Variable<String>(bucketListId);
    map['name'] = Variable<String>(name);
    map['estimated_cost'] = Variable<int>(estimatedCost);
    map['is_purchased'] = Variable<int>(isPurchased);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  BucketListItemsTableCompanion toCompanion(bool nullToAbsent) {
    return BucketListItemsTableCompanion(
      bucketListItemId: Value(bucketListItemId),
      bucketListId: Value(bucketListId),
      name: Value(name),
      estimatedCost: Value(estimatedCost),
      isPurchased: Value(isPurchased),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BucketListItemsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BucketListItemsTableData(
      bucketListItemId: serializer.fromJson<String>(json['bucketListItemId']),
      bucketListId: serializer.fromJson<String>(json['bucketListId']),
      name: serializer.fromJson<String>(json['name']),
      estimatedCost: serializer.fromJson<int>(json['estimatedCost']),
      isPurchased: serializer.fromJson<int>(json['isPurchased']),
      transactionId: serializer.fromJson<String?>(json['transactionId']),
      notes: serializer.fromJson<String?>(json['notes']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bucketListItemId': serializer.toJson<String>(bucketListItemId),
      'bucketListId': serializer.toJson<String>(bucketListId),
      'name': serializer.toJson<String>(name),
      'estimatedCost': serializer.toJson<int>(estimatedCost),
      'isPurchased': serializer.toJson<int>(isPurchased),
      'transactionId': serializer.toJson<String?>(transactionId),
      'notes': serializer.toJson<String?>(notes),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  BucketListItemsTableData copyWith(
          {String? bucketListItemId,
          String? bucketListId,
          String? name,
          int? estimatedCost,
          int? isPurchased,
          Value<String?> transactionId = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          int? sortOrder,
          String? createdAt,
          String? updatedAt}) =>
      BucketListItemsTableData(
        bucketListItemId: bucketListItemId ?? this.bucketListItemId,
        bucketListId: bucketListId ?? this.bucketListId,
        name: name ?? this.name,
        estimatedCost: estimatedCost ?? this.estimatedCost,
        isPurchased: isPurchased ?? this.isPurchased,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        notes: notes.present ? notes.value : this.notes,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  BucketListItemsTableData copyWithCompanion(
      BucketListItemsTableCompanion data) {
    return BucketListItemsTableData(
      bucketListItemId: data.bucketListItemId.present
          ? data.bucketListItemId.value
          : this.bucketListItemId,
      bucketListId: data.bucketListId.present
          ? data.bucketListId.value
          : this.bucketListId,
      name: data.name.present ? data.name.value : this.name,
      estimatedCost: data.estimatedCost.present
          ? data.estimatedCost.value
          : this.estimatedCost,
      isPurchased:
          data.isPurchased.present ? data.isPurchased.value : this.isPurchased,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      notes: data.notes.present ? data.notes.value : this.notes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BucketListItemsTableData(')
          ..write('bucketListItemId: $bucketListItemId, ')
          ..write('bucketListId: $bucketListId, ')
          ..write('name: $name, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('isPurchased: $isPurchased, ')
          ..write('transactionId: $transactionId, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      bucketListItemId,
      bucketListId,
      name,
      estimatedCost,
      isPurchased,
      transactionId,
      notes,
      sortOrder,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BucketListItemsTableData &&
          other.bucketListItemId == this.bucketListItemId &&
          other.bucketListId == this.bucketListId &&
          other.name == this.name &&
          other.estimatedCost == this.estimatedCost &&
          other.isPurchased == this.isPurchased &&
          other.transactionId == this.transactionId &&
          other.notes == this.notes &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BucketListItemsTableCompanion
    extends UpdateCompanion<BucketListItemsTableData> {
  final Value<String> bucketListItemId;
  final Value<String> bucketListId;
  final Value<String> name;
  final Value<int> estimatedCost;
  final Value<int> isPurchased;
  final Value<String?> transactionId;
  final Value<String?> notes;
  final Value<int> sortOrder;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const BucketListItemsTableCompanion({
    this.bucketListItemId = const Value.absent(),
    this.bucketListId = const Value.absent(),
    this.name = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.isPurchased = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BucketListItemsTableCompanion.insert({
    required String bucketListItemId,
    required String bucketListId,
    required String name,
    this.estimatedCost = const Value.absent(),
    this.isPurchased = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : bucketListItemId = Value(bucketListItemId),
        bucketListId = Value(bucketListId),
        name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BucketListItemsTableData> custom({
    Expression<String>? bucketListItemId,
    Expression<String>? bucketListId,
    Expression<String>? name,
    Expression<int>? estimatedCost,
    Expression<int>? isPurchased,
    Expression<String>? transactionId,
    Expression<String>? notes,
    Expression<int>? sortOrder,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bucketListItemId != null) 'bucket_list_item_id': bucketListItemId,
      if (bucketListId != null) 'bucket_list_id': bucketListId,
      if (name != null) 'name': name,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
      if (isPurchased != null) 'is_purchased': isPurchased,
      if (transactionId != null) 'transaction_id': transactionId,
      if (notes != null) 'notes': notes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BucketListItemsTableCompanion copyWith(
      {Value<String>? bucketListItemId,
      Value<String>? bucketListId,
      Value<String>? name,
      Value<int>? estimatedCost,
      Value<int>? isPurchased,
      Value<String?>? transactionId,
      Value<String?>? notes,
      Value<int>? sortOrder,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return BucketListItemsTableCompanion(
      bucketListItemId: bucketListItemId ?? this.bucketListItemId,
      bucketListId: bucketListId ?? this.bucketListId,
      name: name ?? this.name,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      isPurchased: isPurchased ?? this.isPurchased,
      transactionId: transactionId ?? this.transactionId,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bucketListItemId.present) {
      map['bucket_list_item_id'] = Variable<String>(bucketListItemId.value);
    }
    if (bucketListId.present) {
      map['bucket_list_id'] = Variable<String>(bucketListId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (estimatedCost.present) {
      map['estimated_cost'] = Variable<int>(estimatedCost.value);
    }
    if (isPurchased.present) {
      map['is_purchased'] = Variable<int>(isPurchased.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BucketListItemsTableCompanion(')
          ..write('bucketListItemId: $bucketListItemId, ')
          ..write('bucketListId: $bucketListId, ')
          ..write('name: $name, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('isPurchased: $isPurchased, ')
          ..write('transactionId: $transactionId, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $PeriodConfigHistoryTableTable periodConfigHistoryTable =
      $PeriodConfigHistoryTableTable(this);
  late final $FinancialPeriodsTableTable financialPeriodsTable =
      $FinancialPeriodsTableTable(this);
  late final $CategoriesTableTable categoriesTable =
      $CategoriesTableTable(this);
  late final $SubcategoriesTableTable subcategoriesTable =
      $SubcategoriesTableTable(this);
  late final $GoalsTableTable goalsTable = $GoalsTableTable(this);
  late final $InvestmentsTableTable investmentsTable =
      $InvestmentsTableTable(this);
  late final $RecurringTransactionsTableTable recurringTransactionsTable =
      $RecurringTransactionsTableTable(this);
  late final $BucketListsTableTable bucketListsTable =
      $BucketListsTableTable(this);
  late final $TransactionsTableTable transactionsTable =
      $TransactionsTableTable(this);
  late final $InvestmentRecordsTableTable investmentRecordsTable =
      $InvestmentRecordsTableTable(this);
  late final $BudgetsTableTable budgetsTable = $BudgetsTableTable(this);
  late final $GroceryItemsTableTable groceryItemsTable =
      $GroceryItemsTableTable(this);
  late final $BucketListItemsTableTable bucketListItemsTable =
      $BucketListItemsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        settingsTable,
        periodConfigHistoryTable,
        financialPeriodsTable,
        categoriesTable,
        subcategoriesTable,
        goalsTable,
        investmentsTable,
        recurringTransactionsTable,
        bucketListsTable,
        transactionsTable,
        investmentRecordsTable,
        budgetsTable,
        groceryItemsTable,
        bucketListItemsTable
      ];
}

typedef $$SettingsTableTableCreateCompanionBuilder = SettingsTableCompanion
    Function({
  required String settingKey,
  required String settingValue,
  Value<int> rowid,
});
typedef $$SettingsTableTableUpdateCompanionBuilder = SettingsTableCompanion
    Function({
  Value<String> settingKey,
  Value<String> settingValue,
  Value<int> rowid,
});

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settingValue => $composableBuilder(
      column: $table.settingValue, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settingValue => $composableBuilder(
      column: $table.settingValue,
      builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => column);

  GeneratedColumn<String> get settingValue => $composableBuilder(
      column: $table.settingValue, builder: (column) => column);
}

class $$SettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTableTable,
    SettingsTableData,
    $$SettingsTableTableFilterComposer,
    $$SettingsTableTableOrderingComposer,
    $$SettingsTableTableAnnotationComposer,
    $$SettingsTableTableCreateCompanionBuilder,
    $$SettingsTableTableUpdateCompanionBuilder,
    (
      SettingsTableData,
      BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsTableData>
    ),
    SettingsTableData,
    PrefetchHooks Function()> {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> settingKey = const Value.absent(),
            Value<String> settingValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsTableCompanion(
            settingKey: settingKey,
            settingValue: settingValue,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String settingKey,
            required String settingValue,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsTableCompanion.insert(
            settingKey: settingKey,
            settingValue: settingValue,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTableTable,
    SettingsTableData,
    $$SettingsTableTableFilterComposer,
    $$SettingsTableTableOrderingComposer,
    $$SettingsTableTableAnnotationComposer,
    $$SettingsTableTableCreateCompanionBuilder,
    $$SettingsTableTableUpdateCompanionBuilder,
    (
      SettingsTableData,
      BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsTableData>
    ),
    SettingsTableData,
    PrefetchHooks Function()>;
typedef $$PeriodConfigHistoryTableTableCreateCompanionBuilder
    = PeriodConfigHistoryTableCompanion Function({
  Value<int> id,
  required int cutoffDay,
  required String effectiveFrom,
});
typedef $$PeriodConfigHistoryTableTableUpdateCompanionBuilder
    = PeriodConfigHistoryTableCompanion Function({
  Value<int> id,
  Value<int> cutoffDay,
  Value<String> effectiveFrom,
});

class $$PeriodConfigHistoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodConfigHistoryTableTable> {
  $$PeriodConfigHistoryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cutoffDay => $composableBuilder(
      column: $table.cutoffDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => ColumnFilters(column));
}

class $$PeriodConfigHistoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodConfigHistoryTableTable> {
  $$PeriodConfigHistoryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cutoffDay => $composableBuilder(
      column: $table.cutoffDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom,
      builder: (column) => ColumnOrderings(column));
}

class $$PeriodConfigHistoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodConfigHistoryTableTable> {
  $$PeriodConfigHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cutoffDay =>
      $composableBuilder(column: $table.cutoffDay, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => column);
}

class $$PeriodConfigHistoryTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PeriodConfigHistoryTableTable,
    PeriodConfigHistoryTableData,
    $$PeriodConfigHistoryTableTableFilterComposer,
    $$PeriodConfigHistoryTableTableOrderingComposer,
    $$PeriodConfigHistoryTableTableAnnotationComposer,
    $$PeriodConfigHistoryTableTableCreateCompanionBuilder,
    $$PeriodConfigHistoryTableTableUpdateCompanionBuilder,
    (
      PeriodConfigHistoryTableData,
      BaseReferences<_$AppDatabase, $PeriodConfigHistoryTableTable,
          PeriodConfigHistoryTableData>
    ),
    PeriodConfigHistoryTableData,
    PrefetchHooks Function()> {
  $$PeriodConfigHistoryTableTableTableManager(
      _$AppDatabase db, $PeriodConfigHistoryTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodConfigHistoryTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodConfigHistoryTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodConfigHistoryTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> cutoffDay = const Value.absent(),
            Value<String> effectiveFrom = const Value.absent(),
          }) =>
              PeriodConfigHistoryTableCompanion(
            id: id,
            cutoffDay: cutoffDay,
            effectiveFrom: effectiveFrom,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int cutoffDay,
            required String effectiveFrom,
          }) =>
              PeriodConfigHistoryTableCompanion.insert(
            id: id,
            cutoffDay: cutoffDay,
            effectiveFrom: effectiveFrom,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PeriodConfigHistoryTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $PeriodConfigHistoryTableTable,
        PeriodConfigHistoryTableData,
        $$PeriodConfigHistoryTableTableFilterComposer,
        $$PeriodConfigHistoryTableTableOrderingComposer,
        $$PeriodConfigHistoryTableTableAnnotationComposer,
        $$PeriodConfigHistoryTableTableCreateCompanionBuilder,
        $$PeriodConfigHistoryTableTableUpdateCompanionBuilder,
        (
          PeriodConfigHistoryTableData,
          BaseReferences<_$AppDatabase, $PeriodConfigHistoryTableTable,
              PeriodConfigHistoryTableData>
        ),
        PeriodConfigHistoryTableData,
        PrefetchHooks Function()>;
typedef $$FinancialPeriodsTableTableCreateCompanionBuilder
    = FinancialPeriodsTableCompanion Function({
  required String periodCode,
  required String startDate,
  required String endDate,
  required int financialYear,
  required int cutoffDay,
  Value<int> rowid,
});
typedef $$FinancialPeriodsTableTableUpdateCompanionBuilder
    = FinancialPeriodsTableCompanion Function({
  Value<String> periodCode,
  Value<String> startDate,
  Value<String> endDate,
  Value<int> financialYear,
  Value<int> cutoffDay,
  Value<int> rowid,
});

final class $$FinancialPeriodsTableTableReferences extends BaseReferences<
    _$AppDatabase, $FinancialPeriodsTableTable, FinancialPeriodsTableData> {
  $$FinancialPeriodsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTableTable,
      List<TransactionsTableData>> _transactionsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.transactionsTable,
          aliasName: $_aliasNameGenerator(db.financialPeriodsTable.periodCode,
              db.transactionsTable.periodCode));

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.periodCode.periodCode
                .sqlEquals($_itemColumn<String>('period_code')!));

    final cache =
        $_typedResult.readTableOrNull(_transactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$FinancialPeriodsTableTableFilterComposer
    extends Composer<_$AppDatabase, $FinancialPeriodsTableTable> {
  $$FinancialPeriodsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get periodCode => $composableBuilder(
      column: $table.periodCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cutoffDay => $composableBuilder(
      column: $table.cutoffDay, builder: (column) => ColumnFilters(column));

  Expression<bool> transactionsTableRefs(
      Expression<bool> Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.periodCode,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.periodCode,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$FinancialPeriodsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancialPeriodsTableTable> {
  $$FinancialPeriodsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get periodCode => $composableBuilder(
      column: $table.periodCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get financialYear => $composableBuilder(
      column: $table.financialYear,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cutoffDay => $composableBuilder(
      column: $table.cutoffDay, builder: (column) => ColumnOrderings(column));
}

class $$FinancialPeriodsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancialPeriodsTableTable> {
  $$FinancialPeriodsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get periodCode => $composableBuilder(
      column: $table.periodCode, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => column);

  GeneratedColumn<int> get cutoffDay =>
      $composableBuilder(column: $table.cutoffDay, builder: (column) => column);

  Expression<T> transactionsTableRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.periodCode,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.periodCode,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$FinancialPeriodsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FinancialPeriodsTableTable,
    FinancialPeriodsTableData,
    $$FinancialPeriodsTableTableFilterComposer,
    $$FinancialPeriodsTableTableOrderingComposer,
    $$FinancialPeriodsTableTableAnnotationComposer,
    $$FinancialPeriodsTableTableCreateCompanionBuilder,
    $$FinancialPeriodsTableTableUpdateCompanionBuilder,
    (FinancialPeriodsTableData, $$FinancialPeriodsTableTableReferences),
    FinancialPeriodsTableData,
    PrefetchHooks Function({bool transactionsTableRefs})> {
  $$FinancialPeriodsTableTableTableManager(
      _$AppDatabase db, $FinancialPeriodsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialPeriodsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialPeriodsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialPeriodsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> periodCode = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String> endDate = const Value.absent(),
            Value<int> financialYear = const Value.absent(),
            Value<int> cutoffDay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FinancialPeriodsTableCompanion(
            periodCode: periodCode,
            startDate: startDate,
            endDate: endDate,
            financialYear: financialYear,
            cutoffDay: cutoffDay,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String periodCode,
            required String startDate,
            required String endDate,
            required int financialYear,
            required int cutoffDay,
            Value<int> rowid = const Value.absent(),
          }) =>
              FinancialPeriodsTableCompanion.insert(
            periodCode: periodCode,
            startDate: startDate,
            endDate: endDate,
            financialYear: financialYear,
            cutoffDay: cutoffDay,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FinancialPeriodsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({transactionsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionsTableRefs) db.transactionsTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsTableRefs)
                    await $_getPrefetchedData<FinancialPeriodsTableData,
                            $FinancialPeriodsTableTable, TransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$FinancialPeriodsTableTableReferences
                            ._transactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$FinancialPeriodsTableTableReferences(
                                    db, table, p0)
                                .transactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.periodCode == item.periodCode),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$FinancialPeriodsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $FinancialPeriodsTableTable,
        FinancialPeriodsTableData,
        $$FinancialPeriodsTableTableFilterComposer,
        $$FinancialPeriodsTableTableOrderingComposer,
        $$FinancialPeriodsTableTableAnnotationComposer,
        $$FinancialPeriodsTableTableCreateCompanionBuilder,
        $$FinancialPeriodsTableTableUpdateCompanionBuilder,
        (FinancialPeriodsTableData, $$FinancialPeriodsTableTableReferences),
        FinancialPeriodsTableData,
        PrefetchHooks Function({bool transactionsTableRefs})>;
typedef $$CategoriesTableTableCreateCompanionBuilder = CategoriesTableCompanion
    Function({
  required String categoryId,
  required String name,
  required String type,
  Value<int> isActive,
  Value<String?> spendingBucket,
  Value<int> rowid,
});
typedef $$CategoriesTableTableUpdateCompanionBuilder = CategoriesTableCompanion
    Function({
  Value<String> categoryId,
  Value<String> name,
  Value<String> type,
  Value<int> isActive,
  Value<String?> spendingBucket,
  Value<int> rowid,
});

final class $$CategoriesTableTableReferences extends BaseReferences<
    _$AppDatabase, $CategoriesTableTable, CategoriesTableData> {
  $$CategoriesTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SubcategoriesTableTable,
      List<SubcategoriesTableData>> _subcategoriesTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.subcategoriesTable,
          aliasName: $_aliasNameGenerator(
              db.categoriesTable.categoryId, db.subcategoriesTable.categoryId));

  $$SubcategoriesTableTableProcessedTableManager get subcategoriesTableRefs {
    final manager =
        $$SubcategoriesTableTableTableManager($_db, $_db.subcategoriesTable)
            .filter((f) => f.categoryId.categoryId
                .sqlEquals($_itemColumn<String>('category_id')!));

    final cache =
        $_typedResult.readTableOrNull(_subcategoriesTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RecurringTransactionsTableTable,
          List<RecurringTransactionsTableData>>
      _recurringTransactionsTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.recurringTransactionsTable,
              aliasName: $_aliasNameGenerator(db.categoriesTable.categoryId,
                  db.recurringTransactionsTable.categoryId));

  $$RecurringTransactionsTableTableProcessedTableManager
      get recurringTransactionsTableRefs {
    final manager = $$RecurringTransactionsTableTableTableManager(
            $_db, $_db.recurringTransactionsTable)
        .filter((f) => f.categoryId.categoryId
            .sqlEquals($_itemColumn<String>('category_id')!));

    final cache = $_typedResult
        .readTableOrNull(_recurringTransactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TransactionsTableTable,
      List<TransactionsTableData>> _transactionsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.transactionsTable,
          aliasName: $_aliasNameGenerator(
              db.categoriesTable.categoryId, db.transactionsTable.categoryId));

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.categoryId.categoryId
                .sqlEquals($_itemColumn<String>('category_id')!));

    final cache =
        $_typedResult.readTableOrNull(_transactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnFilters(column));

  Expression<bool> subcategoriesTableRefs(
      Expression<bool> Function($$SubcategoriesTableTableFilterComposer f) f) {
    final $$SubcategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.subcategoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SubcategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.subcategoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> recurringTransactionsTableRefs(
      Expression<bool> Function(
              $$RecurringTransactionsTableTableFilterComposer f)
          f) {
    final $$RecurringTransactionsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.categoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> transactionsTableRefs(
      Expression<bool> Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket, builder: (column) => column);

  Expression<T> subcategoriesTableRefs<T extends Object>(
      Expression<T> Function($$SubcategoriesTableTableAnnotationComposer a) f) {
    final $$SubcategoriesTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.subcategoriesTable,
            getReferencedColumn: (t) => t.categoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SubcategoriesTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.subcategoriesTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> recurringTransactionsTableRefs<T extends Object>(
      Expression<T> Function(
              $$RecurringTransactionsTableTableAnnotationComposer a)
          f) {
    final $$RecurringTransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.categoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> transactionsTableRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.categoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CategoriesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriesTableTable,
    CategoriesTableData,
    $$CategoriesTableTableFilterComposer,
    $$CategoriesTableTableOrderingComposer,
    $$CategoriesTableTableAnnotationComposer,
    $$CategoriesTableTableCreateCompanionBuilder,
    $$CategoriesTableTableUpdateCompanionBuilder,
    (CategoriesTableData, $$CategoriesTableTableReferences),
    CategoriesTableData,
    PrefetchHooks Function(
        {bool subcategoriesTableRefs,
        bool recurringTransactionsTableRefs,
        bool transactionsTableRefs})> {
  $$CategoriesTableTableTableManager(
      _$AppDatabase db, $CategoriesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> categoryId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int> isActive = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesTableCompanion(
            categoryId: categoryId,
            name: name,
            type: type,
            isActive: isActive,
            spendingBucket: spendingBucket,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String categoryId,
            required String name,
            required String type,
            Value<int> isActive = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesTableCompanion.insert(
            categoryId: categoryId,
            name: name,
            type: type,
            isActive: isActive,
            spendingBucket: spendingBucket,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoriesTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {subcategoriesTableRefs = false,
              recurringTransactionsTableRefs = false,
              transactionsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (subcategoriesTableRefs) db.subcategoriesTable,
                if (recurringTransactionsTableRefs)
                  db.recurringTransactionsTable,
                if (transactionsTableRefs) db.transactionsTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (subcategoriesTableRefs)
                    await $_getPrefetchedData<CategoriesTableData,
                            $CategoriesTableTable, SubcategoriesTableData>(
                        currentTable: table,
                        referencedTable: $$CategoriesTableTableReferences
                            ._subcategoriesTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableTableReferences(db, table, p0)
                                .subcategoriesTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.categoryId),
                        typedResults: items),
                  if (recurringTransactionsTableRefs)
                    await $_getPrefetchedData<
                            CategoriesTableData,
                            $CategoriesTableTable,
                            RecurringTransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$CategoriesTableTableReferences
                            ._recurringTransactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableTableReferences(db, table, p0)
                                .recurringTransactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.categoryId),
                        typedResults: items),
                  if (transactionsTableRefs)
                    await $_getPrefetchedData<CategoriesTableData,
                            $CategoriesTableTable, TransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$CategoriesTableTableReferences
                            ._transactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableTableReferences(db, table, p0)
                                .transactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.categoryId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriesTableTable,
    CategoriesTableData,
    $$CategoriesTableTableFilterComposer,
    $$CategoriesTableTableOrderingComposer,
    $$CategoriesTableTableAnnotationComposer,
    $$CategoriesTableTableCreateCompanionBuilder,
    $$CategoriesTableTableUpdateCompanionBuilder,
    (CategoriesTableData, $$CategoriesTableTableReferences),
    CategoriesTableData,
    PrefetchHooks Function(
        {bool subcategoriesTableRefs,
        bool recurringTransactionsTableRefs,
        bool transactionsTableRefs})>;
typedef $$SubcategoriesTableTableCreateCompanionBuilder
    = SubcategoriesTableCompanion Function({
  required String subcategoryId,
  required String categoryId,
  required String name,
  Value<int> isActive,
  Value<String?> spendingBucket,
  Value<int> rowid,
});
typedef $$SubcategoriesTableTableUpdateCompanionBuilder
    = SubcategoriesTableCompanion Function({
  Value<String> subcategoryId,
  Value<String> categoryId,
  Value<String> name,
  Value<int> isActive,
  Value<String?> spendingBucket,
  Value<int> rowid,
});

final class $$SubcategoriesTableTableReferences extends BaseReferences<
    _$AppDatabase, $SubcategoriesTableTable, SubcategoriesTableData> {
  $$SubcategoriesTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoriesTable.createAlias($_aliasNameGenerator(
          db.subcategoriesTable.categoryId, db.categoriesTable.categoryId));

  $$CategoriesTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager =
        $$CategoriesTableTableTableManager($_db, $_db.categoriesTable)
            .filter((f) => f.categoryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$RecurringTransactionsTableTable,
          List<RecurringTransactionsTableData>>
      _recurringTransactionsTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.recurringTransactionsTable,
              aliasName: $_aliasNameGenerator(
                  db.subcategoriesTable.subcategoryId,
                  db.recurringTransactionsTable.subcategoryId));

  $$RecurringTransactionsTableTableProcessedTableManager
      get recurringTransactionsTableRefs {
    final manager = $$RecurringTransactionsTableTableTableManager(
            $_db, $_db.recurringTransactionsTable)
        .filter((f) => f.subcategoryId.subcategoryId
            .sqlEquals($_itemColumn<String>('subcategory_id')!));

    final cache = $_typedResult
        .readTableOrNull(_recurringTransactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TransactionsTableTable,
      List<TransactionsTableData>> _transactionsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.transactionsTable,
          aliasName: $_aliasNameGenerator(db.subcategoriesTable.subcategoryId,
              db.transactionsTable.subcategoryId));

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.subcategoryId.subcategoryId
                .sqlEquals($_itemColumn<String>('subcategory_id')!));

    final cache =
        $_typedResult.readTableOrNull(_transactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SubcategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $SubcategoriesTableTable> {
  $$SubcategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnFilters(column));

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> recurringTransactionsTableRefs(
      Expression<bool> Function(
              $$RecurringTransactionsTableTableFilterComposer f)
          f) {
    final $$RecurringTransactionsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.subcategoryId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.subcategoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> transactionsTableRefs(
      Expression<bool> Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subcategoryId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.subcategoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SubcategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SubcategoriesTableTable> {
  $$SubcategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnOrderings(column));

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableOrderingComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SubcategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubcategoriesTableTable> {
  $$SubcategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket, builder: (column) => column);

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableAnnotationComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> recurringTransactionsTableRefs<T extends Object>(
      Expression<T> Function(
              $$RecurringTransactionsTableTableAnnotationComposer a)
          f) {
    final $$RecurringTransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.subcategoryId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.subcategoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> transactionsTableRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.subcategoryId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.subcategoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$SubcategoriesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SubcategoriesTableTable,
    SubcategoriesTableData,
    $$SubcategoriesTableTableFilterComposer,
    $$SubcategoriesTableTableOrderingComposer,
    $$SubcategoriesTableTableAnnotationComposer,
    $$SubcategoriesTableTableCreateCompanionBuilder,
    $$SubcategoriesTableTableUpdateCompanionBuilder,
    (SubcategoriesTableData, $$SubcategoriesTableTableReferences),
    SubcategoriesTableData,
    PrefetchHooks Function(
        {bool categoryId,
        bool recurringTransactionsTableRefs,
        bool transactionsTableRefs})> {
  $$SubcategoriesTableTableTableManager(
      _$AppDatabase db, $SubcategoriesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubcategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubcategoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubcategoriesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> subcategoryId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> isActive = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SubcategoriesTableCompanion(
            subcategoryId: subcategoryId,
            categoryId: categoryId,
            name: name,
            isActive: isActive,
            spendingBucket: spendingBucket,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String subcategoryId,
            required String categoryId,
            required String name,
            Value<int> isActive = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SubcategoriesTableCompanion.insert(
            subcategoryId: subcategoryId,
            categoryId: categoryId,
            name: name,
            isActive: isActive,
            spendingBucket: spendingBucket,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SubcategoriesTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoryId = false,
              recurringTransactionsTableRefs = false,
              transactionsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recurringTransactionsTableRefs)
                  db.recurringTransactionsTable,
                if (transactionsTableRefs) db.transactionsTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable: $$SubcategoriesTableTableReferences
                        ._categoryIdTable(db),
                    referencedColumn: $$SubcategoriesTableTableReferences
                        ._categoryIdTable(db)
                        .categoryId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recurringTransactionsTableRefs)
                    await $_getPrefetchedData<
                            SubcategoriesTableData,
                            $SubcategoriesTableTable,
                            RecurringTransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$SubcategoriesTableTableReferences
                            ._recurringTransactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SubcategoriesTableTableReferences(db, table, p0)
                                .recurringTransactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.subcategoryId == item.subcategoryId),
                        typedResults: items),
                  if (transactionsTableRefs)
                    await $_getPrefetchedData<SubcategoriesTableData,
                            $SubcategoriesTableTable, TransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$SubcategoriesTableTableReferences
                            ._transactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SubcategoriesTableTableReferences(db, table, p0)
                                .transactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.subcategoryId == item.subcategoryId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SubcategoriesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SubcategoriesTableTable,
    SubcategoriesTableData,
    $$SubcategoriesTableTableFilterComposer,
    $$SubcategoriesTableTableOrderingComposer,
    $$SubcategoriesTableTableAnnotationComposer,
    $$SubcategoriesTableTableCreateCompanionBuilder,
    $$SubcategoriesTableTableUpdateCompanionBuilder,
    (SubcategoriesTableData, $$SubcategoriesTableTableReferences),
    SubcategoriesTableData,
    PrefetchHooks Function(
        {bool categoryId,
        bool recurringTransactionsTableRefs,
        bool transactionsTableRefs})>;
typedef $$GoalsTableTableCreateCompanionBuilder = GoalsTableCompanion Function({
  required String goalId,
  required String goalName,
  Value<String?> goalCategory,
  required int targetAmount,
  required String startDate,
  Value<String?> targetDate,
  Value<String> status,
  Value<String?> completedAt,
  Value<int> autoCompleteSuspended,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$GoalsTableTableUpdateCompanionBuilder = GoalsTableCompanion Function({
  Value<String> goalId,
  Value<String> goalName,
  Value<String?> goalCategory,
  Value<int> targetAmount,
  Value<String> startDate,
  Value<String?> targetDate,
  Value<String> status,
  Value<String?> completedAt,
  Value<int> autoCompleteSuspended,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$GoalsTableTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTableTable, GoalsTableData> {
  $$GoalsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurringTransactionsTableTable,
          List<RecurringTransactionsTableData>>
      _recurringTransactionsTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.recurringTransactionsTable,
              aliasName: $_aliasNameGenerator(
                  db.goalsTable.goalId, db.recurringTransactionsTable.goalId));

  $$RecurringTransactionsTableTableProcessedTableManager
      get recurringTransactionsTableRefs {
    final manager = $$RecurringTransactionsTableTableTableManager(
            $_db, $_db.recurringTransactionsTable)
        .filter(
            (f) => f.goalId.goalId.sqlEquals($_itemColumn<String>('goal_id')!));

    final cache = $_typedResult
        .readTableOrNull(_recurringTransactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BucketListsTableTable, List<BucketListsTableData>>
      _bucketListsTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.bucketListsTable,
              aliasName: $_aliasNameGenerator(
                  db.goalsTable.goalId, db.bucketListsTable.goalId));

  $$BucketListsTableTableProcessedTableManager get bucketListsTableRefs {
    final manager =
        $$BucketListsTableTableTableManager($_db, $_db.bucketListsTable).filter(
            (f) => f.goalId.goalId.sqlEquals($_itemColumn<String>('goal_id')!));

    final cache =
        $_typedResult.readTableOrNull(_bucketListsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InvestmentRecordsTableTable,
      List<InvestmentRecordsTableData>> _investmentRecordsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.investmentRecordsTable,
          aliasName: $_aliasNameGenerator(
              db.goalsTable.goalId, db.investmentRecordsTable.goalId));

  $$InvestmentRecordsTableTableProcessedTableManager
      get investmentRecordsTableRefs {
    final manager = $$InvestmentRecordsTableTableTableManager(
            $_db, $_db.investmentRecordsTable)
        .filter(
            (f) => f.goalId.goalId.sqlEquals($_itemColumn<String>('goal_id')!));

    final cache =
        $_typedResult.readTableOrNull(_investmentRecordsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$GoalsTableTableFilterComposer
    extends Composer<_$AppDatabase, $GoalsTableTable> {
  $$GoalsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalName => $composableBuilder(
      column: $table.goalName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalCategory => $composableBuilder(
      column: $table.goalCategory, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoCompleteSuspended => $composableBuilder(
      column: $table.autoCompleteSuspended,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> recurringTransactionsTableRefs(
      Expression<bool> Function(
              $$RecurringTransactionsTableTableFilterComposer f)
          f) {
    final $$RecurringTransactionsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.goalId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.goalId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> bucketListsTableRefs(
      Expression<bool> Function($$BucketListsTableTableFilterComposer f) f) {
    final $$BucketListsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableFilterComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> investmentRecordsTableRefs(
      Expression<bool> Function($$InvestmentRecordsTableTableFilterComposer f)
          f) {
    final $$InvestmentRecordsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.goalId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.goalId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$GoalsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTableTable> {
  $$GoalsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalName => $composableBuilder(
      column: $table.goalName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalCategory => $composableBuilder(
      column: $table.goalCategory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoCompleteSuspended => $composableBuilder(
      column: $table.autoCompleteSuspended,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$GoalsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTableTable> {
  $$GoalsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get goalName =>
      $composableBuilder(column: $table.goalName, builder: (column) => column);

  GeneratedColumn<String> get goalCategory => $composableBuilder(
      column: $table.goalCategory, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get autoCompleteSuspended => $composableBuilder(
      column: $table.autoCompleteSuspended, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> recurringTransactionsTableRefs<T extends Object>(
      Expression<T> Function(
              $$RecurringTransactionsTableTableAnnotationComposer a)
          f) {
    final $$RecurringTransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.goalId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.goalId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> bucketListsTableRefs<T extends Object>(
      Expression<T> Function($$BucketListsTableTableAnnotationComposer a) f) {
    final $$BucketListsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> investmentRecordsTableRefs<T extends Object>(
      Expression<T> Function($$InvestmentRecordsTableTableAnnotationComposer a)
          f) {
    final $$InvestmentRecordsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.goalId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.goalId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$GoalsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalsTableTable,
    GoalsTableData,
    $$GoalsTableTableFilterComposer,
    $$GoalsTableTableOrderingComposer,
    $$GoalsTableTableAnnotationComposer,
    $$GoalsTableTableCreateCompanionBuilder,
    $$GoalsTableTableUpdateCompanionBuilder,
    (GoalsTableData, $$GoalsTableTableReferences),
    GoalsTableData,
    PrefetchHooks Function(
        {bool recurringTransactionsTableRefs,
        bool bucketListsTableRefs,
        bool investmentRecordsTableRefs})> {
  $$GoalsTableTableTableManager(_$AppDatabase db, $GoalsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> goalId = const Value.absent(),
            Value<String> goalName = const Value.absent(),
            Value<String?> goalCategory = const Value.absent(),
            Value<int> targetAmount = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String?> targetDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> completedAt = const Value.absent(),
            Value<int> autoCompleteSuspended = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalsTableCompanion(
            goalId: goalId,
            goalName: goalName,
            goalCategory: goalCategory,
            targetAmount: targetAmount,
            startDate: startDate,
            targetDate: targetDate,
            status: status,
            completedAt: completedAt,
            autoCompleteSuspended: autoCompleteSuspended,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String goalId,
            required String goalName,
            Value<String?> goalCategory = const Value.absent(),
            required int targetAmount,
            required String startDate,
            Value<String?> targetDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> completedAt = const Value.absent(),
            Value<int> autoCompleteSuspended = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalsTableCompanion.insert(
            goalId: goalId,
            goalName: goalName,
            goalCategory: goalCategory,
            targetAmount: targetAmount,
            startDate: startDate,
            targetDate: targetDate,
            status: status,
            completedAt: completedAt,
            autoCompleteSuspended: autoCompleteSuspended,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$GoalsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {recurringTransactionsTableRefs = false,
              bucketListsTableRefs = false,
              investmentRecordsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recurringTransactionsTableRefs)
                  db.recurringTransactionsTable,
                if (bucketListsTableRefs) db.bucketListsTable,
                if (investmentRecordsTableRefs) db.investmentRecordsTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recurringTransactionsTableRefs)
                    await $_getPrefetchedData<GoalsTableData, $GoalsTableTable,
                            RecurringTransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$GoalsTableTableReferences
                            ._recurringTransactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GoalsTableTableReferences(db, table, p0)
                                .recurringTransactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.goalId == item.goalId),
                        typedResults: items),
                  if (bucketListsTableRefs)
                    await $_getPrefetchedData<GoalsTableData, $GoalsTableTable,
                            BucketListsTableData>(
                        currentTable: table,
                        referencedTable: $$GoalsTableTableReferences
                            ._bucketListsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GoalsTableTableReferences(db, table, p0)
                                .bucketListsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.goalId == item.goalId),
                        typedResults: items),
                  if (investmentRecordsTableRefs)
                    await $_getPrefetchedData<GoalsTableData, $GoalsTableTable,
                            InvestmentRecordsTableData>(
                        currentTable: table,
                        referencedTable: $$GoalsTableTableReferences
                            ._investmentRecordsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GoalsTableTableReferences(db, table, p0)
                                .investmentRecordsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.goalId == item.goalId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$GoalsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalsTableTable,
    GoalsTableData,
    $$GoalsTableTableFilterComposer,
    $$GoalsTableTableOrderingComposer,
    $$GoalsTableTableAnnotationComposer,
    $$GoalsTableTableCreateCompanionBuilder,
    $$GoalsTableTableUpdateCompanionBuilder,
    (GoalsTableData, $$GoalsTableTableReferences),
    GoalsTableData,
    PrefetchHooks Function(
        {bool recurringTransactionsTableRefs,
        bool bucketListsTableRefs,
        bool investmentRecordsTableRefs})>;
typedef $$InvestmentsTableTableCreateCompanionBuilder
    = InvestmentsTableCompanion Function({
  required String investmentId,
  required String investmentName,
  required String investmentType,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$InvestmentsTableTableUpdateCompanionBuilder
    = InvestmentsTableCompanion Function({
  Value<String> investmentId,
  Value<String> investmentName,
  Value<String> investmentType,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$InvestmentsTableTableReferences extends BaseReferences<
    _$AppDatabase, $InvestmentsTableTable, InvestmentsTableData> {
  $$InvestmentsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurringTransactionsTableTable,
          List<RecurringTransactionsTableData>>
      _recurringTransactionsTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.recurringTransactionsTable,
              aliasName: $_aliasNameGenerator(db.investmentsTable.investmentId,
                  db.recurringTransactionsTable.investmentId));

  $$RecurringTransactionsTableTableProcessedTableManager
      get recurringTransactionsTableRefs {
    final manager = $$RecurringTransactionsTableTableTableManager(
            $_db, $_db.recurringTransactionsTable)
        .filter((f) => f.investmentId.investmentId
            .sqlEquals($_itemColumn<String>('investment_id')!));

    final cache = $_typedResult
        .readTableOrNull(_recurringTransactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InvestmentRecordsTableTable,
      List<InvestmentRecordsTableData>> _investmentRecordsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.investmentRecordsTable,
          aliasName: $_aliasNameGenerator(db.investmentsTable.investmentId,
              db.investmentRecordsTable.investmentId));

  $$InvestmentRecordsTableTableProcessedTableManager
      get investmentRecordsTableRefs {
    final manager = $$InvestmentRecordsTableTableTableManager(
            $_db, $_db.investmentRecordsTable)
        .filter((f) => f.investmentId.investmentId
            .sqlEquals($_itemColumn<String>('investment_id')!));

    final cache =
        $_typedResult.readTableOrNull(_investmentRecordsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$InvestmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentsTableTable> {
  $$InvestmentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get investmentId => $composableBuilder(
      column: $table.investmentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get investmentName => $composableBuilder(
      column: $table.investmentName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get investmentType => $composableBuilder(
      column: $table.investmentType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> recurringTransactionsTableRefs(
      Expression<bool> Function(
              $$RecurringTransactionsTableTableFilterComposer f)
          f) {
    final $$RecurringTransactionsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.investmentId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.investmentId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> investmentRecordsTableRefs(
      Expression<bool> Function($$InvestmentRecordsTableTableFilterComposer f)
          f) {
    final $$InvestmentRecordsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.investmentId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.investmentId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$InvestmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentsTableTable> {
  $$InvestmentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get investmentId => $composableBuilder(
      column: $table.investmentId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get investmentName => $composableBuilder(
      column: $table.investmentName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get investmentType => $composableBuilder(
      column: $table.investmentType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$InvestmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentsTableTable> {
  $$InvestmentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get investmentId => $composableBuilder(
      column: $table.investmentId, builder: (column) => column);

  GeneratedColumn<String> get investmentName => $composableBuilder(
      column: $table.investmentName, builder: (column) => column);

  GeneratedColumn<String> get investmentType => $composableBuilder(
      column: $table.investmentType, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> recurringTransactionsTableRefs<T extends Object>(
      Expression<T> Function(
              $$RecurringTransactionsTableTableAnnotationComposer a)
          f) {
    final $$RecurringTransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.investmentId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.investmentId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> investmentRecordsTableRefs<T extends Object>(
      Expression<T> Function($$InvestmentRecordsTableTableAnnotationComposer a)
          f) {
    final $$InvestmentRecordsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.investmentId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.investmentId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$InvestmentsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvestmentsTableTable,
    InvestmentsTableData,
    $$InvestmentsTableTableFilterComposer,
    $$InvestmentsTableTableOrderingComposer,
    $$InvestmentsTableTableAnnotationComposer,
    $$InvestmentsTableTableCreateCompanionBuilder,
    $$InvestmentsTableTableUpdateCompanionBuilder,
    (InvestmentsTableData, $$InvestmentsTableTableReferences),
    InvestmentsTableData,
    PrefetchHooks Function(
        {bool recurringTransactionsTableRefs,
        bool investmentRecordsTableRefs})> {
  $$InvestmentsTableTableTableManager(
      _$AppDatabase db, $InvestmentsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> investmentId = const Value.absent(),
            Value<String> investmentName = const Value.absent(),
            Value<String> investmentType = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvestmentsTableCompanion(
            investmentId: investmentId,
            investmentName: investmentName,
            investmentType: investmentType,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String investmentId,
            required String investmentName,
            required String investmentType,
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvestmentsTableCompanion.insert(
            investmentId: investmentId,
            investmentName: investmentName,
            investmentType: investmentType,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$InvestmentsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {recurringTransactionsTableRefs = false,
              investmentRecordsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recurringTransactionsTableRefs)
                  db.recurringTransactionsTable,
                if (investmentRecordsTableRefs) db.investmentRecordsTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recurringTransactionsTableRefs)
                    await $_getPrefetchedData<
                            InvestmentsTableData,
                            $InvestmentsTableTable,
                            RecurringTransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$InvestmentsTableTableReferences
                            ._recurringTransactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InvestmentsTableTableReferences(db, table, p0)
                                .recurringTransactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.investmentId == item.investmentId),
                        typedResults: items),
                  if (investmentRecordsTableRefs)
                    await $_getPrefetchedData<InvestmentsTableData,
                            $InvestmentsTableTable, InvestmentRecordsTableData>(
                        currentTable: table,
                        referencedTable: $$InvestmentsTableTableReferences
                            ._investmentRecordsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InvestmentsTableTableReferences(db, table, p0)
                                .investmentRecordsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.investmentId == item.investmentId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$InvestmentsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InvestmentsTableTable,
    InvestmentsTableData,
    $$InvestmentsTableTableFilterComposer,
    $$InvestmentsTableTableOrderingComposer,
    $$InvestmentsTableTableAnnotationComposer,
    $$InvestmentsTableTableCreateCompanionBuilder,
    $$InvestmentsTableTableUpdateCompanionBuilder,
    (InvestmentsTableData, $$InvestmentsTableTableReferences),
    InvestmentsTableData,
    PrefetchHooks Function(
        {bool recurringTransactionsTableRefs,
        bool investmentRecordsTableRefs})>;
typedef $$RecurringTransactionsTableTableCreateCompanionBuilder
    = RecurringTransactionsTableCompanion Function({
  required String recurringId,
  required String description,
  required String type,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  Value<String?> investmentId,
  Value<String?> goalId,
  required int amount,
  required String frequency,
  required String startDate,
  Value<String?> endDate,
  required String nextRunDate,
  Value<int> isActive,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$RecurringTransactionsTableTableUpdateCompanionBuilder
    = RecurringTransactionsTableCompanion Function({
  Value<String> recurringId,
  Value<String> description,
  Value<String> type,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  Value<String?> investmentId,
  Value<String?> goalId,
  Value<int> amount,
  Value<String> frequency,
  Value<String> startDate,
  Value<String?> endDate,
  Value<String> nextRunDate,
  Value<int> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$RecurringTransactionsTableTableReferences extends BaseReferences<
    _$AppDatabase,
    $RecurringTransactionsTableTable,
    RecurringTransactionsTableData> {
  $$RecurringTransactionsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoriesTable.createAlias($_aliasNameGenerator(
          db.recurringTransactionsTable.categoryId,
          db.categoriesTable.categoryId));

  $$CategoriesTableTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager =
        $$CategoriesTableTableTableManager($_db, $_db.categoriesTable)
            .filter((f) => f.categoryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SubcategoriesTableTable _subcategoryIdTable(_$AppDatabase db) =>
      db.subcategoriesTable.createAlias($_aliasNameGenerator(
          db.recurringTransactionsTable.subcategoryId,
          db.subcategoriesTable.subcategoryId));

  $$SubcategoriesTableTableProcessedTableManager? get subcategoryId {
    final $_column = $_itemColumn<String>('subcategory_id');
    if ($_column == null) return null;
    final manager =
        $$SubcategoriesTableTableTableManager($_db, $_db.subcategoriesTable)
            .filter((f) => f.subcategoryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subcategoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $InvestmentsTableTable _investmentIdTable(_$AppDatabase db) =>
      db.investmentsTable.createAlias($_aliasNameGenerator(
          db.recurringTransactionsTable.investmentId,
          db.investmentsTable.investmentId));

  $$InvestmentsTableTableProcessedTableManager? get investmentId {
    final $_column = $_itemColumn<String>('investment_id');
    if ($_column == null) return null;
    final manager =
        $$InvestmentsTableTableTableManager($_db, $_db.investmentsTable)
            .filter((f) => f.investmentId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $GoalsTableTable _goalIdTable(_$AppDatabase db) =>
      db.goalsTable.createAlias($_aliasNameGenerator(
          db.recurringTransactionsTable.goalId, db.goalsTable.goalId));

  $$GoalsTableTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<String>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableTableManager($_db, $_db.goalsTable)
        .filter((f) => f.goalId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$TransactionsTableTable,
      List<TransactionsTableData>> _transactionsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.transactionsTable,
          aliasName: $_aliasNameGenerator(
              db.recurringTransactionsTable.recurringId,
              db.transactionsTable.recurringId));

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.recurringId.recurringId
                .sqlEquals($_itemColumn<String>('recurring_id')!));

    final cache =
        $_typedResult.readTableOrNull(_transactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RecurringTransactionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTableTable> {
  $$RecurringTransactionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextRunDate => $composableBuilder(
      column: $table.nextRunDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableFilterComposer get subcategoryId {
    final $$SubcategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subcategoryId,
        referencedTable: $db.subcategoriesTable,
        getReferencedColumn: (t) => t.subcategoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SubcategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.subcategoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$InvestmentsTableTableFilterComposer get investmentId {
    final $$InvestmentsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableFilterComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GoalsTableTableFilterComposer get goalId {
    final $$GoalsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableFilterComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> transactionsTableRefs(
      Expression<bool> Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recurringId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.recurringId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RecurringTransactionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTableTable> {
  $$RecurringTransactionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextRunDate => $composableBuilder(
      column: $table.nextRunDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableOrderingComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableOrderingComposer get subcategoryId {
    final $$SubcategoriesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subcategoryId,
        referencedTable: $db.subcategoriesTable,
        getReferencedColumn: (t) => t.subcategoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SubcategoriesTableTableOrderingComposer(
              $db: $db,
              $table: $db.subcategoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$InvestmentsTableTableOrderingComposer get investmentId {
    final $$InvestmentsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableOrderingComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GoalsTableTableOrderingComposer get goalId {
    final $$GoalsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableOrderingComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RecurringTransactionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTableTable> {
  $$RecurringTransactionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get nextRunDate => $composableBuilder(
      column: $table.nextRunDate, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableAnnotationComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableAnnotationComposer get subcategoryId {
    final $$SubcategoriesTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.subcategoryId,
            referencedTable: $db.subcategoriesTable,
            getReferencedColumn: (t) => t.subcategoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SubcategoriesTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.subcategoriesTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$InvestmentsTableTableAnnotationComposer get investmentId {
    final $$InvestmentsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GoalsTableTableAnnotationComposer get goalId {
    final $$GoalsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> transactionsTableRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.recurringId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.recurringId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$RecurringTransactionsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecurringTransactionsTableTable,
    RecurringTransactionsTableData,
    $$RecurringTransactionsTableTableFilterComposer,
    $$RecurringTransactionsTableTableOrderingComposer,
    $$RecurringTransactionsTableTableAnnotationComposer,
    $$RecurringTransactionsTableTableCreateCompanionBuilder,
    $$RecurringTransactionsTableTableUpdateCompanionBuilder,
    (
      RecurringTransactionsTableData,
      $$RecurringTransactionsTableTableReferences
    ),
    RecurringTransactionsTableData,
    PrefetchHooks Function(
        {bool categoryId,
        bool subcategoryId,
        bool investmentId,
        bool goalId,
        bool transactionsTableRefs})> {
  $$RecurringTransactionsTableTableTableManager(
      _$AppDatabase db, $RecurringTransactionsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTransactionsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringTransactionsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> recurringId = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            Value<String?> investmentId = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String?> endDate = const Value.absent(),
            Value<String> nextRunDate = const Value.absent(),
            Value<int> isActive = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringTransactionsTableCompanion(
            recurringId: recurringId,
            description: description,
            type: type,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            investmentId: investmentId,
            goalId: goalId,
            amount: amount,
            frequency: frequency,
            startDate: startDate,
            endDate: endDate,
            nextRunDate: nextRunDate,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String recurringId,
            required String description,
            required String type,
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            Value<String?> investmentId = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            required int amount,
            required String frequency,
            required String startDate,
            Value<String?> endDate = const Value.absent(),
            required String nextRunDate,
            Value<int> isActive = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringTransactionsTableCompanion.insert(
            recurringId: recurringId,
            description: description,
            type: type,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            investmentId: investmentId,
            goalId: goalId,
            amount: amount,
            frequency: frequency,
            startDate: startDate,
            endDate: endDate,
            nextRunDate: nextRunDate,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RecurringTransactionsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoryId = false,
              subcategoryId = false,
              investmentId = false,
              goalId = false,
              transactionsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionsTableRefs) db.transactionsTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable: $$RecurringTransactionsTableTableReferences
                        ._categoryIdTable(db),
                    referencedColumn:
                        $$RecurringTransactionsTableTableReferences
                            ._categoryIdTable(db)
                            .categoryId,
                  ) as T;
                }
                if (subcategoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.subcategoryId,
                    referencedTable: $$RecurringTransactionsTableTableReferences
                        ._subcategoryIdTable(db),
                    referencedColumn:
                        $$RecurringTransactionsTableTableReferences
                            ._subcategoryIdTable(db)
                            .subcategoryId,
                  ) as T;
                }
                if (investmentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.investmentId,
                    referencedTable: $$RecurringTransactionsTableTableReferences
                        ._investmentIdTable(db),
                    referencedColumn:
                        $$RecurringTransactionsTableTableReferences
                            ._investmentIdTable(db)
                            .investmentId,
                  ) as T;
                }
                if (goalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.goalId,
                    referencedTable: $$RecurringTransactionsTableTableReferences
                        ._goalIdTable(db),
                    referencedColumn:
                        $$RecurringTransactionsTableTableReferences
                            ._goalIdTable(db)
                            .goalId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsTableRefs)
                    await $_getPrefetchedData<
                            RecurringTransactionsTableData,
                            $RecurringTransactionsTableTable,
                            TransactionsTableData>(
                        currentTable: table,
                        referencedTable:
                            $$RecurringTransactionsTableTableReferences
                                ._transactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RecurringTransactionsTableTableReferences(
                                    db, table, p0)
                                .transactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.recurringId == item.recurringId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RecurringTransactionsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $RecurringTransactionsTableTable,
        RecurringTransactionsTableData,
        $$RecurringTransactionsTableTableFilterComposer,
        $$RecurringTransactionsTableTableOrderingComposer,
        $$RecurringTransactionsTableTableAnnotationComposer,
        $$RecurringTransactionsTableTableCreateCompanionBuilder,
        $$RecurringTransactionsTableTableUpdateCompanionBuilder,
        (
          RecurringTransactionsTableData,
          $$RecurringTransactionsTableTableReferences
        ),
        RecurringTransactionsTableData,
        PrefetchHooks Function(
            {bool categoryId,
            bool subcategoryId,
            bool investmentId,
            bool goalId,
            bool transactionsTableRefs})>;
typedef $$BucketListsTableTableCreateCompanionBuilder
    = BucketListsTableCompanion Function({
  required String bucketListId,
  required String name,
  Value<String?> bucketType,
  Value<String?> targetDate,
  Value<int?> budgetAmount,
  Value<String?> goalId,
  Value<String> status,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$BucketListsTableTableUpdateCompanionBuilder
    = BucketListsTableCompanion Function({
  Value<String> bucketListId,
  Value<String> name,
  Value<String?> bucketType,
  Value<String?> targetDate,
  Value<int?> budgetAmount,
  Value<String?> goalId,
  Value<String> status,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$BucketListsTableTableReferences extends BaseReferences<
    _$AppDatabase, $BucketListsTableTable, BucketListsTableData> {
  $$BucketListsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTableTable _goalIdTable(_$AppDatabase db) =>
      db.goalsTable.createAlias($_aliasNameGenerator(
          db.bucketListsTable.goalId, db.goalsTable.goalId));

  $$GoalsTableTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<String>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableTableManager($_db, $_db.goalsTable)
        .filter((f) => f.goalId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$TransactionsTableTable,
      List<TransactionsTableData>> _transactionsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.transactionsTable,
          aliasName: $_aliasNameGenerator(db.bucketListsTable.bucketListId,
              db.transactionsTable.bucketListId));

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.bucketListId.bucketListId
                .sqlEquals($_itemColumn<String>('bucket_list_id')!));

    final cache =
        $_typedResult.readTableOrNull(_transactionsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BucketListItemsTableTable,
      List<BucketListItemsTableData>> _bucketListItemsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.bucketListItemsTable,
          aliasName: $_aliasNameGenerator(db.bucketListsTable.bucketListId,
              db.bucketListItemsTable.bucketListId));

  $$BucketListItemsTableTableProcessedTableManager
      get bucketListItemsTableRefs {
    final manager =
        $$BucketListItemsTableTableTableManager($_db, $_db.bucketListItemsTable)
            .filter((f) => f.bucketListId.bucketListId
                .sqlEquals($_itemColumn<String>('bucket_list_id')!));

    final cache =
        $_typedResult.readTableOrNull(_bucketListItemsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BucketListsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BucketListsTableTable> {
  $$BucketListsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bucketListId => $composableBuilder(
      column: $table.bucketListId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bucketType => $composableBuilder(
      column: $table.bucketType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get budgetAmount => $composableBuilder(
      column: $table.budgetAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$GoalsTableTableFilterComposer get goalId {
    final $$GoalsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableFilterComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> transactionsTableRefs(
      Expression<bool> Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bucketListItemsTableRefs(
      Expression<bool> Function($$BucketListItemsTableTableFilterComposer f)
          f) {
    final $$BucketListItemsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListItemsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListItemsTableTableFilterComposer(
              $db: $db,
              $table: $db.bucketListItemsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BucketListsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BucketListsTableTable> {
  $$BucketListsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bucketListId => $composableBuilder(
      column: $table.bucketListId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bucketType => $composableBuilder(
      column: $table.bucketType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get budgetAmount => $composableBuilder(
      column: $table.budgetAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$GoalsTableTableOrderingComposer get goalId {
    final $$GoalsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableOrderingComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BucketListsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BucketListsTableTable> {
  $$BucketListsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bucketListId => $composableBuilder(
      column: $table.bucketListId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get bucketType => $composableBuilder(
      column: $table.bucketType, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<int> get budgetAmount => $composableBuilder(
      column: $table.budgetAmount, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GoalsTableTableAnnotationComposer get goalId {
    final $$GoalsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> transactionsTableRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.bucketListId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.bucketListId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> bucketListItemsTableRefs<T extends Object>(
      Expression<T> Function($$BucketListItemsTableTableAnnotationComposer a)
          f) {
    final $$BucketListItemsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.bucketListId,
            referencedTable: $db.bucketListItemsTable,
            getReferencedColumn: (t) => t.bucketListId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BucketListItemsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.bucketListItemsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$BucketListsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BucketListsTableTable,
    BucketListsTableData,
    $$BucketListsTableTableFilterComposer,
    $$BucketListsTableTableOrderingComposer,
    $$BucketListsTableTableAnnotationComposer,
    $$BucketListsTableTableCreateCompanionBuilder,
    $$BucketListsTableTableUpdateCompanionBuilder,
    (BucketListsTableData, $$BucketListsTableTableReferences),
    BucketListsTableData,
    PrefetchHooks Function(
        {bool goalId,
        bool transactionsTableRefs,
        bool bucketListItemsTableRefs})> {
  $$BucketListsTableTableTableManager(
      _$AppDatabase db, $BucketListsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BucketListsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BucketListsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BucketListsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> bucketListId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> bucketType = const Value.absent(),
            Value<String?> targetDate = const Value.absent(),
            Value<int?> budgetAmount = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BucketListsTableCompanion(
            bucketListId: bucketListId,
            name: name,
            bucketType: bucketType,
            targetDate: targetDate,
            budgetAmount: budgetAmount,
            goalId: goalId,
            status: status,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String bucketListId,
            required String name,
            Value<String?> bucketType = const Value.absent(),
            Value<String?> targetDate = const Value.absent(),
            Value<int?> budgetAmount = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BucketListsTableCompanion.insert(
            bucketListId: bucketListId,
            name: name,
            bucketType: bucketType,
            targetDate: targetDate,
            budgetAmount: budgetAmount,
            goalId: goalId,
            status: status,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$BucketListsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {goalId = false,
              transactionsTableRefs = false,
              bucketListItemsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionsTableRefs) db.transactionsTable,
                if (bucketListItemsTableRefs) db.bucketListItemsTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (goalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.goalId,
                    referencedTable:
                        $$BucketListsTableTableReferences._goalIdTable(db),
                    referencedColumn: $$BucketListsTableTableReferences
                        ._goalIdTable(db)
                        .goalId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsTableRefs)
                    await $_getPrefetchedData<BucketListsTableData,
                            $BucketListsTableTable, TransactionsTableData>(
                        currentTable: table,
                        referencedTable: $$BucketListsTableTableReferences
                            ._transactionsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BucketListsTableTableReferences(db, table, p0)
                                .transactionsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.bucketListId == item.bucketListId),
                        typedResults: items),
                  if (bucketListItemsTableRefs)
                    await $_getPrefetchedData<BucketListsTableData,
                            $BucketListsTableTable, BucketListItemsTableData>(
                        currentTable: table,
                        referencedTable: $$BucketListsTableTableReferences
                            ._bucketListItemsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BucketListsTableTableReferences(db, table, p0)
                                .bucketListItemsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.bucketListId == item.bucketListId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BucketListsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BucketListsTableTable,
    BucketListsTableData,
    $$BucketListsTableTableFilterComposer,
    $$BucketListsTableTableOrderingComposer,
    $$BucketListsTableTableAnnotationComposer,
    $$BucketListsTableTableCreateCompanionBuilder,
    $$BucketListsTableTableUpdateCompanionBuilder,
    (BucketListsTableData, $$BucketListsTableTableReferences),
    BucketListsTableData,
    PrefetchHooks Function(
        {bool goalId,
        bool transactionsTableRefs,
        bool bucketListItemsTableRefs})>;
typedef $$TransactionsTableTableCreateCompanionBuilder
    = TransactionsTableCompanion Function({
  required String transactionId,
  required String transactionDate,
  required String type,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  Value<String?> description,
  required int amount,
  required String periodCode,
  Value<String?> recurringId,
  Value<String?> bucketListId,
  Value<String?> spendingBucket,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$TransactionsTableTableUpdateCompanionBuilder
    = TransactionsTableCompanion Function({
  Value<String> transactionId,
  Value<String> transactionDate,
  Value<String> type,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  Value<String?> description,
  Value<int> amount,
  Value<String> periodCode,
  Value<String?> recurringId,
  Value<String?> bucketListId,
  Value<String?> spendingBucket,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$TransactionsTableTableReferences extends BaseReferences<
    _$AppDatabase, $TransactionsTableTable, TransactionsTableData> {
  $$TransactionsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoriesTable.createAlias($_aliasNameGenerator(
          db.transactionsTable.categoryId, db.categoriesTable.categoryId));

  $$CategoriesTableTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager =
        $$CategoriesTableTableTableManager($_db, $_db.categoriesTable)
            .filter((f) => f.categoryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SubcategoriesTableTable _subcategoryIdTable(_$AppDatabase db) =>
      db.subcategoriesTable.createAlias($_aliasNameGenerator(
          db.transactionsTable.subcategoryId,
          db.subcategoriesTable.subcategoryId));

  $$SubcategoriesTableTableProcessedTableManager? get subcategoryId {
    final $_column = $_itemColumn<String>('subcategory_id');
    if ($_column == null) return null;
    final manager =
        $$SubcategoriesTableTableTableManager($_db, $_db.subcategoriesTable)
            .filter((f) => f.subcategoryId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subcategoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $FinancialPeriodsTableTable _periodCodeTable(_$AppDatabase db) =>
      db.financialPeriodsTable.createAlias($_aliasNameGenerator(
          db.transactionsTable.periodCode,
          db.financialPeriodsTable.periodCode));

  $$FinancialPeriodsTableTableProcessedTableManager get periodCode {
    final $_column = $_itemColumn<String>('period_code')!;

    final manager = $$FinancialPeriodsTableTableTableManager(
            $_db, $_db.financialPeriodsTable)
        .filter((f) => f.periodCode.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $RecurringTransactionsTableTable _recurringIdTable(_$AppDatabase db) =>
      db.recurringTransactionsTable.createAlias($_aliasNameGenerator(
          db.transactionsTable.recurringId,
          db.recurringTransactionsTable.recurringId));

  $$RecurringTransactionsTableTableProcessedTableManager? get recurringId {
    final $_column = $_itemColumn<String>('recurring_id');
    if ($_column == null) return null;
    final manager = $$RecurringTransactionsTableTableTableManager(
            $_db, $_db.recurringTransactionsTable)
        .filter((f) => f.recurringId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurringIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $BucketListsTableTable _bucketListIdTable(_$AppDatabase db) =>
      db.bucketListsTable.createAlias($_aliasNameGenerator(
          db.transactionsTable.bucketListId, db.bucketListsTable.bucketListId));

  $$BucketListsTableTableProcessedTableManager? get bucketListId {
    final $_column = $_itemColumn<String>('bucket_list_id');
    if ($_column == null) return null;
    final manager =
        $$BucketListsTableTableTableManager($_db, $_db.bucketListsTable)
            .filter((f) => f.bucketListId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bucketListIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$InvestmentRecordsTableTable,
      List<InvestmentRecordsTableData>> _investmentRecordsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.investmentRecordsTable,
          aliasName: $_aliasNameGenerator(db.transactionsTable.transactionId,
              db.investmentRecordsTable.transactionId));

  $$InvestmentRecordsTableTableProcessedTableManager
      get investmentRecordsTableRefs {
    final manager = $$InvestmentRecordsTableTableTableManager(
            $_db, $_db.investmentRecordsTable)
        .filter((f) => f.transactionId.transactionId
            .sqlEquals($_itemColumn<String>('transaction_id')!));

    final cache =
        $_typedResult.readTableOrNull(_investmentRecordsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BucketListItemsTableTable,
      List<BucketListItemsTableData>> _bucketListItemsTableRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.bucketListItemsTable,
          aliasName: $_aliasNameGenerator(db.transactionsTable.transactionId,
              db.bucketListItemsTable.transactionId));

  $$BucketListItemsTableTableProcessedTableManager
      get bucketListItemsTableRefs {
    final manager =
        $$BucketListItemsTableTableTableManager($_db, $_db.bucketListItemsTable)
            .filter((f) => f.transactionId.transactionId
                .sqlEquals($_itemColumn<String>('transaction_id')!));

    final cache =
        $_typedResult.readTableOrNull(_bucketListItemsTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TransactionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionDate => $composableBuilder(
      column: $table.transactionDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableFilterComposer get subcategoryId {
    final $$SubcategoriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subcategoryId,
        referencedTable: $db.subcategoriesTable,
        getReferencedColumn: (t) => t.subcategoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SubcategoriesTableTableFilterComposer(
              $db: $db,
              $table: $db.subcategoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$FinancialPeriodsTableTableFilterComposer get periodCode {
    final $$FinancialPeriodsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.periodCode,
            referencedTable: $db.financialPeriodsTable,
            getReferencedColumn: (t) => t.periodCode,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$FinancialPeriodsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.financialPeriodsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$RecurringTransactionsTableTableFilterComposer get recurringId {
    final $$RecurringTransactionsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.recurringId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.recurringId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BucketListsTableTableFilterComposer get bucketListId {
    final $$BucketListsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableFilterComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> investmentRecordsTableRefs(
      Expression<bool> Function($$InvestmentRecordsTableTableFilterComposer f)
          f) {
    final $$InvestmentRecordsTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.transactionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableFilterComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> bucketListItemsTableRefs(
      Expression<bool> Function($$BucketListItemsTableTableFilterComposer f)
          f) {
    final $$BucketListItemsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.bucketListItemsTable,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListItemsTableTableFilterComposer(
              $db: $db,
              $table: $db.bucketListItemsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TransactionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionDate => $composableBuilder(
      column: $table.transactionDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableOrderingComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableOrderingComposer get subcategoryId {
    final $$SubcategoriesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.subcategoryId,
        referencedTable: $db.subcategoriesTable,
        getReferencedColumn: (t) => t.subcategoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SubcategoriesTableTableOrderingComposer(
              $db: $db,
              $table: $db.subcategoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$FinancialPeriodsTableTableOrderingComposer get periodCode {
    final $$FinancialPeriodsTableTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.periodCode,
            referencedTable: $db.financialPeriodsTable,
            getReferencedColumn: (t) => t.periodCode,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$FinancialPeriodsTableTableOrderingComposer(
                  $db: $db,
                  $table: $db.financialPeriodsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$RecurringTransactionsTableTableOrderingComposer get recurringId {
    final $$RecurringTransactionsTableTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.recurringId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.recurringId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableOrderingComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BucketListsTableTableOrderingComposer get bucketListId {
    final $$BucketListsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableOrderingComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get transactionDate => $composableBuilder(
      column: $table.transactionDate, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get spendingBucket => $composableBuilder(
      column: $table.spendingBucket, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categoriesTable,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableTableAnnotationComposer(
              $db: $db,
              $table: $db.categoriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SubcategoriesTableTableAnnotationComposer get subcategoryId {
    final $$SubcategoriesTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.subcategoryId,
            referencedTable: $db.subcategoriesTable,
            getReferencedColumn: (t) => t.subcategoryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$SubcategoriesTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.subcategoriesTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$FinancialPeriodsTableTableAnnotationComposer get periodCode {
    final $$FinancialPeriodsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.periodCode,
            referencedTable: $db.financialPeriodsTable,
            getReferencedColumn: (t) => t.periodCode,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$FinancialPeriodsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.financialPeriodsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$RecurringTransactionsTableTableAnnotationComposer get recurringId {
    final $$RecurringTransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.recurringId,
            referencedTable: $db.recurringTransactionsTable,
            getReferencedColumn: (t) => t.recurringId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$RecurringTransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.recurringTransactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BucketListsTableTableAnnotationComposer get bucketListId {
    final $$BucketListsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> investmentRecordsTableRefs<T extends Object>(
      Expression<T> Function($$InvestmentRecordsTableTableAnnotationComposer a)
          f) {
    final $$InvestmentRecordsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionId,
            referencedTable: $db.investmentRecordsTable,
            getReferencedColumn: (t) => t.transactionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InvestmentRecordsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.investmentRecordsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> bucketListItemsTableRefs<T extends Object>(
      Expression<T> Function($$BucketListItemsTableTableAnnotationComposer a)
          f) {
    final $$BucketListItemsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionId,
            referencedTable: $db.bucketListItemsTable,
            getReferencedColumn: (t) => t.transactionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BucketListItemsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.bucketListItemsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$TransactionsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionsTableTable,
    TransactionsTableData,
    $$TransactionsTableTableFilterComposer,
    $$TransactionsTableTableOrderingComposer,
    $$TransactionsTableTableAnnotationComposer,
    $$TransactionsTableTableCreateCompanionBuilder,
    $$TransactionsTableTableUpdateCompanionBuilder,
    (TransactionsTableData, $$TransactionsTableTableReferences),
    TransactionsTableData,
    PrefetchHooks Function(
        {bool categoryId,
        bool subcategoryId,
        bool periodCode,
        bool recurringId,
        bool bucketListId,
        bool investmentRecordsTableRefs,
        bool bucketListItemsTableRefs})> {
  $$TransactionsTableTableTableManager(
      _$AppDatabase db, $TransactionsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> transactionId = const Value.absent(),
            Value<String> transactionDate = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> periodCode = const Value.absent(),
            Value<String?> recurringId = const Value.absent(),
            Value<String?> bucketListId = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsTableCompanion(
            transactionId: transactionId,
            transactionDate: transactionDate,
            type: type,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            description: description,
            amount: amount,
            periodCode: periodCode,
            recurringId: recurringId,
            bucketListId: bucketListId,
            spendingBucket: spendingBucket,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String transactionId,
            required String transactionDate,
            required String type,
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            Value<String?> description = const Value.absent(),
            required int amount,
            required String periodCode,
            Value<String?> recurringId = const Value.absent(),
            Value<String?> bucketListId = const Value.absent(),
            Value<String?> spendingBucket = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsTableCompanion.insert(
            transactionId: transactionId,
            transactionDate: transactionDate,
            type: type,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            description: description,
            amount: amount,
            periodCode: periodCode,
            recurringId: recurringId,
            bucketListId: bucketListId,
            spendingBucket: spendingBucket,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$TransactionsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoryId = false,
              subcategoryId = false,
              periodCode = false,
              recurringId = false,
              bucketListId = false,
              investmentRecordsTableRefs = false,
              bucketListItemsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (investmentRecordsTableRefs) db.investmentRecordsTable,
                if (bucketListItemsTableRefs) db.bucketListItemsTable
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$TransactionsTableTableReferences._categoryIdTable(db),
                    referencedColumn: $$TransactionsTableTableReferences
                        ._categoryIdTable(db)
                        .categoryId,
                  ) as T;
                }
                if (subcategoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.subcategoryId,
                    referencedTable: $$TransactionsTableTableReferences
                        ._subcategoryIdTable(db),
                    referencedColumn: $$TransactionsTableTableReferences
                        ._subcategoryIdTable(db)
                        .subcategoryId,
                  ) as T;
                }
                if (periodCode) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.periodCode,
                    referencedTable:
                        $$TransactionsTableTableReferences._periodCodeTable(db),
                    referencedColumn: $$TransactionsTableTableReferences
                        ._periodCodeTable(db)
                        .periodCode,
                  ) as T;
                }
                if (recurringId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.recurringId,
                    referencedTable: $$TransactionsTableTableReferences
                        ._recurringIdTable(db),
                    referencedColumn: $$TransactionsTableTableReferences
                        ._recurringIdTable(db)
                        .recurringId,
                  ) as T;
                }
                if (bucketListId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bucketListId,
                    referencedTable: $$TransactionsTableTableReferences
                        ._bucketListIdTable(db),
                    referencedColumn: $$TransactionsTableTableReferences
                        ._bucketListIdTable(db)
                        .bucketListId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (investmentRecordsTableRefs)
                    await $_getPrefetchedData<
                            TransactionsTableData,
                            $TransactionsTableTable,
                            InvestmentRecordsTableData>(
                        currentTable: table,
                        referencedTable: $$TransactionsTableTableReferences
                            ._investmentRecordsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableTableReferences(db, table, p0)
                                .investmentRecordsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.transactionId),
                        typedResults: items),
                  if (bucketListItemsTableRefs)
                    await $_getPrefetchedData<TransactionsTableData,
                            $TransactionsTableTable, BucketListItemsTableData>(
                        currentTable: table,
                        referencedTable: $$TransactionsTableTableReferences
                            ._bucketListItemsTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableTableReferences(db, table, p0)
                                .bucketListItemsTableRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionId == item.transactionId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TransactionsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionsTableTable,
    TransactionsTableData,
    $$TransactionsTableTableFilterComposer,
    $$TransactionsTableTableOrderingComposer,
    $$TransactionsTableTableAnnotationComposer,
    $$TransactionsTableTableCreateCompanionBuilder,
    $$TransactionsTableTableUpdateCompanionBuilder,
    (TransactionsTableData, $$TransactionsTableTableReferences),
    TransactionsTableData,
    PrefetchHooks Function(
        {bool categoryId,
        bool subcategoryId,
        bool periodCode,
        bool recurringId,
        bool bucketListId,
        bool investmentRecordsTableRefs,
        bool bucketListItemsTableRefs})>;
typedef $$InvestmentRecordsTableTableCreateCompanionBuilder
    = InvestmentRecordsTableCompanion Function({
  required String investmentRecordId,
  required String investmentId,
  Value<String?> transactionId,
  required String recordType,
  required String investmentDate,
  required int amount,
  Value<String?> goalId,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$InvestmentRecordsTableTableUpdateCompanionBuilder
    = InvestmentRecordsTableCompanion Function({
  Value<String> investmentRecordId,
  Value<String> investmentId,
  Value<String?> transactionId,
  Value<String> recordType,
  Value<String> investmentDate,
  Value<int> amount,
  Value<String?> goalId,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$InvestmentRecordsTableTableReferences extends BaseReferences<
    _$AppDatabase, $InvestmentRecordsTableTable, InvestmentRecordsTableData> {
  $$InvestmentRecordsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $InvestmentsTableTable _investmentIdTable(_$AppDatabase db) =>
      db.investmentsTable.createAlias($_aliasNameGenerator(
          db.investmentRecordsTable.investmentId,
          db.investmentsTable.investmentId));

  $$InvestmentsTableTableProcessedTableManager get investmentId {
    final $_column = $_itemColumn<String>('investment_id')!;

    final manager =
        $$InvestmentsTableTableTableManager($_db, $_db.investmentsTable)
            .filter((f) => f.investmentId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TransactionsTableTable _transactionIdTable(_$AppDatabase db) =>
      db.transactionsTable.createAlias($_aliasNameGenerator(
          db.investmentRecordsTable.transactionId,
          db.transactionsTable.transactionId));

  $$TransactionsTableTableProcessedTableManager? get transactionId {
    final $_column = $_itemColumn<String>('transaction_id');
    if ($_column == null) return null;
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.transactionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $GoalsTableTable _goalIdTable(_$AppDatabase db) =>
      db.goalsTable.createAlias($_aliasNameGenerator(
          db.investmentRecordsTable.goalId, db.goalsTable.goalId));

  $$GoalsTableTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<String>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableTableManager($_db, $_db.goalsTable)
        .filter((f) => f.goalId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InvestmentRecordsTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentRecordsTableTable> {
  $$InvestmentRecordsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get investmentRecordId => $composableBuilder(
      column: $table.investmentRecordId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get investmentDate => $composableBuilder(
      column: $table.investmentDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$InvestmentsTableTableFilterComposer get investmentId {
    final $$InvestmentsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableFilterComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableFilterComposer get transactionId {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GoalsTableTableFilterComposer get goalId {
    final $$GoalsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableFilterComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvestmentRecordsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentRecordsTableTable> {
  $$InvestmentRecordsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get investmentRecordId => $composableBuilder(
      column: $table.investmentRecordId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get investmentDate => $composableBuilder(
      column: $table.investmentDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$InvestmentsTableTableOrderingComposer get investmentId {
    final $$InvestmentsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableOrderingComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableOrderingComposer get transactionId {
    final $$TransactionsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableOrderingComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$GoalsTableTableOrderingComposer get goalId {
    final $$GoalsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableOrderingComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvestmentRecordsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentRecordsTableTable> {
  $$InvestmentRecordsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get investmentRecordId => $composableBuilder(
      column: $table.investmentRecordId, builder: (column) => column);

  GeneratedColumn<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => column);

  GeneratedColumn<String> get investmentDate => $composableBuilder(
      column: $table.investmentDate, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InvestmentsTableTableAnnotationComposer get investmentId {
    final $$InvestmentsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.investmentId,
        referencedTable: $db.investmentsTable,
        getReferencedColumn: (t) => t.investmentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvestmentsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.investmentsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableAnnotationComposer get transactionId {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.transactionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$GoalsTableTableAnnotationComposer get goalId {
    final $$GoalsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goalsTable,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.goalsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvestmentRecordsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvestmentRecordsTableTable,
    InvestmentRecordsTableData,
    $$InvestmentRecordsTableTableFilterComposer,
    $$InvestmentRecordsTableTableOrderingComposer,
    $$InvestmentRecordsTableTableAnnotationComposer,
    $$InvestmentRecordsTableTableCreateCompanionBuilder,
    $$InvestmentRecordsTableTableUpdateCompanionBuilder,
    (InvestmentRecordsTableData, $$InvestmentRecordsTableTableReferences),
    InvestmentRecordsTableData,
    PrefetchHooks Function(
        {bool investmentId, bool transactionId, bool goalId})> {
  $$InvestmentRecordsTableTableTableManager(
      _$AppDatabase db, $InvestmentRecordsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentRecordsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentRecordsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentRecordsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> investmentRecordId = const Value.absent(),
            Value<String> investmentId = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String> recordType = const Value.absent(),
            Value<String> investmentDate = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvestmentRecordsTableCompanion(
            investmentRecordId: investmentRecordId,
            investmentId: investmentId,
            transactionId: transactionId,
            recordType: recordType,
            investmentDate: investmentDate,
            amount: amount,
            goalId: goalId,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String investmentRecordId,
            required String investmentId,
            Value<String?> transactionId = const Value.absent(),
            required String recordType,
            required String investmentDate,
            required int amount,
            Value<String?> goalId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvestmentRecordsTableCompanion.insert(
            investmentRecordId: investmentRecordId,
            investmentId: investmentId,
            transactionId: transactionId,
            recordType: recordType,
            investmentDate: investmentDate,
            amount: amount,
            goalId: goalId,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$InvestmentRecordsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {investmentId = false, transactionId = false, goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (investmentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.investmentId,
                    referencedTable: $$InvestmentRecordsTableTableReferences
                        ._investmentIdTable(db),
                    referencedColumn: $$InvestmentRecordsTableTableReferences
                        ._investmentIdTable(db)
                        .investmentId,
                  ) as T;
                }
                if (transactionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.transactionId,
                    referencedTable: $$InvestmentRecordsTableTableReferences
                        ._transactionIdTable(db),
                    referencedColumn: $$InvestmentRecordsTableTableReferences
                        ._transactionIdTable(db)
                        .transactionId,
                  ) as T;
                }
                if (goalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.goalId,
                    referencedTable: $$InvestmentRecordsTableTableReferences
                        ._goalIdTable(db),
                    referencedColumn: $$InvestmentRecordsTableTableReferences
                        ._goalIdTable(db)
                        .goalId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$InvestmentRecordsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $InvestmentRecordsTableTable,
        InvestmentRecordsTableData,
        $$InvestmentRecordsTableTableFilterComposer,
        $$InvestmentRecordsTableTableOrderingComposer,
        $$InvestmentRecordsTableTableAnnotationComposer,
        $$InvestmentRecordsTableTableCreateCompanionBuilder,
        $$InvestmentRecordsTableTableUpdateCompanionBuilder,
        (InvestmentRecordsTableData, $$InvestmentRecordsTableTableReferences),
        InvestmentRecordsTableData,
        PrefetchHooks Function(
            {bool investmentId, bool transactionId, bool goalId})>;
typedef $$BudgetsTableTableCreateCompanionBuilder = BudgetsTableCompanion
    Function({
  required String budgetId,
  required String name,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  required int targetAmount,
  required String periodType,
  required String startDate,
  Value<int> isActive,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$BudgetsTableTableUpdateCompanionBuilder = BudgetsTableCompanion
    Function({
  Value<String> budgetId,
  Value<String> name,
  Value<String?> categoryId,
  Value<String?> subcategoryId,
  Value<int> targetAmount,
  Value<String> periodType,
  Value<String> startDate,
  Value<int> isActive,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$BudgetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTableTable> {
  $$BudgetsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get budgetId => $composableBuilder(
      column: $table.budgetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$BudgetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTableTable> {
  $$BudgetsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get budgetId => $composableBuilder(
      column: $table.budgetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BudgetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTableTable> {
  $$BudgetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get budgetId =>
      $composableBuilder(column: $table.budgetId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get subcategoryId => $composableBuilder(
      column: $table.subcategoryId, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BudgetsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BudgetsTableTable,
    BudgetsTableData,
    $$BudgetsTableTableFilterComposer,
    $$BudgetsTableTableOrderingComposer,
    $$BudgetsTableTableAnnotationComposer,
    $$BudgetsTableTableCreateCompanionBuilder,
    $$BudgetsTableTableUpdateCompanionBuilder,
    (
      BudgetsTableData,
      BaseReferences<_$AppDatabase, $BudgetsTableTable, BudgetsTableData>
    ),
    BudgetsTableData,
    PrefetchHooks Function()> {
  $$BudgetsTableTableTableManager(_$AppDatabase db, $BudgetsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> budgetId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            Value<int> targetAmount = const Value.absent(),
            Value<String> periodType = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<int> isActive = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsTableCompanion(
            budgetId: budgetId,
            name: name,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            targetAmount: targetAmount,
            periodType: periodType,
            startDate: startDate,
            isActive: isActive,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String budgetId,
            required String name,
            Value<String?> categoryId = const Value.absent(),
            Value<String?> subcategoryId = const Value.absent(),
            required int targetAmount,
            required String periodType,
            required String startDate,
            Value<int> isActive = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsTableCompanion.insert(
            budgetId: budgetId,
            name: name,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            targetAmount: targetAmount,
            periodType: periodType,
            startDate: startDate,
            isActive: isActive,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BudgetsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BudgetsTableTable,
    BudgetsTableData,
    $$BudgetsTableTableFilterComposer,
    $$BudgetsTableTableOrderingComposer,
    $$BudgetsTableTableAnnotationComposer,
    $$BudgetsTableTableCreateCompanionBuilder,
    $$BudgetsTableTableUpdateCompanionBuilder,
    (
      BudgetsTableData,
      BaseReferences<_$AppDatabase, $BudgetsTableTable, BudgetsTableData>
    ),
    BudgetsTableData,
    PrefetchHooks Function()>;
typedef $$GroceryItemsTableTableCreateCompanionBuilder
    = GroceryItemsTableCompanion Function({
  required String groceryItemId,
  required String name,
  Value<String?> category,
  required double quantity,
  required String unit,
  Value<int?> unitPrice,
  Value<String?> purchaseDate,
  Value<String?> expiryDate,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$GroceryItemsTableTableUpdateCompanionBuilder
    = GroceryItemsTableCompanion Function({
  Value<String> groceryItemId,
  Value<String> name,
  Value<String?> category,
  Value<double> quantity,
  Value<String> unit,
  Value<int?> unitPrice,
  Value<String?> purchaseDate,
  Value<String?> expiryDate,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$GroceryItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $GroceryItemsTableTable> {
  $$GroceryItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groceryItemId => $composableBuilder(
      column: $table.groceryItemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$GroceryItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $GroceryItemsTableTable> {
  $$GroceryItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groceryItemId => $composableBuilder(
      column: $table.groceryItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$GroceryItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroceryItemsTableTable> {
  $$GroceryItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groceryItemId => $composableBuilder(
      column: $table.groceryItemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GroceryItemsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GroceryItemsTableTable,
    GroceryItemsTableData,
    $$GroceryItemsTableTableFilterComposer,
    $$GroceryItemsTableTableOrderingComposer,
    $$GroceryItemsTableTableAnnotationComposer,
    $$GroceryItemsTableTableCreateCompanionBuilder,
    $$GroceryItemsTableTableUpdateCompanionBuilder,
    (
      GroceryItemsTableData,
      BaseReferences<_$AppDatabase, $GroceryItemsTableTable,
          GroceryItemsTableData>
    ),
    GroceryItemsTableData,
    PrefetchHooks Function()> {
  $$GroceryItemsTableTableTableManager(
      _$AppDatabase db, $GroceryItemsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroceryItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroceryItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroceryItemsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> groceryItemId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> category = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unit = const Value.absent(),
            Value<int?> unitPrice = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<String?> expiryDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GroceryItemsTableCompanion(
            groceryItemId: groceryItemId,
            name: name,
            category: category,
            quantity: quantity,
            unit: unit,
            unitPrice: unitPrice,
            purchaseDate: purchaseDate,
            expiryDate: expiryDate,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String groceryItemId,
            required String name,
            Value<String?> category = const Value.absent(),
            required double quantity,
            required String unit,
            Value<int?> unitPrice = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<String?> expiryDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              GroceryItemsTableCompanion.insert(
            groceryItemId: groceryItemId,
            name: name,
            category: category,
            quantity: quantity,
            unit: unit,
            unitPrice: unitPrice,
            purchaseDate: purchaseDate,
            expiryDate: expiryDate,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GroceryItemsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GroceryItemsTableTable,
    GroceryItemsTableData,
    $$GroceryItemsTableTableFilterComposer,
    $$GroceryItemsTableTableOrderingComposer,
    $$GroceryItemsTableTableAnnotationComposer,
    $$GroceryItemsTableTableCreateCompanionBuilder,
    $$GroceryItemsTableTableUpdateCompanionBuilder,
    (
      GroceryItemsTableData,
      BaseReferences<_$AppDatabase, $GroceryItemsTableTable,
          GroceryItemsTableData>
    ),
    GroceryItemsTableData,
    PrefetchHooks Function()>;
typedef $$BucketListItemsTableTableCreateCompanionBuilder
    = BucketListItemsTableCompanion Function({
  required String bucketListItemId,
  required String bucketListId,
  required String name,
  Value<int> estimatedCost,
  Value<int> isPurchased,
  Value<String?> transactionId,
  Value<String?> notes,
  Value<int> sortOrder,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$BucketListItemsTableTableUpdateCompanionBuilder
    = BucketListItemsTableCompanion Function({
  Value<String> bucketListItemId,
  Value<String> bucketListId,
  Value<String> name,
  Value<int> estimatedCost,
  Value<int> isPurchased,
  Value<String?> transactionId,
  Value<String?> notes,
  Value<int> sortOrder,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

final class $$BucketListItemsTableTableReferences extends BaseReferences<
    _$AppDatabase, $BucketListItemsTableTable, BucketListItemsTableData> {
  $$BucketListItemsTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BucketListsTableTable _bucketListIdTable(_$AppDatabase db) =>
      db.bucketListsTable.createAlias($_aliasNameGenerator(
          db.bucketListItemsTable.bucketListId,
          db.bucketListsTable.bucketListId));

  $$BucketListsTableTableProcessedTableManager get bucketListId {
    final $_column = $_itemColumn<String>('bucket_list_id')!;

    final manager =
        $$BucketListsTableTableTableManager($_db, $_db.bucketListsTable)
            .filter((f) => f.bucketListId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bucketListIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TransactionsTableTable _transactionIdTable(_$AppDatabase db) =>
      db.transactionsTable.createAlias($_aliasNameGenerator(
          db.bucketListItemsTable.transactionId,
          db.transactionsTable.transactionId));

  $$TransactionsTableTableProcessedTableManager? get transactionId {
    final $_column = $_itemColumn<String>('transaction_id');
    if ($_column == null) return null;
    final manager =
        $$TransactionsTableTableTableManager($_db, $_db.transactionsTable)
            .filter((f) => f.transactionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BucketListItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BucketListItemsTableTable> {
  $$BucketListItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bucketListItemId => $composableBuilder(
      column: $table.bucketListItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$BucketListsTableTableFilterComposer get bucketListId {
    final $$BucketListsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableFilterComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableFilterComposer get transactionId {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableFilterComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BucketListItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BucketListItemsTableTable> {
  $$BucketListItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bucketListItemId => $composableBuilder(
      column: $table.bucketListItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$BucketListsTableTableOrderingComposer get bucketListId {
    final $$BucketListsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableOrderingComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableOrderingComposer get transactionId {
    final $$TransactionsTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.transactionId,
        referencedTable: $db.transactionsTable,
        getReferencedColumn: (t) => t.transactionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableTableOrderingComposer(
              $db: $db,
              $table: $db.transactionsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BucketListItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BucketListItemsTableTable> {
  $$BucketListItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bucketListItemId => $composableBuilder(
      column: $table.bucketListItemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost, builder: (column) => column);

  GeneratedColumn<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BucketListsTableTableAnnotationComposer get bucketListId {
    final $$BucketListsTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bucketListId,
        referencedTable: $db.bucketListsTable,
        getReferencedColumn: (t) => t.bucketListId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BucketListsTableTableAnnotationComposer(
              $db: $db,
              $table: $db.bucketListsTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableTableAnnotationComposer get transactionId {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.transactionId,
            referencedTable: $db.transactionsTable,
            getReferencedColumn: (t) => t.transactionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$TransactionsTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.transactionsTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$BucketListItemsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BucketListItemsTableTable,
    BucketListItemsTableData,
    $$BucketListItemsTableTableFilterComposer,
    $$BucketListItemsTableTableOrderingComposer,
    $$BucketListItemsTableTableAnnotationComposer,
    $$BucketListItemsTableTableCreateCompanionBuilder,
    $$BucketListItemsTableTableUpdateCompanionBuilder,
    (BucketListItemsTableData, $$BucketListItemsTableTableReferences),
    BucketListItemsTableData,
    PrefetchHooks Function({bool bucketListId, bool transactionId})> {
  $$BucketListItemsTableTableTableManager(
      _$AppDatabase db, $BucketListItemsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BucketListItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BucketListItemsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BucketListItemsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> bucketListItemId = const Value.absent(),
            Value<String> bucketListId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> estimatedCost = const Value.absent(),
            Value<int> isPurchased = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BucketListItemsTableCompanion(
            bucketListItemId: bucketListItemId,
            bucketListId: bucketListId,
            name: name,
            estimatedCost: estimatedCost,
            isPurchased: isPurchased,
            transactionId: transactionId,
            notes: notes,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String bucketListItemId,
            required String bucketListId,
            required String name,
            Value<int> estimatedCost = const Value.absent(),
            Value<int> isPurchased = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BucketListItemsTableCompanion.insert(
            bucketListItemId: bucketListItemId,
            bucketListId: bucketListId,
            name: name,
            estimatedCost: estimatedCost,
            isPurchased: isPurchased,
            transactionId: transactionId,
            notes: notes,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$BucketListItemsTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {bucketListId = false, transactionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (bucketListId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bucketListId,
                    referencedTable: $$BucketListItemsTableTableReferences
                        ._bucketListIdTable(db),
                    referencedColumn: $$BucketListItemsTableTableReferences
                        ._bucketListIdTable(db)
                        .bucketListId,
                  ) as T;
                }
                if (transactionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.transactionId,
                    referencedTable: $$BucketListItemsTableTableReferences
                        ._transactionIdTable(db),
                    referencedColumn: $$BucketListItemsTableTableReferences
                        ._transactionIdTable(db)
                        .transactionId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BucketListItemsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $BucketListItemsTableTable,
        BucketListItemsTableData,
        $$BucketListItemsTableTableFilterComposer,
        $$BucketListItemsTableTableOrderingComposer,
        $$BucketListItemsTableTableAnnotationComposer,
        $$BucketListItemsTableTableCreateCompanionBuilder,
        $$BucketListItemsTableTableUpdateCompanionBuilder,
        (BucketListItemsTableData, $$BucketListItemsTableTableReferences),
        BucketListItemsTableData,
        PrefetchHooks Function({bool bucketListId, bool transactionId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$PeriodConfigHistoryTableTableTableManager get periodConfigHistoryTable =>
      $$PeriodConfigHistoryTableTableTableManager(
          _db, _db.periodConfigHistoryTable);
  $$FinancialPeriodsTableTableTableManager get financialPeriodsTable =>
      $$FinancialPeriodsTableTableTableManager(_db, _db.financialPeriodsTable);
  $$CategoriesTableTableTableManager get categoriesTable =>
      $$CategoriesTableTableTableManager(_db, _db.categoriesTable);
  $$SubcategoriesTableTableTableManager get subcategoriesTable =>
      $$SubcategoriesTableTableTableManager(_db, _db.subcategoriesTable);
  $$GoalsTableTableTableManager get goalsTable =>
      $$GoalsTableTableTableManager(_db, _db.goalsTable);
  $$InvestmentsTableTableTableManager get investmentsTable =>
      $$InvestmentsTableTableTableManager(_db, _db.investmentsTable);
  $$RecurringTransactionsTableTableTableManager
      get recurringTransactionsTable =>
          $$RecurringTransactionsTableTableTableManager(
              _db, _db.recurringTransactionsTable);
  $$BucketListsTableTableTableManager get bucketListsTable =>
      $$BucketListsTableTableTableManager(_db, _db.bucketListsTable);
  $$TransactionsTableTableTableManager get transactionsTable =>
      $$TransactionsTableTableTableManager(_db, _db.transactionsTable);
  $$InvestmentRecordsTableTableTableManager get investmentRecordsTable =>
      $$InvestmentRecordsTableTableTableManager(
          _db, _db.investmentRecordsTable);
  $$BudgetsTableTableTableManager get budgetsTable =>
      $$BudgetsTableTableTableManager(_db, _db.budgetsTable);
  $$GroceryItemsTableTableTableManager get groceryItemsTable =>
      $$GroceryItemsTableTableTableManager(_db, _db.groceryItemsTable);
  $$BucketListItemsTableTableTableManager get bucketListItemsTable =>
      $$BucketListItemsTableTableTableManager(_db, _db.bucketListItemsTable);
}
