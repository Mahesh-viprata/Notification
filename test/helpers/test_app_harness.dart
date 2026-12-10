import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_executors.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/telemetry/device_info_service.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeReachabilityService implements ReachabilityService {
  FakeReachabilityService({this.connected = true});

  bool connected;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  void emitConnected({required bool connected}) {
    this.connected = connected;
    if (!_controller.isClosed) {
      _controller.add(connected);
    }
  }

  @override
  Stream<bool> get onInterfaceConnectedChanged => _controller.stream;

  @override
  Future<bool> hasActiveInterface() async => connected;

  @override
  Future<bool> isReachable({String? host}) async => connected;

  Future<void> dispose() => _controller.close();
}

class FakeVisitTracker extends VisitTracker {
  FakeVisitTracker();

  final List<({String event, String page, String languageCode})> events = [];

  @override
  Future<void> track({
    required String event,
    required String page,
    required String languageCode,
    String device = 'phone',
    bool oncePerSession = false,
  }) async {
    events.add((event: event, page: page, languageCode: languageCode));
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentSession});

  OperatorSession? currentSession;
  AppFailure? nextSignInError;
  bool forcePasswordChangeOnNextSignIn = false;
  int? seedSubscriptionExpiresAtMs;
  HeartbeatResult nextHeartbeat = (active: true, reason: null);
  int signInCount = 0;
  int signOutCount = 0;
  final StreamController<void> unexpectedSignOutController =
      StreamController<void>.broadcast();

  @override
  Stream<void> get onUnexpectedTenantSignOut =>
      unexpectedSignOutController.stream;

  @override
  Future<OperatorSession?> restoreSession() async => currentSession;

  @override
  Future<OperatorSession> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (nextSignInError != null) {
      throw nextSignInError!;
    }
    signInCount++;
    final now = DateTime.now();
    final session = OperatorSession(
      email: email.trim().toLowerCase(),
      clientName: 'Mani',
      businessName: 'Sunday Collect',
      tenantDbUrl: 'https://tenant.supabase.co',
      tenantAnonKey: 'sb_publishable_test',
      tenantAuthRequired: true,
      deviceSessionManaged: true,
      mustChangePassword: forcePasswordChangeOnNextSignIn,
      rememberMe: rememberMe,
      loginTimestampMs: now.millisecondsSinceEpoch,
      expiresAtMs: now.add(const Duration(days: 7)).millisecondsSinceEpoch,
      subscriptionExpiresAtMs:
          seedSubscriptionExpiresAtMs ??
          now.add(const Duration(days: 60)).millisecondsSinceEpoch,
    );
    currentSession = session;
    return session;
  }

  @override
  Future<void> signOut({OperatorSession? session}) async {
    signOutCount++;
    currentSession = null;
  }

  @override
  Future<OperatorSession> changePassword({
    required OperatorSession session,
    required String currentPassword,
    required String newPassword,
  }) async {
    final updated = session.copyWith(mustChangePassword: false);
    currentSession = updated;
    return updated;
  }

  @override
  Future<HeartbeatResult> pingHeartbeat({required String email}) async =>
      nextHeartbeat;

  Future<void> dispose() => unexpectedSignOutController.close();
}

class FakeLedgerRepository extends LedgerRepository {
  FakeLedgerRepository({
    required this.dao,
    required super.syncEngine,
    LedgerSnapshot? seedSnapshot,
  }) : seedSnapshot = seedSnapshot ?? buildRichLedgerSnapshot(),
       super(
         localDao: dao,
         remoteDataSource: TenantLedgerRemoteDataSource(
           TenantSupabaseManager(SecureStorageService()),
         ),
       );

  final LedgerLocalDao dao;
  LedgerSnapshot seedSnapshot;
  int syncFromCloudCalls = 0;

  @override
  Future<({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})>
  syncFromCloud(String tenantEmail) async {
    syncFromCloudCalls++;
    await dao.saveSnapshot(tenantEmail, seedSnapshot);
    final pending = await dao.loadOutbox(tenantEmail);
    return (
      snapshot: seedSnapshot,
      fromCloud: true,
      pendingUnsent: pending.length,
    );
  }
}

