import 'package:drift/native.dart';
import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/core/widgets/finroute_checkbox.dart';
import 'package:finroute_collect/core/widgets/finroute_logo.dart';
import 'package:finroute_collect/features/archive/presentation/screens/archive_screen.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_quick_sheet.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  OperatorSession? currentSession;
  int? seedExpiresAtMs;

  @override
  Stream<void> get onUnexpectedTenantSignOut => const Stream<void>.empty();

  @override
  Future<OperatorSession?> restoreSession() async => currentSession;

  @override
  Future<OperatorSession> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final now = DateTime.now();
    final session = OperatorSession(
      email: email,
      clientName: 'Mani',
      businessName: 'Mani Sunday',
      tenantDbUrl: 'https://tenant.supabase.co',
      tenantAnonKey: 'sb_publishable_test',
      tenantAuthRequired: true,
      deviceSessionManaged: true,
      mustChangePassword: false,
      rememberMe: rememberMe,
      loginTimestampMs: now.millisecondsSinceEpoch,
      expiresAtMs:
          seedExpiresAtMs ??
          now.add(const Duration(days: 30)).millisecondsSinceEpoch,
    );
    currentSession = session;
    return session;
  }

  @override
  Future<void> signOut({OperatorSession? session}) async {
    currentSession = null;
  }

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

class _FakeLedgerRepository extends LedgerRepository {
  _FakeLedgerRepository({
    required super.localDao,
    required super.syncEngine,
    this.seedSnapshot = const LedgerSnapshot(),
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
  late _FakeAuthRepository fakeAuth;
  late AppDatabase inMemoryDb;

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    fakeAuth = _FakeAuthRepository();
    inMemoryDb = AppDatabase(NativeDatabase.memory());
    await configureDependencies(
      authRepositoryOverride: fakeAuth,
      databaseOverride: inMemoryDb,
    );
  });

  tearDown(() async {
    await inMemoryDb.close();
    await sl.reset();
  });

