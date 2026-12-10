import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';

/// Data Access Object handling atomic local mirror reads/writes and FIFO
/// `outbox_queue` persistence scoped strictly per `tenantEmail`.
class LedgerLocalDao {
  LedgerLocalDao(this._db);

  final AppDatabase _db;

  /// Loads the complete cached [LedgerSnapshot] for [tenantEmail].
  Future<LedgerSnapshot> loadSnapshot(String tenantEmail) async {
    final key = tenantEmail.trim().toLowerCase();

    final customersRows =
        await (_db.select(_db.localCustomers)
              ..where((t) => t.tenantEmail.equals(key))
              ..orderBy([(t) => OrderingTerm.asc(t.rowOrder)]))
            .get();
    final weeksRows =
        await (_db.select(_db.localWeeks)
              ..where((t) => t.tenantEmail.equals(key))
              ..orderBy([(t) => OrderingTerm.asc(t.colIndex)]))
            .get();
    final paymentRows = await (_db.select(
      _db.localPayments,
    )..where((t) => t.tenantEmail.equals(key))).get();
    final reconRows = await (_db.select(
      _db.localReconciliations,
    )..where((t) => t.tenantEmail.equals(key))).get();
    final archiveRows = await (_db.select(
      _db.localLoanArchive,
    )..where((t) => t.tenantEmail.equals(key))).get();
    final periodRows =
        await (_db.select(_db.localPeriods)
              ..where((t) => t.tenantEmail.equals(key))
              ..orderBy([(t) => OrderingTerm.asc(t.periodNo)]))
            .get();
    final adjRows = await (_db.select(
      _db.localAdjustments,
    )..where((t) => t.tenantEmail.equals(key))).get();
    final settingsRow = await (_db.select(
      _db.localTenantSettings,
    )..where((t) => t.tenantEmail.equals(key))).getSingleOrNull();

    final paymentsByCustomer = <String, Map<String, double>>{};
    for (final p in paymentRows) {
      paymentsByCustomer.putIfAbsent(p.customerId, () => {})[p.weekId] =
          p.amount;
    }

    final weeks = weeksRows
        .map(
          (w) => LedgerWeek(
            id: w.id,
            colIndex: w.colIndex,
            label: w.label,
            date: w.weekDate,
          ),
        )
        .toList(growable: false);

    final rawCustomers = <LedgerCustomer>[];
    for (var i = 0; i < customersRows.length; i++) {
      final c = customersRows[i];
      rawCustomers.add(
        LedgerCustomer(
          id: c.id,
          rowId: 'row-${c.id}-$i',
          name: c.name,
          phone: c.phone,
          disbursed: c.disbursed,
          originalAmount: c.originalAmount,
          disbursedDate: c.disbursedDate,
          startWeekId: c.startWeekId,
          isVillageDivider: c.isVillageDivider,
          villageName: c.villageName,
          villageId: c.villageId,
          rowOrder: c.rowOrder,
          renewedAtWeek: c.renewedAtWeek,
          pastCyclePayments: _decodeDoubleMap(c.pastCyclePaymentsJson),
          isArchived: c.isArchived,
          carriedPaid: c.carriedPaid,
          payments: paymentsByCustomer[c.id] ?? const {},
        ),
      );
    }

    final adjustments = adjRows
        .map(
          (a) => LedgerAdjustment(
            id: a.id,
            weekId: a.weekId,
            customerId: a.customerId,
            kind: a.kind,
            amount: a.amount,
            reason: a.reason,
            refPeriodNo: a.refPeriodNo,
            refWeekId: a.refWeekId,
            createdBy: a.createdBy,
            createdAt: a.createdAt,
          ),
        )
        .toList(growable: false);

    final customers = LedgerCalculator.attachAdjustmentTotals(
      LedgerCalculator.normalizeCustomers(rawCustomers),
      adjustments,
      weeks,
    );

    final reconMap = <String, WeeklyReconEntry>{
      for (final r in reconRows)
        r.weekId: WeeklyReconEntry(
          weekId: r.weekId,
          prevCash: r.prevCash,
          expenses: r.expenses,
          amountGiven: r.amountGiven,
          salaries: r.salaries,
          notes: r.notes,
          collectionsSnapshot: r.collectionsSnapshot,
        ),
    };

    final archive = archiveRows
        .map(
          (a) => ArchivedLoan(
            id: a.id,
            originalId: a.originalCustomerId,
            name: a.name,
            phone: a.phone,
            villageName: a.villageName,
            villageId: a.villageId,
            disbursed: a.disbursed,
            originalAmount: a.originalAmount,
            totalRepaid: a.totalRepaid,
            finalBalance: a.finalBalance,
            status: a.status,
            reason: a.reason,
            dateArchived: a.dateArchived,
            payments: _decodeDoubleMap(a.paymentsSnapshotJson),
          ),
        )
        .toList(growable: false);

    final periods = periodRows
        .map(
          (p) => ClosedPeriod(
            id: p.id,
            periodNo: p.periodNo,
            startWeekId: p.startWeekId,
            endWeekId: p.endWeekId,
            startCol: p.startCol,
            endCol: p.endCol,
            startDate: p.startDate,
            endDate: p.endDate,
            status: p.status,
            totals: _decodeDynamicMap(p.totalsJson),
            pdfPath: p.pdfPath,
            sheetPath: p.sheetPath,
            jsonPath: p.jsonPath,
            pdfBytes: p.pdfBytes,
            closedAt: p.closedAt,
            closedBy: p.closedBy,
            purgedAt: p.purgedAt,
          ),
        )
        .toList(growable: false);

    return LedgerSnapshot(
      weeks: weeks,
      customers: customers,
      weeklyReconciliation: reconMap,
      archive: archive,
      periods: periods,
      adjustments: adjustments,
      periodsSupported: settingsRow?.periodsSupported ?? false,
      periodMonths: settingsRow?.periodMonths ?? 4,
      periodsKept: settingsRow?.periodsKept ?? 3,
      lenderProfile: LenderProfile(
        businessName: settingsRow?.businessName ?? '',
        lenderName: settingsRow?.lenderName ?? '',
        phone: settingsRow?.phone ?? '',
        collectionDay: settingsRow?.collectionDay ?? '',
        notes: settingsRow?.notes ?? '',
      ),
      lastSyncedAt: settingsRow?.lastSyncedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(settingsRow!.lastSyncedAtMs!)
          : null,
    );
  }