class FakeChangeLogService extends ChangeLogService {
  FakeChangeLogService({
    ChangeHistoryResult? result,
    this.error,
  }) : result =
           result ??
           ChangeHistoryResult(
             supported: true,
             items: [
               ChangeLogItem(
                 id: 'cl-1',
                 tableName: 'payments',
                 action: 'INSERT',
                 title: 'Payment added',
                 subject: 'దేవర సత్యవేణి — Week 3 (30/11/2026)',
                 changes: const [
                   ChangeFieldDiff(
                     field: 'amount',
                     label: 'Payment',
                     fromValue: '—',
                     toValue: '₹ 500',
                   ),
                 ],
                 who: 'operator@finroute.site',
                 when: DateTime(2026, 12, 8, 9, 30),
               ),
               ChangeLogItem(
                 id: 'cl-2',
                 tableName: 'customers',
                 action: 'UPDATE',
                 title: 'Customer updated',
                 subject: 'CUST-102 — Lakshmi Devi',
                 changes: const [
                   ChangeFieldDiff(
                     field: 'disbursed',
                     label: 'Payable',
                     fromValue: '₹ 10,000',
                     toValue: '₹ 12,000',
                   ),
                 ],
                 who: 'operator@finroute.site',
                 when: DateTime(2026, 12, 7, 18, 15),
               ),
             ],
           ),
       super(TenantSupabaseManager(SecureStorageService()));

  ChangeHistoryResult result;
  Exception? error;
  int fetchCalls = 0;

  @override
  Future<ChangeHistoryResult> fetchLatest({
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    bool isTelugu = false,
  }) async {
    fetchCalls++;
    if (error != null) throw error!;
    return result;
  }
}

class FakeLedgerExportService extends LedgerExportService {
  FakeLedgerExportService()
    : super(TenantSupabaseManager(SecureStorageService()));

  int pdfShareCalls = 0;
  int csvShareCalls = 0;
  int backupCalls = 0;

  @override
  Future<void> sharePdfReport({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required LedgerKpis kpis,
    required ReconciliationSummary reconciliation,
    String? subtitle,
  }) async {
    pdfShareCalls++;
  }

  @override
  Future<void> shareCsvExport({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required ReconciliationSummary reconciliation,
  }) async {
    csvShareCalls++;
  }

  @override
  Future<Map<String, int>> exportAndShareFullBackup({
    required String email,
    required String businessName,
    required String clientName,
  }) async {
    backupCalls++;
    return const {'customers': 4, 'weeks': 4, 'payments': 6};
  }
}

class FakePeriodCloseService extends PeriodCloseService {
  FakePeriodCloseService()
    : super(
        tenantManager: TenantSupabaseManager(SecureStorageService()),
        exportService: FakeLedgerExportService(),
      );

  int signedUrlCalls = 0;
  int closePeriodCalls = 0;
  Exception? nextError;

  @override
  Future<String> createSignedReportUrl(
    String storagePath, {
    bool download = false,
    int expiresInSeconds = 600,
  }) async {
    signedUrlCalls++;
    if (nextError != null) throw nextError!;
    return 'https://example.com/signed/$storagePath';
  }

  @override
  Future<PeriodCloseOutcome> closePeriod({
    required PeriodCloseReport report,
    required LedgerSnapshot snapshot,
    required String businessName,
    required String email,
    required bool includeCsv,
    required void Function(String stepLabel) onStep,
    bool isTelugu = false,
  }) async {
    closePeriodCalls++;
    if (nextError != null) throw nextError!;
    onStep(isTelugu ? 'కాలం మూసివేత పూర్తైంది…' : 'Finalizing period…');
    return PeriodCloseOutcome(
      title:
          'Period ${report.periodNo} (${report.startDate} to ${report.endDate})',
      pdfPath: 'period_${report.periodNo}/report.pdf',
      jsonPath: 'period_${report.periodNo}/archive.json',
      sheetPath: includeCsv ? 'period_${report.periodNo}/ledger.csv' : null,
      pdfBytes: Uint8List.fromList(utf8.encode('%PDF-1.4\n%fake\n')),
      csvContent: includeCsv ? 'Customer ID,Name\n' : null,
      jsonContent: jsonEncode({'periodNo': report.periodNo}),
    );
  }
}

