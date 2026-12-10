// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalVillagesTable extends LocalVillages
    with TableInfo<$LocalVillagesTable, LocalVillage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalVillagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [tenantEmail, id, name, displayOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_villages';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVillage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalVillage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVillage(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $LocalVillagesTable createAlias(String alias) {
    return $LocalVillagesTable(attachedDatabase, alias);
  }
}

class LocalVillage extends DataClass implements Insertable<LocalVillage> {
  final String tenantEmail;
  final String id;
  final String name;
  final int displayOrder;
  const LocalVillage({
    required this.tenantEmail,
    required this.id,
    required this.name,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  LocalVillagesCompanion toCompanion(bool nullToAbsent) {
    return LocalVillagesCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      name: Value(name),
      displayOrder: Value(displayOrder),
    );
  }

  factory LocalVillage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVillage(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  LocalVillage copyWith({
    String? tenantEmail,
    String? id,
    String? name,
    int? displayOrder,
  }) => LocalVillage(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    name: name ?? this.name,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  LocalVillage copyWithCompanion(LocalVillagesCompanion data) {
    return LocalVillage(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVillage(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tenantEmail, id, name, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVillage &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.name == this.name &&
          other.displayOrder == this.displayOrder);
}

class LocalVillagesCompanion extends UpdateCompanion<LocalVillage> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<String> name;
  final Value<int> displayOrder;
  final Value<int> rowid;
  const LocalVillagesCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalVillagesCompanion.insert({
    required String tenantEmail,
    required String id,
    required String name,
    this.displayOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       name = Value(name);
  static Insertable<LocalVillage> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? displayOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (displayOrder != null) 'display_order': displayOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalVillagesCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<String>? name,
    Value<int>? displayOrder,
    Value<int>? rowid,
  }) {
    return LocalVillagesCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      name: name ?? this.name,
      displayOrder: displayOrder ?? this.displayOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalVillagesCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomersTable extends LocalCustomers
    with TableInfo<$LocalCustomersTable, LocalCustomer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _disbursedMeta = const VerificationMeta(
    'disbursed',
  );
  @override
  late final GeneratedColumn<double> disbursed = GeneratedColumn<double>(
    'disbursed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _originalAmountMeta = const VerificationMeta(
    'originalAmount',
  );
  @override
  late final GeneratedColumn<double> originalAmount = GeneratedColumn<double>(
    'original_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _disbursedDateMeta = const VerificationMeta(
    'disbursedDate',
  );
  @override
  late final GeneratedColumn<String> disbursedDate = GeneratedColumn<String>(
    'disbursed_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startWeekIdMeta = const VerificationMeta(
    'startWeekId',
  );
  @override
  late final GeneratedColumn<String> startWeekId = GeneratedColumn<String>(
    'start_week_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVillageDividerMeta = const VerificationMeta(
    'isVillageDivider',
  );
  @override
  late final GeneratedColumn<bool> isVillageDivider = GeneratedColumn<bool>(
    'is_village_divider',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_village_divider" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _villageNameMeta = const VerificationMeta(
    'villageName',
  );
  @override
  late final GeneratedColumn<String> villageName = GeneratedColumn<String>(
    'village_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _villageIdMeta = const VerificationMeta(
    'villageId',
  );
  @override
  late final GeneratedColumn<String> villageId = GeneratedColumn<String>(
    'village_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rowOrderMeta = const VerificationMeta(
    'rowOrder',
  );
  @override
  late final GeneratedColumn<int> rowOrder = GeneratedColumn<int>(
    'row_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _renewedAtWeekMeta = const VerificationMeta(
    'renewedAtWeek',
  );
  @override
  late final GeneratedColumn<String> renewedAtWeek = GeneratedColumn<String>(
    'renewed_at_week',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pastCyclePaymentsJsonMeta =
      const VerificationMeta('pastCyclePaymentsJson');
  @override
  late final GeneratedColumn<String> pastCyclePaymentsJson =
      GeneratedColumn<String>(
        'past_cycle_payments_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _carriedPaidMeta = const VerificationMeta(
    'carriedPaid',
  );
  @override
  late final GeneratedColumn<double> carriedPaid = GeneratedColumn<double>(
    'carried_paid',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    id,
    name,
    phone,
    disbursed,
    originalAmount,
    disbursedDate,
    startWeekId,
    isVillageDivider,
    villageName,
    villageId,
    rowOrder,
    renewedAtWeek,
    pastCyclePaymentsJson,
    isArchived,
    carriedPaid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCustomer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('disbursed')) {
      context.handle(
        _disbursedMeta,
        disbursed.isAcceptableOrUnknown(data['disbursed']!, _disbursedMeta),
      );
    }
    if (data.containsKey('original_amount')) {
      context.handle(
        _originalAmountMeta,
        originalAmount.isAcceptableOrUnknown(
          data['original_amount']!,
          _originalAmountMeta,
        ),
      );
    }
    if (data.containsKey('disbursed_date')) {
      context.handle(
        _disbursedDateMeta,
        disbursedDate.isAcceptableOrUnknown(
          data['disbursed_date']!,
          _disbursedDateMeta,
        ),
      );
    }
    if (data.containsKey('start_week_id')) {
      context.handle(
        _startWeekIdMeta,
        startWeekId.isAcceptableOrUnknown(
          data['start_week_id']!,
          _startWeekIdMeta,
        ),
      );
    }
    if (data.containsKey('is_village_divider')) {
      context.handle(
        _isVillageDividerMeta,
        isVillageDivider.isAcceptableOrUnknown(
          data['is_village_divider']!,
          _isVillageDividerMeta,
        ),
      );
    }
    if (data.containsKey('village_name')) {
      context.handle(
        _villageNameMeta,
        villageName.isAcceptableOrUnknown(
          data['village_name']!,
          _villageNameMeta,
        ),
      );
    }
    if (data.containsKey('village_id')) {
      context.handle(
        _villageIdMeta,
        villageId.isAcceptableOrUnknown(data['village_id']!, _villageIdMeta),
      );
    }
    if (data.containsKey('row_order')) {
      context.handle(
        _rowOrderMeta,
        rowOrder.isAcceptableOrUnknown(data['row_order']!, _rowOrderMeta),
      );
    }
    if (data.containsKey('renewed_at_week')) {
      context.handle(
        _renewedAtWeekMeta,
        renewedAtWeek.isAcceptableOrUnknown(
          data['renewed_at_week']!,
          _renewedAtWeekMeta,
        ),
      );
    }
    if (data.containsKey('past_cycle_payments_json')) {
      context.handle(
        _pastCyclePaymentsJsonMeta,
        pastCyclePaymentsJson.isAcceptableOrUnknown(
          data['past_cycle_payments_json']!,
          _pastCyclePaymentsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('carried_paid')) {
      context.handle(
        _carriedPaidMeta,
        carriedPaid.isAcceptableOrUnknown(
          data['carried_paid']!,
          _carriedPaidMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalCustomer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomer(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      disbursed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}disbursed'],
      )!,
      originalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}original_amount'],
      )!,
      disbursedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disbursed_date'],
      )!,
      startWeekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_week_id'],
      ),
      isVillageDivider: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_village_divider'],
      )!,
      villageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village_name'],
      )!,
      villageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village_id'],
      ),
      rowOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_order'],
      )!,
      renewedAtWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renewed_at_week'],
      ),
      pastCyclePaymentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}past_cycle_payments_json'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      carriedPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carried_paid'],
      )!,
    );
  }

  @override
  $LocalCustomersTable createAlias(String alias) {
    return $LocalCustomersTable(attachedDatabase, alias);
  }
}

class LocalCustomer extends DataClass implements Insertable<LocalCustomer> {
  final String tenantEmail;
  final String id;
  final String name;
  final String phone;
  final double disbursed;
  final double originalAmount;
  final String disbursedDate;
  final String? startWeekId;
  final bool isVillageDivider;
  final String villageName;
  final String? villageId;
  final int rowOrder;
  final String? renewedAtWeek;
  final String? pastCyclePaymentsJson;
  final bool isArchived;
  final double carriedPaid;
  const LocalCustomer({
    required this.tenantEmail,
    required this.id,
    required this.name,
    required this.phone,
    required this.disbursed,
    required this.originalAmount,
    required this.disbursedDate,
    this.startWeekId,
    required this.isVillageDivider,
    required this.villageName,
    this.villageId,
    required this.rowOrder,
    this.renewedAtWeek,
    this.pastCyclePaymentsJson,
    required this.isArchived,
    required this.carriedPaid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['disbursed'] = Variable<double>(disbursed);
    map['original_amount'] = Variable<double>(originalAmount);
    map['disbursed_date'] = Variable<String>(disbursedDate);
    if (!nullToAbsent || startWeekId != null) {
      map['start_week_id'] = Variable<String>(startWeekId);
    }
    map['is_village_divider'] = Variable<bool>(isVillageDivider);
    map['village_name'] = Variable<String>(villageName);
    if (!nullToAbsent || villageId != null) {
      map['village_id'] = Variable<String>(villageId);
    }
    map['row_order'] = Variable<int>(rowOrder);
    if (!nullToAbsent || renewedAtWeek != null) {
      map['renewed_at_week'] = Variable<String>(renewedAtWeek);
    }
    if (!nullToAbsent || pastCyclePaymentsJson != null) {
      map['past_cycle_payments_json'] = Variable<String>(pastCyclePaymentsJson);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['carried_paid'] = Variable<double>(carriedPaid);
    return map;
  }

  LocalCustomersCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomersCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      disbursed: Value(disbursed),
      originalAmount: Value(originalAmount),
      disbursedDate: Value(disbursedDate),
      startWeekId: startWeekId == null && nullToAbsent
          ? const Value.absent()
          : Value(startWeekId),
      isVillageDivider: Value(isVillageDivider),
      villageName: Value(villageName),
      villageId: villageId == null && nullToAbsent
          ? const Value.absent()
          : Value(villageId),
      rowOrder: Value(rowOrder),
      renewedAtWeek: renewedAtWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(renewedAtWeek),
      pastCyclePaymentsJson: pastCyclePaymentsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(pastCyclePaymentsJson),
      isArchived: Value(isArchived),
      carriedPaid: Value(carriedPaid),
    );
  }