  /// Atomically replaces the cached tenant mirror inside one SQLite transaction.
  Future<void> saveSnapshot(
    String tenantEmail,
    LedgerSnapshot snapshot, {
    OutboxItem? enqueueOutbox,
  }) async {
    final key = tenantEmail.trim().toLowerCase();
    await _db.transaction(() async {
      await (_db.delete(
        _db.localCustomers,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localWeeks,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localPayments,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localReconciliations,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localLoanArchive,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localPeriods,
      )..where((t) => t.tenantEmail.equals(key))).go();
      await (_db.delete(
        _db.localAdjustments,
      )..where((t) => t.tenantEmail.equals(key))).go();

      await _db.batch((batch) {
        if (snapshot.weeks.isNotEmpty) {
          batch.insertAll(
            _db.localWeeks,
            snapshot.weeks.map(
              (w) => LocalWeeksCompanion.insert(
                tenantEmail: key,
                id: w.id,
                colIndex: Value(w.colIndex),
                label: w.label,
                weekDate: Value(w.date),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }

        if (snapshot.customers.isNotEmpty) {
          final customerCompanions = <LocalCustomersCompanion>[];
          final paymentCompanions = <LocalPaymentsCompanion>[];

          for (var i = 0; i < snapshot.customers.length; i++) {
            final c = snapshot.customers[i];
            customerCompanions.add(
              LocalCustomersCompanion.insert(
                tenantEmail: key,
                id: c.id,
                name: c.name,
                phone: Value(c.phone),
                disbursed: Value(c.disbursed),
                originalAmount: Value(c.originalAmount),
                disbursedDate: Value(c.disbursedDate),
                startWeekId: Value(c.startWeekId),
                isVillageDivider: Value(c.isVillageDivider),
                villageName: Value(c.villageName),
                villageId: Value(c.villageId),
                rowOrder: Value(i + 1),
                renewedAtWeek: Value(c.renewedAtWeek),
                pastCyclePaymentsJson: Value(
                  c.pastCyclePayments.isEmpty
                      ? null
                      : jsonEncode(c.pastCyclePayments),
                ),
                isArchived: Value(c.isArchived),
                carriedPaid: Value(c.carriedPaid),
              ),
            );

            c.payments.forEach((weekId, amount) {
              paymentCompanions.add(
                LocalPaymentsCompanion.insert(
                  tenantEmail: key,
                  customerId: c.id,
                  weekId: weekId,
                  amount: Value(amount),
                ),
              );
            });
          }

          batch.insertAll(
            _db.localCustomers,
            customerCompanions,
            mode: InsertMode.insertOrReplace,
          );
          if (paymentCompanions.isNotEmpty) {
            batch.insertAll(
              _db.localPayments,
              paymentCompanions,
              mode: InsertMode.insertOrReplace,
            );
          }
        }

        if (snapshot.weeklyReconciliation.isNotEmpty) {
          batch.insertAll(
            _db.localReconciliations,
            snapshot.weeklyReconciliation.values.map(
              (r) => LocalReconciliationsCompanion.insert(
                tenantEmail: key,
                weekId: r.weekId,
                prevCash: Value(r.prevCash),
                expenses: Value(r.expenses),
                amountGiven: Value(r.amountGiven),
                salaries: Value(r.salaries),
                notes: Value(r.notes),
                collectionsSnapshot: Value(r.collectionsSnapshot),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }

        if (snapshot.archive.isNotEmpty) {
          batch.insertAll(
            _db.localLoanArchive,
            snapshot.archive.map(
              (a) => LocalLoanArchiveCompanion.insert(
                tenantEmail: key,
                id: a.id,
                originalCustomerId: Value(a.originalId),
                name: a.name,
                phone: Value(a.phone),
                villageName: Value(a.villageName),
                villageId: Value(a.villageId),
                disbursed: Value(a.disbursed),
                originalAmount: Value(a.originalAmount),
                totalRepaid: Value(a.totalRepaid),
                finalBalance: Value(a.finalBalance),
                status: Value(a.status),
                reason: Value(a.reason),
                dateArchived: Value(a.dateArchived),
                paymentsSnapshotJson: Value(jsonEncode(a.payments)),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }

        if (snapshot.periods.isNotEmpty) {
          batch.insertAll(
            _db.localPeriods,
            snapshot.periods.map(
              (p) => LocalPeriodsCompanion.insert(
                tenantEmail: key,
                id: p.id,
                periodNo: p.periodNo,
                startWeekId: Value(p.startWeekId),
                endWeekId: Value(p.endWeekId),
                startCol: Value(p.startCol),
                endCol: Value(p.endCol),
                startDate: Value(p.startDate),
                endDate: Value(p.endDate),
                status: Value(p.status),
                totalsJson: Value(jsonEncode(p.totals)),
                pdfPath: Value(p.pdfPath),
                sheetPath: Value(p.sheetPath),
                jsonPath: Value(p.jsonPath),
                pdfBytes: Value(p.pdfBytes),
                closedAt: Value(p.closedAt),
                closedBy: Value(p.closedBy),
                purgedAt: Value(p.purgedAt),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }

        if (snapshot.adjustments.isNotEmpty) {
          batch.insertAll(
            _db.localAdjustments,
            snapshot.adjustments.map(
              (a) => LocalAdjustmentsCompanion.insert(
                tenantEmail: key,
                id: a.id,
                weekId: a.weekId,
                customerId: Value(a.customerId),
                kind: a.kind,
                amount: Value(a.amount),
                reason: Value(a.reason),
                refPeriodNo: Value(a.refPeriodNo),
                refWeekId: Value(a.refWeekId),
                createdBy: Value(a.createdBy),
                createdAt: Value(a.createdAt),
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });

      await _db
          .into(_db.localTenantSettings)
          .insertOnConflictUpdate(
            LocalTenantSettingsCompanion.insert(
              tenantEmail: key,
              businessName: Value(snapshot.lenderProfile.businessName),
              lenderName: Value(snapshot.lenderProfile.lenderName),
              phone: Value(snapshot.lenderProfile.phone),
              collectionDay: Value(snapshot.lenderProfile.collectionDay),
              notes: Value(snapshot.lenderProfile.notes),
              periodMonths: Value(snapshot.periodMonths),
              periodsKept: Value(snapshot.periodsKept),
              periodsSupported: Value(snapshot.periodsSupported),
              lastSyncedAtMs: Value(
                snapshot.lastSyncedAt?.millisecondsSinceEpoch,
              ),
            ),
          );

      if (enqueueOutbox != null) {
        await _enqueueOutboxInTxn(enqueueOutbox);
      }
    });
  }

  /// Atomically upserts one payment cell locally and enqueues its outbox entry.
  Future<void> upsertPaymentAndEnqueue({
    required String tenantEmail,
    required String customerId,
    required String weekId,
    required double amount,
    required OutboxItem outboxItem,
  }) async {
    final key = tenantEmail.trim().toLowerCase();
    await _db.transaction(() async {
      await _db
          .into(_db.localPayments)
          .insertOnConflictUpdate(
            LocalPaymentsCompanion.insert(
              tenantEmail: key,
              customerId: customerId,
              weekId: weekId,
              amount: Value(amount),
            ),
          );
      await _enqueueOutboxInTxn(outboxItem);
    });
  }

  // ---- Outbox operations ----

  Future<void> enqueueOutbox(OutboxItem item) async {
    await _db.transaction(() => _enqueueOutboxInTxn(item));
  }

  Future<void> _enqueueOutboxInTxn(OutboxItem item) async {
    final key = item.tenantEmail.trim().toLowerCase();
    if (item.coalesceKey != null && item.coalesceKey!.isNotEmpty) {
      await (_db.delete(_db.outboxQueue)..where(
            (t) =>
                t.tenantEmail.equals(key) &
                t.coalesceKey.equals(item.coalesceKey!) &
                t.state.isNotValue('sending'),
          ))
          .go();
    }
    await _db
        .into(_db.outboxQueue)
        .insert(
          OutboxQueueCompanion.insert(
            id: item.id,
            tenantEmail: key,
            actionType: item.actionType,
            coalesceKey: Value(item.coalesceKey),
            label: Value(item.label),
            payloadJson: item.payloadJson,
            state: Value(item.state.name),
            attempts: Value(item.attempts),
            lastError: Value(item.lastError),
            createdAtMs: item.createdAtMs,
          ),
        );
  }

  Future<List<OutboxItem>> loadOutbox(String tenantEmail) async {
    final key = tenantEmail.trim().toLowerCase();
    final rows =
        await (_db.select(_db.outboxQueue)
              ..where((t) => t.tenantEmail.equals(key))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
            .get();
    return rows.map(_mapOutboxRow).toList(growable: false);
  }

  Future<void> resetInterruptedSending(String tenantEmail) async {
    final key = tenantEmail.trim().toLowerCase();
    await (_db.update(_db.outboxQueue)..where(
          (t) => t.tenantEmail.equals(key) & t.state.equals('sending'),
        ))
        .write(const OutboxQueueCompanion(state: Value('pending')));
  }

  Future<void> updateOutboxItem(
    String id, {
    required OutboxItemState state,
    int? attempts,
    String? lastError,
    bool clearError = false,
  }) async {
    await (_db.update(_db.outboxQueue)..where((t) => t.id.equals(id))).write(
      OutboxQueueCompanion(
        state: Value(state.name),
        attempts: attempts != null ? Value(attempts) : const Value.absent(),
        lastError: clearError
            ? const Value(null)
            : (lastError != null ? Value(lastError) : const Value.absent()),
      ),
    );
  }

  Future<void> removeOutboxItem(String id) async {
    await (_db.delete(_db.outboxQueue)..where((t) => t.id.equals(id))).go();
  }

  Future<void> retryAllFailed(String tenantEmail) async {
    final key = tenantEmail.trim().toLowerCase();
    await (_db.update(_db.outboxQueue)..where(
          (t) => t.tenantEmail.equals(key) & t.state.equals('failed'),
        ))
        .write(
          const OutboxQueueCompanion(
            state: Value('pending'),
            lastError: Value(null),
          ),
        );
  }

  static OutboxItem _mapOutboxRow(OutboxQueueData r) {
    final parsedState = switch (r.state) {
      'sending' => OutboxItemState.sending,
      'failed' => OutboxItemState.failed,
      _ => OutboxItemState.pending,
    };
    return OutboxItem(
      id: r.id,
      tenantEmail: r.tenantEmail,
      actionType: r.actionType,
      coalesceKey: r.coalesceKey,
      label: r.label,
      payloadJson: r.payloadJson,
      state: parsedState,
      attempts: r.attempts,
      lastError: r.lastError,
      createdAtMs: r.createdAtMs,
    );
  }

  static Map<String, double> _decodeDoubleMap(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final result = <String, double>{};
      decoded.forEach((k, v) {
        final numVal = v is num ? v.toDouble() : double.tryParse(v.toString());
        if (numVal != null) result[k.toString()] = numVal;
      });
      return result;
    } on FormatException {
      return const {};
    }
  }

  static Map<String, dynamic> _decodeDynamicMap(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    } on FormatException {
      return const {};
    }
  }
}