class _FakeMockSupabaseClient extends Mock implements SupabaseClient {}

class _FakeTenantManager extends Mock implements TenantSupabaseManager {
  _FakeTenantManager(this._fakeClient);

  final SupabaseClient? _fakeClient;

  @override
  SupabaseClient? get client => _fakeClient;
}

class ConfigurableOutboxExecutors extends OutboxExecutors {
  ConfigurableOutboxExecutors({this.onExecute});

  final Future<void> Function(String actionType, String payloadJson)? onExecute;
  final List<({String actionType, String payloadJson})> executed = [];

  @override
  Future<void> execute(
    SupabaseClient client, {
    required String actionType,
    required String payloadJson,
  }) async {
    executed.add((actionType: actionType, payloadJson: payloadJson));
    if (onExecute != null) {
      await onExecute!(actionType, payloadJson);
    }
  }
}

/// Builds a rich multi-village, closed-period + open-period ledger snapshot for
/// comprehensive smoke, regression, and E2E tests.
LedgerSnapshot buildRichLedgerSnapshot({
  bool includeClosedPeriod = true,
  bool includeRenewedAndArchived = true,
  int extraOpenWeeks = 0,
}) {
  final weeks = <LedgerWeek>[
    const LedgerWeek(
      id: 'w1',
      colIndex: 1,
      label: 'Week 1',
      date: '02/11/2026',
    ),
    const LedgerWeek(
      id: 'w2',
      colIndex: 2,
      label: 'Week 2',
      date: '09/11/2026',
    ),
    const LedgerWeek(
      id: 'w3',
      colIndex: 3,
      label: 'Week 3',
      date: '16/11/2026',
    ),
    const LedgerWeek(
      id: 'w4',
      colIndex: 4,
      label: 'Week 4',
      date: '23/11/2026',
    ),
    for (var i = 0; i < extraOpenWeeks; i++)
      LedgerWeek(
        id: 'w${5 + i}',
        colIndex: 5 + i,
        label: 'Week ${5 + i}',
        date: '${(30 + i).toString().padLeft(2, '0')}/11/2026',
      ),
  ];

  final customers = <LedgerCustomer>[
    const LedgerCustomer(
      id: 'VIL-1',
      rowId: 'div-1',
      name: '002',
      villageName: '002',
      villageId: 'VIL-1',
      isVillageDivider: true,
    ),
    const LedgerCustomer(
      id: 'CUST-101',
      rowId: 'r-101',
      name: 'దేవర సత్యవేణి',
      phone: '9876543210',
      villageName: '002',
      villageId: 'VIL-1',
      rowOrder: 1,
      disbursed: 12000,
      originalAmount: 10000,
      disbursedDate: '02/11/2026',
      payments: {'w1': 1000, 'w2': 1000, 'w3': 1000},
    ),
    LedgerCustomer(
      id: 'CUST-102',
      rowId: 'r-102',
      name: 'Lakshmi Devi',
      phone: '9123456789',
      villageName: '002',
      villageId: 'VIL-1',
      rowOrder: 2,
      disbursed: 10000,
      originalAmount: 8000,
      disbursedDate: '09/11/2026',
      renewedAtWeek: includeRenewedAndArchived ? 'w3' : null,
      pastCyclePayments: includeRenewedAndArchived
          ? const {'w2': 500}
          : const {},
      payments: const {'w3': 1000, 'w4': 0},
    ),
    const LedgerCustomer(
      id: 'VIL-2',
      rowId: 'div-2',
      name: '003',
      villageName: '003',
      villageId: 'VIL-2',
      rowOrder: 3,
      isVillageDivider: true,
    ),
    const LedgerCustomer(
      id: 'CUST-103',
      rowId: 'r-103',
      name: 'Ravi Kumar',
      phone: '9988776655',
      villageName: '003',
      villageId: 'VIL-2',
      rowOrder: 4,
      disbursed: 5000,
      originalAmount: 5000,
      disbursedDate: '09/11/2026',
      payments: {'w2': 2500, 'w3': 2500},
    ),
    const LedgerCustomer(
      id: 'CUST-104',
      rowId: 'r-104',
      name: 'Anitha Rao',
      villageName: '003',
      villageId: 'VIL-2',
      rowOrder: 5,
      disbursed: 8000,
      originalAmount: 8000,
      disbursedDate: '16/11/2026',
      payments: {'w3': 500},
    ),
  ];

  final archive = includeRenewedAndArchived
      ? const [
          ArchivedLoan(
            id: 'CUST-101__arch_1',
            originalId: 'CUST-101',
            name: 'Old Customer Cleared',
            phone: '9000011111',
            villageName: '002',
            villageId: 'VIL-1',
            disbursed: 10000,
            originalAmount: 9000,
            totalRepaid: 10000,
            reason: 'Paid off',
            dateArchived: '25/10/2026',
            payments: {'w1': 500},
          ),
          ArchivedLoan(
            id: 'CUST-102__arch_1',
            originalId: 'CUST-102',
            name: 'Lakshmi Devi',
            phone: '9123456789',
            villageName: '002',
            villageId: 'VIL-1',
            disbursed: 8000,
            originalAmount: 7000,
            totalRepaid: 8000,
            status: 'Renewed',
            reason: 'Renewed loan',
            dateArchived: '16/11/2026',
            payments: {'w2': 500},
          ),
          ArchivedLoan(
            id: 'CUST-199__arch_1',
            originalId: 'CUST-199',
            name: 'Suresh Deleted',
            phone: '9000099999',
            villageName: '003',
            villageId: 'VIL-2',
            disbursed: 6000,
            originalAmount: 5000,
            totalRepaid: 2000,
            finalBalance: 4000,
            status: 'Deleted',
            reason: 'Moved away',
            dateArchived: '17/11/2026',
          ),
        ]
      : const <ArchivedLoan>[];

  final periods = includeClosedPeriod
      ? const [
          ClosedPeriod(
            id: 'period-1',
            periodNo: 1,
            startWeekId: 'w1',
            endWeekId: 'w1',
            startCol: 1,
            endCol: 1,
            startDate: '02/11/2026',
            endDate: '08/11/2026',
            status: 'closed',
            totals: {
              'collections': 1000,
              'closingCash': 4500,
              'outstandingBalance': 24000,
            },
            pdfPath: 'period_1/report.pdf',
            sheetPath: 'period_1/ledger.csv',
            jsonPath: 'period_1/archive.json',
          ),
        ]
      : const <ClosedPeriod>[];

  const recon = {
    'w1': WeeklyReconEntry(
      weekId: 'w1',
      prevCash: 4000,
      expenses: 500,
      notes: 'Period 1 fuel',
    ),
    'w2': WeeklyReconEntry(
      weekId: 'w2',
      expenses: 200,
      salaries: 300,
      notes: 'Existing route note',
    ),
    'w3': WeeklyReconEntry(weekId: 'w3', expenses: 150),
  };

  final adjustments = includeClosedPeriod
      ? const [
          LedgerAdjustment(
            id: 'adj-1',
            weekId: 'w2',
            customerId: 'CUST-101',
            kind: 'payment',
            amount: 250,
            reason: 'Late slip correction',
            refPeriodNo: 1,
            refWeekId: 'w1',
            createdBy: 'operator@finroute.site',
            createdAt: '2026-11-10T10:00:00Z',
          ),
        ]
      : const <LedgerAdjustment>[];

  return LedgerSnapshot(
    weeks: weeks,
    customers: customers,
    weeklyReconciliation: recon,
    archive: archive,
    periods: periods,
    adjustments: adjustments,
    lenderProfile: const LenderProfile(
      businessName: 'Sunday Collect',
      lenderName: 'Sai Manikanta',
      phone: '9876543210',
      collectionDay: 'Sunday',
      notes: 'Weekly route ledger',
    ),
    periodsSupported: true,
  );
}