  factory LocalCustomer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomer(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      disbursed: serializer.fromJson<double>(json['disbursed']),
      originalAmount: serializer.fromJson<double>(json['originalAmount']),
      disbursedDate: serializer.fromJson<String>(json['disbursedDate']),
      startWeekId: serializer.fromJson<String?>(json['startWeekId']),
      isVillageDivider: serializer.fromJson<bool>(json['isVillageDivider']),
      villageName: serializer.fromJson<String>(json['villageName']),
      villageId: serializer.fromJson<String?>(json['villageId']),
      rowOrder: serializer.fromJson<int>(json['rowOrder']),
      renewedAtWeek: serializer.fromJson<String?>(json['renewedAtWeek']),
      pastCyclePaymentsJson: serializer.fromJson<String?>(
        json['pastCyclePaymentsJson'],
      ),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      carriedPaid: serializer.fromJson<double>(json['carriedPaid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'disbursed': serializer.toJson<double>(disbursed),
      'originalAmount': serializer.toJson<double>(originalAmount),
      'disbursedDate': serializer.toJson<String>(disbursedDate),
      'startWeekId': serializer.toJson<String?>(startWeekId),
      'isVillageDivider': serializer.toJson<bool>(isVillageDivider),
      'villageName': serializer.toJson<String>(villageName),
      'villageId': serializer.toJson<String?>(villageId),
      'rowOrder': serializer.toJson<int>(rowOrder),
      'renewedAtWeek': serializer.toJson<String?>(renewedAtWeek),
      'pastCyclePaymentsJson': serializer.toJson<String?>(
        pastCyclePaymentsJson,
      ),
      'isArchived': serializer.toJson<bool>(isArchived),
      'carriedPaid': serializer.toJson<double>(carriedPaid),
    };
  }

  LocalCustomer copyWith({
    String? tenantEmail,
    String? id,
    String? name,
    String? phone,
    double? disbursed,
    double? originalAmount,
    String? disbursedDate,
    Value<String?> startWeekId = const Value.absent(),
    bool? isVillageDivider,
    String? villageName,
    Value<String?> villageId = const Value.absent(),
    int? rowOrder,
    Value<String?> renewedAtWeek = const Value.absent(),
    Value<String?> pastCyclePaymentsJson = const Value.absent(),
    bool? isArchived,
    double? carriedPaid,
  }) => LocalCustomer(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    disbursed: disbursed ?? this.disbursed,
    originalAmount: originalAmount ?? this.originalAmount,
    disbursedDate: disbursedDate ?? this.disbursedDate,
    startWeekId: startWeekId.present ? startWeekId.value : this.startWeekId,
    isVillageDivider: isVillageDivider ?? this.isVillageDivider,
    villageName: villageName ?? this.villageName,
    villageId: villageId.present ? villageId.value : this.villageId,
    rowOrder: rowOrder ?? this.rowOrder,
    renewedAtWeek: renewedAtWeek.present
        ? renewedAtWeek.value
        : this.renewedAtWeek,
    pastCyclePaymentsJson: pastCyclePaymentsJson.present
        ? pastCyclePaymentsJson.value
        : this.pastCyclePaymentsJson,
    isArchived: isArchived ?? this.isArchived,
    carriedPaid: carriedPaid ?? this.carriedPaid,
  );
  LocalCustomer copyWithCompanion(LocalCustomersCompanion data) {
    return LocalCustomer(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      disbursed: data.disbursed.present ? data.disbursed.value : this.disbursed,
      originalAmount: data.originalAmount.present
          ? data.originalAmount.value
          : this.originalAmount,
      disbursedDate: data.disbursedDate.present
          ? data.disbursedDate.value
          : this.disbursedDate,
      startWeekId: data.startWeekId.present
          ? data.startWeekId.value
          : this.startWeekId,
      isVillageDivider: data.isVillageDivider.present
          ? data.isVillageDivider.value
          : this.isVillageDivider,
      villageName: data.villageName.present
          ? data.villageName.value
          : this.villageName,
      villageId: data.villageId.present ? data.villageId.value : this.villageId,
      rowOrder: data.rowOrder.present ? data.rowOrder.value : this.rowOrder,
      renewedAtWeek: data.renewedAtWeek.present
          ? data.renewedAtWeek.value
          : this.renewedAtWeek,
      pastCyclePaymentsJson: data.pastCyclePaymentsJson.present
          ? data.pastCyclePaymentsJson.value
          : this.pastCyclePaymentsJson,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      carriedPaid: data.carriedPaid.present
          ? data.carriedPaid.value
          : this.carriedPaid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomer(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('disbursed: $disbursed, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('disbursedDate: $disbursedDate, ')
          ..write('startWeekId: $startWeekId, ')
          ..write('isVillageDivider: $isVillageDivider, ')
          ..write('villageName: $villageName, ')
          ..write('villageId: $villageId, ')
          ..write('rowOrder: $rowOrder, ')
          ..write('renewedAtWeek: $renewedAtWeek, ')
          ..write('pastCyclePaymentsJson: $pastCyclePaymentsJson, ')
          ..write('isArchived: $isArchived, ')
          ..write('carriedPaid: $carriedPaid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    id,
    name,
    phone,
    disbursed,
    originalAmount,
    disbursedDate,
    startWeekId,
    isVillageDivider,
    villageName,
    villageId,
    rowOrder,
    renewedAtWeek,
    pastCyclePaymentsJson,
    isArchived,
    carriedPaid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomer &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.disbursed == this.disbursed &&
          other.originalAmount == this.originalAmount &&
          other.disbursedDate == this.disbursedDate &&
          other.startWeekId == this.startWeekId &&
          other.isVillageDivider == this.isVillageDivider &&
          other.villageName == this.villageName &&
          other.villageId == this.villageId &&
          other.rowOrder == this.rowOrder &&
          other.renewedAtWeek == this.renewedAtWeek &&
          other.pastCyclePaymentsJson == this.pastCyclePaymentsJson &&
          other.isArchived == this.isArchived &&
          other.carriedPaid == this.carriedPaid);
}

class LocalCustomersCompanion extends UpdateCompanion<LocalCustomer> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<double> disbursed;
  final Value<double> originalAmount;
  final Value<String> disbursedDate;
  final Value<String?> startWeekId;
  final Value<bool> isVillageDivider;
  final Value<String> villageName;
  final Value<String?> villageId;
  final Value<int> rowOrder;
  final Value<String?> renewedAtWeek;
  final Value<String?> pastCyclePaymentsJson;
  final Value<bool> isArchived;
  final Value<double> carriedPaid;
  final Value<int> rowid;
  const LocalCustomersCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.disbursed = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.disbursedDate = const Value.absent(),
    this.startWeekId = const Value.absent(),
    this.isVillageDivider = const Value.absent(),
    this.villageName = const Value.absent(),
    this.villageId = const Value.absent(),
    this.rowOrder = const Value.absent(),
    this.renewedAtWeek = const Value.absent(),
    this.pastCyclePaymentsJson = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.carriedPaid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomersCompanion.insert({
    required String tenantEmail,
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.disbursed = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.disbursedDate = const Value.absent(),
    this.startWeekId = const Value.absent(),
    this.isVillageDivider = const Value.absent(),
    this.villageName = const Value.absent(),
    this.villageId = const Value.absent(),
    this.rowOrder = const Value.absent(),
    this.renewedAtWeek = const Value.absent(),
    this.pastCyclePaymentsJson = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.carriedPaid = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       name = Value(name);
  static Insertable<LocalCustomer> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<double>? disbursed,
    Expression<double>? originalAmount,
    Expression<String>? disbursedDate,
    Expression<String>? startWeekId,
    Expression<bool>? isVillageDivider,
    Expression<String>? villageName,
    Expression<String>? villageId,
    Expression<int>? rowOrder,
    Expression<String>? renewedAtWeek,
    Expression<String>? pastCyclePaymentsJson,
    Expression<bool>? isArchived,
    Expression<double>? carriedPaid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (disbursed != null) 'disbursed': disbursed,
      if (originalAmount != null) 'original_amount': originalAmount,
      if (disbursedDate != null) 'disbursed_date': disbursedDate,
      if (startWeekId != null) 'start_week_id': startWeekId,
      if (isVillageDivider != null) 'is_village_divider': isVillageDivider,
      if (villageName != null) 'village_name': villageName,
      if (villageId != null) 'village_id': villageId,
      if (rowOrder != null) 'row_order': rowOrder,
      if (renewedAtWeek != null) 'renewed_at_week': renewedAtWeek,
      if (pastCyclePaymentsJson != null)
        'past_cycle_payments_json': pastCyclePaymentsJson,
      if (isArchived != null) 'is_archived': isArchived,
      if (carriedPaid != null) 'carried_paid': carriedPaid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomersCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<String>? name,
    Value<String>? phone,
    Value<double>? disbursed,
    Value<double>? originalAmount,
    Value<String>? disbursedDate,
    Value<String?>? startWeekId,
    Value<bool>? isVillageDivider,
    Value<String>? villageName,
    Value<String?>? villageId,
    Value<int>? rowOrder,
    Value<String?>? renewedAtWeek,
    Value<String?>? pastCyclePaymentsJson,
    Value<bool>? isArchived,
    Value<double>? carriedPaid,
    Value<int>? rowid,
  }) {
    return LocalCustomersCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      disbursed: disbursed ?? this.disbursed,
      originalAmount: originalAmount ?? this.originalAmount,
      disbursedDate: disbursedDate ?? this.disbursedDate,
      startWeekId: startWeekId ?? this.startWeekId,
      isVillageDivider: isVillageDivider ?? this.isVillageDivider,
      villageName: villageName ?? this.villageName,
      villageId: villageId ?? this.villageId,
      rowOrder: rowOrder ?? this.rowOrder,
      renewedAtWeek: renewedAtWeek ?? this.renewedAtWeek,
      pastCyclePaymentsJson:
          pastCyclePaymentsJson ?? this.pastCyclePaymentsJson,
      isArchived: isArchived ?? this.isArchived,
      carriedPaid: carriedPaid ?? this.carriedPaid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (disbursed.present) {
      map['disbursed'] = Variable<double>(disbursed.value);
    }
    if (originalAmount.present) {
      map['original_amount'] = Variable<double>(originalAmount.value);
    }
    if (disbursedDate.present) {
      map['disbursed_date'] = Variable<String>(disbursedDate.value);
    }
    if (startWeekId.present) {
      map['start_week_id'] = Variable<String>(startWeekId.value);
    }
    if (isVillageDivider.present) {
      map['is_village_divider'] = Variable<bool>(isVillageDivider.value);
    }
    if (villageName.present) {
      map['village_name'] = Variable<String>(villageName.value);
    }
    if (villageId.present) {
      map['village_id'] = Variable<String>(villageId.value);
    }
    if (rowOrder.present) {
      map['row_order'] = Variable<int>(rowOrder.value);
    }
    if (renewedAtWeek.present) {
      map['renewed_at_week'] = Variable<String>(renewedAtWeek.value);
    }
    if (pastCyclePaymentsJson.present) {
      map['past_cycle_payments_json'] = Variable<String>(
        pastCyclePaymentsJson.value,
      );
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (carriedPaid.present) {
      map['carried_paid'] = Variable<double>(carriedPaid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomersCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('disbursed: $disbursed, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('disbursedDate: $disbursedDate, ')
          ..write('startWeekId: $startWeekId, ')
          ..write('isVillageDivider: $isVillageDivider, ')
          ..write('villageName: $villageName, ')
          ..write('villageId: $villageId, ')
          ..write('rowOrder: $rowOrder, ')
          ..write('renewedAtWeek: $renewedAtWeek, ')
          ..write('pastCyclePaymentsJson: $pastCyclePaymentsJson, ')
          ..write('isArchived: $isArchived, ')
          ..write('carriedPaid: $carriedPaid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWeeksTable extends LocalWeeks
    with TableInfo<$LocalWeeksTable, LocalWeek> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWeeksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colIndexMeta = const VerificationMeta(
    'colIndex',
  );
  @override
  late final GeneratedColumn<int> colIndex = GeneratedColumn<int>(
    'col_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekDateMeta = const VerificationMeta(
    'weekDate',
  );
  @override
  late final GeneratedColumn<String> weekDate = GeneratedColumn<String>(
    'week_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    id,
    colIndex,
    label,
    weekDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_weeks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWeek> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('col_index')) {
      context.handle(
        _colIndexMeta,
        colIndex.isAcceptableOrUnknown(data['col_index']!, _colIndexMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('week_date')) {
      context.handle(
        _weekDateMeta,
        weekDate.isAcceptableOrUnknown(data['week_date']!, _weekDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalWeek map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWeek(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      colIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}col_index'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      weekDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_date'],
      )!,
    );
  }

  @override
  $LocalWeeksTable createAlias(String alias) {
    return $LocalWeeksTable(attachedDatabase, alias);
  }
}

class LocalWeek extends DataClass implements Insertable<LocalWeek> {
  final String tenantEmail;
  final String id;
  final int colIndex;
  final String label;
  final String weekDate;
  const LocalWeek({
    required this.tenantEmail,
    required this.id,
    required this.colIndex,
    required this.label,
    required this.weekDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['col_index'] = Variable<int>(colIndex);
    map['label'] = Variable<String>(label);
    map['week_date'] = Variable<String>(weekDate);
    return map;
  }

  LocalWeeksCompanion toCompanion(bool nullToAbsent) {
    return LocalWeeksCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      colIndex: Value(colIndex),
      label: Value(label),
      weekDate: Value(weekDate),
    );
  }

  factory LocalWeek.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWeek(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      colIndex: serializer.fromJson<int>(json['colIndex']),
      label: serializer.fromJson<String>(json['label']),
      weekDate: serializer.fromJson<String>(json['weekDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'colIndex': serializer.toJson<int>(colIndex),
      'label': serializer.toJson<String>(label),
      'weekDate': serializer.toJson<String>(weekDate),
    };
  }

  LocalWeek copyWith({
    String? tenantEmail,
    String? id,
    int? colIndex,
    String? label,
    String? weekDate,
  }) => LocalWeek(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    colIndex: colIndex ?? this.colIndex,
    label: label ?? this.label,
    weekDate: weekDate ?? this.weekDate,
  );
  LocalWeek copyWithCompanion(LocalWeeksCompanion data) {
    return LocalWeek(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      colIndex: data.colIndex.present ? data.colIndex.value : this.colIndex,
      label: data.label.present ? data.label.value : this.label,
      weekDate: data.weekDate.present ? data.weekDate.value : this.weekDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWeek(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('colIndex: $colIndex, ')
          ..write('label: $label, ')
          ..write('weekDate: $weekDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tenantEmail, id, colIndex, label, weekDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWeek &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.colIndex == this.colIndex &&
          other.label == this.label &&
          other.weekDate == this.weekDate);
}

class LocalWeeksCompanion extends UpdateCompanion<LocalWeek> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<int> colIndex;
  final Value<String> label;
  final Value<String> weekDate;
  final Value<int> rowid;
  const LocalWeeksCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.colIndex = const Value.absent(),
    this.label = const Value.absent(),
    this.weekDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWeeksCompanion.insert({
    required String tenantEmail,
    required String id,
    this.colIndex = const Value.absent(),
    required String label,
    this.weekDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       label = Value(label);
  static Insertable<LocalWeek> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<int>? colIndex,
    Expression<String>? label,
    Expression<String>? weekDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (colIndex != null) 'col_index': colIndex,
      if (label != null) 'label': label,
      if (weekDate != null) 'week_date': weekDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWeeksCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<int>? colIndex,
    Value<String>? label,
    Value<String>? weekDate,
    Value<int>? rowid,
  }) {
    return LocalWeeksCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      colIndex: colIndex ?? this.colIndex,
      label: label ?? this.label,
      weekDate: weekDate ?? this.weekDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (colIndex.present) {
      map['col_index'] = Variable<int>(colIndex.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (weekDate.present) {
      map['week_date'] = Variable<String>(weekDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWeeksCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('colIndex: $colIndex, ')
          ..write('label: $label, ')
          ..write('weekDate: $weekDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPaymentsTable extends LocalPayments
    with TableInfo<$LocalPaymentsTable, LocalPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekIdMeta = const VerificationMeta('weekId');
  @override
  late final GeneratedColumn<String> weekId = GeneratedColumn<String>(
    'week_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    customerId,
    weekId,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('week_id')) {
      context.handle(
        _weekIdMeta,
        weekId.isAcceptableOrUnknown(data['week_id']!, _weekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_weekIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, customerId, weekId};
  @override
  LocalPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPayment(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      weekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $LocalPaymentsTable createAlias(String alias) {
    return $LocalPaymentsTable(attachedDatabase, alias);
  }
}

class LocalPayment extends DataClass implements Insertable<LocalPayment> {
  final String tenantEmail;
  final String customerId;
  final String weekId;
  final double amount;
  const LocalPayment({
    required this.tenantEmail,
    required this.customerId,
    required this.weekId,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['customer_id'] = Variable<String>(customerId);
    map['week_id'] = Variable<String>(weekId);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  LocalPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LocalPaymentsCompanion(
      tenantEmail: Value(tenantEmail),
      customerId: Value(customerId),
      weekId: Value(weekId),
      amount: Value(amount),
    );
  }

  factory LocalPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPayment(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      customerId: serializer.fromJson<String>(json['customerId']),
      weekId: serializer.fromJson<String>(json['weekId']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'customerId': serializer.toJson<String>(customerId),
      'weekId': serializer.toJson<String>(weekId),
      'amount': serializer.toJson<double>(amount),
    };
  }

  LocalPayment copyWith({
    String? tenantEmail,
    String? customerId,
    String? weekId,
    double? amount,
  }) => LocalPayment(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    customerId: customerId ?? this.customerId,
    weekId: weekId ?? this.weekId,
    amount: amount ?? this.amount,
  );
  LocalPayment copyWithCompanion(LocalPaymentsCompanion data) {
    return LocalPayment(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      weekId: data.weekId.present ? data.weekId.value : this.weekId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPayment(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('customerId: $customerId, ')
          ..write('weekId: $weekId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tenantEmail, customerId, weekId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPayment &&
          other.tenantEmail == this.tenantEmail &&
          other.customerId == this.customerId &&
          other.weekId == this.weekId &&
          other.amount == this.amount);
}

class LocalPaymentsCompanion extends UpdateCompanion<LocalPayment> {
  final Value<String> tenantEmail;
  final Value<String> customerId;
  final Value<String> weekId;
  final Value<double> amount;
  final Value<int> rowid;
  const LocalPaymentsCompanion({
    this.tenantEmail = const Value.absent(),
    this.customerId = const Value.absent(),
    this.weekId = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPaymentsCompanion.insert({
    required String tenantEmail,
    required String customerId,
    required String weekId,
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       customerId = Value(customerId),
       weekId = Value(weekId);
  static Insertable<LocalPayment> custom({
    Expression<String>? tenantEmail,
    Expression<String>? customerId,
    Expression<String>? weekId,
    Expression<double>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (customerId != null) 'customer_id': customerId,
      if (weekId != null) 'week_id': weekId,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPaymentsCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? customerId,
    Value<String>? weekId,
    Value<double>? amount,
    Value<int>? rowid,
  }) {
    return LocalPaymentsCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      customerId: customerId ?? this.customerId,
      weekId: weekId ?? this.weekId,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (weekId.present) {
      map['week_id'] = Variable<String>(weekId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPaymentsCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('customerId: $customerId, ')
          ..write('weekId: $weekId, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalReconciliationsTable extends LocalReconciliations
    with TableInfo<$LocalReconciliationsTable, LocalReconciliation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReconciliationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekIdMeta = const VerificationMeta('weekId');
  @override
  late final GeneratedColumn<String> weekId = GeneratedColumn<String>(
    'week_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevCashMeta = const VerificationMeta(
    'prevCash',
  );
  @override
  late final GeneratedColumn<double> prevCash = GeneratedColumn<double>(
    'prev_cash',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expensesMeta = const VerificationMeta(
    'expenses',
  );
  @override
  late final GeneratedColumn<double> expenses = GeneratedColumn<double>(
    'expenses',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _amountGivenMeta = const VerificationMeta(
    'amountGiven',
  );
  @override
  late final GeneratedColumn<double> amountGiven = GeneratedColumn<double>(
    'amount_given',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _salariesMeta = const VerificationMeta(
    'salaries',
  );
  @override
  late final GeneratedColumn<double> salaries = GeneratedColumn<double>(
    'salaries',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _collectionsSnapshotMeta =
      const VerificationMeta('collectionsSnapshot');
  @override
  late final GeneratedColumn<double> collectionsSnapshot =
      GeneratedColumn<double>(
        'collections_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    weekId,
    prevCash,
    expenses,
    amountGiven,
    salaries,
    notes,
    collectionsSnapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_reconciliations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReconciliation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('week_id')) {
      context.handle(
        _weekIdMeta,
        weekId.isAcceptableOrUnknown(data['week_id']!, _weekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_weekIdMeta);
    }
    if (data.containsKey('prev_cash')) {
      context.handle(
        _prevCashMeta,
        prevCash.isAcceptableOrUnknown(data['prev_cash']!, _prevCashMeta),
      );
    }
    if (data.containsKey('expenses')) {
      context.handle(
        _expensesMeta,
        expenses.isAcceptableOrUnknown(data['expenses']!, _expensesMeta),
      );
    }
    if (data.containsKey('amount_given')) {
      context.handle(
        _amountGivenMeta,
        amountGiven.isAcceptableOrUnknown(
          data['amount_given']!,
          _amountGivenMeta,
        ),
      );
    }
    if (data.containsKey('salaries')) {
      context.handle(
        _salariesMeta,
        salaries.isAcceptableOrUnknown(data['salaries']!, _salariesMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('collections_snapshot')) {
      context.handle(
        _collectionsSnapshotMeta,
        collectionsSnapshot.isAcceptableOrUnknown(
          data['collections_snapshot']!,
          _collectionsSnapshotMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, weekId};
  @override
  LocalReconciliation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReconciliation(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      weekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_id'],
      )!,
      prevCash: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prev_cash'],
      ),
      expenses: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}expenses'],
      )!,
      amountGiven: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount_given'],
      )!,
      salaries: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}salaries'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      collectionsSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}collections_snapshot'],
      ),
    );
  }

  @override
  $LocalReconciliationsTable createAlias(String alias) {
    return $LocalReconciliationsTable(attachedDatabase, alias);
  }
}

class LocalReconciliation extends DataClass
    implements Insertable<LocalReconciliation> {
  final String tenantEmail;
  final String weekId;
  final double? prevCash;
  final double expenses;
  final double amountGiven;
  final double salaries;
  final String notes;
  final double? collectionsSnapshot;
  const LocalReconciliation({
    required this.tenantEmail,
    required this.weekId,
    this.prevCash,
    required this.expenses,
    required this.amountGiven,
    required this.salaries,
    required this.notes,
    this.collectionsSnapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['week_id'] = Variable<String>(weekId);
    if (!nullToAbsent || prevCash != null) {
      map['prev_cash'] = Variable<double>(prevCash);
    }
    map['expenses'] = Variable<double>(expenses);
    map['amount_given'] = Variable<double>(amountGiven);
    map['salaries'] = Variable<double>(salaries);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || collectionsSnapshot != null) {
      map['collections_snapshot'] = Variable<double>(collectionsSnapshot);
    }
    return map;
  }

  LocalReconciliationsCompanion toCompanion(bool nullToAbsent) {
    return LocalReconciliationsCompanion(
      tenantEmail: Value(tenantEmail),
      weekId: Value(weekId),
      prevCash: prevCash == null && nullToAbsent
          ? const Value.absent()
          : Value(prevCash),
      expenses: Value(expenses),
      amountGiven: Value(amountGiven),
      salaries: Value(salaries),
      notes: Value(notes),
      collectionsSnapshot: collectionsSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(collectionsSnapshot),
    );
  }

  factory LocalReconciliation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReconciliation(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      weekId: serializer.fromJson<String>(json['weekId']),
      prevCash: serializer.fromJson<double?>(json['prevCash']),
      expenses: serializer.fromJson<double>(json['expenses']),
      amountGiven: serializer.fromJson<double>(json['amountGiven']),
      salaries: serializer.fromJson<double>(json['salaries']),
      notes: serializer.fromJson<String>(json['notes']),
      collectionsSnapshot: serializer.fromJson<double?>(
        json['collectionsSnapshot'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'weekId': serializer.toJson<String>(weekId),
      'prevCash': serializer.toJson<double?>(prevCash),
      'expenses': serializer.toJson<double>(expenses),
      'amountGiven': serializer.toJson<double>(amountGiven),
      'salaries': serializer.toJson<double>(salaries),
      'notes': serializer.toJson<String>(notes),
      'collectionsSnapshot': serializer.toJson<double?>(collectionsSnapshot),
    };
  }

  LocalReconciliation copyWith({
    String? tenantEmail,
    String? weekId,
    Value<double?> prevCash = const Value.absent(),
    double? expenses,
    double? amountGiven,
    double? salaries,
    String? notes,
    Value<double?> collectionsSnapshot = const Value.absent(),
  }) => LocalReconciliation(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    weekId: weekId ?? this.weekId,
    prevCash: prevCash.present ? prevCash.value : this.prevCash,
    expenses: expenses ?? this.expenses,
    amountGiven: amountGiven ?? this.amountGiven,
    salaries: salaries ?? this.salaries,
    notes: notes ?? this.notes,
    collectionsSnapshot: collectionsSnapshot.present
        ? collectionsSnapshot.value
        : this.collectionsSnapshot,
  );
  LocalReconciliation copyWithCompanion(LocalReconciliationsCompanion data) {
    return LocalReconciliation(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      weekId: data.weekId.present ? data.weekId.value : this.weekId,
      prevCash: data.prevCash.present ? data.prevCash.value : this.prevCash,
      expenses: data.expenses.present ? data.expenses.value : this.expenses,
      amountGiven: data.amountGiven.present
          ? data.amountGiven.value
          : this.amountGiven,
      salaries: data.salaries.present ? data.salaries.value : this.salaries,
      notes: data.notes.present ? data.notes.value : this.notes,
      collectionsSnapshot: data.collectionsSnapshot.present
          ? data.collectionsSnapshot.value
          : this.collectionsSnapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReconciliation(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('weekId: $weekId, ')
          ..write('prevCash: $prevCash, ')
          ..write('expenses: $expenses, ')
          ..write('amountGiven: $amountGiven, ')
          ..write('salaries: $salaries, ')
          ..write('notes: $notes, ')
          ..write('collectionsSnapshot: $collectionsSnapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    weekId,
    prevCash,
    expenses,
    amountGiven,
    salaries,
    notes,
    collectionsSnapshot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReconciliation &&
          other.tenantEmail == this.tenantEmail &&
          other.weekId == this.weekId &&
          other.prevCash == this.prevCash &&
          other.expenses == this.expenses &&
          other.amountGiven == this.amountGiven &&
          other.salaries == this.salaries &&
          other.notes == this.notes &&
          other.collectionsSnapshot == this.collectionsSnapshot);
}

class LocalReconciliationsCompanion
    extends UpdateCompanion<LocalReconciliation> {
  final Value<String> tenantEmail;
  final Value<String> weekId;
  final Value<double?> prevCash;
  final Value<double> expenses;
  final Value<double> amountGiven;
  final Value<double> salaries;
  final Value<String> notes;
  final Value<double?> collectionsSnapshot;
  final Value<int> rowid;
  const LocalReconciliationsCompanion({
    this.tenantEmail = const Value.absent(),
    this.weekId = const Value.absent(),
    this.prevCash = const Value.absent(),
    this.expenses = const Value.absent(),
    this.amountGiven = const Value.absent(),
    this.salaries = const Value.absent(),
    this.notes = const Value.absent(),
    this.collectionsSnapshot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalReconciliationsCompanion.insert({
    required String tenantEmail,
    required String weekId,
    this.prevCash = const Value.absent(),
    this.expenses = const Value.absent(),
    this.amountGiven = const Value.absent(),
    this.salaries = const Value.absent(),
    this.notes = const Value.absent(),
    this.collectionsSnapshot = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       weekId = Value(weekId);
  static Insertable<LocalReconciliation> custom({
    Expression<String>? tenantEmail,
    Expression<String>? weekId,
    Expression<double>? prevCash,
    Expression<double>? expenses,
    Expression<double>? amountGiven,
    Expression<double>? salaries,
    Expression<String>? notes,
    Expression<double>? collectionsSnapshot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (weekId != null) 'week_id': weekId,
      if (prevCash != null) 'prev_cash': prevCash,
      if (expenses != null) 'expenses': expenses,
      if (amountGiven != null) 'amount_given': amountGiven,
      if (salaries != null) 'salaries': salaries,
      if (notes != null) 'notes': notes,
      if (collectionsSnapshot != null)
        'collections_snapshot': collectionsSnapshot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalReconciliationsCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? weekId,
    Value<double?>? prevCash,
    Value<double>? expenses,
    Value<double>? amountGiven,
    Value<double>? salaries,
    Value<String>? notes,
    Value<double?>? collectionsSnapshot,
    Value<int>? rowid,
  }) {
    return LocalReconciliationsCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      weekId: weekId ?? this.weekId,
      prevCash: prevCash ?? this.prevCash,
      expenses: expenses ?? this.expenses,
      amountGiven: amountGiven ?? this.amountGiven,
      salaries: salaries ?? this.salaries,
      notes: notes ?? this.notes,
      collectionsSnapshot: collectionsSnapshot ?? this.collectionsSnapshot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (weekId.present) {
      map['week_id'] = Variable<String>(weekId.value);
    }
    if (prevCash.present) {
      map['prev_cash'] = Variable<double>(prevCash.value);
    }
    if (expenses.present) {
      map['expenses'] = Variable<double>(expenses.value);
    }
    if (amountGiven.present) {
      map['amount_given'] = Variable<double>(amountGiven.value);
    }
    if (salaries.present) {
      map['salaries'] = Variable<double>(salaries.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (collectionsSnapshot.present) {
      map['collections_snapshot'] = Variable<double>(collectionsSnapshot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReconciliationsCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('weekId: $weekId, ')
          ..write('prevCash: $prevCash, ')
          ..write('expenses: $expenses, ')
          ..write('amountGiven: $amountGiven, ')
          ..write('salaries: $salaries, ')
          ..write('notes: $notes, ')
          ..write('collectionsSnapshot: $collectionsSnapshot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalLoanArchiveTable extends LocalLoanArchive
    with TableInfo<$LocalLoanArchiveTable, LocalLoanArchiveData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalLoanArchiveTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalCustomerIdMeta =
      const VerificationMeta('originalCustomerId');
  @override
  late final GeneratedColumn<String> originalCustomerId =
      GeneratedColumn<String>(
        'original_customer_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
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
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _villageNameMeta = const VerificationMeta(
    'villageName',
  );
  @override
  late final GeneratedColumn<String> villageName = GeneratedColumn<String>(
    'village_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _villageIdMeta = const VerificationMeta(
    'villageId',
  );
  @override
  late final GeneratedColumn<String> villageId = GeneratedColumn<String>(
    'village_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disbursedMeta = const VerificationMeta(
    'disbursed',
  );
  @override
  late final GeneratedColumn<double> disbursed = GeneratedColumn<double>(
    'disbursed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _originalAmountMeta = const VerificationMeta(
    'originalAmount',
  );
  @override
  late final GeneratedColumn<double> originalAmount = GeneratedColumn<double>(
    'original_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalRepaidMeta = const VerificationMeta(
    'totalRepaid',
  );
  @override
  late final GeneratedColumn<double> totalRepaid = GeneratedColumn<double>(
    'total_repaid',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _finalBalanceMeta = const VerificationMeta(
    'finalBalance',
  );
  @override
  late final GeneratedColumn<double> finalBalance = GeneratedColumn<double>(
    'final_balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Paid Off'),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateArchivedMeta = const VerificationMeta(
    'dateArchived',
  );
  @override
  late final GeneratedColumn<String> dateArchived = GeneratedColumn<String>(
    'date_archived',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paymentsSnapshotJsonMeta =
      const VerificationMeta('paymentsSnapshotJson');
  @override
  late final GeneratedColumn<String> paymentsSnapshotJson =
      GeneratedColumn<String>(
        'payments_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    id,
    originalCustomerId,
    name,
    phone,
    villageName,
    villageId,
    disbursed,
    originalAmount,
    totalRepaid,
    finalBalance,
    status,
    reason,
    dateArchived,
    paymentsSnapshotJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_loan_archive';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLoanArchiveData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('original_customer_id')) {
      context.handle(
        _originalCustomerIdMeta,
        originalCustomerId.isAcceptableOrUnknown(
          data['original_customer_id']!,
          _originalCustomerIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('village_name')) {
      context.handle(
        _villageNameMeta,
        villageName.isAcceptableOrUnknown(
          data['village_name']!,
          _villageNameMeta,
        ),
      );
    }
    if (data.containsKey('village_id')) {
      context.handle(
        _villageIdMeta,
        villageId.isAcceptableOrUnknown(data['village_id']!, _villageIdMeta),
      );
    }
    if (data.containsKey('disbursed')) {
      context.handle(
        _disbursedMeta,
        disbursed.isAcceptableOrUnknown(data['disbursed']!, _disbursedMeta),
      );
    }
    if (data.containsKey('original_amount')) {
      context.handle(
        _originalAmountMeta,
        originalAmount.isAcceptableOrUnknown(
          data['original_amount']!,
          _originalAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_repaid')) {
      context.handle(
        _totalRepaidMeta,
        totalRepaid.isAcceptableOrUnknown(
          data['total_repaid']!,
          _totalRepaidMeta,
        ),
      );
    }
    if (data.containsKey('final_balance')) {
      context.handle(
        _finalBalanceMeta,
        finalBalance.isAcceptableOrUnknown(
          data['final_balance']!,
          _finalBalanceMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('date_archived')) {
      context.handle(
        _dateArchivedMeta,
        dateArchived.isAcceptableOrUnknown(
          data['date_archived']!,
          _dateArchivedMeta,
        ),
      );
    }
    if (data.containsKey('payments_snapshot_json')) {
      context.handle(
        _paymentsSnapshotJsonMeta,
        paymentsSnapshotJson.isAcceptableOrUnknown(
          data['payments_snapshot_json']!,
          _paymentsSnapshotJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalLoanArchiveData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLoanArchiveData(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      originalCustomerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_customer_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      villageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village_name'],
      )!,
      villageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}village_id'],
      ),
      disbursed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}disbursed'],
      )!,
      originalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}original_amount'],
      )!,
      totalRepaid: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_repaid'],
      )!,
      finalBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}final_balance'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      dateArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_archived'],
      )!,
      paymentsSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payments_snapshot_json'],
      )!,
    );
  }

  @override
  $LocalLoanArchiveTable createAlias(String alias) {
    return $LocalLoanArchiveTable(attachedDatabase, alias);
  }
}

class LocalLoanArchiveData extends DataClass
    implements Insertable<LocalLoanArchiveData> {
  final String tenantEmail;
  final String id;
  final String originalCustomerId;
  final String name;
  final String phone;
  final String villageName;
  final String? villageId;
  final double disbursed;
  final double originalAmount;
  final double totalRepaid;
  final double finalBalance;
  final String status;
  final String reason;
  final String dateArchived;
  final String paymentsSnapshotJson;
  const LocalLoanArchiveData({
    required this.tenantEmail,
    required this.id,
    required this.originalCustomerId,
    required this.name,
    required this.phone,
    required this.villageName,
    this.villageId,
    required this.disbursed,
    required this.originalAmount,
    required this.totalRepaid,
    required this.finalBalance,
    required this.status,
    required this.reason,
    required this.dateArchived,
    required this.paymentsSnapshotJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['original_customer_id'] = Variable<String>(originalCustomerId);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['village_name'] = Variable<String>(villageName);
    if (!nullToAbsent || villageId != null) {
      map['village_id'] = Variable<String>(villageId);
    }
    map['disbursed'] = Variable<double>(disbursed);
    map['original_amount'] = Variable<double>(originalAmount);
    map['total_repaid'] = Variable<double>(totalRepaid);
    map['final_balance'] = Variable<double>(finalBalance);
    map['status'] = Variable<String>(status);
    map['reason'] = Variable<String>(reason);
    map['date_archived'] = Variable<String>(dateArchived);
    map['payments_snapshot_json'] = Variable<String>(paymentsSnapshotJson);
    return map;
  }

  LocalLoanArchiveCompanion toCompanion(bool nullToAbsent) {
    return LocalLoanArchiveCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      originalCustomerId: Value(originalCustomerId),
      name: Value(name),
      phone: Value(phone),
      villageName: Value(villageName),
      villageId: villageId == null && nullToAbsent
          ? const Value.absent()
          : Value(villageId),
      disbursed: Value(disbursed),
      originalAmount: Value(originalAmount),
      totalRepaid: Value(totalRepaid),
      finalBalance: Value(finalBalance),
      status: Value(status),
      reason: Value(reason),
      dateArchived: Value(dateArchived),
      paymentsSnapshotJson: Value(paymentsSnapshotJson),
    );
  }

  factory LocalLoanArchiveData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLoanArchiveData(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      originalCustomerId: serializer.fromJson<String>(
        json['originalCustomerId'],
      ),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      villageName: serializer.fromJson<String>(json['villageName']),
      villageId: serializer.fromJson<String?>(json['villageId']),
      disbursed: serializer.fromJson<double>(json['disbursed']),
      originalAmount: serializer.fromJson<double>(json['originalAmount']),
      totalRepaid: serializer.fromJson<double>(json['totalRepaid']),
      finalBalance: serializer.fromJson<double>(json['finalBalance']),
      status: serializer.fromJson<String>(json['status']),
      reason: serializer.fromJson<String>(json['reason']),
      dateArchived: serializer.fromJson<String>(json['dateArchived']),
      paymentsSnapshotJson: serializer.fromJson<String>(
        json['paymentsSnapshotJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'originalCustomerId': serializer.toJson<String>(originalCustomerId),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'villageName': serializer.toJson<String>(villageName),
      'villageId': serializer.toJson<String?>(villageId),
      'disbursed': serializer.toJson<double>(disbursed),
      'originalAmount': serializer.toJson<double>(originalAmount),
      'totalRepaid': serializer.toJson<double>(totalRepaid),
      'finalBalance': serializer.toJson<double>(finalBalance),
      'status': serializer.toJson<String>(status),
      'reason': serializer.toJson<String>(reason),
      'dateArchived': serializer.toJson<String>(dateArchived),
      'paymentsSnapshotJson': serializer.toJson<String>(paymentsSnapshotJson),
    };
  }

  LocalLoanArchiveData copyWith({
    String? tenantEmail,
    String? id,
    String? originalCustomerId,
    String? name,
    String? phone,
    String? villageName,
    Value<String?> villageId = const Value.absent(),
    double? disbursed,
    double? originalAmount,
    double? totalRepaid,
    double? finalBalance,
    String? status,
    String? reason,
    String? dateArchived,
    String? paymentsSnapshotJson,
  }) => LocalLoanArchiveData(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    originalCustomerId: originalCustomerId ?? this.originalCustomerId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    villageName: villageName ?? this.villageName,
    villageId: villageId.present ? villageId.value : this.villageId,
    disbursed: disbursed ?? this.disbursed,
    originalAmount: originalAmount ?? this.originalAmount,
    totalRepaid: totalRepaid ?? this.totalRepaid,
    finalBalance: finalBalance ?? this.finalBalance,
    status: status ?? this.status,
    reason: reason ?? this.reason,
    dateArchived: dateArchived ?? this.dateArchived,
    paymentsSnapshotJson: paymentsSnapshotJson ?? this.paymentsSnapshotJson,
  );
  LocalLoanArchiveData copyWithCompanion(LocalLoanArchiveCompanion data) {
    return LocalLoanArchiveData(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      originalCustomerId: data.originalCustomerId.present
          ? data.originalCustomerId.value
          : this.originalCustomerId,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      villageName: data.villageName.present
          ? data.villageName.value
          : this.villageName,
      villageId: data.villageId.present ? data.villageId.value : this.villageId,
      disbursed: data.disbursed.present ? data.disbursed.value : this.disbursed,
      originalAmount: data.originalAmount.present
          ? data.originalAmount.value
          : this.originalAmount,
      totalRepaid: data.totalRepaid.present
          ? data.totalRepaid.value
          : this.totalRepaid,
      finalBalance: data.finalBalance.present
          ? data.finalBalance.value
          : this.finalBalance,
      status: data.status.present ? data.status.value : this.status,
      reason: data.reason.present ? data.reason.value : this.reason,
      dateArchived: data.dateArchived.present
          ? data.dateArchived.value
          : this.dateArchived,
      paymentsSnapshotJson: data.paymentsSnapshotJson.present
          ? data.paymentsSnapshotJson.value
          : this.paymentsSnapshotJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLoanArchiveData(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('originalCustomerId: $originalCustomerId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('villageName: $villageName, ')
          ..write('villageId: $villageId, ')
          ..write('disbursed: $disbursed, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('totalRepaid: $totalRepaid, ')
          ..write('finalBalance: $finalBalance, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('dateArchived: $dateArchived, ')
          ..write('paymentsSnapshotJson: $paymentsSnapshotJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    id,
    originalCustomerId,
    name,
    phone,
    villageName,
    villageId,
    disbursed,
    originalAmount,
    totalRepaid,
    finalBalance,
    status,
    reason,
    dateArchived,
    paymentsSnapshotJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLoanArchiveData &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.originalCustomerId == this.originalCustomerId &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.villageName == this.villageName &&
          other.villageId == this.villageId &&
          other.disbursed == this.disbursed &&
          other.originalAmount == this.originalAmount &&
          other.totalRepaid == this.totalRepaid &&
          other.finalBalance == this.finalBalance &&
          other.status == this.status &&
          other.reason == this.reason &&
          other.dateArchived == this.dateArchived &&
          other.paymentsSnapshotJson == this.paymentsSnapshotJson);
}

class LocalLoanArchiveCompanion extends UpdateCompanion<LocalLoanArchiveData> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<String> originalCustomerId;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> villageName;
  final Value<String?> villageId;
  final Value<double> disbursed;
  final Value<double> originalAmount;
  final Value<double> totalRepaid;
  final Value<double> finalBalance;
  final Value<String> status;
  final Value<String> reason;
  final Value<String> dateArchived;
  final Value<String> paymentsSnapshotJson;
  final Value<int> rowid;
  const LocalLoanArchiveCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.originalCustomerId = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.villageName = const Value.absent(),
    this.villageId = const Value.absent(),
    this.disbursed = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.totalRepaid = const Value.absent(),
    this.finalBalance = const Value.absent(),
    this.status = const Value.absent(),
    this.reason = const Value.absent(),
    this.dateArchived = const Value.absent(),
    this.paymentsSnapshotJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalLoanArchiveCompanion.insert({
    required String tenantEmail,
    required String id,
    this.originalCustomerId = const Value.absent(),
    required String name,
    this.phone = const Value.absent(),
    this.villageName = const Value.absent(),
    this.villageId = const Value.absent(),
    this.disbursed = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.totalRepaid = const Value.absent(),
    this.finalBalance = const Value.absent(),
    this.status = const Value.absent(),
    this.reason = const Value.absent(),
    this.dateArchived = const Value.absent(),
    this.paymentsSnapshotJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       name = Value(name);
  static Insertable<LocalLoanArchiveData> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<String>? originalCustomerId,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? villageName,
    Expression<String>? villageId,
    Expression<double>? disbursed,
    Expression<double>? originalAmount,
    Expression<double>? totalRepaid,
    Expression<double>? finalBalance,
    Expression<String>? status,
    Expression<String>? reason,
    Expression<String>? dateArchived,
    Expression<String>? paymentsSnapshotJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (originalCustomerId != null)
        'original_customer_id': originalCustomerId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (villageName != null) 'village_name': villageName,
      if (villageId != null) 'village_id': villageId,
      if (disbursed != null) 'disbursed': disbursed,
      if (originalAmount != null) 'original_amount': originalAmount,
      if (totalRepaid != null) 'total_repaid': totalRepaid,
      if (finalBalance != null) 'final_balance': finalBalance,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
      if (dateArchived != null) 'date_archived': dateArchived,
      if (paymentsSnapshotJson != null)
        'payments_snapshot_json': paymentsSnapshotJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalLoanArchiveCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<String>? originalCustomerId,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? villageName,
    Value<String?>? villageId,
    Value<double>? disbursed,
    Value<double>? originalAmount,
    Value<double>? totalRepaid,
    Value<double>? finalBalance,
    Value<String>? status,
    Value<String>? reason,
    Value<String>? dateArchived,
    Value<String>? paymentsSnapshotJson,
    Value<int>? rowid,
  }) {
    return LocalLoanArchiveCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      originalCustomerId: originalCustomerId ?? this.originalCustomerId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      villageName: villageName ?? this.villageName,
      villageId: villageId ?? this.villageId,
      disbursed: disbursed ?? this.disbursed,
      originalAmount: originalAmount ?? this.originalAmount,
      totalRepaid: totalRepaid ?? this.totalRepaid,
      finalBalance: finalBalance ?? this.finalBalance,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      dateArchived: dateArchived ?? this.dateArchived,
      paymentsSnapshotJson: paymentsSnapshotJson ?? this.paymentsSnapshotJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (originalCustomerId.present) {
      map['original_customer_id'] = Variable<String>(originalCustomerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (villageName.present) {
      map['village_name'] = Variable<String>(villageName.value);
    }
    if (villageId.present) {
      map['village_id'] = Variable<String>(villageId.value);
    }
    if (disbursed.present) {
      map['disbursed'] = Variable<double>(disbursed.value);
    }
    if (originalAmount.present) {
      map['original_amount'] = Variable<double>(originalAmount.value);
    }
    if (totalRepaid.present) {
      map['total_repaid'] = Variable<double>(totalRepaid.value);
    }
    if (finalBalance.present) {
      map['final_balance'] = Variable<double>(finalBalance.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (dateArchived.present) {
      map['date_archived'] = Variable<String>(dateArchived.value);
    }
    if (paymentsSnapshotJson.present) {
      map['payments_snapshot_json'] = Variable<String>(
        paymentsSnapshotJson.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalLoanArchiveCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('originalCustomerId: $originalCustomerId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('villageName: $villageName, ')
          ..write('villageId: $villageId, ')
          ..write('disbursed: $disbursed, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('totalRepaid: $totalRepaid, ')
          ..write('finalBalance: $finalBalance, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('dateArchived: $dateArchived, ')
          ..write('paymentsSnapshotJson: $paymentsSnapshotJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPeriodsTable extends LocalPeriods
    with TableInfo<$LocalPeriodsTable, LocalPeriod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodNoMeta = const VerificationMeta(
    'periodNo',
  );
  @override
  late final GeneratedColumn<int> periodNo = GeneratedColumn<int>(
    'period_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startWeekIdMeta = const VerificationMeta(
    'startWeekId',
  );
  @override
  late final GeneratedColumn<String> startWeekId = GeneratedColumn<String>(
    'start_week_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endWeekIdMeta = const VerificationMeta(
    'endWeekId',
  );
  @override
  late final GeneratedColumn<String> endWeekId = GeneratedColumn<String>(
    'end_week_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startColMeta = const VerificationMeta(
    'startCol',
  );
  @override
  late final GeneratedColumn<int> startCol = GeneratedColumn<int>(
    'start_col',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _endColMeta = const VerificationMeta('endCol');
  @override
  late final GeneratedColumn<int> endCol = GeneratedColumn<int>(
    'end_col',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('closed'),
  );
  static const VerificationMeta _totalsJsonMeta = const VerificationMeta(
    'totalsJson',
  );
  @override
  late final GeneratedColumn<String> totalsJson = GeneratedColumn<String>(
    'totals_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _pdfPathMeta = const VerificationMeta(
    'pdfPath',
  );
  @override
  late final GeneratedColumn<String> pdfPath = GeneratedColumn<String>(
    'pdf_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sheetPathMeta = const VerificationMeta(
    'sheetPath',
  );
  @override
  late final GeneratedColumn<String> sheetPath = GeneratedColumn<String>(
    'sheet_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonPathMeta = const VerificationMeta(
    'jsonPath',
  );
  @override
  late final GeneratedColumn<String> jsonPath = GeneratedColumn<String>(
    'json_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pdfBytesMeta = const VerificationMeta(
    'pdfBytes',
  );
  @override
  late final GeneratedColumn<int> pdfBytes = GeneratedColumn<int>(
    'pdf_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<String> closedAt = GeneratedColumn<String>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedByMeta = const VerificationMeta(
    'closedBy',
  );
  @override
  late final GeneratedColumn<String> closedBy = GeneratedColumn<String>(
    'closed_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _purgedAtMeta = const VerificationMeta(
    'purgedAt',
  );
  @override
  late final GeneratedColumn<String> purgedAt = GeneratedColumn<String>(
    'purged_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    id,
    periodNo,
    startWeekId,
    endWeekId,
    startCol,
    endCol,
    startDate,
    endDate,
    status,
    totalsJson,
    pdfPath,
    sheetPath,
    jsonPath,
    pdfBytes,
    closedAt,
    closedBy,
    purgedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPeriod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_no')) {
      context.handle(
        _periodNoMeta,
        periodNo.isAcceptableOrUnknown(data['period_no']!, _periodNoMeta),
      );
    } else if (isInserting) {
      context.missing(_periodNoMeta);
    }
    if (data.containsKey('start_week_id')) {
      context.handle(
        _startWeekIdMeta,
        startWeekId.isAcceptableOrUnknown(
          data['start_week_id']!,
          _startWeekIdMeta,
        ),
      );
    }
    if (data.containsKey('end_week_id')) {
      context.handle(
        _endWeekIdMeta,
        endWeekId.isAcceptableOrUnknown(data['end_week_id']!, _endWeekIdMeta),
      );
    }
    if (data.containsKey('start_col')) {
      context.handle(
        _startColMeta,
        startCol.isAcceptableOrUnknown(data['start_col']!, _startColMeta),
      );
    }
    if (data.containsKey('end_col')) {
      context.handle(
        _endColMeta,
        endCol.isAcceptableOrUnknown(data['end_col']!, _endColMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('totals_json')) {
      context.handle(
        _totalsJsonMeta,
        totalsJson.isAcceptableOrUnknown(data['totals_json']!, _totalsJsonMeta),
      );
    }
    if (data.containsKey('pdf_path')) {
      context.handle(
        _pdfPathMeta,
        pdfPath.isAcceptableOrUnknown(data['pdf_path']!, _pdfPathMeta),
      );
    }
    if (data.containsKey('sheet_path')) {
      context.handle(
        _sheetPathMeta,
        sheetPath.isAcceptableOrUnknown(data['sheet_path']!, _sheetPathMeta),
      );
    }
    if (data.containsKey('json_path')) {
      context.handle(
        _jsonPathMeta,
        jsonPath.isAcceptableOrUnknown(data['json_path']!, _jsonPathMeta),
      );
    }
    if (data.containsKey('pdf_bytes')) {
      context.handle(
        _pdfBytesMeta,
        pdfBytes.isAcceptableOrUnknown(data['pdf_bytes']!, _pdfBytesMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('closed_by')) {
      context.handle(
        _closedByMeta,
        closedBy.isAcceptableOrUnknown(data['closed_by']!, _closedByMeta),
      );
    }
    if (data.containsKey('purged_at')) {
      context.handle(
        _purgedAtMeta,
        purgedAt.isAcceptableOrUnknown(data['purged_at']!, _purgedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalPeriod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPeriod(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_no'],
      )!,
      startWeekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_week_id'],
      )!,
      endWeekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_week_id'],
      )!,
      startCol: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_col'],
      )!,
      endCol: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_col'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}totals_json'],
      )!,
      pdfPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pdf_path'],
      ),
      sheetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheet_path'],
      ),
      jsonPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_path'],
      ),
      pdfBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pdf_bytes'],
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_at'],
      ),
      closedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_by'],
      )!,
      purgedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purged_at'],
      ),
    );
  }

  @override
  $LocalPeriodsTable createAlias(String alias) {
    return $LocalPeriodsTable(attachedDatabase, alias);
  }
}

class LocalPeriod extends DataClass implements Insertable<LocalPeriod> {
  final String tenantEmail;
  final String id;
  final int periodNo;
  final String startWeekId;
  final String endWeekId;
  final int startCol;
  final int endCol;
  final String startDate;
  final String endDate;
  final String status;
  final String totalsJson;
  final String? pdfPath;
  final String? sheetPath;
  final String? jsonPath;
  final int? pdfBytes;
  final String? closedAt;
  final String closedBy;
  final String? purgedAt;
  const LocalPeriod({
    required this.tenantEmail,
    required this.id,
    required this.periodNo,
    required this.startWeekId,
    required this.endWeekId,
    required this.startCol,
    required this.endCol,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalsJson,
    this.pdfPath,
    this.sheetPath,
    this.jsonPath,
    this.pdfBytes,
    this.closedAt,
    required this.closedBy,
    this.purgedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['period_no'] = Variable<int>(periodNo);
    map['start_week_id'] = Variable<String>(startWeekId);
    map['end_week_id'] = Variable<String>(endWeekId);
    map['start_col'] = Variable<int>(startCol);
    map['end_col'] = Variable<int>(endCol);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['status'] = Variable<String>(status);
    map['totals_json'] = Variable<String>(totalsJson);
    if (!nullToAbsent || pdfPath != null) {
      map['pdf_path'] = Variable<String>(pdfPath);
    }
    if (!nullToAbsent || sheetPath != null) {
      map['sheet_path'] = Variable<String>(sheetPath);
    }
    if (!nullToAbsent || jsonPath != null) {
      map['json_path'] = Variable<String>(jsonPath);
    }
    if (!nullToAbsent || pdfBytes != null) {
      map['pdf_bytes'] = Variable<int>(pdfBytes);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<String>(closedAt);
    }
    map['closed_by'] = Variable<String>(closedBy);
    if (!nullToAbsent || purgedAt != null) {
      map['purged_at'] = Variable<String>(purgedAt);
    }
    return map;
  }

  LocalPeriodsCompanion toCompanion(bool nullToAbsent) {
    return LocalPeriodsCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      periodNo: Value(periodNo),
      startWeekId: Value(startWeekId),
      endWeekId: Value(endWeekId),
      startCol: Value(startCol),
      endCol: Value(endCol),
      startDate: Value(startDate),
      endDate: Value(endDate),
      status: Value(status),
      totalsJson: Value(totalsJson),
      pdfPath: pdfPath == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfPath),
      sheetPath: sheetPath == null && nullToAbsent
          ? const Value.absent()
          : Value(sheetPath),
      jsonPath: jsonPath == null && nullToAbsent
          ? const Value.absent()
          : Value(jsonPath),
      pdfBytes: pdfBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfBytes),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      closedBy: Value(closedBy),
      purgedAt: purgedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgedAt),
    );
  }

  factory LocalPeriod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPeriod(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      periodNo: serializer.fromJson<int>(json['periodNo']),
      startWeekId: serializer.fromJson<String>(json['startWeekId']),
      endWeekId: serializer.fromJson<String>(json['endWeekId']),
      startCol: serializer.fromJson<int>(json['startCol']),
      endCol: serializer.fromJson<int>(json['endCol']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      status: serializer.fromJson<String>(json['status']),
      totalsJson: serializer.fromJson<String>(json['totalsJson']),
      pdfPath: serializer.fromJson<String?>(json['pdfPath']),
      sheetPath: serializer.fromJson<String?>(json['sheetPath']),
      jsonPath: serializer.fromJson<String?>(json['jsonPath']),
      pdfBytes: serializer.fromJson<int?>(json['pdfBytes']),
      closedAt: serializer.fromJson<String?>(json['closedAt']),
      closedBy: serializer.fromJson<String>(json['closedBy']),
      purgedAt: serializer.fromJson<String?>(json['purgedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'periodNo': serializer.toJson<int>(periodNo),
      'startWeekId': serializer.toJson<String>(startWeekId),
      'endWeekId': serializer.toJson<String>(endWeekId),
      'startCol': serializer.toJson<int>(startCol),
      'endCol': serializer.toJson<int>(endCol),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'status': serializer.toJson<String>(status),
      'totalsJson': serializer.toJson<String>(totalsJson),
      'pdfPath': serializer.toJson<String?>(pdfPath),
      'sheetPath': serializer.toJson<String?>(sheetPath),
      'jsonPath': serializer.toJson<String?>(jsonPath),
      'pdfBytes': serializer.toJson<int?>(pdfBytes),
      'closedAt': serializer.toJson<String?>(closedAt),
      'closedBy': serializer.toJson<String>(closedBy),
      'purgedAt': serializer.toJson<String?>(purgedAt),
    };
  }

  LocalPeriod copyWith({
    String? tenantEmail,
    String? id,
    int? periodNo,
    String? startWeekId,
    String? endWeekId,
    int? startCol,
    int? endCol,
    String? startDate,
    String? endDate,
    String? status,
    String? totalsJson,
    Value<String?> pdfPath = const Value.absent(),
    Value<String?> sheetPath = const Value.absent(),
    Value<String?> jsonPath = const Value.absent(),
    Value<int?> pdfBytes = const Value.absent(),
    Value<String?> closedAt = const Value.absent(),
    String? closedBy,
    Value<String?> purgedAt = const Value.absent(),
  }) => LocalPeriod(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    periodNo: periodNo ?? this.periodNo,
    startWeekId: startWeekId ?? this.startWeekId,
    endWeekId: endWeekId ?? this.endWeekId,
    startCol: startCol ?? this.startCol,
    endCol: endCol ?? this.endCol,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    status: status ?? this.status,
    totalsJson: totalsJson ?? this.totalsJson,
    pdfPath: pdfPath.present ? pdfPath.value : this.pdfPath,
    sheetPath: sheetPath.present ? sheetPath.value : this.sheetPath,
    jsonPath: jsonPath.present ? jsonPath.value : this.jsonPath,
    pdfBytes: pdfBytes.present ? pdfBytes.value : this.pdfBytes,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    closedBy: closedBy ?? this.closedBy,
    purgedAt: purgedAt.present ? purgedAt.value : this.purgedAt,
  );
  LocalPeriod copyWithCompanion(LocalPeriodsCompanion data) {
    return LocalPeriod(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      periodNo: data.periodNo.present ? data.periodNo.value : this.periodNo,
      startWeekId: data.startWeekId.present
          ? data.startWeekId.value
          : this.startWeekId,
      endWeekId: data.endWeekId.present ? data.endWeekId.value : this.endWeekId,
      startCol: data.startCol.present ? data.startCol.value : this.startCol,
      endCol: data.endCol.present ? data.endCol.value : this.endCol,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      status: data.status.present ? data.status.value : this.status,
      totalsJson: data.totalsJson.present
          ? data.totalsJson.value
          : this.totalsJson,
      pdfPath: data.pdfPath.present ? data.pdfPath.value : this.pdfPath,
      sheetPath: data.sheetPath.present ? data.sheetPath.value : this.sheetPath,
      jsonPath: data.jsonPath.present ? data.jsonPath.value : this.jsonPath,
      pdfBytes: data.pdfBytes.present ? data.pdfBytes.value : this.pdfBytes,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      closedBy: data.closedBy.present ? data.closedBy.value : this.closedBy,
      purgedAt: data.purgedAt.present ? data.purgedAt.value : this.purgedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPeriod(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('periodNo: $periodNo, ')
          ..write('startWeekId: $startWeekId, ')
          ..write('endWeekId: $endWeekId, ')
          ..write('startCol: $startCol, ')
          ..write('endCol: $endCol, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('totalsJson: $totalsJson, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('sheetPath: $sheetPath, ')
          ..write('jsonPath: $jsonPath, ')
          ..write('pdfBytes: $pdfBytes, ')
          ..write('closedAt: $closedAt, ')
          ..write('closedBy: $closedBy, ')
          ..write('purgedAt: $purgedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    id,
    periodNo,
    startWeekId,
    endWeekId,
    startCol,
    endCol,
    startDate,
    endDate,
    status,
    totalsJson,
    pdfPath,
    sheetPath,
    jsonPath,
    pdfBytes,
    closedAt,
    closedBy,
    purgedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPeriod &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.periodNo == this.periodNo &&
          other.startWeekId == this.startWeekId &&
          other.endWeekId == this.endWeekId &&
          other.startCol == this.startCol &&
          other.endCol == this.endCol &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.status == this.status &&
          other.totalsJson == this.totalsJson &&
          other.pdfPath == this.pdfPath &&
          other.sheetPath == this.sheetPath &&
          other.jsonPath == this.jsonPath &&
          other.pdfBytes == this.pdfBytes &&
          other.closedAt == this.closedAt &&
          other.closedBy == this.closedBy &&
          other.purgedAt == this.purgedAt);
}

class LocalPeriodsCompanion extends UpdateCompanion<LocalPeriod> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<int> periodNo;
  final Value<String> startWeekId;
  final Value<String> endWeekId;
  final Value<int> startCol;
  final Value<int> endCol;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<String> status;
  final Value<String> totalsJson;
  final Value<String?> pdfPath;
  final Value<String?> sheetPath;
  final Value<String?> jsonPath;
  final Value<int?> pdfBytes;
  final Value<String?> closedAt;
  final Value<String> closedBy;
  final Value<String?> purgedAt;
  final Value<int> rowid;
  const LocalPeriodsCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.periodNo = const Value.absent(),
    this.startWeekId = const Value.absent(),
    this.endWeekId = const Value.absent(),
    this.startCol = const Value.absent(),
    this.endCol = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.totalsJson = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.sheetPath = const Value.absent(),
    this.jsonPath = const Value.absent(),
    this.pdfBytes = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.closedBy = const Value.absent(),
    this.purgedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPeriodsCompanion.insert({
    required String tenantEmail,
    required String id,
    required int periodNo,
    this.startWeekId = const Value.absent(),
    this.endWeekId = const Value.absent(),
    this.startCol = const Value.absent(),
    this.endCol = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.totalsJson = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.sheetPath = const Value.absent(),
    this.jsonPath = const Value.absent(),
    this.pdfBytes = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.closedBy = const Value.absent(),
    this.purgedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       periodNo = Value(periodNo);
  static Insertable<LocalPeriod> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<int>? periodNo,
    Expression<String>? startWeekId,
    Expression<String>? endWeekId,
    Expression<int>? startCol,
    Expression<int>? endCol,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? status,
    Expression<String>? totalsJson,
    Expression<String>? pdfPath,
    Expression<String>? sheetPath,
    Expression<String>? jsonPath,
    Expression<int>? pdfBytes,
    Expression<String>? closedAt,
    Expression<String>? closedBy,
    Expression<String>? purgedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (periodNo != null) 'period_no': periodNo,
      if (startWeekId != null) 'start_week_id': startWeekId,
      if (endWeekId != null) 'end_week_id': endWeekId,
      if (startCol != null) 'start_col': startCol,
      if (endCol != null) 'end_col': endCol,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (totalsJson != null) 'totals_json': totalsJson,
      if (pdfPath != null) 'pdf_path': pdfPath,
      if (sheetPath != null) 'sheet_path': sheetPath,
      if (jsonPath != null) 'json_path': jsonPath,
      if (pdfBytes != null) 'pdf_bytes': pdfBytes,
      if (closedAt != null) 'closed_at': closedAt,
      if (closedBy != null) 'closed_by': closedBy,
      if (purgedAt != null) 'purged_at': purgedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPeriodsCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<int>? periodNo,
    Value<String>? startWeekId,
    Value<String>? endWeekId,
    Value<int>? startCol,
    Value<int>? endCol,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<String>? status,
    Value<String>? totalsJson,
    Value<String?>? pdfPath,
    Value<String?>? sheetPath,
    Value<String?>? jsonPath,
    Value<int?>? pdfBytes,
    Value<String?>? closedAt,
    Value<String>? closedBy,
    Value<String?>? purgedAt,
    Value<int>? rowid,
  }) {
    return LocalPeriodsCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      periodNo: periodNo ?? this.periodNo,
      startWeekId: startWeekId ?? this.startWeekId,
      endWeekId: endWeekId ?? this.endWeekId,
      startCol: startCol ?? this.startCol,
      endCol: endCol ?? this.endCol,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      totalsJson: totalsJson ?? this.totalsJson,
      pdfPath: pdfPath ?? this.pdfPath,
      sheetPath: sheetPath ?? this.sheetPath,
      jsonPath: jsonPath ?? this.jsonPath,
      pdfBytes: pdfBytes ?? this.pdfBytes,
      closedAt: closedAt ?? this.closedAt,
      closedBy: closedBy ?? this.closedBy,
      purgedAt: purgedAt ?? this.purgedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodNo.present) {
      map['period_no'] = Variable<int>(periodNo.value);
    }
    if (startWeekId.present) {
      map['start_week_id'] = Variable<String>(startWeekId.value);
    }
    if (endWeekId.present) {
      map['end_week_id'] = Variable<String>(endWeekId.value);
    }
    if (startCol.present) {
      map['start_col'] = Variable<int>(startCol.value);
    }
    if (endCol.present) {
      map['end_col'] = Variable<int>(endCol.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalsJson.present) {
      map['totals_json'] = Variable<String>(totalsJson.value);
    }
    if (pdfPath.present) {
      map['pdf_path'] = Variable<String>(pdfPath.value);
    }
    if (sheetPath.present) {
      map['sheet_path'] = Variable<String>(sheetPath.value);
    }
    if (jsonPath.present) {
      map['json_path'] = Variable<String>(jsonPath.value);
    }
    if (pdfBytes.present) {
      map['pdf_bytes'] = Variable<int>(pdfBytes.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<String>(closedAt.value);
    }
    if (closedBy.present) {
      map['closed_by'] = Variable<String>(closedBy.value);
    }
    if (purgedAt.present) {
      map['purged_at'] = Variable<String>(purgedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPeriodsCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('periodNo: $periodNo, ')
          ..write('startWeekId: $startWeekId, ')
          ..write('endWeekId: $endWeekId, ')
          ..write('startCol: $startCol, ')
          ..write('endCol: $endCol, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('totalsJson: $totalsJson, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('sheetPath: $sheetPath, ')
          ..write('jsonPath: $jsonPath, ')
          ..write('pdfBytes: $pdfBytes, ')
          ..write('closedAt: $closedAt, ')
          ..write('closedBy: $closedBy, ')
          ..write('purgedAt: $purgedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAdjustmentsTable extends LocalAdjustments
    with TableInfo<$LocalAdjustmentsTable, LocalAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekIdMeta = const VerificationMeta('weekId');
  @override
  late final GeneratedColumn<String> weekId = GeneratedColumn<String>(
    'week_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _refPeriodNoMeta = const VerificationMeta(
    'refPeriodNo',
  );
  @override
  late final GeneratedColumn<int> refPeriodNo = GeneratedColumn<int>(
    'ref_period_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refWeekIdMeta = const VerificationMeta(
    'refWeekId',
  );
  @override
  late final GeneratedColumn<String> refWeekId = GeneratedColumn<String>(
    'ref_week_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    id,
    weekId,
    customerId,
    kind,
    amount,
    reason,
    refPeriodNo,
    refWeekId,
    createdBy,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('week_id')) {
      context.handle(
        _weekIdMeta,
        weekId.isAcceptableOrUnknown(data['week_id']!, _weekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_weekIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('ref_period_no')) {
      context.handle(
        _refPeriodNoMeta,
        refPeriodNo.isAcceptableOrUnknown(
          data['ref_period_no']!,
          _refPeriodNoMeta,
        ),
      );
    }
    if (data.containsKey('ref_week_id')) {
      context.handle(
        _refWeekIdMeta,
        refWeekId.isAcceptableOrUnknown(data['ref_week_id']!, _refWeekIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail, id};
  @override
  LocalAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAdjustment(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      weekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      refPeriodNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_period_no'],
      ),
      refWeekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_week_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $LocalAdjustmentsTable createAlias(String alias) {
    return $LocalAdjustmentsTable(attachedDatabase, alias);
  }
}

class LocalAdjustment extends DataClass implements Insertable<LocalAdjustment> {
  final String tenantEmail;
  final String id;
  final String weekId;
  final String? customerId;
  final String kind;
  final double amount;
  final String reason;
  final int? refPeriodNo;
  final String? refWeekId;
  final String createdBy;
  final String? createdAt;
  const LocalAdjustment({
    required this.tenantEmail,
    required this.id,
    required this.weekId,
    this.customerId,
    required this.kind,
    required this.amount,
    required this.reason,
    this.refPeriodNo,
    this.refWeekId,
    required this.createdBy,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['id'] = Variable<String>(id);
    map['week_id'] = Variable<String>(weekId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<double>(amount);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || refPeriodNo != null) {
      map['ref_period_no'] = Variable<int>(refPeriodNo);
    }
    if (!nullToAbsent || refWeekId != null) {
      map['ref_week_id'] = Variable<String>(refWeekId);
    }
    map['created_by'] = Variable<String>(createdBy);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    return map;
  }

  LocalAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return LocalAdjustmentsCompanion(
      tenantEmail: Value(tenantEmail),
      id: Value(id),
      weekId: Value(weekId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      kind: Value(kind),
      amount: Value(amount),
      reason: Value(reason),
      refPeriodNo: refPeriodNo == null && nullToAbsent
          ? const Value.absent()
          : Value(refPeriodNo),
      refWeekId: refWeekId == null && nullToAbsent
          ? const Value.absent()
          : Value(refWeekId),
      createdBy: Value(createdBy),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory LocalAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAdjustment(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      id: serializer.fromJson<String>(json['id']),
      weekId: serializer.fromJson<String>(json['weekId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<double>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      refPeriodNo: serializer.fromJson<int?>(json['refPeriodNo']),
      refWeekId: serializer.fromJson<String?>(json['refWeekId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'id': serializer.toJson<String>(id),
      'weekId': serializer.toJson<String>(weekId),
      'customerId': serializer.toJson<String?>(customerId),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<double>(amount),
      'reason': serializer.toJson<String>(reason),
      'refPeriodNo': serializer.toJson<int?>(refPeriodNo),
      'refWeekId': serializer.toJson<String?>(refWeekId),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<String?>(createdAt),
    };
  }

  LocalAdjustment copyWith({
    String? tenantEmail,
    String? id,
    String? weekId,
    Value<String?> customerId = const Value.absent(),
    String? kind,
    double? amount,
    String? reason,
    Value<int?> refPeriodNo = const Value.absent(),
    Value<String?> refWeekId = const Value.absent(),
    String? createdBy,
    Value<String?> createdAt = const Value.absent(),
  }) => LocalAdjustment(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    id: id ?? this.id,
    weekId: weekId ?? this.weekId,
    customerId: customerId.present ? customerId.value : this.customerId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    refPeriodNo: refPeriodNo.present ? refPeriodNo.value : this.refPeriodNo,
    refWeekId: refWeekId.present ? refWeekId.value : this.refWeekId,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  LocalAdjustment copyWithCompanion(LocalAdjustmentsCompanion data) {
    return LocalAdjustment(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      id: data.id.present ? data.id.value : this.id,
      weekId: data.weekId.present ? data.weekId.value : this.weekId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      refPeriodNo: data.refPeriodNo.present
          ? data.refPeriodNo.value
          : this.refPeriodNo,
      refWeekId: data.refWeekId.present ? data.refWeekId.value : this.refWeekId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAdjustment(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('weekId: $weekId, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refPeriodNo: $refPeriodNo, ')
          ..write('refWeekId: $refWeekId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    id,
    weekId,
    customerId,
    kind,
    amount,
    reason,
    refPeriodNo,
    refWeekId,
    createdBy,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAdjustment &&
          other.tenantEmail == this.tenantEmail &&
          other.id == this.id &&
          other.weekId == this.weekId &&
          other.customerId == this.customerId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.refPeriodNo == this.refPeriodNo &&
          other.refWeekId == this.refWeekId &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt);
}

class LocalAdjustmentsCompanion extends UpdateCompanion<LocalAdjustment> {
  final Value<String> tenantEmail;
  final Value<String> id;
  final Value<String> weekId;
  final Value<String?> customerId;
  final Value<String> kind;
  final Value<double> amount;
  final Value<String> reason;
  final Value<int?> refPeriodNo;
  final Value<String?> refWeekId;
  final Value<String> createdBy;
  final Value<String?> createdAt;
  final Value<int> rowid;
  const LocalAdjustmentsCompanion({
    this.tenantEmail = const Value.absent(),
    this.id = const Value.absent(),
    this.weekId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.refPeriodNo = const Value.absent(),
    this.refWeekId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAdjustmentsCompanion.insert({
    required String tenantEmail,
    required String id,
    required String weekId,
    this.customerId = const Value.absent(),
    required String kind,
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.refPeriodNo = const Value.absent(),
    this.refWeekId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail),
       id = Value(id),
       weekId = Value(weekId),
       kind = Value(kind);
  static Insertable<LocalAdjustment> custom({
    Expression<String>? tenantEmail,
    Expression<String>? id,
    Expression<String>? weekId,
    Expression<String>? customerId,
    Expression<String>? kind,
    Expression<double>? amount,
    Expression<String>? reason,
    Expression<int>? refPeriodNo,
    Expression<String>? refWeekId,
    Expression<String>? createdBy,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (id != null) 'id': id,
      if (weekId != null) 'week_id': weekId,
      if (customerId != null) 'customer_id': customerId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (refPeriodNo != null) 'ref_period_no': refPeriodNo,
      if (refWeekId != null) 'ref_week_id': refWeekId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAdjustmentsCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? id,
    Value<String>? weekId,
    Value<String?>? customerId,
    Value<String>? kind,
    Value<double>? amount,
    Value<String>? reason,
    Value<int?>? refPeriodNo,
    Value<String?>? refWeekId,
    Value<String>? createdBy,
    Value<String?>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalAdjustmentsCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      id: id ?? this.id,
      weekId: weekId ?? this.weekId,
      customerId: customerId ?? this.customerId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      refPeriodNo: refPeriodNo ?? this.refPeriodNo,
      refWeekId: refWeekId ?? this.refWeekId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (weekId.present) {
      map['week_id'] = Variable<String>(weekId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (refPeriodNo.present) {
      map['ref_period_no'] = Variable<int>(refPeriodNo.value);
    }
    if (refWeekId.present) {
      map['ref_week_id'] = Variable<String>(refWeekId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAdjustmentsCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('id: $id, ')
          ..write('weekId: $weekId, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refPeriodNo: $refPeriodNo, ')
          ..write('refWeekId: $refWeekId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalTenantSettingsTable extends LocalTenantSettings
    with TableInfo<$LocalTenantSettingsTable, LocalTenantSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTenantSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessNameMeta = const VerificationMeta(
    'businessName',
  );
  @override
  late final GeneratedColumn<String> businessName = GeneratedColumn<String>(
    'business_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lenderNameMeta = const VerificationMeta(
    'lenderName',
  );
  @override
  late final GeneratedColumn<String> lenderName = GeneratedColumn<String>(
    'lender_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _collectionDayMeta = const VerificationMeta(
    'collectionDay',
  );
  @override
  late final GeneratedColumn<String> collectionDay = GeneratedColumn<String>(
    'collection_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _periodMonthsMeta = const VerificationMeta(
    'periodMonths',
  );
  @override
  late final GeneratedColumn<int> periodMonths = GeneratedColumn<int>(
    'period_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _periodsKeptMeta = const VerificationMeta(
    'periodsKept',
  );
  @override
  late final GeneratedColumn<int> periodsKept = GeneratedColumn<int>(
    'periods_kept',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _periodsSupportedMeta = const VerificationMeta(
    'periodsSupported',
  );
  @override
  late final GeneratedColumn<bool> periodsSupported = GeneratedColumn<bool>(
    'periods_supported',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("periods_supported" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastSyncedAtMsMeta = const VerificationMeta(
    'lastSyncedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastSyncedAtMs = GeneratedColumn<int>(
    'last_synced_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantEmail,
    businessName,
    lenderName,
    phone,
    collectionDay,
    notes,
    periodMonths,
    periodsKept,
    periodsSupported,
    lastSyncedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_tenant_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTenantSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('business_name')) {
      context.handle(
        _businessNameMeta,
        businessName.isAcceptableOrUnknown(
          data['business_name']!,
          _businessNameMeta,
        ),
      );
    }
    if (data.containsKey('lender_name')) {
      context.handle(
        _lenderNameMeta,
        lenderName.isAcceptableOrUnknown(data['lender_name']!, _lenderNameMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('collection_day')) {
      context.handle(
        _collectionDayMeta,
        collectionDay.isAcceptableOrUnknown(
          data['collection_day']!,
          _collectionDayMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('period_months')) {
      context.handle(
        _periodMonthsMeta,
        periodMonths.isAcceptableOrUnknown(
          data['period_months']!,
          _periodMonthsMeta,
        ),
      );
    }
    if (data.containsKey('periods_kept')) {
      context.handle(
        _periodsKeptMeta,
        periodsKept.isAcceptableOrUnknown(
          data['periods_kept']!,
          _periodsKeptMeta,
        ),
      );
    }
    if (data.containsKey('periods_supported')) {
      context.handle(
        _periodsSupportedMeta,
        periodsSupported.isAcceptableOrUnknown(
          data['periods_supported']!,
          _periodsSupportedMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at_ms')) {
      context.handle(
        _lastSyncedAtMsMeta,
        lastSyncedAtMs.isAcceptableOrUnknown(
          data['last_synced_at_ms']!,
          _lastSyncedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantEmail};
  @override
  LocalTenantSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTenantSetting(
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      businessName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_name'],
      )!,
      lenderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lender_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      collectionDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection_day'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      periodMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_months'],
      )!,
      periodsKept: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}periods_kept'],
      )!,
      periodsSupported: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}periods_supported'],
      )!,
      lastSyncedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_at_ms'],
      ),
    );
  }

  @override
  $LocalTenantSettingsTable createAlias(String alias) {
    return $LocalTenantSettingsTable(attachedDatabase, alias);
  }
}

class LocalTenantSetting extends DataClass
    implements Insertable<LocalTenantSetting> {
  final String tenantEmail;
  final String businessName;
  final String lenderName;
  final String phone;
  final String collectionDay;
  final String notes;
  final int periodMonths;
  final int periodsKept;
  final bool periodsSupported;
  final int? lastSyncedAtMs;
  const LocalTenantSetting({
    required this.tenantEmail,
    required this.businessName,
    required this.lenderName,
    required this.phone,
    required this.collectionDay,
    required this.notes,
    required this.periodMonths,
    required this.periodsKept,
    required this.periodsSupported,
    this.lastSyncedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['business_name'] = Variable<String>(businessName);
    map['lender_name'] = Variable<String>(lenderName);
    map['phone'] = Variable<String>(phone);
    map['collection_day'] = Variable<String>(collectionDay);
    map['notes'] = Variable<String>(notes);
    map['period_months'] = Variable<int>(periodMonths);
    map['periods_kept'] = Variable<int>(periodsKept);
    map['periods_supported'] = Variable<bool>(periodsSupported);
    if (!nullToAbsent || lastSyncedAtMs != null) {
      map['last_synced_at_ms'] = Variable<int>(lastSyncedAtMs);
    }
    return map;
  }

  LocalTenantSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalTenantSettingsCompanion(
      tenantEmail: Value(tenantEmail),
      businessName: Value(businessName),
      lenderName: Value(lenderName),
      phone: Value(phone),
      collectionDay: Value(collectionDay),
      notes: Value(notes),
      periodMonths: Value(periodMonths),
      periodsKept: Value(periodsKept),
      periodsSupported: Value(periodsSupported),
      lastSyncedAtMs: lastSyncedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAtMs),
    );
  }

  factory LocalTenantSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTenantSetting(
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      businessName: serializer.fromJson<String>(json['businessName']),
      lenderName: serializer.fromJson<String>(json['lenderName']),
      phone: serializer.fromJson<String>(json['phone']),
      collectionDay: serializer.fromJson<String>(json['collectionDay']),
      notes: serializer.fromJson<String>(json['notes']),
      periodMonths: serializer.fromJson<int>(json['periodMonths']),
      periodsKept: serializer.fromJson<int>(json['periodsKept']),
      periodsSupported: serializer.fromJson<bool>(json['periodsSupported']),
      lastSyncedAtMs: serializer.fromJson<int?>(json['lastSyncedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'businessName': serializer.toJson<String>(businessName),
      'lenderName': serializer.toJson<String>(lenderName),
      'phone': serializer.toJson<String>(phone),
      'collectionDay': serializer.toJson<String>(collectionDay),
      'notes': serializer.toJson<String>(notes),
      'periodMonths': serializer.toJson<int>(periodMonths),
      'periodsKept': serializer.toJson<int>(periodsKept),
      'periodsSupported': serializer.toJson<bool>(periodsSupported),
      'lastSyncedAtMs': serializer.toJson<int?>(lastSyncedAtMs),
    };
  }

  LocalTenantSetting copyWith({
    String? tenantEmail,
    String? businessName,
    String? lenderName,
    String? phone,
    String? collectionDay,
    String? notes,
    int? periodMonths,
    int? periodsKept,
    bool? periodsSupported,
    Value<int?> lastSyncedAtMs = const Value.absent(),
  }) => LocalTenantSetting(
    tenantEmail: tenantEmail ?? this.tenantEmail,
    businessName: businessName ?? this.businessName,
    lenderName: lenderName ?? this.lenderName,
    phone: phone ?? this.phone,
    collectionDay: collectionDay ?? this.collectionDay,
    notes: notes ?? this.notes,
    periodMonths: periodMonths ?? this.periodMonths,
    periodsKept: periodsKept ?? this.periodsKept,
    periodsSupported: periodsSupported ?? this.periodsSupported,
    lastSyncedAtMs: lastSyncedAtMs.present
        ? lastSyncedAtMs.value
        : this.lastSyncedAtMs,
  );
  LocalTenantSetting copyWithCompanion(LocalTenantSettingsCompanion data) {
    return LocalTenantSetting(
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      businessName: data.businessName.present
          ? data.businessName.value
          : this.businessName,
      lenderName: data.lenderName.present
          ? data.lenderName.value
          : this.lenderName,
      phone: data.phone.present ? data.phone.value : this.phone,
      collectionDay: data.collectionDay.present
          ? data.collectionDay.value
          : this.collectionDay,
      notes: data.notes.present ? data.notes.value : this.notes,
      periodMonths: data.periodMonths.present
          ? data.periodMonths.value
          : this.periodMonths,
      periodsKept: data.periodsKept.present
          ? data.periodsKept.value
          : this.periodsKept,
      periodsSupported: data.periodsSupported.present
          ? data.periodsSupported.value
          : this.periodsSupported,
      lastSyncedAtMs: data.lastSyncedAtMs.present
          ? data.lastSyncedAtMs.value
          : this.lastSyncedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTenantSetting(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('businessName: $businessName, ')
          ..write('lenderName: $lenderName, ')
          ..write('phone: $phone, ')
          ..write('collectionDay: $collectionDay, ')
          ..write('notes: $notes, ')
          ..write('periodMonths: $periodMonths, ')
          ..write('periodsKept: $periodsKept, ')
          ..write('periodsSupported: $periodsSupported, ')
          ..write('lastSyncedAtMs: $lastSyncedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tenantEmail,
    businessName,
    lenderName,
    phone,
    collectionDay,
    notes,
    periodMonths,
    periodsKept,
    periodsSupported,
    lastSyncedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTenantSetting &&
          other.tenantEmail == this.tenantEmail &&
          other.businessName == this.businessName &&
          other.lenderName == this.lenderName &&
          other.phone == this.phone &&
          other.collectionDay == this.collectionDay &&
          other.notes == this.notes &&
          other.periodMonths == this.periodMonths &&
          other.periodsKept == this.periodsKept &&
          other.periodsSupported == this.periodsSupported &&
          other.lastSyncedAtMs == this.lastSyncedAtMs);
}

class LocalTenantSettingsCompanion extends UpdateCompanion<LocalTenantSetting> {
  final Value<String> tenantEmail;
  final Value<String> businessName;
  final Value<String> lenderName;
  final Value<String> phone;
  final Value<String> collectionDay;
  final Value<String> notes;
  final Value<int> periodMonths;
  final Value<int> periodsKept;
  final Value<bool> periodsSupported;
  final Value<int?> lastSyncedAtMs;
  final Value<int> rowid;
  const LocalTenantSettingsCompanion({
    this.tenantEmail = const Value.absent(),
    this.businessName = const Value.absent(),
    this.lenderName = const Value.absent(),
    this.phone = const Value.absent(),
    this.collectionDay = const Value.absent(),
    this.notes = const Value.absent(),
    this.periodMonths = const Value.absent(),
    this.periodsKept = const Value.absent(),
    this.periodsSupported = const Value.absent(),
    this.lastSyncedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTenantSettingsCompanion.insert({
    required String tenantEmail,
    this.businessName = const Value.absent(),
    this.lenderName = const Value.absent(),
    this.phone = const Value.absent(),
    this.collectionDay = const Value.absent(),
    this.notes = const Value.absent(),
    this.periodMonths = const Value.absent(),
    this.periodsKept = const Value.absent(),
    this.periodsSupported = const Value.absent(),
    this.lastSyncedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantEmail = Value(tenantEmail);
  static Insertable<LocalTenantSetting> custom({
    Expression<String>? tenantEmail,
    Expression<String>? businessName,
    Expression<String>? lenderName,
    Expression<String>? phone,
    Expression<String>? collectionDay,
    Expression<String>? notes,
    Expression<int>? periodMonths,
    Expression<int>? periodsKept,
    Expression<bool>? periodsSupported,
    Expression<int>? lastSyncedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (businessName != null) 'business_name': businessName,
      if (lenderName != null) 'lender_name': lenderName,
      if (phone != null) 'phone': phone,
      if (collectionDay != null) 'collection_day': collectionDay,
      if (notes != null) 'notes': notes,
      if (periodMonths != null) 'period_months': periodMonths,
      if (periodsKept != null) 'periods_kept': periodsKept,
      if (periodsSupported != null) 'periods_supported': periodsSupported,
      if (lastSyncedAtMs != null) 'last_synced_at_ms': lastSyncedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTenantSettingsCompanion copyWith({
    Value<String>? tenantEmail,
    Value<String>? businessName,
    Value<String>? lenderName,
    Value<String>? phone,
    Value<String>? collectionDay,
    Value<String>? notes,
    Value<int>? periodMonths,
    Value<int>? periodsKept,
    Value<bool>? periodsSupported,
    Value<int?>? lastSyncedAtMs,
    Value<int>? rowid,
  }) {
    return LocalTenantSettingsCompanion(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      businessName: businessName ?? this.businessName,
      lenderName: lenderName ?? this.lenderName,
      phone: phone ?? this.phone,
      collectionDay: collectionDay ?? this.collectionDay,
      notes: notes ?? this.notes,
      periodMonths: periodMonths ?? this.periodMonths,
      periodsKept: periodsKept ?? this.periodsKept,
      periodsSupported: periodsSupported ?? this.periodsSupported,
      lastSyncedAtMs: lastSyncedAtMs ?? this.lastSyncedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (businessName.present) {
      map['business_name'] = Variable<String>(businessName.value);
    }
    if (lenderName.present) {
      map['lender_name'] = Variable<String>(lenderName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (collectionDay.present) {
      map['collection_day'] = Variable<String>(collectionDay.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (periodMonths.present) {
      map['period_months'] = Variable<int>(periodMonths.value);
    }
    if (periodsKept.present) {
      map['periods_kept'] = Variable<int>(periodsKept.value);
    }
    if (periodsSupported.present) {
      map['periods_supported'] = Variable<bool>(periodsSupported.value);
    }
    if (lastSyncedAtMs.present) {
      map['last_synced_at_ms'] = Variable<int>(lastSyncedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTenantSettingsCompanion(')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('businessName: $businessName, ')
          ..write('lenderName: $lenderName, ')
          ..write('phone: $phone, ')
          ..write('collectionDay: $collectionDay, ')
          ..write('notes: $notes, ')
          ..write('periodMonths: $periodMonths, ')
          ..write('periodsKept: $periodsKept, ')
          ..write('periodsSupported: $periodsSupported, ')
          ..write('lastSyncedAtMs: $lastSyncedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxQueueTable extends OutboxQueue
    with TableInfo<$OutboxQueueTable, OutboxQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantEmailMeta = const VerificationMeta(
    'tenantEmail',
  );
  @override
  late final GeneratedColumn<String> tenantEmail = GeneratedColumn<String>(
    'tenant_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionTypeMeta = const VerificationMeta(
    'actionType',
  );
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
    'action_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coalesceKeyMeta = const VerificationMeta(
    'coalesceKey',
  );
  @override
  late final GeneratedColumn<String> coalesceKey = GeneratedColumn<String>(
    'coalesce_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantEmail,
    actionType,
    coalesceKey,
    label,
    payloadJson,
    state,
    attempts,
    lastError,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_email')) {
      context.handle(
        _tenantEmailMeta,
        tenantEmail.isAcceptableOrUnknown(
          data['tenant_email']!,
          _tenantEmailMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenantEmailMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
        _actionTypeMeta,
        actionType.isAcceptableOrUnknown(data['action_type']!, _actionTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('coalesce_key')) {
      context.handle(
        _coalesceKeyMeta,
        coalesceKey.isAcceptableOrUnknown(
          data['coalesce_key']!,
          _coalesceKeyMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_email'],
      )!,
      actionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_type'],
      )!,
      coalesceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coalesce_key'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $OutboxQueueTable createAlias(String alias) {
    return $OutboxQueueTable(attachedDatabase, alias);
  }
}

class OutboxQueueData extends DataClass implements Insertable<OutboxQueueData> {
  final String id;
  final String tenantEmail;
  final String actionType;
  final String? coalesceKey;
  final String label;
  final String payloadJson;
  final String state;
  final int attempts;
  final String? lastError;
  final int createdAtMs;
  const OutboxQueueData({
    required this.id,
    required this.tenantEmail,
    required this.actionType,
    this.coalesceKey,
    required this.label,
    required this.payloadJson,
    required this.state,
    required this.attempts,
    this.lastError,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_email'] = Variable<String>(tenantEmail);
    map['action_type'] = Variable<String>(actionType);
    if (!nullToAbsent || coalesceKey != null) {
      map['coalesce_key'] = Variable<String>(coalesceKey);
    }
    map['label'] = Variable<String>(label);
    map['payload_json'] = Variable<String>(payloadJson);
    map['state'] = Variable<String>(state);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  OutboxQueueCompanion toCompanion(bool nullToAbsent) {
    return OutboxQueueCompanion(
      id: Value(id),
      tenantEmail: Value(tenantEmail),
      actionType: Value(actionType),
      coalesceKey: coalesceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(coalesceKey),
      label: Value(label),
      payloadJson: Value(payloadJson),
      state: Value(state),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory OutboxQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxQueueData(
      id: serializer.fromJson<String>(json['id']),
      tenantEmail: serializer.fromJson<String>(json['tenantEmail']),
      actionType: serializer.fromJson<String>(json['actionType']),
      coalesceKey: serializer.fromJson<String?>(json['coalesceKey']),
      label: serializer.fromJson<String>(json['label']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      state: serializer.fromJson<String>(json['state']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantEmail': serializer.toJson<String>(tenantEmail),
      'actionType': serializer.toJson<String>(actionType),
      'coalesceKey': serializer.toJson<String?>(coalesceKey),
      'label': serializer.toJson<String>(label),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'state': serializer.toJson<String>(state),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  OutboxQueueData copyWith({
    String? id,
    String? tenantEmail,
    String? actionType,
    Value<String?> coalesceKey = const Value.absent(),
    String? label,
    String? payloadJson,
    String? state,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    int? createdAtMs,
  }) => OutboxQueueData(
    id: id ?? this.id,
    tenantEmail: tenantEmail ?? this.tenantEmail,
    actionType: actionType ?? this.actionType,
    coalesceKey: coalesceKey.present ? coalesceKey.value : this.coalesceKey,
    label: label ?? this.label,
    payloadJson: payloadJson ?? this.payloadJson,
    state: state ?? this.state,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  OutboxQueueData copyWithCompanion(OutboxQueueCompanion data) {
    return OutboxQueueData(
      id: data.id.present ? data.id.value : this.id,
      tenantEmail: data.tenantEmail.present
          ? data.tenantEmail.value
          : this.tenantEmail,
      actionType: data.actionType.present
          ? data.actionType.value
          : this.actionType,
      coalesceKey: data.coalesceKey.present
          ? data.coalesceKey.value
          : this.coalesceKey,
      label: data.label.present ? data.label.value : this.label,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueData(')
          ..write('id: $id, ')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('actionType: $actionType, ')
          ..write('coalesceKey: $coalesceKey, ')
          ..write('label: $label, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantEmail,
    actionType,
    coalesceKey,
    label,
    payloadJson,
    state,
    attempts,
    lastError,
    createdAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxQueueData &&
          other.id == this.id &&
          other.tenantEmail == this.tenantEmail &&
          other.actionType == this.actionType &&
          other.coalesceKey == this.coalesceKey &&
          other.label == this.label &&
          other.payloadJson == this.payloadJson &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAtMs == this.createdAtMs);
}

class OutboxQueueCompanion extends UpdateCompanion<OutboxQueueData> {
  final Value<String> id;
  final Value<String> tenantEmail;
  final Value<String> actionType;
  final Value<String?> coalesceKey;
  final Value<String> label;
  final Value<String> payloadJson;
  final Value<String> state;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const OutboxQueueCompanion({
    this.id = const Value.absent(),
    this.tenantEmail = const Value.absent(),
    this.actionType = const Value.absent(),
    this.coalesceKey = const Value.absent(),
    this.label = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxQueueCompanion.insert({
    required String id,
    required String tenantEmail,
    required String actionType,
    this.coalesceKey = const Value.absent(),
    this.label = const Value.absent(),
    required String payloadJson,
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantEmail = Value(tenantEmail),
       actionType = Value(actionType),
       payloadJson = Value(payloadJson),
       createdAtMs = Value(createdAtMs);
  static Insertable<OutboxQueueData> custom({
    Expression<String>? id,
    Expression<String>? tenantEmail,
    Expression<String>? actionType,
    Expression<String>? coalesceKey,
    Expression<String>? label,
    Expression<String>? payloadJson,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantEmail != null) 'tenant_email': tenantEmail,
      if (actionType != null) 'action_type': actionType,
      if (coalesceKey != null) 'coalesce_key': coalesceKey,
      if (label != null) 'label': label,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxQueueCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantEmail,
    Value<String>? actionType,
    Value<String?>? coalesceKey,
    Value<String>? label,
    Value<String>? payloadJson,
    Value<String>? state,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return OutboxQueueCompanion(
      id: id ?? this.id,
      tenantEmail: tenantEmail ?? this.tenantEmail,
      actionType: actionType ?? this.actionType,
      coalesceKey: coalesceKey ?? this.coalesceKey,
      label: label ?? this.label,
      payloadJson: payloadJson ?? this.payloadJson,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantEmail.present) {
      map['tenant_email'] = Variable<String>(tenantEmail.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (coalesceKey.present) {
      map['coalesce_key'] = Variable<String>(coalesceKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueCompanion(')
          ..write('id: $id, ')
          ..write('tenantEmail: $tenantEmail, ')
          ..write('actionType: $actionType, ')
          ..write('coalesceKey: $coalesceKey, ')
          ..write('label: $label, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalVillagesTable localVillages = $LocalVillagesTable(this);
  late final $LocalCustomersTable localCustomers = $LocalCustomersTable(this);
  late final $LocalWeeksTable localWeeks = $LocalWeeksTable(this);
  late final $LocalPaymentsTable localPayments = $LocalPaymentsTable(this);
  late final $LocalReconciliationsTable localReconciliations =
      $LocalReconciliationsTable(this);
  late final $LocalLoanArchiveTable localLoanArchive = $LocalLoanArchiveTable(
    this,
  );
  late final $LocalPeriodsTable localPeriods = $LocalPeriodsTable(this);
  late final $LocalAdjustmentsTable localAdjustments = $LocalAdjustmentsTable(
    this,
  );
  late final $LocalTenantSettingsTable localTenantSettings =
      $LocalTenantSettingsTable(this);
  late final $OutboxQueueTable outboxQueue = $OutboxQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localVillages,
    localCustomers,
    localWeeks,
    localPayments,
    localReconciliations,
    localLoanArchive,
    localPeriods,
    localAdjustments,
    localTenantSettings,
    outboxQueue,
  ];
}

typedef $$LocalVillagesTableCreateCompanionBuilder =
    LocalVillagesCompanion Function({
      required String tenantEmail,
      required String id,
      required String name,
      Value<int> displayOrder,
      Value<int> rowid,
    });
typedef $$LocalVillagesTableUpdateCompanionBuilder =
    LocalVillagesCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<String> name,
      Value<int> displayOrder,
      Value<int> rowid,
    });

class $$LocalVillagesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalVillagesTable> {
  $$LocalVillagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalVillagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalVillagesTable> {
  $$LocalVillagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalVillagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalVillagesTable> {
  $$LocalVillagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );
}

class $$LocalVillagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalVillagesTable,
          LocalVillage,
          $$LocalVillagesTableFilterComposer,
          $$LocalVillagesTableOrderingComposer,
          $$LocalVillagesTableAnnotationComposer,
          $$LocalVillagesTableCreateCompanionBuilder,
          $$LocalVillagesTableUpdateCompanionBuilder,
          (
            LocalVillage,
            BaseReferences<_$AppDatabase, $LocalVillagesTable, LocalVillage>,
          ),
          LocalVillage,
          PrefetchHooks Function()
        > {
  $$LocalVillagesTableTableManager(_$AppDatabase db, $LocalVillagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalVillagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalVillagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalVillagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalVillagesCompanion(
                tenantEmail: tenantEmail,
                id: id,
                name: name,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                required String name,
                Value<int> displayOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalVillagesCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                name: name,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalVillagesTable, LocalVillage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalVillagesTable,
                    LocalVillage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalVillagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalVillagesTable,
      LocalVillage,
      $$LocalVillagesTableFilterComposer,
      $$LocalVillagesTableOrderingComposer,
      $$LocalVillagesTableAnnotationComposer,
      $$LocalVillagesTableCreateCompanionBuilder,
      $$LocalVillagesTableUpdateCompanionBuilder,
      (
        LocalVillage,
        BaseReferences<_$AppDatabase, $LocalVillagesTable, LocalVillage>,
      ),
      LocalVillage,
      PrefetchHooks Function()
    >;
typedef $$LocalCustomersTableCreateCompanionBuilder =
    LocalCustomersCompanion Function({
      required String tenantEmail,
      required String id,
      required String name,
      Value<String> phone,
      Value<double> disbursed,
      Value<double> originalAmount,
      Value<String> disbursedDate,
      Value<String?> startWeekId,
      Value<bool> isVillageDivider,
      Value<String> villageName,
      Value<String?> villageId,
      Value<int> rowOrder,
      Value<String?> renewedAtWeek,
      Value<String?> pastCyclePaymentsJson,
      Value<bool> isArchived,
      Value<double> carriedPaid,
      Value<int> rowid,
    });
typedef $$LocalCustomersTableUpdateCompanionBuilder =
    LocalCustomersCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<String> name,
      Value<String> phone,
      Value<double> disbursed,
      Value<double> originalAmount,
      Value<String> disbursedDate,
      Value<String?> startWeekId,
      Value<bool> isVillageDivider,
      Value<String> villageName,
      Value<String?> villageId,
      Value<int> rowOrder,
      Value<String?> renewedAtWeek,
      Value<String?> pastCyclePaymentsJson,
      Value<bool> isArchived,
      Value<double> carriedPaid,
      Value<int> rowid,
    });

class $$LocalCustomersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get disbursed => $composableBuilder(
    column: $table.disbursed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disbursedDate => $composableBuilder(
    column: $table.disbursedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVillageDivider => $composableBuilder(
    column: $table.isVillageDivider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get villageId => $composableBuilder(
    column: $table.villageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowOrder => $composableBuilder(
    column: $table.rowOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renewedAtWeek => $composableBuilder(
    column: $table.renewedAtWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pastCyclePaymentsJson => $composableBuilder(
    column: $table.pastCyclePaymentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carriedPaid => $composableBuilder(
    column: $table.carriedPaid,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalCustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get disbursed => $composableBuilder(
    column: $table.disbursed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disbursedDate => $composableBuilder(
    column: $table.disbursedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVillageDivider => $composableBuilder(
    column: $table.isVillageDivider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get villageId => $composableBuilder(
    column: $table.villageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowOrder => $composableBuilder(
    column: $table.rowOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renewedAtWeek => $composableBuilder(
    column: $table.renewedAtWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pastCyclePaymentsJson => $composableBuilder(
    column: $table.pastCyclePaymentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carriedPaid => $composableBuilder(
    column: $table.carriedPaid,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalCustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<double> get disbursed =>
      $composableBuilder(column: $table.disbursed, builder: (column) => column);

  GeneratedColumn<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disbursedDate => $composableBuilder(
    column: $table.disbursedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVillageDivider => $composableBuilder(
    column: $table.isVillageDivider,
    builder: (column) => column,
  );

  GeneratedColumn<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get villageId =>
      $composableBuilder(column: $table.villageId, builder: (column) => column);

  GeneratedColumn<int> get rowOrder =>
      $composableBuilder(column: $table.rowOrder, builder: (column) => column);

  GeneratedColumn<String> get renewedAtWeek => $composableBuilder(
    column: $table.renewedAtWeek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pastCyclePaymentsJson => $composableBuilder(
    column: $table.pastCyclePaymentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carriedPaid => $composableBuilder(
    column: $table.carriedPaid,
    builder: (column) => column,
  );
}

class $$LocalCustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCustomersTable,
          LocalCustomer,
          $$LocalCustomersTableFilterComposer,
          $$LocalCustomersTableOrderingComposer,
          $$LocalCustomersTableAnnotationComposer,
          $$LocalCustomersTableCreateCompanionBuilder,
          $$LocalCustomersTableUpdateCompanionBuilder,
          (
            LocalCustomer,
            BaseReferences<_$AppDatabase, $LocalCustomersTable, LocalCustomer>,
          ),
          LocalCustomer,
          PrefetchHooks Function()
        > {
  $$LocalCustomersTableTableManager(
    _$AppDatabase db,
    $LocalCustomersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<double> disbursed = const Value.absent(),
                Value<double> originalAmount = const Value.absent(),
                Value<String> disbursedDate = const Value.absent(),
                Value<String?> startWeekId = const Value.absent(),
                Value<bool> isVillageDivider = const Value.absent(),
                Value<String> villageName = const Value.absent(),
                Value<String?> villageId = const Value.absent(),
                Value<int> rowOrder = const Value.absent(),
                Value<String?> renewedAtWeek = const Value.absent(),
                Value<String?> pastCyclePaymentsJson = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<double> carriedPaid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomersCompanion(
                tenantEmail: tenantEmail,
                id: id,
                name: name,
                phone: phone,
                disbursed: disbursed,
                originalAmount: originalAmount,
                disbursedDate: disbursedDate,
                startWeekId: startWeekId,
                isVillageDivider: isVillageDivider,
                villageName: villageName,
                villageId: villageId,
                rowOrder: rowOrder,
                renewedAtWeek: renewedAtWeek,
                pastCyclePaymentsJson: pastCyclePaymentsJson,
                isArchived: isArchived,
                carriedPaid: carriedPaid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                required String name,
                Value<String> phone = const Value.absent(),
                Value<double> disbursed = const Value.absent(),
                Value<double> originalAmount = const Value.absent(),
                Value<String> disbursedDate = const Value.absent(),
                Value<String?> startWeekId = const Value.absent(),
                Value<bool> isVillageDivider = const Value.absent(),
                Value<String> villageName = const Value.absent(),
                Value<String?> villageId = const Value.absent(),
                Value<int> rowOrder = const Value.absent(),
                Value<String?> renewedAtWeek = const Value.absent(),
                Value<String?> pastCyclePaymentsJson = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<double> carriedPaid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomersCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                name: name,
                phone: phone,
                disbursed: disbursed,
                originalAmount: originalAmount,
                disbursedDate: disbursedDate,
                startWeekId: startWeekId,
                isVillageDivider: isVillageDivider,
                villageName: villageName,
                villageId: villageId,
                rowOrder: rowOrder,
                renewedAtWeek: renewedAtWeek,
                pastCyclePaymentsJson: pastCyclePaymentsJson,
                isArchived: isArchived,
                carriedPaid: carriedPaid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalCustomersTable, LocalCustomer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalCustomersTable,
                    LocalCustomer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalCustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCustomersTable,
      LocalCustomer,
      $$LocalCustomersTableFilterComposer,
      $$LocalCustomersTableOrderingComposer,
      $$LocalCustomersTableAnnotationComposer,
      $$LocalCustomersTableCreateCompanionBuilder,
      $$LocalCustomersTableUpdateCompanionBuilder,
      (
        LocalCustomer,
        BaseReferences<_$AppDatabase, $LocalCustomersTable, LocalCustomer>,
      ),
      LocalCustomer,
      PrefetchHooks Function()
    >;
typedef $$LocalWeeksTableCreateCompanionBuilder =
    LocalWeeksCompanion Function({
      required String tenantEmail,
      required String id,
      Value<int> colIndex,
      required String label,
      Value<String> weekDate,
      Value<int> rowid,
    });
typedef $$LocalWeeksTableUpdateCompanionBuilder =
    LocalWeeksCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<int> colIndex,
      Value<String> label,
      Value<String> weekDate,
      Value<int> rowid,
    });

class $$LocalWeeksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWeeksTable> {
  $$LocalWeeksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colIndex => $composableBuilder(
    column: $table.colIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekDate => $composableBuilder(
    column: $table.weekDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWeeksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWeeksTable> {
  $$LocalWeeksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colIndex => $composableBuilder(
    column: $table.colIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekDate => $composableBuilder(
    column: $table.weekDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWeeksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWeeksTable> {
  $$LocalWeeksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get colIndex =>
      $composableBuilder(column: $table.colIndex, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get weekDate =>
      $composableBuilder(column: $table.weekDate, builder: (column) => column);
}

class $$LocalWeeksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWeeksTable,
          LocalWeek,
          $$LocalWeeksTableFilterComposer,
          $$LocalWeeksTableOrderingComposer,
          $$LocalWeeksTableAnnotationComposer,
          $$LocalWeeksTableCreateCompanionBuilder,
          $$LocalWeeksTableUpdateCompanionBuilder,
          (
            LocalWeek,
            BaseReferences<_$AppDatabase, $LocalWeeksTable, LocalWeek>,
          ),
          LocalWeek,
          PrefetchHooks Function()
        > {
  $$LocalWeeksTableTableManager(_$AppDatabase db, $LocalWeeksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWeeksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWeeksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWeeksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int> colIndex = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> weekDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWeeksCompanion(
                tenantEmail: tenantEmail,
                id: id,
                colIndex: colIndex,
                label: label,
                weekDate: weekDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                Value<int> colIndex = const Value.absent(),
                required String label,
                Value<String> weekDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWeeksCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                colIndex: colIndex,
                label: label,
                weekDate: weekDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalWeeksTable, LocalWeek>(table),
                  BaseReferences<_$AppDatabase, $LocalWeeksTable, LocalWeek>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWeeksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWeeksTable,
      LocalWeek,
      $$LocalWeeksTableFilterComposer,
      $$LocalWeeksTableOrderingComposer,
      $$LocalWeeksTableAnnotationComposer,
      $$LocalWeeksTableCreateCompanionBuilder,
      $$LocalWeeksTableUpdateCompanionBuilder,
      (LocalWeek, BaseReferences<_$AppDatabase, $LocalWeeksTable, LocalWeek>),
      LocalWeek,
      PrefetchHooks Function()
    >;
typedef $$LocalPaymentsTableCreateCompanionBuilder =
    LocalPaymentsCompanion Function({
      required String tenantEmail,
      required String customerId,
      required String weekId,
      Value<double> amount,
      Value<int> rowid,
    });
typedef $$LocalPaymentsTableUpdateCompanionBuilder =
    LocalPaymentsCompanion Function({
      Value<String> tenantEmail,
      Value<String> customerId,
      Value<String> weekId,
      Value<double> amount,
      Value<int> rowid,
    });

class $$LocalPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekId =>
      $composableBuilder(column: $table.weekId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$LocalPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPaymentsTable,
          LocalPayment,
          $$LocalPaymentsTableFilterComposer,
          $$LocalPaymentsTableOrderingComposer,
          $$LocalPaymentsTableAnnotationComposer,
          $$LocalPaymentsTableCreateCompanionBuilder,
          $$LocalPaymentsTableUpdateCompanionBuilder,
          (
            LocalPayment,
            BaseReferences<_$AppDatabase, $LocalPaymentsTable, LocalPayment>,
          ),
          LocalPayment,
          PrefetchHooks Function()
        > {
  $$LocalPaymentsTableTableManager(_$AppDatabase db, $LocalPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> weekId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPaymentsCompanion(
                tenantEmail: tenantEmail,
                customerId: customerId,
                weekId: weekId,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String customerId,
                required String weekId,
                Value<double> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPaymentsCompanion.insert(
                tenantEmail: tenantEmail,
                customerId: customerId,
                weekId: weekId,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalPaymentsTable, LocalPayment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalPaymentsTable,
                    LocalPayment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPaymentsTable,
      LocalPayment,
      $$LocalPaymentsTableFilterComposer,
      $$LocalPaymentsTableOrderingComposer,
      $$LocalPaymentsTableAnnotationComposer,
      $$LocalPaymentsTableCreateCompanionBuilder,
      $$LocalPaymentsTableUpdateCompanionBuilder,
      (
        LocalPayment,
        BaseReferences<_$AppDatabase, $LocalPaymentsTable, LocalPayment>,
      ),
      LocalPayment,
      PrefetchHooks Function()
    >;
typedef $$LocalReconciliationsTableCreateCompanionBuilder =
    LocalReconciliationsCompanion Function({
      required String tenantEmail,
      required String weekId,
      Value<double?> prevCash,
      Value<double> expenses,
      Value<double> amountGiven,
      Value<double> salaries,
      Value<String> notes,
      Value<double?> collectionsSnapshot,
      Value<int> rowid,
    });
typedef $$LocalReconciliationsTableUpdateCompanionBuilder =
    LocalReconciliationsCompanion Function({
      Value<String> tenantEmail,
      Value<String> weekId,
      Value<double?> prevCash,
      Value<double> expenses,
      Value<double> amountGiven,
      Value<double> salaries,
      Value<String> notes,
      Value<double?> collectionsSnapshot,
      Value<int> rowid,
    });

class $$LocalReconciliationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalReconciliationsTable> {
  $$LocalReconciliationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prevCash => $composableBuilder(
    column: $table.prevCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get expenses => $composableBuilder(
    column: $table.expenses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amountGiven => $composableBuilder(
    column: $table.amountGiven,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salaries => $composableBuilder(
    column: $table.salaries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get collectionsSnapshot => $composableBuilder(
    column: $table.collectionsSnapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalReconciliationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalReconciliationsTable> {
  $$LocalReconciliationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prevCash => $composableBuilder(
    column: $table.prevCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get expenses => $composableBuilder(
    column: $table.expenses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amountGiven => $composableBuilder(
    column: $table.amountGiven,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salaries => $composableBuilder(
    column: $table.salaries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get collectionsSnapshot => $composableBuilder(
    column: $table.collectionsSnapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalReconciliationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalReconciliationsTable> {
  $$LocalReconciliationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekId =>
      $composableBuilder(column: $table.weekId, builder: (column) => column);

  GeneratedColumn<double> get prevCash =>
      $composableBuilder(column: $table.prevCash, builder: (column) => column);

  GeneratedColumn<double> get expenses =>
      $composableBuilder(column: $table.expenses, builder: (column) => column);

  GeneratedColumn<double> get amountGiven => $composableBuilder(
    column: $table.amountGiven,
    builder: (column) => column,
  );

  GeneratedColumn<double> get salaries =>
      $composableBuilder(column: $table.salaries, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get collectionsSnapshot => $composableBuilder(
    column: $table.collectionsSnapshot,
    builder: (column) => column,
  );
}

class $$LocalReconciliationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalReconciliationsTable,
          LocalReconciliation,
          $$LocalReconciliationsTableFilterComposer,
          $$LocalReconciliationsTableOrderingComposer,
          $$LocalReconciliationsTableAnnotationComposer,
          $$LocalReconciliationsTableCreateCompanionBuilder,
          $$LocalReconciliationsTableUpdateCompanionBuilder,
          (
            LocalReconciliation,
            BaseReferences<
              _$AppDatabase,
              $LocalReconciliationsTable,
              LocalReconciliation
            >,
          ),
          LocalReconciliation,
          PrefetchHooks Function()
        > {
  $$LocalReconciliationsTableTableManager(
    _$AppDatabase db,
    $LocalReconciliationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReconciliationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReconciliationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalReconciliationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> weekId = const Value.absent(),
                Value<double?> prevCash = const Value.absent(),
                Value<double> expenses = const Value.absent(),
                Value<double> amountGiven = const Value.absent(),
                Value<double> salaries = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<double?> collectionsSnapshot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalReconciliationsCompanion(
                tenantEmail: tenantEmail,
                weekId: weekId,
                prevCash: prevCash,
                expenses: expenses,
                amountGiven: amountGiven,
                salaries: salaries,
                notes: notes,
                collectionsSnapshot: collectionsSnapshot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String weekId,
                Value<double?> prevCash = const Value.absent(),
                Value<double> expenses = const Value.absent(),
                Value<double> amountGiven = const Value.absent(),
                Value<double> salaries = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<double?> collectionsSnapshot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalReconciliationsCompanion.insert(
                tenantEmail: tenantEmail,
                weekId: weekId,
                prevCash: prevCash,
                expenses: expenses,
                amountGiven: amountGiven,
                salaries: salaries,
                notes: notes,
                collectionsSnapshot: collectionsSnapshot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalReconciliationsTable, LocalReconciliation>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalReconciliationsTable,
                    LocalReconciliation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalReconciliationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalReconciliationsTable,
      LocalReconciliation,
      $$LocalReconciliationsTableFilterComposer,
      $$LocalReconciliationsTableOrderingComposer,
      $$LocalReconciliationsTableAnnotationComposer,
      $$LocalReconciliationsTableCreateCompanionBuilder,
      $$LocalReconciliationsTableUpdateCompanionBuilder,
      (
        LocalReconciliation,
        BaseReferences<
          _$AppDatabase,
          $LocalReconciliationsTable,
          LocalReconciliation
        >,
      ),
      LocalReconciliation,
      PrefetchHooks Function()
    >;
typedef $$LocalLoanArchiveTableCreateCompanionBuilder =
    LocalLoanArchiveCompanion Function({
      required String tenantEmail,
      required String id,
      Value<String> originalCustomerId,
      required String name,
      Value<String> phone,
      Value<String> villageName,
      Value<String?> villageId,
      Value<double> disbursed,
      Value<double> originalAmount,
      Value<double> totalRepaid,
      Value<double> finalBalance,
      Value<String> status,
      Value<String> reason,
      Value<String> dateArchived,
      Value<String> paymentsSnapshotJson,
      Value<int> rowid,
    });
typedef $$LocalLoanArchiveTableUpdateCompanionBuilder =
    LocalLoanArchiveCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<String> originalCustomerId,
      Value<String> name,
      Value<String> phone,
      Value<String> villageName,
      Value<String?> villageId,
      Value<double> disbursed,
      Value<double> originalAmount,
      Value<double> totalRepaid,
      Value<double> finalBalance,
      Value<String> status,
      Value<String> reason,
      Value<String> dateArchived,
      Value<String> paymentsSnapshotJson,
      Value<int> rowid,
    });

class $$LocalLoanArchiveTableFilterComposer
    extends Composer<_$AppDatabase, $LocalLoanArchiveTable> {
  $$LocalLoanArchiveTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalCustomerId => $composableBuilder(
    column: $table.originalCustomerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get villageId => $composableBuilder(
    column: $table.villageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get disbursed => $composableBuilder(
    column: $table.disbursed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRepaid => $composableBuilder(
    column: $table.totalRepaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finalBalance => $composableBuilder(
    column: $table.finalBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateArchived => $composableBuilder(
    column: $table.dateArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentsSnapshotJson => $composableBuilder(
    column: $table.paymentsSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalLoanArchiveTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalLoanArchiveTable> {
  $$LocalLoanArchiveTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalCustomerId => $composableBuilder(
    column: $table.originalCustomerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get villageId => $composableBuilder(
    column: $table.villageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get disbursed => $composableBuilder(
    column: $table.disbursed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRepaid => $composableBuilder(
    column: $table.totalRepaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finalBalance => $composableBuilder(
    column: $table.finalBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateArchived => $composableBuilder(
    column: $table.dateArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentsSnapshotJson => $composableBuilder(
    column: $table.paymentsSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalLoanArchiveTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalLoanArchiveTable> {
  $$LocalLoanArchiveTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get originalCustomerId => $composableBuilder(
    column: $table.originalCustomerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get villageName => $composableBuilder(
    column: $table.villageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get villageId =>
      $composableBuilder(column: $table.villageId, builder: (column) => column);

  GeneratedColumn<double> get disbursed =>
      $composableBuilder(column: $table.disbursed, builder: (column) => column);

  GeneratedColumn<double> get originalAmount => $composableBuilder(
    column: $table.originalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRepaid => $composableBuilder(
    column: $table.totalRepaid,
    builder: (column) => column,
  );

  GeneratedColumn<double> get finalBalance => $composableBuilder(
    column: $table.finalBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get dateArchived => $composableBuilder(
    column: $table.dateArchived,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentsSnapshotJson => $composableBuilder(
    column: $table.paymentsSnapshotJson,
    builder: (column) => column,
  );
}

class $$LocalLoanArchiveTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalLoanArchiveTable,
          LocalLoanArchiveData,
          $$LocalLoanArchiveTableFilterComposer,
          $$LocalLoanArchiveTableOrderingComposer,
          $$LocalLoanArchiveTableAnnotationComposer,
          $$LocalLoanArchiveTableCreateCompanionBuilder,
          $$LocalLoanArchiveTableUpdateCompanionBuilder,
          (
            LocalLoanArchiveData,
            BaseReferences<
              _$AppDatabase,
              $LocalLoanArchiveTable,
              LocalLoanArchiveData
            >,
          ),
          LocalLoanArchiveData,
          PrefetchHooks Function()
        > {
  $$LocalLoanArchiveTableTableManager(
    _$AppDatabase db,
    $LocalLoanArchiveTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalLoanArchiveTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalLoanArchiveTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalLoanArchiveTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> originalCustomerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> villageName = const Value.absent(),
                Value<String?> villageId = const Value.absent(),
                Value<double> disbursed = const Value.absent(),
                Value<double> originalAmount = const Value.absent(),
                Value<double> totalRepaid = const Value.absent(),
                Value<double> finalBalance = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> dateArchived = const Value.absent(),
                Value<String> paymentsSnapshotJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalLoanArchiveCompanion(
                tenantEmail: tenantEmail,
                id: id,
                originalCustomerId: originalCustomerId,
                name: name,
                phone: phone,
                villageName: villageName,
                villageId: villageId,
                disbursed: disbursed,
                originalAmount: originalAmount,
                totalRepaid: totalRepaid,
                finalBalance: finalBalance,
                status: status,
                reason: reason,
                dateArchived: dateArchived,
                paymentsSnapshotJson: paymentsSnapshotJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                Value<String> originalCustomerId = const Value.absent(),
                required String name,
                Value<String> phone = const Value.absent(),
                Value<String> villageName = const Value.absent(),
                Value<String?> villageId = const Value.absent(),
                Value<double> disbursed = const Value.absent(),
                Value<double> originalAmount = const Value.absent(),
                Value<double> totalRepaid = const Value.absent(),
                Value<double> finalBalance = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> dateArchived = const Value.absent(),
                Value<String> paymentsSnapshotJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalLoanArchiveCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                originalCustomerId: originalCustomerId,
                name: name,
                phone: phone,
                villageName: villageName,
                villageId: villageId,
                disbursed: disbursed,
                originalAmount: originalAmount,
                totalRepaid: totalRepaid,
                finalBalance: finalBalance,
                status: status,
                reason: reason,
                dateArchived: dateArchived,
                paymentsSnapshotJson: paymentsSnapshotJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalLoanArchiveTable, LocalLoanArchiveData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalLoanArchiveTable,
                    LocalLoanArchiveData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalLoanArchiveTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalLoanArchiveTable,
      LocalLoanArchiveData,
      $$LocalLoanArchiveTableFilterComposer,
      $$LocalLoanArchiveTableOrderingComposer,
      $$LocalLoanArchiveTableAnnotationComposer,
      $$LocalLoanArchiveTableCreateCompanionBuilder,
      $$LocalLoanArchiveTableUpdateCompanionBuilder,
      (
        LocalLoanArchiveData,
        BaseReferences<
          _$AppDatabase,
          $LocalLoanArchiveTable,
          LocalLoanArchiveData
        >,
      ),
      LocalLoanArchiveData,
      PrefetchHooks Function()
    >;
typedef $$LocalPeriodsTableCreateCompanionBuilder =
    LocalPeriodsCompanion Function({
      required String tenantEmail,
      required String id,
      required int periodNo,
      Value<String> startWeekId,
      Value<String> endWeekId,
      Value<int> startCol,
      Value<int> endCol,
      Value<String> startDate,
      Value<String> endDate,
      Value<String> status,
      Value<String> totalsJson,
      Value<String?> pdfPath,
      Value<String?> sheetPath,
      Value<String?> jsonPath,
      Value<int?> pdfBytes,
      Value<String?> closedAt,
      Value<String> closedBy,
      Value<String?> purgedAt,
      Value<int> rowid,
    });
typedef $$LocalPeriodsTableUpdateCompanionBuilder =
    LocalPeriodsCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<int> periodNo,
      Value<String> startWeekId,
      Value<String> endWeekId,
      Value<int> startCol,
      Value<int> endCol,
      Value<String> startDate,
      Value<String> endDate,
      Value<String> status,
      Value<String> totalsJson,
      Value<String?> pdfPath,
      Value<String?> sheetPath,
      Value<String?> jsonPath,
      Value<int?> pdfBytes,
      Value<String?> closedAt,
      Value<String> closedBy,
      Value<String?> purgedAt,
      Value<int> rowid,
    });

class $$LocalPeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPeriodsTable> {
  $$LocalPeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodNo => $composableBuilder(
    column: $table.periodNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endWeekId => $composableBuilder(
    column: $table.endWeekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startCol => $composableBuilder(
    column: $table.startCol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endCol => $composableBuilder(
    column: $table.endCol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sheetPath => $composableBuilder(
    column: $table.sheetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonPath => $composableBuilder(
    column: $table.jsonPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pdfBytes => $composableBuilder(
    column: $table.pdfBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedBy => $composableBuilder(
    column: $table.closedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgedAt => $composableBuilder(
    column: $table.purgedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPeriodsTable> {
  $$LocalPeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodNo => $composableBuilder(
    column: $table.periodNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endWeekId => $composableBuilder(
    column: $table.endWeekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startCol => $composableBuilder(
    column: $table.startCol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endCol => $composableBuilder(
    column: $table.endCol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sheetPath => $composableBuilder(
    column: $table.sheetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonPath => $composableBuilder(
    column: $table.jsonPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pdfBytes => $composableBuilder(
    column: $table.pdfBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedBy => $composableBuilder(
    column: $table.closedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgedAt => $composableBuilder(
    column: $table.purgedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPeriodsTable> {
  $$LocalPeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get periodNo =>
      $composableBuilder(column: $table.periodNo, builder: (column) => column);

  GeneratedColumn<String> get startWeekId => $composableBuilder(
    column: $table.startWeekId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endWeekId =>
      $composableBuilder(column: $table.endWeekId, builder: (column) => column);

  GeneratedColumn<int> get startCol =>
      $composableBuilder(column: $table.startCol, builder: (column) => column);

  GeneratedColumn<int> get endCol =>
      $composableBuilder(column: $table.endCol, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pdfPath =>
      $composableBuilder(column: $table.pdfPath, builder: (column) => column);

  GeneratedColumn<String> get sheetPath =>
      $composableBuilder(column: $table.sheetPath, builder: (column) => column);

  GeneratedColumn<String> get jsonPath =>
      $composableBuilder(column: $table.jsonPath, builder: (column) => column);

  GeneratedColumn<int> get pdfBytes =>
      $composableBuilder(column: $table.pdfBytes, builder: (column) => column);

  GeneratedColumn<String> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get closedBy =>
      $composableBuilder(column: $table.closedBy, builder: (column) => column);

  GeneratedColumn<String> get purgedAt =>
      $composableBuilder(column: $table.purgedAt, builder: (column) => column);
}

class $$LocalPeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPeriodsTable,
          LocalPeriod,
          $$LocalPeriodsTableFilterComposer,
          $$LocalPeriodsTableOrderingComposer,
          $$LocalPeriodsTableAnnotationComposer,
          $$LocalPeriodsTableCreateCompanionBuilder,
          $$LocalPeriodsTableUpdateCompanionBuilder,
          (
            LocalPeriod,
            BaseReferences<_$AppDatabase, $LocalPeriodsTable, LocalPeriod>,
          ),
          LocalPeriod,
          PrefetchHooks Function()
        > {
  $$LocalPeriodsTableTableManager(_$AppDatabase db, $LocalPeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int> periodNo = const Value.absent(),
                Value<String> startWeekId = const Value.absent(),
                Value<String> endWeekId = const Value.absent(),
                Value<int> startCol = const Value.absent(),
                Value<int> endCol = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> totalsJson = const Value.absent(),
                Value<String?> pdfPath = const Value.absent(),
                Value<String?> sheetPath = const Value.absent(),
                Value<String?> jsonPath = const Value.absent(),
                Value<int?> pdfBytes = const Value.absent(),
                Value<String?> closedAt = const Value.absent(),
                Value<String> closedBy = const Value.absent(),
                Value<String?> purgedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPeriodsCompanion(
                tenantEmail: tenantEmail,
                id: id,
                periodNo: periodNo,
                startWeekId: startWeekId,
                endWeekId: endWeekId,
                startCol: startCol,
                endCol: endCol,
                startDate: startDate,
                endDate: endDate,
                status: status,
                totalsJson: totalsJson,
                pdfPath: pdfPath,
                sheetPath: sheetPath,
                jsonPath: jsonPath,
                pdfBytes: pdfBytes,
                closedAt: closedAt,
                closedBy: closedBy,
                purgedAt: purgedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                required int periodNo,
                Value<String> startWeekId = const Value.absent(),
                Value<String> endWeekId = const Value.absent(),
                Value<int> startCol = const Value.absent(),
                Value<int> endCol = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> totalsJson = const Value.absent(),
                Value<String?> pdfPath = const Value.absent(),
                Value<String?> sheetPath = const Value.absent(),
                Value<String?> jsonPath = const Value.absent(),
                Value<int?> pdfBytes = const Value.absent(),
                Value<String?> closedAt = const Value.absent(),
                Value<String> closedBy = const Value.absent(),
                Value<String?> purgedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPeriodsCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                periodNo: periodNo,
                startWeekId: startWeekId,
                endWeekId: endWeekId,
                startCol: startCol,
                endCol: endCol,
                startDate: startDate,
                endDate: endDate,
                status: status,
                totalsJson: totalsJson,
                pdfPath: pdfPath,
                sheetPath: sheetPath,
                jsonPath: jsonPath,
                pdfBytes: pdfBytes,
                closedAt: closedAt,
                closedBy: closedBy,
                purgedAt: purgedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalPeriodsTable, LocalPeriod>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalPeriodsTable,
                    LocalPeriod
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPeriodsTable,
      LocalPeriod,
      $$LocalPeriodsTableFilterComposer,
      $$LocalPeriodsTableOrderingComposer,
      $$LocalPeriodsTableAnnotationComposer,
      $$LocalPeriodsTableCreateCompanionBuilder,
      $$LocalPeriodsTableUpdateCompanionBuilder,
      (
        LocalPeriod,
        BaseReferences<_$AppDatabase, $LocalPeriodsTable, LocalPeriod>,
      ),
      LocalPeriod,
      PrefetchHooks Function()
    >;
typedef $$LocalAdjustmentsTableCreateCompanionBuilder =
    LocalAdjustmentsCompanion Function({
      required String tenantEmail,
      required String id,
      required String weekId,
      Value<String?> customerId,
      required String kind,
      Value<double> amount,
      Value<String> reason,
      Value<int?> refPeriodNo,
      Value<String?> refWeekId,
      Value<String> createdBy,
      Value<String?> createdAt,
      Value<int> rowid,
    });
typedef $$LocalAdjustmentsTableUpdateCompanionBuilder =
    LocalAdjustmentsCompanion Function({
      Value<String> tenantEmail,
      Value<String> id,
      Value<String> weekId,
      Value<String?> customerId,
      Value<String> kind,
      Value<double> amount,
      Value<String> reason,
      Value<int?> refPeriodNo,
      Value<String?> refWeekId,
      Value<String> createdBy,
      Value<String?> createdAt,
      Value<int> rowid,
    });

class $$LocalAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAdjustmentsTable> {
  $$LocalAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refPeriodNo => $composableBuilder(
    column: $table.refPeriodNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refWeekId => $composableBuilder(
    column: $table.refWeekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAdjustmentsTable> {
  $$LocalAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekId => $composableBuilder(
    column: $table.weekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refPeriodNo => $composableBuilder(
    column: $table.refPeriodNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refWeekId => $composableBuilder(
    column: $table.refWeekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAdjustmentsTable> {
  $$LocalAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weekId =>
      $composableBuilder(column: $table.weekId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get refPeriodNo => $composableBuilder(
    column: $table.refPeriodNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refWeekId =>
      $composableBuilder(column: $table.refWeekId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAdjustmentsTable,
          LocalAdjustment,
          $$LocalAdjustmentsTableFilterComposer,
          $$LocalAdjustmentsTableOrderingComposer,
          $$LocalAdjustmentsTableAnnotationComposer,
          $$LocalAdjustmentsTableCreateCompanionBuilder,
          $$LocalAdjustmentsTableUpdateCompanionBuilder,
          (
            LocalAdjustment,
            BaseReferences<
              _$AppDatabase,
              $LocalAdjustmentsTable,
              LocalAdjustment
            >,
          ),
          LocalAdjustment,
          PrefetchHooks Function()
        > {
  $$LocalAdjustmentsTableTableManager(
    _$AppDatabase db,
    $LocalAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAdjustmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> weekId = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int?> refPeriodNo = const Value.absent(),
                Value<String?> refWeekId = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAdjustmentsCompanion(
                tenantEmail: tenantEmail,
                id: id,
                weekId: weekId,
                customerId: customerId,
                kind: kind,
                amount: amount,
                reason: reason,
                refPeriodNo: refPeriodNo,
                refWeekId: refWeekId,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                required String id,
                required String weekId,
                Value<String?> customerId = const Value.absent(),
                required String kind,
                Value<double> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int?> refPeriodNo = const Value.absent(),
                Value<String?> refWeekId = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAdjustmentsCompanion.insert(
                tenantEmail: tenantEmail,
                id: id,
                weekId: weekId,
                customerId: customerId,
                kind: kind,
                amount: amount,
                reason: reason,
                refPeriodNo: refPeriodNo,
                refWeekId: refWeekId,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalAdjustmentsTable, LocalAdjustment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalAdjustmentsTable,
                    LocalAdjustment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAdjustmentsTable,
      LocalAdjustment,
      $$LocalAdjustmentsTableFilterComposer,
      $$LocalAdjustmentsTableOrderingComposer,
      $$LocalAdjustmentsTableAnnotationComposer,
      $$LocalAdjustmentsTableCreateCompanionBuilder,
      $$LocalAdjustmentsTableUpdateCompanionBuilder,
      (
        LocalAdjustment,
        BaseReferences<_$AppDatabase, $LocalAdjustmentsTable, LocalAdjustment>,
      ),
      LocalAdjustment,
      PrefetchHooks Function()
    >;
typedef $$LocalTenantSettingsTableCreateCompanionBuilder =
    LocalTenantSettingsCompanion Function({
      required String tenantEmail,
      Value<String> businessName,
      Value<String> lenderName,
      Value<String> phone,
      Value<String> collectionDay,
      Value<String> notes,
      Value<int> periodMonths,
      Value<int> periodsKept,
      Value<bool> periodsSupported,
      Value<int?> lastSyncedAtMs,
      Value<int> rowid,
    });
typedef $$LocalTenantSettingsTableUpdateCompanionBuilder =
    LocalTenantSettingsCompanion Function({
      Value<String> tenantEmail,
      Value<String> businessName,
      Value<String> lenderName,
      Value<String> phone,
      Value<String> collectionDay,
      Value<String> notes,
      Value<int> periodMonths,
      Value<int> periodsKept,
      Value<bool> periodsSupported,
      Value<int?> lastSyncedAtMs,
      Value<int> rowid,
    });

class $$LocalTenantSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTenantSettingsTable> {
  $$LocalTenantSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectionDay => $composableBuilder(
    column: $table.collectionDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodMonths => $composableBuilder(
    column: $table.periodMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodsKept => $composableBuilder(
    column: $table.periodsKept,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get periodsSupported => $composableBuilder(
    column: $table.periodsSupported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalTenantSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTenantSettingsTable> {
  $$LocalTenantSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectionDay => $composableBuilder(
    column: $table.collectionDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodMonths => $composableBuilder(
    column: $table.periodMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodsKept => $composableBuilder(
    column: $table.periodsKept,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get periodsSupported => $composableBuilder(
    column: $table.periodsSupported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalTenantSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTenantSettingsTable> {
  $$LocalTenantSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get collectionDay => $composableBuilder(
    column: $table.collectionDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get periodMonths => $composableBuilder(
    column: $table.periodMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodsKept => $composableBuilder(
    column: $table.periodsKept,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get periodsSupported => $composableBuilder(
    column: $table.periodsSupported,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => column,
  );
}

class $$LocalTenantSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalTenantSettingsTable,
          LocalTenantSetting,
          $$LocalTenantSettingsTableFilterComposer,
          $$LocalTenantSettingsTableOrderingComposer,
          $$LocalTenantSettingsTableAnnotationComposer,
          $$LocalTenantSettingsTableCreateCompanionBuilder,
          $$LocalTenantSettingsTableUpdateCompanionBuilder,
          (
            LocalTenantSetting,
            BaseReferences<
              _$AppDatabase,
              $LocalTenantSettingsTable,
              LocalTenantSetting
            >,
          ),
          LocalTenantSetting,
          PrefetchHooks Function()
        > {
  $$LocalTenantSettingsTableTableManager(
    _$AppDatabase db,
    $LocalTenantSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTenantSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTenantSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalTenantSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> tenantEmail = const Value.absent(),
                Value<String> businessName = const Value.absent(),
                Value<String> lenderName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> collectionDay = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> periodMonths = const Value.absent(),
                Value<int> periodsKept = const Value.absent(),
                Value<bool> periodsSupported = const Value.absent(),
                Value<int?> lastSyncedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTenantSettingsCompanion(
                tenantEmail: tenantEmail,
                businessName: businessName,
                lenderName: lenderName,
                phone: phone,
                collectionDay: collectionDay,
                notes: notes,
                periodMonths: periodMonths,
                periodsKept: periodsKept,
                periodsSupported: periodsSupported,
                lastSyncedAtMs: lastSyncedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantEmail,
                Value<String> businessName = const Value.absent(),
                Value<String> lenderName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> collectionDay = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> periodMonths = const Value.absent(),
                Value<int> periodsKept = const Value.absent(),
                Value<bool> periodsSupported = const Value.absent(),
                Value<int?> lastSyncedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTenantSettingsCompanion.insert(
                tenantEmail: tenantEmail,
                businessName: businessName,
                lenderName: lenderName,
                phone: phone,
                collectionDay: collectionDay,
                notes: notes,
                periodMonths: periodMonths,
                periodsKept: periodsKept,
                periodsSupported: periodsSupported,
                lastSyncedAtMs: lastSyncedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalTenantSettingsTable, LocalTenantSetting>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalTenantSettingsTable,
                    LocalTenantSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalTenantSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalTenantSettingsTable,
      LocalTenantSetting,
      $$LocalTenantSettingsTableFilterComposer,
      $$LocalTenantSettingsTableOrderingComposer,
      $$LocalTenantSettingsTableAnnotationComposer,
      $$LocalTenantSettingsTableCreateCompanionBuilder,
      $$LocalTenantSettingsTableUpdateCompanionBuilder,
      (
        LocalTenantSetting,
        BaseReferences<
          _$AppDatabase,
          $LocalTenantSettingsTable,
          LocalTenantSetting
        >,
      ),
      LocalTenantSetting,
      PrefetchHooks Function()
    >;
typedef $$OutboxQueueTableCreateCompanionBuilder =
    OutboxQueueCompanion Function({
      required String id,
      required String tenantEmail,
      required String actionType,
      Value<String?> coalesceKey,
      Value<String> label,
      required String payloadJson,
      Value<String> state,
      Value<int> attempts,
      Value<String?> lastError,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$OutboxQueueTableUpdateCompanionBuilder =
    OutboxQueueCompanion Function({
      Value<String> id,
      Value<String> tenantEmail,
      Value<String> actionType,
      Value<String?> coalesceKey,
      Value<String> label,
      Value<String> payloadJson,
      Value<String> state,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$OutboxQueueTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableFilterComposer({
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

  ColumnFilters<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coalesceKey => $composableBuilder(
    column: $table.coalesceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableOrderingComposer({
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

  ColumnOrderings<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coalesceKey => $composableBuilder(
    column: $table.coalesceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantEmail => $composableBuilder(
    column: $table.tenantEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coalesceKey => $composableBuilder(
    column: $table.coalesceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$OutboxQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxQueueTable,
          OutboxQueueData,
          $$OutboxQueueTableFilterComposer,
          $$OutboxQueueTableOrderingComposer,
          $$OutboxQueueTableAnnotationComposer,
          $$OutboxQueueTableCreateCompanionBuilder,
          $$OutboxQueueTableUpdateCompanionBuilder,
          (
            OutboxQueueData,
            BaseReferences<_$AppDatabase, $OutboxQueueTable, OutboxQueueData>,
          ),
          OutboxQueueData,
          PrefetchHooks Function()
        > {
  $$OutboxQueueTableTableManager(_$AppDatabase db, $OutboxQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantEmail = const Value.absent(),
                Value<String> actionType = const Value.absent(),
                Value<String?> coalesceKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxQueueCompanion(
                id: id,
                tenantEmail: tenantEmail,
                actionType: actionType,
                coalesceKey: coalesceKey,
                label: label,
                payloadJson: payloadJson,
                state: state,
                attempts: attempts,
                lastError: lastError,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantEmail,
                required String actionType,
                Value<String?> coalesceKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                required String payloadJson,
                Value<String> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => OutboxQueueCompanion.insert(
                id: id,
                tenantEmail: tenantEmail,
                actionType: actionType,
                coalesceKey: coalesceKey,
                label: label,
                payloadJson: payloadJson,
                state: state,
                attempts: attempts,
                lastError: lastError,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxQueueTable, OutboxQueueData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxQueueTable,
                    OutboxQueueData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxQueueTable,
      OutboxQueueData,
      $$OutboxQueueTableFilterComposer,
      $$OutboxQueueTableOrderingComposer,
      $$OutboxQueueTableAnnotationComposer,
      $$OutboxQueueTableCreateCompanionBuilder,
      $$OutboxQueueTableUpdateCompanionBuilder,
      (
        OutboxQueueData,
        BaseReferences<_$AppDatabase, $OutboxQueueTable, OutboxQueueData>,
      ),
      OutboxQueueData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalVillagesTableTableManager get localVillages =>
      $$LocalVillagesTableTableManager(_db, _db.localVillages);
  $$LocalCustomersTableTableManager get localCustomers =>
      $$LocalCustomersTableTableManager(_db, _db.localCustomers);
  $$LocalWeeksTableTableManager get localWeeks =>
      $$LocalWeeksTableTableManager(_db, _db.localWeeks);
  $$LocalPaymentsTableTableManager get localPayments =>
      $$LocalPaymentsTableTableManager(_db, _db.localPayments);
  $$LocalReconciliationsTableTableManager get localReconciliations =>
      $$LocalReconciliationsTableTableManager(_db, _db.localReconciliations);
  $$LocalLoanArchiveTableTableManager get localLoanArchive =>
      $$LocalLoanArchiveTableTableManager(_db, _db.localLoanArchive);
  $$LocalPeriodsTableTableManager get localPeriods =>
      $$LocalPeriodsTableTableManager(_db, _db.localPeriods);
  $$LocalAdjustmentsTableTableManager get localAdjustments =>
      $$LocalAdjustmentsTableTableManager(_db, _db.localAdjustments);
  $$LocalTenantSettingsTableTableManager get localTenantSettings =>
      $$LocalTenantSettingsTableTableManager(_db, _db.localTenantSettings);
  $$OutboxQueueTableTableManager get outboxQueue =>
      $$OutboxQueueTableTableManager(_db, _db.outboxQueue);
}
