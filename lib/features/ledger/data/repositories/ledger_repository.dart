import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';

/// Offline-first repository combining the Drift local mirror, FIFO Outbox
/// engine, and live tenant Supabase remote datasource.
class LedgerRepository {
  LedgerRepository({
    required LedgerLocalDao localDao,
    required TenantLedgerRemoteDataSource remoteDataSource,
    required OutboxSyncEngine syncEngine,
  }) : _localDao = localDao,
       _remoteDataSource = remoteDataSource,
       _syncEngine = syncEngine;

  final LedgerLocalDao _localDao;
  final TenantLedgerRemoteDataSource _remoteDataSource;
  final OutboxSyncEngine _syncEngine;

  /// Loads the cached local snapshot immediately (works 100% offline).
  Future<LedgerSnapshot> loadLocalSnapshot(String tenantEmail) {
    return _localDao.loadSnapshot(tenantEmail);
  }

  /// Flushes any pending outbox edits first; if all edits are sent, pulls the
  /// latest live tenant ledger from Supabase and updates the Drift mirror.
  ///
  /// Retries waking paused Supabase DBs up to 2 times (matching web behavior).
  Future<({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})>
  syncFromCloud(String tenantEmail) async {
    final remaining = await _syncEngine.flushNow();
    if (remaining > 0) {
      final cached = await _localDao.loadSnapshot(tenantEmail);
      _syncEngine.updateCloudStatus(
        connected: false,
        bannerText: 'Showing data saved on this device',
      );
      return (snapshot: cached, fromCloud: false, pendingUnsent: remaining);
    }

    var attempt = 0;
    while (true) {
      try {
        final remote = await _remoteDataSource.fetchFullLedger();
        await _localDao.saveSnapshot(tenantEmail, remote);
        _syncEngine.updateCloudStatus(connected: true);
        return (snapshot: remote, fromCloud: true, pendingUnsent: 0);
      } on UnauthorizedFailure {
        rethrow;
      } on AppFailure catch (failure) {
        final isWakeable =
            failure is TimeoutFailure ||
            failure is NetworkFailure ||
            failure.code == '503' ||
            failure.code == '504';
        if (isWakeable && attempt < 2) {
          attempt++;
          _syncEngine.updateCloudStatus(
            connected: false,
            bannerText: 'Waking database (attempt $attempt/2)…',
          );
          await Future<void>.delayed(const Duration(milliseconds: 2200));
          continue;
        }
        _syncEngine.updateCloudStatus(
          connected: false,
          error: failure.message,
          bannerText: 'Showing data saved on this device',
        );
        final cached = await _localDao.loadSnapshot(tenantEmail);
        return (snapshot: cached, fromCloud: false, pendingUnsent: 0);
      }
    }
  }

  /// Persists an optimistic payment locally and queues `payment` in FIFO outbox.
  Future<void> savePaymentOptimistic({
    required String tenantEmail,
    required String customerId,
    required String customerName,
    required String weekId,
    required String weekLabel,
    required double amount,
  }) async {
    final outboxItem = _syncEngine.buildItem(
      tenantEmail: tenantEmail,
      actionType: 'payment',
      coalesceKey: 'payment:$customerId:$weekId',
      label: 'Payment ₹${amount.round()} ($weekLabel) for "$customerName"',
      payload: {
        'customerId': customerId,
        'weekId': weekId,
        'amount': amount,
      },
    );

    await _localDao.upsertPaymentAndEnqueue(
      tenantEmail: tenantEmail,
      customerId: customerId,
      weekId: weekId,
      amount: amount,
      outboxItem: outboxItem,
    );
    await _syncEngine.notifyEnqueued();
  }

  /// Persists an updated [LedgerSnapshot] locally along with one or more
  /// queued outbox mutations.
  Future<void> commitSnapshotMutation({
    required String tenantEmail,
    required LedgerSnapshot updatedSnapshot,
    required List<
      ({
        String actionType,
        Map<String, dynamic> payload,
        String? coalesceKey,
        String label,
      })
    >
    outboxMutations,
  }) async {
    if (outboxMutations.isEmpty) {
      await _localDao.saveSnapshot(tenantEmail, updatedSnapshot);
      return;
    }

    final first = outboxMutations.first;
    final firstItem = _syncEngine.buildItem(
      tenantEmail: tenantEmail,
      actionType: first.actionType,
      payload: first.payload,
      coalesceKey: first.coalesceKey,
      label: first.label,
    );

    await _localDao.saveSnapshot(
      tenantEmail,
      updatedSnapshot,
      enqueueOutbox: firstItem,
    );

    for (var i = 1; i < outboxMutations.length; i++) {
      final m = outboxMutations[i];
      await _localDao.enqueueOutbox(
        _syncEngine.buildItem(
          tenantEmail: tenantEmail,
          actionType: m.actionType,
          payload: m.payload,
          coalesceKey: m.coalesceKey,
          label: m.label,
        ),
      );
    }

    await _syncEngine.notifyEnqueued();
  }
}