OperatorSession buildSampleSession({
  String email = 'operator@finroute.site',
  bool mustChangePassword = false,
  DateTime? expiresAt,
  DateTime? subscriptionExpiresAt,
}) {
  final now = DateTime.now();
  return OperatorSession(
    email: email,
    clientName: 'Sai Manikanta',
    businessName: 'Sunday Collect',
    tenantDbUrl: 'https://tenant.supabase.co',
    tenantAnonKey: 'sb_publishable_test',
    tenantAuthRequired: true,
    deviceSessionManaged: true,
    mustChangePassword: mustChangePassword,
    rememberMe: true,
    loginTimestampMs: now.millisecondsSinceEpoch,
    expiresAtMs:
        (expiresAt ?? now.add(const Duration(days: 7))).millisecondsSinceEpoch,
    subscriptionExpiresAtMs:
        (subscriptionExpiresAt ?? now.add(const Duration(days: 60)))
            .millisecondsSinceEpoch,
  );
}

class TestAppHarness {
  TestAppHarness._({
    required this.db,
    required this.dao,
    required this.authRepo,
    required this.ledgerRepo,
    required this.reachability,
    required this.syncEngine,
    required this.visitTracker,
    required this.changeLogService,
    required this.periodCloseService,
    required this.exportService,
    required this.executors,
  });

