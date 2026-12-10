import 'package:drift/native.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('OutboxSyncEngine static policy', () {
    test('backoff schedule follows 5s -> 15s -> 60s -> 120s cap', () {
      expect(OutboxSyncEngine.backoffForAttempt(1), const Duration(seconds: 5));
      expect(
        OutboxSyncEngine.backoffForAttempt(2),
        const Duration(seconds: 15),
      );
      expect(
        OutboxSyncEngine.backoffForAttempt(3),
        const Duration(seconds: 60),
      );
      expect(
        OutboxSyncEngine.backoffForAttempt(4),
        const Duration(seconds: 120),
      );
      expect(
        OutboxSyncEngine.backoffForAttempt(10),
        const Duration(seconds: 120),
      );
    });

    test(
      'classifies RLS 42501 as auth, JWT/network as retry, SQL constraint as failed',
      () {
        expect(
          OutboxSyncEngine.classifyError(
            const PostgrestException(
              message: 'permission denied',
              code: '42501',
            ),
          ),
          OutboxErrorDisposition.auth,
        );
        expect(
          OutboxSyncEngine.classifyError(
            const PostgrestException(message: 'JWT expired', code: 'PGRST301'),
          ),
          OutboxErrorDisposition.retry,
        );
        expect(
          OutboxSyncEngine.classifyError(Exception('SocketException: offline')),
          OutboxErrorDisposition.retry,
        );
        expect(
          OutboxSyncEngine.classifyError(
            const PostgrestException(
              message: 'violates not-null constraint',
              code: '23502',
            ),
          ),
          OutboxErrorDisposition.failed,
        );
      },
    );
  });

  group('LedgerLocalDao & Drift offline persistence', () {
    late AppDatabase db;
    late LedgerLocalDao dao;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      dao = LedgerLocalDao(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('persists and restores a complete tenant ledger snapshot', () async {
      const tenant = 'operator@finroute.site';
      const snapshot = LedgerSnapshot(
        weeks: [
          LedgerWeek(
            id: 'w1',
            colIndex: 1,
            label: 'Week 1',
            date: '01/03/2026',
          ),
        ],
        customers: [
          LedgerCustomer(
            id: 'CUST-101',
            rowId: 'r-101',
            name: 'లక్ష్మి',
            phone: '9876543210',
            disbursed: 12000,
            originalAmount: 10000,
            disbursedDate: '01/03/2026',
            payments: {'w1': 500},
          ),
        ],
        lenderProfile: LenderProfile(
          businessName: 'Mani Sunday',
          lenderName: 'Saimani',
          collectionDay: 'Sunday',
        ),
        periodsSupported: true,
      );

      await dao.saveSnapshot(tenant, snapshot);
      final loaded = await dao.loadSnapshot(tenant);

      expect(loaded.weeks.length, 1);
      expect(loaded.customers.length, 1);
      expect(loaded.customers.first.name, 'లక్ష్మి');
      expect(loaded.customers.first.payments['w1'], 500);
      expect(loaded.lenderProfile.businessName, 'Mani Sunday');
      expect(loaded.periodsSupported, isTrue);
    });

    test(
      'coalesces duplicate pending payment mutations and recovers sending rows',
      () async {
        const tenant = 'operator@finroute.site';
        await dao.saveSnapshot(
          tenant,
          const LedgerSnapshot(
            weeks: [
              LedgerWeek(
                id: 'w1',
                colIndex: 1,
                label: 'Week 1',
                date: '01/03/2026',
              ),
            ],
            customers: [
              LedgerCustomer(
                id: 'CUST-101',
                rowId: 'r-101',
                name: 'Ramesh',
                disbursed: 10000,
              ),
            ],
          ),
        );

        await dao.upsertPaymentAndEnqueue(
          tenantEmail: tenant,
          customerId: 'CUST-101',
          weekId: 'w1',
          amount: 500,
          outboxItem: const OutboxItem(
            id: 'item-1',
            tenantEmail: tenant,
            actionType: 'payment',
            coalesceKey: 'payment:CUST-101:w1',
            label: 'Payment 500',
            payloadJson: '{"customerId":"CUST-101","weekId":"w1","amount":500}',
            createdAtMs: 1000,
          ),
        );

        await dao.upsertPaymentAndEnqueue(
          tenantEmail: tenant,
          customerId: 'CUST-101',
          weekId: 'w1',
          amount: 750,
          outboxItem: const OutboxItem(
            id: 'item-2',
            tenantEmail: tenant,
            actionType: 'payment',
            coalesceKey: 'payment:CUST-101:w1',
            label: 'Payment 750',
            payloadJson: '{"customerId":"CUST-101","weekId":"w1","amount":750}',
            createdAtMs: 2000,
          ),
        );

        final outbox = await dao.loadOutbox(tenant);
        expect(outbox.length, 1);
        expect(outbox.first.payloadJson, contains('750'));

        // Simulate mid-flight app crash while sending, then verify recovery.
        await dao.updateOutboxItem(
          outbox.first.id,
          state: OutboxItemState.sending,
          attempts: 1,
        );
        await dao.resetInterruptedSending(tenant);

        final recovered = await dao.loadOutbox(tenant);
        expect(recovered.first.state, OutboxItemState.pending);
      },
    );
  });
}
