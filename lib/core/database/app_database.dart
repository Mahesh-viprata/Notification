import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class LocalVillages extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalCustomers extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  RealColumn get disbursed => real().withDefault(const Constant(0))();
  RealColumn get originalAmount => real().withDefault(const Constant(0))();
  TextColumn get disbursedDate => text().withDefault(const Constant(''))();
  TextColumn get startWeekId => text().nullable()();
  BoolColumn get isVillageDivider =>
      boolean().withDefault(const Constant(false))();
  TextColumn get villageName => text().withDefault(const Constant(''))();
  TextColumn get villageId => text().nullable()();
  IntColumn get rowOrder => integer().withDefault(const Constant(0))();
  TextColumn get renewedAtWeek => text().nullable()();
  TextColumn get pastCyclePaymentsJson => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  RealColumn get carriedPaid => real().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalWeeks extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  IntColumn get colIndex => integer().withDefault(const Constant(1))();
  TextColumn get label => text()();
  TextColumn get weekDate => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalPayments extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get customerId => text()();
  TextColumn get weekId => text()();
  RealColumn get amount => real().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, customerId, weekId};
}

class LocalReconciliations extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get weekId => text()();
  RealColumn get prevCash => real().nullable()();
  RealColumn get expenses => real().withDefault(const Constant(0))();
  RealColumn get amountGiven => real().withDefault(const Constant(0))();
  RealColumn get salaries => real().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  RealColumn get collectionsSnapshot => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, weekId};
}

class LocalLoanArchive extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  TextColumn get originalCustomerId => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get villageName => text().withDefault(const Constant(''))();
  TextColumn get villageId => text().nullable()();
  RealColumn get disbursed => real().withDefault(const Constant(0))();
  RealColumn get originalAmount => real().withDefault(const Constant(0))();
  RealColumn get totalRepaid => real().withDefault(const Constant(0))();
  RealColumn get finalBalance => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('Paid Off'))();
  TextColumn get reason => text().withDefault(const Constant(''))();
  TextColumn get dateArchived => text().withDefault(const Constant(''))();
  TextColumn get paymentsSnapshotJson =>
      text().withDefault(const Constant('{}'))();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalPeriods extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  IntColumn get periodNo => integer()();
  TextColumn get startWeekId => text().withDefault(const Constant(''))();
  TextColumn get endWeekId => text().withDefault(const Constant(''))();
  IntColumn get startCol => integer().withDefault(const Constant(0))();
  IntColumn get endCol => integer().withDefault(const Constant(0))();
  TextColumn get startDate => text().withDefault(const Constant(''))();
  TextColumn get endDate => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('closed'))();
  TextColumn get totalsJson => text().withDefault(const Constant('{}'))();
  TextColumn get pdfPath => text().nullable()();
  TextColumn get sheetPath => text().nullable()();
  TextColumn get jsonPath => text().nullable()();
  IntColumn get pdfBytes => integer().nullable()();
  TextColumn get closedAt => text().nullable()();
  TextColumn get closedBy => text().withDefault(const Constant(''))();
  TextColumn get purgedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalAdjustments extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get id => text()();
  TextColumn get weekId => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get kind => text()();
  RealColumn get amount => real().withDefault(const Constant(0))();
  TextColumn get reason => text().withDefault(const Constant(''))();
  IntColumn get refPeriodNo => integer().nullable()();
  TextColumn get refWeekId => text().nullable()();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail, id};
}

class LocalTenantSettings extends Table {
  TextColumn get tenantEmail => text()();
  TextColumn get businessName => text().withDefault(const Constant(''))();
  TextColumn get lenderName => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get collectionDay => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get periodMonths => integer().withDefault(const Constant(4))();
  IntColumn get periodsKept => integer().withDefault(const Constant(3))();
  BoolColumn get periodsSupported =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastSyncedAtMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tenantEmail};
}

class OutboxQueue extends Table {
  TextColumn get id => text()();
  TextColumn get tenantEmail => text()();
  TextColumn get actionType => text()();
  TextColumn get coalesceKey => text().nullable()();
  TextColumn get label => text().withDefault(const Constant(''))();
  TextColumn get payloadJson => text()();
  TextColumn get state => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    LocalVillages,
    LocalCustomers,
    LocalWeeks,
    LocalPayments,
    LocalReconciliations,
    LocalLoanArchive,
    LocalPeriods,
    LocalAdjustments,
    LocalTenantSettings,
    OutboxQueue,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openDefaultConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openDefaultConnection() {
    return driftDatabase(name: 'finroute_collect_v1');
  }
}
