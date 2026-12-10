import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/network/master_supabase_service.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_executors.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/telemetry/device_info_service.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:finroute_collect/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockReachability extends Mock implements ReachabilityService {}

class _MockTenantManager extends Mock implements TenantSupabaseManager {}

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockMasterService extends Mock implements MasterSupabaseService {}

class _MockSecureStorage extends Mock implements SecureStorageService {}

class _MockDeviceInfo extends Mock implements DeviceInfoService {}

class _RecordingExecutors extends OutboxExecutors {
  _RecordingExecutors(this.handler);

  final Future<void> Function(String actionType, Map<String, dynamic> payload)
  handler;

  @override
  Future<void> execute(
    SupabaseClient client, {
    required String actionType,
    required String payloadJson,
  }) async {
    final payload = Map<String, dynamic>.from(
      jsonDecode(payloadJson) as Map<dynamic, dynamic>,
    );
    await handler(actionType, payload);
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(const Duration(seconds: 5));
  });

  group('Regression: OutboxSyncEngine drain, retry, RLS & failure isolation', () {
    late AppDatabase db;
    late LedgerLocalDao dao;
    late _MockReachability reachability;
    late _MockTenantManager tenantManager;
    late _MockSupabaseClient client;
    late StreamController<bool> connectivityStream;

    const tenant = 'operator@finroute.site';

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dao = LedgerLocalDao(db);
      reachability = _MockReachability();
      tenantManager = _MockTenantManager();
      client = _MockSupabaseClient();
      connectivityStream = StreamController<bool>.broadcast();

      when(
        () => reachability.onInterfaceConnectedChanged,
      ).thenAnswer((_) => connectivityStream.stream);
      when(() => tenantManager.client).thenReturn(client);

      await dao.saveSnapshot(
        tenant,
        const LedgerSnapshot(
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
              id: 'CUST-1',
              rowId: 'r-1',
              name: 'Ramesh',
              disbursed: 5000,
            ),
          ],
        ),
      );
    });

    tearDown(() async {
      await connectivityStream.close();
      await db.close();
    });

    test(
      'defers flush while offline and drains FIFO once connectivity returns',
      () async {
        final executedActions = <String>[];
        var online = false;
        when(
          () => reachability.hasActiveInterface(),
        ).thenAnswer((_) async => online);

        final engine = OutboxSyncEngine(
          localDao: dao,
          tenantManager: tenantManager,
          reachability: reachability,
          errorReporter: ErrorReporter(deviceLabelProvider: () => 'test'),
          executors: _RecordingExecutors((action, payload) async {
            executedActions.add('$action:${payload['amount']}');
          }),
        );
        addTearDown(engine.dispose);

        await engine.attachTenant(tenant);
        await dao.upsertPaymentAndEnqueue(
          tenantEmail: tenant,
          customerId: 'CUST-1',
          weekId: 'w1',
          amount: 500,
          outboxItem: engine.buildItem(
            tenantEmail: tenant,
            actionType: 'payment',
            coalesceKey: 'payment:CUST-1:w1',
            payload: {'customerId': 'CUST-1', 'weekId': 'w1', 'amount': 500},
          ),
        );
        await engine.notifyEnqueued();

        final remainingOffline = await engine.flushNow();
        expect(remainingOffline, 1);
        expect(executedActions, isEmpty);
        expect(engine.currentState.cloudConnected, isFalse);

        online = true;
        final remainingOnline = await engine.flushNow();
        expect(remainingOnline, 0);
        expect(executedActions, ['payment:500']);
        expect(engine.currentState.cloudConnected, isTrue);
      },
    );

    test(
      'handles transient SocketException with retry backoff, RLS 42501 with authBlocked, and SQL constraint without blocking queue',
      () async {
        when(
          () => reachability.hasActiveInterface(),
        ).thenAnswer((_) async => true);

        var throwRls = false;
        var throwSocket = true;
        final succeededIds = <String>[];

        final engine = OutboxSyncEngine(
          localDao: dao,
          tenantManager: tenantManager,
          reachability: reachability,
          errorReporter: ErrorReporter(deviceLabelProvider: () => 'test'),
          executors: _RecordingExecutors((action, payload) async {
            final tag = payload['tag']?.toString() ?? '';
            if (tag == 'bad_sql') {
              throw const PostgrestException(
                message: 'null value in column',
                code: '23502',
              );
            }
            if (throwSocket && tag == 'flaky') {
              throw const SocketException('Connection reset');
            }
            if (throwRls) {
              throw const PostgrestException(
                message: 'permission denied for table payments',
                code: '42501',
              );
            }
            succeededIds.add(tag);
          }),
        );
        addTearDown(engine.dispose);

        await engine.attachTenant(tenant);
        await dao.upsertPaymentAndEnqueue(
          tenantEmail: tenant,
          customerId: 'CUST-1',
          weekId: 'w1',
          amount: 100,
          outboxItem: engine.buildItem(
            tenantEmail: tenant,
            actionType: 'payment',
            payload: {'tag': 'bad_sql'},
          ),
        );
        await dao.upsertPaymentAndEnqueue(
          tenantEmail: tenant,
          customerId: 'CUST-1',
          weekId: 'w1',
          amount: 200,
          outboxItem: engine.buildItem(
            tenantEmail: tenant,
            actionType: 'payment',
            payload: {'tag': 'flaky'},
          ),
        );

        // 1. First item permanently fails (23502) -> skipped to failed; second item hits SocketException -> retry pending
        await engine.flushNow();
        expect(engine.currentState.failedCount, 1);
        expect(engine.currentState.pendingCount, 1);
        expect(engine.currentState.entries.length, 2);
        expect(engine.currentState.authBlocked, isFalse);

        // 2. RLS failure blocks queue safely
        throwSocket = false;
        throwRls = true;
        await engine.flushNow();
        expect(engine.currentState.authBlocked, isTrue);

        // 3. Re-auth resolves RLS; retryAllNow resets failed & drains flaky; discard removes bad_sql after failure
        throwRls = false;
        await engine.retryAllNow();
        expect(succeededIds, ['flaky']);
        final failedId = engine.currentState.entries
            .firstWhere((e) => e.state == OutboxItemState.failed)
            .id;
        await engine.discardEntry(failedId);
        expect(engine.currentState.pendingCount, 0);
      },
    );
  });

  group(
    'Regression: SupabaseAuthRepository gateway, legacy fallback & offline heartbeat',
    () {
      late _MockMasterService masterService;
      late _MockTenantManager tenantManager;
      late _MockSecureStorage secureStorage;
      late _MockDeviceInfo deviceInfo;
      late _MockSupabaseClient tenantClient;
      late SupabaseAuthRepository repo;

      setUp(() {
        masterService = _MockMasterService();
        tenantManager = _MockTenantManager();
        secureStorage = _MockSecureStorage();
        deviceInfo = _MockDeviceInfo();
        tenantClient = _MockSupabaseClient();

        when(
          () => tenantManager.onUnexpectedSignedOut,
        ).thenAnswer((_) => const Stream<void>.empty());
        when(
          () => secureStorage.getOrCreateDeviceSessionId(),
        ).thenAnswer((_) async => 'dev-123');
        when(() => deviceInfo.deviceLabel).thenReturn('Pixel 8');
        when(
          () => secureStorage.writeOperatorSessionJson(any()),
        ).thenAnswer((_) async {});
        when(
          () => tenantManager.connect(
            tenantDbUrl: any(named: 'tenantDbUrl'),
            tenantAnonKey: any(named: 'tenantAnonKey'),
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
            tenantAuthRequired: any(named: 'tenantAuthRequired'),
          ),
        ).thenAnswer((_) async => tenantClient);

        repo = SupabaseAuthRepository(
          masterService: masterService,
          tenantManager: tenantManager,
          secureStorage: secureStorage,
          deviceInfo: deviceInfo,
          clock: () => DateTime(2026, 12, 10, 12),
        );
      });

      test(
        'signIn parses DD/MM/YYYY subscription expiry, connects tenant client, and persists session',
        () async {
          when(
            () => masterService.invokeFunction(
              'tenant-login',
              body: any(named: 'body'),
            ),
          ).thenAnswer(
            (_) async => {
              'success': true,
              'tenantDbUrl': 'https://abc.supabase.co',
              'tenantAnonKey': 'sb_publishable_key',
              'tenantAuthRequired': true,
              'clientName': 'Sai',
              'businessName': 'Sunday Route',
              'expiresAt': '20/12/2026',
              'session': {
                'access_token': 'acc-tok',
                'refresh_token': 'ref-tok',
              },
            },
          );

          final session = await repo.signIn(
            email: '  Operator@FinRoute.site ',
            password: 'password123',
            rememberMe: true,
          );

          expect(session.email, 'operator@finroute.site');
          expect(session.businessName, 'Sunday Route');
          expect(
            session.subscriptionExpiresAtMs,
            DateTime(2026, 12, 20).millisecondsSinceEpoch,
          );
          verify(() => secureStorage.writeOperatorSessionJson(any())).called(1);
        },
      );

      test(
        'signIn falls back to verify_tenant_login RPC ONLY on 404 edge function response',
        () async {
          when(
            () => masterService.invokeFunction(
              'tenant-login',
              body: any(named: 'body'),
            ),
          ).thenThrow(const ServerFailure('Not found', code: '404'));
          when(
            () => masterService.rpc(
              'verify_tenant_login',
              params: any(named: 'params'),
            ),
          ).thenAnswer(
            (_) async => {
              'success': true,
              'tenant_supabase_url': 'https://legacy.supabase.co',
              'tenant_anon_key': 'legacy-anon-key',
              'client_name': 'Legacy Client',
            },
          );

          final session = await repo.signIn(
            email: 'legacy@finroute.site',
            password: 'secret',
            rememberMe: false,
          );

          expect(session.deviceSessionManaged, isFalse);
          expect(session.clientName, 'Legacy Client');
        },
      );

      test(
        'pingHeartbeat returns active:null when offline so active collection never signs out',
        () async {
          when(
            () => masterService.invokeFunction(
              'tenant-session',
              body: any(named: 'body'),
              timeout: any(named: 'timeout'),
            ),
          ).thenThrow(const SocketException('No route to host'));

          final heartbeat = await repo.pingHeartbeat(
            email: 'operator@finroute.site',
          );
          expect(heartbeat.active, isNull);
          expect(heartbeat.reason, isNull);
        },
      );
    },
  );
}