  testWidgets(
    'unauthenticated app boots Welcome, toggles Telugu, and signs in',
    (tester) async {
      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      // Lands on Compact Welcome Screen in English.
      expect(find.text('Partner sign in'), findsOneWidget);
      expect(
        find.text('Weekly collection ledger for microfinance routes'),
        findsOneWidget,
      );

      // Toggle to Telugu and verify instant update.
      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();
      expect(find.text('భాగస్వామి లాగిన్'), findsOneWidget);

      // Switch back to English and open Login.
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Partner sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to your ledger'), findsOneWidget);

      // Fill email & password, accept Terms consent, and sign in.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'operator@finroute.site');
      await tester.enterText(fields.at(1), 'StrongPass123');
      final checkboxes = find.byType(FinRouteCheckboxRow);
      await tester.tap(checkboxes.at(1));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign in to tracker'));
      await tester.pumpAndSettle();

      // Redirected to 4-tab LedgerShell with logo-only AppBar.
      expect(find.byType(FinRouteLogo), findsOneWidget);
      expect(find.text('Collect'), findsOneWidget);
      expect(find.text('Ledger'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
    },
  );

  testWidgets(
    'Design System Gallery renders refined KPI panel in EN & తెలుగు',
    (tester) async {
      await tester.pumpWidget(
        const FinRouteApp(initialLocation: AppRoutes.debugGallery),
      );
      await tester.pumpAndSettle();

      expect(find.text('Design system gallery'), findsOneWidget);
      expect(find.text('₹ 11,22,000'), findsOneWidget);

      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();
      expect(find.text('మిగిలిన బకాయి'), findsOneWidget);
      expect(find.text('అసలు మొత్తం'), findsOneWidget);
    },
  );

  testWidgets(
    'compact 360x820 viewport renders Welcome & Login cleanly in EN and తెలుగు without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('భాగస్వామి లాగిన్'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'PlanExpiryBanner shows when plan ends within 7 days and hides when Dismiss today is tapped',
    (tester) async {
      final now = DateTime.now();
      fakeAuth.currentSession = OperatorSession(
        email: 'operator@finroute.site',
        clientName: 'Mani',
        businessName: 'Mani Sunday',
        tenantDbUrl: 'https://tenant.supabase.co',
        tenantAnonKey: 'sb_publishable_test',
        tenantAuthRequired: true,
        deviceSessionManaged: true,
        mustChangePassword: false,
        rememberMe: true,
        loginTimestampMs: now.millisecondsSinceEpoch,
        expiresAtMs: now.add(const Duration(days: 7)).millisecondsSinceEpoch,
        subscriptionExpiresAtMs: now
            .add(const Duration(days: 3))
            .millisecondsSinceEpoch,
      );

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      expect(find.text('Renew now'), findsOneWidget);
      expect(find.text('Dismiss today'), findsOneWidget);

      await tester.tap(find.text('Dismiss today'));
      await tester.pumpAndSettle();

      expect(find.text('Dismiss today'), findsNothing);
      expect(
        sl<AppPreferences>().getPlanBannerDismissedDate(
          'operator@finroute.site',
        ),
        isNotEmpty,
      );
    },
  );

  testWidgets(
    'ArchiveScreen filters records by search query and status chips',
    (tester) async {
      const archiveSeed = LedgerSnapshot(
        archive: [
          ArchivedLoan(
            id: 'CUST-1__arch_1',
            originalId: 'CUST-1',
            name: 'Lakshmi Devi',
            villageName: '002',
            disbursed: 10000,
            totalRepaid: 10000,
            reason: 'Paid off',
          ),
          ArchivedLoan(
            id: 'CUST-2__arch_1',
            originalId: 'CUST-2',
            name: 'Ravi Kumar',
            villageName: '003',
            disbursed: 15000,
            totalRepaid: 15000,
            status: 'Renewed',
            reason: 'Renewed loan',
          ),
          ArchivedLoan(
            id: 'CUST-3__arch_1',
            originalId: 'CUST-3',
            name: 'Suresh Babu',
            villageName: '004',
            disbursed: 8000,
            totalRepaid: 2000,
            status: 'Deleted',
            reason: 'Deleted borrower',
          ),
        ],
      );

      final fakeRepo = _FakeLedgerRepository(
        localDao: sl<LedgerLocalDao>(),
        syncEngine: sl<OutboxSyncEngine>(),
        seedSnapshot: archiveSeed,
      );
      final cubit = LedgerCubit(
        repository: fakeRepo,
        syncEngine: sl<OutboxSyncEngine>(),
        preferences: sl<AppPreferences>(),
      );
      addTearDown(cubit.close);
      await cubit.initializeForTenant('op@finroute.site');

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
            BlocProvider<LedgerCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            theme: AppTheme.light(const Locale('en')),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ArchiveScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lakshmi Devi'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('Suresh Babu'), findsOneWidget);

      await tester.tap(find.text('Renewed').first);
      await tester.pumpAndSettle();
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('Lakshmi Devi'), findsNothing);
      expect(find.text('Suresh Babu'), findsNothing);

      await tester.tap(find.textContaining('All').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Lakshmi');
      await tester.pumpAndSettle();
      expect(find.text('Lakshmi Devi'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsNothing);
    },
  );

  testWidgets(
    'CustomerQuickSheet displays strikethrough prior-cycle payments and Send receipt action',
    (tester) async {
      const renewedSeed = LedgerSnapshot(
        weeks: [
          LedgerWeek(
            id: 'w1',
            colIndex: 1,
            label: 'Week 1',
            date: '01/11/2026',
          ),
          LedgerWeek(
            id: 'w2',
            colIndex: 2,
            label: 'Week 2',
            date: '08/11/2026',
          ),
        ],
        customers: [
          LedgerCustomer(
            id: 'CUST-105',
            rowId: 'r-105',
            name: 'Padma',
            phone: '9876543210',
            disbursed: 10000,
            originalAmount: 8000,
            renewedAtWeek: 'w2',
            payments: {'w2': 1000},
            pastCyclePayments: {'w1': 500},
          ),
        ],
      );

      final fakeRepo = _FakeLedgerRepository(
        localDao: sl<LedgerLocalDao>(),
        syncEngine: sl<OutboxSyncEngine>(),
        seedSnapshot: renewedSeed,
      );
      final cubit = LedgerCubit(
        repository: fakeRepo,
        syncEngine: sl<OutboxSyncEngine>(),
        preferences: sl<AppPreferences>(),
      );
      addTearDown(cubit.close);
      await cubit.initializeForTenant('op@finroute.site');

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
            BlocProvider<LedgerCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            theme: AppTheme.light(const Locale('en')),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: CustomerQuickSheet(
                  customerRowId: 'r-105',
                  onEditCustomer: (_) {},
                  onRenewCustomer: (_) {},
                  onDeleteCustomer: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Send receipt'), findsOneWidget);
      expect(find.text('Renewed: Week 2'), findsOneWidget);
      final pastText = tester.widget<Text>(find.text('₹ 500'));
      expect(pastText.style?.decoration, TextDecoration.lineThrough);
      final activeText = tester.widget<Text>(find.text('₹ 1,000').last);
      expect(activeText.style?.decoration, isNot(TextDecoration.lineThrough));
    },
  );
}
