import 'package:drift/native.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopSyncEngine extends OutboxSyncEngine {
  _NoopSyncEngine({required super.localDao})
    : super(
        tenantManager: TenantSupabaseManager(SecureStorageService()),
        reachability: ReachabilityService(),
        errorReporter: ErrorReporter(deviceLabelProvider: () => 'test'),
      );

  @override
  Future<void> attachTenant(String tenantEmail) async {}

  @override
  Future<void> notifyEnqueued() async {}

  @override
  Future<int> flushNow() async => 0;
}

class _OfflineFakeLedgerRepository extends LedgerRepository {
  _OfflineFakeLedgerRepository({
    required super.localDao,
    required super.syncEngine,
    required this.seedSnapshot,
  }) : super(
         remoteDataSource: TenantLedgerRemoteDataSource(
           TenantSupabaseManager(SecureStorageService()),
         ),
       );

  final LedgerSnapshot seedSnapshot;

  @override
  Future<({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})>
  syncFromCloud(String tenantEmail) async {
    return (snapshot: seedSnapshot, fromCloud: true, pendingUnsent: 0);
  }
}

void main() {
  late AppDatabase db;
  late LedgerLocalDao dao;
  late _NoopSyncEngine syncEngine;
  late AppPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = AppPreferences(await SharedPreferences.getInstance());
    db = AppDatabase(NativeDatabase.memory());
    dao = LedgerLocalDao(db);
    syncEngine = _NoopSyncEngine(localDao: dao);
  });

  tearDown(() async {
    await db.close();
  });

  LedgerCubit createCubit(LedgerSnapshot snapshot) {
    final repo = _OfflineFakeLedgerRepository(
      localDao: dao,
      syncEngine: syncEngine,
      seedSnapshot: snapshot,
    );
    return LedgerCubit(
      repository: repo,
      syncEngine: syncEngine,
      preferences: prefs,
    );
  }

  group('LedgerCubit parity & state transitions', () {
    test(
      'moveRow swaps borrowers down/up, respects visibleRowIds, crosses dividers, and swaps village blocks',
      () async {
        const snapshot = LedgerSnapshot(
          weeks: [
            LedgerWeek(
              id: 'w1',
              colIndex: 1,
              label: 'Week 1',
              date: '01/11/2026',
            ),
          ],
          customers: [
            LedgerCustomer(
              id: 'VIL-1',
              rowId: 'div-1',
              name: '002',
              villageName: '002',
              villageId: 'VIL-1',
              isVillageDivider: true,
            ),
            LedgerCustomer(
              id: 'CUST-101',
              rowId: 'r-101',
              name: 'Anitha',
              villageName: '002',
              villageId: 'VIL-1',
              disbursed: 5000,
            ),
            LedgerCustomer(
              id: 'CUST-102',
              rowId: 'r-102',
              name: 'Bhavani',
              villageName: '002',
              villageId: 'VIL-1',
              disbursed: 6000,
            ),
            LedgerCustomer(
              id: 'VIL-2',
              rowId: 'div-2',
              name: '003',
              villageName: '003',
              villageId: 'VIL-2',
              isVillageDivider: true,
            ),
            LedgerCustomer(
              id: 'CUST-103',
              rowId: 'r-103',
              name: 'Chandra',
              villageName: '003',
              villageId: 'VIL-2',
              disbursed: 7000,
            ),
          ],
        );

        final cubit = createCubit(snapshot);
        addTearDown(cubit.close);
        await cubit.initializeForTenant('op@finroute.site');

        // 1. Move borrower down within village 002 (verifies insertAt bugfix).
        await cubit.moveRow(rowId: 'r-101', delta: 1);
        expect(
          cubit.state.snapshot.customers.map((c) => c.id).toList(),
          ['VIL-1', 'CUST-102', 'CUST-101', 'VIL-2', 'CUST-103'],
        );

        // 2. Move borrower down across village divider into 003.
        await cubit.moveRow(rowId: 'r-101', delta: 1);
        var namesAfterCross = cubit.state.snapshot.customers
            .map((c) => c.id)
            .toList();
        expect(
          namesAfterCross,
          ['VIL-1', 'CUST-102', 'VIL-2', 'CUST-101', 'CUST-103'],
        );
        final crossed = cubit.state.snapshot.customers.firstWhere(
          (c) => c.rowId == 'r-101',
        );
        expect(crossed.villageName, '003');
        expect(crossed.villageId, 'VIL-2');

        // 3. Move borrower using visibleRowIds skipping hidden rows.
        await cubit.moveRow(
          rowId: 'r-102',
          delta: 1,
          visibleRowIds: const ['r-102', 'r-103'],
        );
        namesAfterCross = cubit.state.snapshot.customers
            .map((c) => c.id)
            .toList();
        expect(
          namesAfterCross,
          ['VIL-1', 'VIL-2', 'CUST-101', 'CUST-103', 'CUST-102'],
        );

        // 4. Swap entire contiguous village block VIL-2 upward ahead of VIL-1.
        await cubit.moveRow(rowId: 'div-2', delta: -1);
        expect(
          cubit.state.snapshot.customers.map((c) => c.id).toList(),
          ['VIL-2', 'CUST-101', 'CUST-103', 'CUST-102', 'VIL-1'],
        );
      },
    );

    test(
      'restoreArchivedLoan deduplicates archived placeholders and inserts under owning village',
      () async {
        const snapshot = LedgerSnapshot(
          customers: [
            LedgerCustomer(
              id: 'VIL-1',
              rowId: 'div-1',
              name: '002',
              villageName: '002',
              villageId: 'VIL-1',
              isVillageDivider: true,
            ),
            LedgerCustomer(
              id: 'CUST-101',
              rowId: 'r-101',
              name: 'Active One',
              villageName: '002',
              villageId: 'VIL-1',
            ),
            LedgerCustomer(
              id: 'CUST-102',
              rowId: 'r-102-arch',
              name: 'Old Archived Copy',
              villageName: '002',
              villageId: 'VIL-1',
              isArchived: true,
            ),
            LedgerCustomer(
              id: 'VIL-2',
              rowId: 'div-2',
              name: '003',
              villageName: '003',
              villageId: 'VIL-2',
              isVillageDivider: true,
            ),
          ],
          archive: [
            ArchivedLoan(
              id: 'CUST-102__arch_1',
              originalId: 'CUST-102',
              name: 'Restored Sita',
              villageName: '002',
              disbursed: 10000,
              originalAmount: 8000,
              payments: {'w1': 10000},
            ),
          ],
        );

        final cubit = createCubit(snapshot);
        addTearDown(cubit.close);
        await cubit.initializeForTenant('op@finroute.site');

        await cubit.restoreArchivedLoan(snapshot.archive.first);

        final customers = cubit.state.snapshot.customers;
        expect(cubit.state.snapshot.archive, isEmpty);
        expect(
          customers.where((c) => c.id == 'CUST-102').length,
          1,
        );
        expect(
          customers.map((c) => c.id).toList(),
          ['VIL-1', 'CUST-101', 'CUST-102', 'VIL-2'],
        );
        final restored = customers.firstWhere((c) => c.id == 'CUST-102');
        expect(restored.isArchived, isFalse);
        expect(restored.villageId, 'VIL-1');
        expect(restored.payments['w1'], 10000);
      },
    );

    test(
      'updateReconciliation preserves existing notes when omitted and updates notes when supplied',
      () async {
        const snapshot = LedgerSnapshot(
          weeks: [
            LedgerWeek(
              id: 'w1',
              colIndex: 1,
              label: 'Week 1',
              date: '01/11/2026',
            ),
          ],
          weeklyReconciliation: {
            'w1': WeeklyReconEntry(
              weekId: 'w1',
              prevCash: 1000,
              expenses: 200,
              notes: 'Diesel + lunch',
            ),
          },
        );

        final cubit = createCubit(snapshot);
        addTearDown(cubit.close);
        await cubit.initializeForTenant('op@finroute.site');

        await cubit.updateReconciliation(
          weekId: 'w1',
          prevCash: 1000,
          expenses: 300,
          amountGiven: 0,
          salaries: 0,
        );
        expect(
          cubit.state.snapshot.weeklyReconciliation['w1']?.notes,
          'Diesel + lunch',
        );

        await cubit.updateReconciliation(
          weekId: 'w1',
          prevCash: 1000,
          expenses: 300,
          amountGiven: 0,
          salaries: 0,
          notes: 'Updated bike repair',
        );
        expect(
          cubit.state.snapshot.weeklyReconciliation['w1']?.notes,
          'Updated bike repair',
        );
      },
    );

    test(
      'LedgerState resolves previousCollectWeek across closed-period boundary & openPeriodExportCustomers',
      () {
        const w1 = LedgerWeek(
          id: 'w1',
          colIndex: 1,
          label: 'Week 1',
          date: '01/11/2026',
        );
        const w2 = LedgerWeek(
          id: 'w2',
          colIndex: 2,
          label: 'Week 2',
          date: '08/11/2026',
        );
        final state = LedgerState(
          selectedCollectWeekId: 'w2',
          searchQuery: 'nothing-matches',
          snapshot: const LedgerSnapshot(
            weeks: [w1, w2],
            periods: [
              ClosedPeriod(
                id: 'p1',
                periodNo: 1,
                startWeekId: 'w1',
                endWeekId: 'w1',
                startCol: 1,
                endCol: 1,
                startDate: '01/11/2026',
                endDate: '01/11/2026',
                status: 'closed',
              ),
            ],
            customers: [
              LedgerCustomer(
                id: 'CUST-101',
                rowId: 'r1',
                name: 'Rama',
                disbursed: 5000,
                payments: {'w1': 500},
              ),
            ],
          ),
        );

        expect(state.openWeeks.map((w) => w.id), ['w2']);
        expect(state.previousCollectWeek?.id, 'w1');
        expect(state.filteredCustomers, isEmpty);
        expect(state.openPeriodExportCustomers.length, 1);
      },
    );
  });
}