  final AppDatabase db;
  final LedgerLocalDao dao;
  final FakeAuthRepository authRepo;
  final FakeLedgerRepository ledgerRepo;
  final FakeReachabilityService reachability;
  final OutboxSyncEngine syncEngine;
  final FakeVisitTracker visitTracker;
  final FakeChangeLogService changeLogService;
  final FakePeriodCloseService periodCloseService;
  final FakeLedgerExportService exportService;
  final ConfigurableOutboxExecutors executors;

  Future<void> dispose() async {
    await syncEngine.dispose();
    await authRepo.dispose();
    await reachability.dispose();
    await db.close();
    await sl.reset();
  }
}

Future<TestAppHarness> setupTestAppHarness({
  OperatorSession? initialSession,
  LedgerSnapshot? seedSnapshot,
  Map<String, Object> initialPrefs = const {},
  bool online = true,
  Future<void> Function(String actionType, String payloadJson)? onOutboxExecute,
}) async {
  await sl.reset();
  SharedPreferences.setMockInitialValues(initialPrefs);

  final db = AppDatabase(NativeDatabase.memory());
  final dao = LedgerLocalDao(db);
  final reachability = FakeReachabilityService(connected: online);
  final authRepo = FakeAuthRepository(currentSession: initialSession);
  final visitTracker = FakeVisitTracker();
  final changeLogService = FakeChangeLogService();
  final periodCloseService = FakePeriodCloseService();
  final exportService = FakeLedgerExportService();
  final executors = ConfigurableOutboxExecutors(onExecute: onOutboxExecute);
  final mockTenantClient = _FakeMockSupabaseClient();
  final syncEngine = OutboxSyncEngine(
    localDao: dao,
    tenantManager: _FakeTenantManager(mockTenantClient),
    reachability: reachability,
    errorReporter: ErrorReporter(deviceLabelProvider: () => 'test-device'),
    executors: executors,
  );
  final ledgerRepo = FakeLedgerRepository(
    dao: dao,
    syncEngine: syncEngine,
    seedSnapshot: seedSnapshot,
  );
  final deviceInfo = DeviceInfoService();

  await configureDependencies(
    authRepositoryOverride: authRepo,
    databaseOverride: db,
    ledgerRepositoryOverride: ledgerRepo,
    reachabilityOverride: reachability,
    visitTrackerOverride: visitTracker,
    syncEngineOverride: syncEngine,
    changeLogServiceOverride: changeLogService,
    periodCloseServiceOverride: periodCloseService,
    ledgerExportServiceOverride: exportService,
    deviceInfoOverride: deviceInfo,
  );

  return TestAppHarness._(
    db: db,
    dao: dao,
    authRepo: authRepo,
    ledgerRepo: ledgerRepo,
    reachability: reachability,
    syncEngine: syncEngine,
    visitTracker: visitTracker,
    changeLogService: changeLogService,
    periodCloseService: periodCloseService,
    exportService: exportService,
    executors: executors,
  );
}
