import 'dart:async';

import 'package:drift/native.dart';
import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_executors.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/telemetry/device_info_service.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/core/widgets/finroute_checkbox.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _OnDeviceReachability implements ReachabilityService {
  final _ctrl = StreamController<bool>.broadcast();
  @override
  Stream<bool> get onInterfaceConnectedChanged => _ctrl.stream;
  @override
  Future<bool> hasActiveInterface() async => true;
  @override
  Future<bool> isReachable({String? host}) async => true;
  Future<void> dispose() => _ctrl.close();
}

class _OnDeviceVisitTracker extends VisitTracker {
  @override
  Future<void> track({
    required String event,
    required String page,
    required String languageCode,
    String device = 'phone',
    bool oncePerSession = false,
  }) async {}
}

class _OnDeviceAuthRepo implements AuthRepository {
  OperatorSession? _session;
  @override
  Stream<void> get onUnexpectedTenantSignOut => const Stream<void>.empty();
  @override
  Future<OperatorSession?> restoreSession() async => _session;
  @override
  Future<OperatorSession> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final now = DateTime.now();
    _session = OperatorSession(
      email: email.trim().toLowerCase(),
      clientName: 'E2E Tester',
      businessName: 'Sunday Collect',
      tenantDbUrl: 'https://tenant.supabase.co',
      tenantAnonKey: 'sb_publishable_e2e',
      tenantAuthRequired: false,
      deviceSessionManaged: false,
      mustChangePassword: false,
      rememberMe: rememberMe,
      loginTimestampMs: now.millisecondsSinceEpoch,
      expiresAtMs: now.add(const Duration(days: 7)).millisecondsSinceEpoch,
    );
    return _session!;
  }

  @override
  Future<void> signOut({OperatorSession? session}) async => _session = null;

  @override
  Future<OperatorSession> changePassword({
    required OperatorSession session,
    required String currentPassword,
    required String newPassword,
  }) async => session.copyWith(mustChangePassword: false);

  @override
  Future<HeartbeatResult> pingHeartbeat({required String email}) async =>
      (active: true, reason: null);
}

class _NoopExecutors extends OutboxExecutors {
  const _NoopExecutors();
  @override
  Future<void> execute(
    SupabaseClient client, {
    required String actionType,
    required String payloadJson,
  }) async {}
}

class _OnDeviceLedgerRepo extends LedgerRepository {
  _OnDeviceLedgerRepo({
    required this.dao,
    required super.syncEngine,
    required this.seed,
  }) : super(
         localDao: dao,
         remoteDataSource: TenantLedgerRemoteDataSource(
           TenantSupabaseManager(SecureStorageService()),
         ),
       );

  final LedgerLocalDao dao;
  final LedgerSnapshot seed;

  @override
  Future<({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})>
  syncFromCloud(String tenantEmail) async {
    await dao.saveSnapshot(tenantEmail, seed);
    return (snapshot: seed, fromCloud: true, pendingUnsent: 0);
  }
}

class _OnDeviceChangeLogService extends ChangeLogService {
  _OnDeviceChangeLogService()
    : super(TenantSupabaseManager(SecureStorageService()));
  @override
  Future<ChangeHistoryResult> fetchLatest({
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    bool isTelugu = false,
  }) async => const ChangeHistoryResult(items: [], supported: true);
}

class _OnDevicePeriodCloseService extends PeriodCloseService {
  _OnDevicePeriodCloseService()
    : super(
        tenantManager: TenantSupabaseManager(SecureStorageService()),
        exportService: LedgerExportService(
          TenantSupabaseManager(SecureStorageService()),
        ),
      );

  @override
  Future<String> createSignedReportUrl(
    String storagePath, {
    bool download = false,
    int expiresInSeconds = 600,
  }) async => 'https://example.com/$storagePath';
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android E2E: Login -> Bilingual switch -> Collect -> Full Table -> Cash -> Periods -> Change history',
    (tester) async {
      await sl.reset();
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      final dao = LedgerLocalDao(db);
      final reach = _OnDeviceReachability();
      final authRepo = _OnDeviceAuthRepo();
      final syncEngine = OutboxSyncEngine(
        localDao: dao,
        tenantManager: TenantSupabaseManager(SecureStorageService()),
        reachability: reach,
        errorReporter: ErrorReporter(deviceLabelProvider: () => 'e2e'),
        executors: const _NoopExecutors(),
      );

      const seed = LedgerSnapshot(
        weeks: [
          LedgerWeek(
            id: 'w1',
            colIndex: 1,
            label: 'Week 1',
            date: '02/11/2026',
          ),
          LedgerWeek(
            id: 'w2',
            colIndex: 2,
            label: 'Week 2',
            date: '09/11/2026',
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
            name: 'లక్ష్మి',
            phone: '9876543210',
            villageName: '002',
            villageId: 'VIL-1',
            disbursed: 10000,
            originalAmount: 9000,
            payments: {'w1': 500},
          ),
        ],
        lenderProfile: LenderProfile(
          businessName: 'Sunday Collect',
          lenderName: 'Sai',
          collectionDay: 'Sunday',
        ),
        periodsSupported: true,
      );

      await configureDependencies(
        authRepositoryOverride: authRepo,
        databaseOverride: db,
        ledgerRepositoryOverride: _OnDeviceLedgerRepo(
          dao: dao,
          syncEngine: syncEngine,
          seed: seed,
        ),
        reachabilityOverride: reach,
        visitTrackerOverride: _OnDeviceVisitTracker(),
        syncEngineOverride: syncEngine,
        changeLogServiceOverride: _OnDeviceChangeLogService(),
        periodCloseServiceOverride: _OnDevicePeriodCloseService(),
        deviceInfoOverride: DeviceInfoService(),
      );

      addTearDown(() async {
        await syncEngine.dispose();
        await reach.dispose();
        await db.close();
        await sl.reset();
      });

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      // Welcome -> Partner sign in
      expect(find.text('Partner sign in'), findsOneWidget);
      await tester.tap(find.text('Partner sign in'));
      await tester.pumpAndSettle();

      // Enter credentials & consent
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'e2e@finroute.site');
      await tester.enterText(fields.at(1), 'Password123');
      await tester.tap(find.byType(FinRouteCheckboxRow).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in to tracker'));
      await tester.pumpAndSettle();

      // Collect tab active
      expect(find.text('Sunday Collect'), findsOneWidget);
      expect(find.text('లక్ష్మి'), findsOneWidget);

      // Ledger -> Full table
      await tester.tap(find.text('Ledger'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Full table'));
      await tester.pumpAndSettle();
      expect(find.text('CUST-101'), findsOneWidget);

      // Cash -> Cash book
      await tester.tap(find.text('Cash'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cash book'));
      await tester.pumpAndSettle();

      // More -> Periods -> Back -> Change history -> Back -> Toggle Telugu
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Periods'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cash book'));
      await tester.pumpAndSettle();
      expect(find.text('Total (2 weeks)'), findsOneWidget);
      Navigator.of(tester.element(find.text('Periods'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change history'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Change history'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();
      expect(find.text('వసూలు'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
