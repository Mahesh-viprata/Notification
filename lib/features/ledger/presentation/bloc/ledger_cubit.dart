import 'dart:async';
import 'dart:math';

import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Central offline-first ledger state controller coordinating Drift cache,
/// live Supabase synchronization, filters, and all optimistic route mutations.
class LedgerCubit extends Cubit<LedgerState> {
  LedgerCubit({
    required LedgerRepository repository,
    required OutboxSyncEngine syncEngine,
    required AppPreferences preferences,
  }) : _repository = repository,
       _syncEngine = syncEngine,
       _preferences = preferences,
       super(const LedgerState());

  final LedgerRepository _repository;
  final OutboxSyncEngine _syncEngine;
  final AppPreferences _preferences;
  final Random _random = Random();

  bool get _isTelugu => _preferences.languageCode == 'te';

  String _tr(String en, String te) => _isTelugu ? te : en;

  /// Loads cached Drift data immediately and syncs fresh cloud data.
  Future<void> initializeForTenant(String tenantEmail) async {
    final key = tenantEmail.trim().toLowerCase();
    if (key.isEmpty) return;

    await _syncEngine.attachTenant(key);
    if (isClosed) return;
    final snoozeMs = _preferences.getPeriodSnoozeUntilMs(key);
    final cached = await _repository.loadLocalSnapshot(key);
    if (isClosed) return;

    emit(
      LedgerState(
        tenantEmail: key,
        snapshot: cached,
        isInitialLoading: cached.isEmpty,
        isRefreshing: true,
        hasLoadedOnce: !cached.isEmpty,
        periodSnoozedUntilMs: snoozeMs,
      ),
    );

    await refreshFromCloud(silent: !cached.isEmpty);
  }

  /// Pulls live data from Supabase after draining any pending outbox items.
  Future<void> refreshFromCloud({bool silent = false}) async {
    final email = state.tenantEmail;
    if (email.isEmpty || isClosed) return;

    if (!silent) {
      emit(state.copyWith(isRefreshing: true, clearError: true));
    }

    try {
      final result = await _repository.syncFromCloud(email);
      if (isClosed) return;
      emit(
        state.copyWith(
          snapshot: result.snapshot,
          isInitialLoading: false,
          isRefreshing: false,
          hasLoadedOnce: true,
          clearError: true,
        ),
      );
      if (!result.fromCloud && result.pendingUnsent > 0) {
        _toast(
          _tr(
            'Showing device data. ${result.pendingUnsent} change(s) will sync when online.',
            'ఫోన్‌లో సేవ్ చేసిన డేటా చూపిస్తోంది. ${result.pendingUnsent} మార్పులు ఆన్‌లైన్ అయినప్పుడు సింక్ అవుతాయి.',
          ),
        );
      }
    } on UnauthorizedFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isInitialLoading: false,
          isRefreshing: false,
          sessionAuthFailed: true,
          errorMessage: failure.message,
        ),
      );
    } on Object catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isInitialLoading: false,
          isRefreshing: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> clearOnSignOut() async {
    await _syncEngine.detachTenant();
    if (isClosed) return;
    emit(const LedgerState(isInitialLoading: false));
  }

  // ---- View & Filter Controls ----

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void setVillageFilter(String villageRowId) =>
      emit(state.copyWith(villageFilter: villageRowId));

  void setStatusFilter(CustomerStatusFilter filter) =>
      emit(state.copyWith(statusFilter: filter));

  void setLedgerViewMode(LedgerViewMode mode) =>
      emit(state.copyWith(ledgerViewMode: mode));

  void toggleReorderMode() =>
      emit(state.copyWith(reorderMode: !state.reorderMode));

  void selectCollectWeek(String weekId) =>
      emit(state.copyWith(selectedCollectWeekId: weekId));

  void selectCashWeek(String weekId) =>
      emit(state.copyWith(selectedCashWeekId: weekId));

  Future<void> snoozePeriodReminder() async {
    final until = WeekDateUtils.nextSundayMidnight(
      DateTime.now(),
    ).millisecondsSinceEpoch;
    await _preferences.setPeriodSnoozeUntilMs(state.tenantEmail, until);
    emit(state.copyWith(periodSnoozedUntilMs: until));
  }

  // ---- Optimistic Mutations (Atomic Drift + Outbox) ----

  Future<void> updatePayment({
    required String customerRowId,
    required String weekId,
    required double amount,
  }) async {
    final idx = state.snapshot.customers.indexWhere(
      (c) => c.rowId == customerRowId || c.id == customerRowId,
    );
    if (idx < 0) return;
    final customer = state.snapshot.customers[idx];
    final week = state.snapshot.weeks.firstWhere(
      (w) => w.id == weekId,
      orElse: () =>
          LedgerWeek(id: weekId, colIndex: 0, label: weekId, date: ''),
    );

    final updatedPayments = Map<String, double>.from(customer.payments)
      ..[weekId] = amount;
    final updatedCustomer = customer.copyWith(payments: updatedPayments);
    final updatedList = List<LedgerCustomer>.from(state.snapshot.customers)
      ..[idx] = updatedCustomer;

    emit(
      state.copyWith(
        snapshot: state.snapshot.copyWith(customers: updatedList),
      ),
    );

    await _repository.savePaymentOptimistic(
      tenantEmail: state.tenantEmail,
      customerId: customer.id,
      customerName: customer.name.isNotEmpty ? customer.name : customer.id,
      weekId: weekId,
      weekLabel: week.label,
      amount: amount,
    );
  }

  Future<void> updateCustomerDetails({
    required LedgerCustomer original,
    required String name,
    required String phone,
    required double disbursed,
    required double originalAmount,
    required String disbursedDate,
    String? targetVillageRowId,
  }) async {
    final idx = state.snapshot.customers.indexWhere(
      (c) => c.rowId == original.rowId || c.id == original.id,
    );
    if (idx < 0) return;

    final updatedCustomer = original.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      disbursed: disbursed,
      originalAmount: originalAmount,
      disbursedDate: disbursedDate.trim(),
    );

    final mutations =
        <
          ({
            String actionType,
            Map<String, dynamic> payload,
            String? coalesceKey,
            String label,
          })
        >[];

    void queueField(String field, Object value, String label) {
      mutations.add((
        actionType: 'customerField',
        payload: {
          'customerId': original.id,
          'field': field,
          'value': value,
          'isVillageDivider': original.isVillageDivider,
        },
        coalesceKey: 'field:${original.id}:$field',
        label: '$label for "${name.trim()}"',
      ));
    }

    if (updatedCustomer.name != original.name) {
      queueField('name', updatedCustomer.name, 'Customer Name');
    }
    if (updatedCustomer.phone != original.phone) {
      queueField('phone', updatedCustomer.phone, 'Phone Number');
    }
    if (updatedCustomer.disbursed != original.disbursed) {
      queueField('disbursed', updatedCustomer.disbursed, 'Payable Amount');
    }
    if (updatedCustomer.originalAmount != original.originalAmount) {
      queueField(
        'originalAmount',
        updatedCustomer.originalAmount,
        'Original Amount',
      );
    }
    if (updatedCustomer.disbursedDate != original.disbursedDate) {
      queueField('disbursedDate', updatedCustomer.disbursedDate, 'Issue Date');
    }

    final updatedList = List<LedgerCustomer>.from(state.snapshot.customers)
      ..[idx] = updatedCustomer;
    final nextSnapshot = state.snapshot.copyWith(customers: updatedList);
    emit(state.copyWith(snapshot: nextSnapshot));

    if (mutations.isNotEmpty) {
      await _repository.commitSnapshotMutation(
        tenantEmail: state.tenantEmail,
        updatedSnapshot: nextSnapshot,
        outboxMutations: mutations,
      );
    }

    if (targetVillageRowId != null && targetVillageRowId.isNotEmpty) {
      await moveCustomerToVillage(
        customerRowId: updatedCustomer.rowId,
        targetVillageRowId: targetVillageRowId,
      );
    } else {
      _toast(
        _tr(
          'Saved details for ${updatedCustomer.name}.',
          '${updatedCustomer.name} వివరాలు సేవ్ అయ్యాయి.',
        ),
      );
    }
  }

  Future<void> addCustomer({
    required String name,
    required double payableAmount,
    required double originalCapital,
    required String phone,
    required String disbursedDate,
    String? startWeekId,
    String? villageDividerRowId,
  }) async {
    final existing = state.snapshot.customers;
    final id = LedgerCalculator.nextCustomerId(existing);
    final effectiveStartWeek =
        startWeekId ??
        (state.snapshot.weeks.isNotEmpty
            ? state.snapshot.weeks.first.id
            : 'week_1');

    LedgerCustomer? villageRow;
    if (villageDividerRowId != null && villageDividerRowId.isNotEmpty) {
      for (final c in existing) {
        if (c.isVillageDivider &&
            (c.rowId == villageDividerRowId || c.id == villageDividerRowId)) {
          villageRow = c;
          break;
        }
      }
    }

    final newCustomer = LedgerCustomer(
      id: id,
      rowId: _uniqueRowId(id),
      name: name.trim(),
      phone: phone.trim(),
      disbursed: payableAmount,
      originalAmount: originalCapital > 0 ? originalCapital : payableAmount,
      disbursedDate: disbursedDate.trim(),
      startWeekId: effectiveStartWeek,
      villageName: villageRow?.villageName ?? '',
      villageId: villageRow?.villageId ?? villageRow?.id,
      rowOrder: existing.length + 1,
    );

    final nextList = List<LedgerCustomer>.from(existing);
    if (villageRow != null) {
      final dividerIdx = nextList.indexWhere(
        (c) => c.rowId == villageRow!.rowId,
      );
      if (dividerIdx >= 0) {
        var insertAt = dividerIdx + 1;
        while (insertAt < nextList.length &&
            !nextList[insertAt].isVillageDivider) {
          insertAt++;
        }
        nextList.insert(insertAt, newCustomer);
      } else {
        nextList.add(newCustomer);
      }
    } else {
      nextList.add(newCustomer);
    }

    final nextSnapshot = state.snapshot.copyWith(customers: nextList);
    emit(state.copyWith(snapshot: nextSnapshot));

    final mutations =
        <
          ({
            String actionType,
            Map<String, dynamic> payload,
            String? coalesceKey,
            String label,
          })
        >[
          (
            actionType: 'addCustomer',
            payload: {
              'customer': {
                'id': newCustomer.id,
                'name': newCustomer.name,
                'phone': newCustomer.phone,
                'disbursed': newCustomer.disbursed,
                'originalAmount': newCustomer.originalAmount,
                'disbursedDate': newCustomer.disbursedDate,
                'startWeekId': newCustomer.startWeekId,
                'isVillageDivider': false,
                'villageName': newCustomer.villageName,
                'villageId': newCustomer.villageId,
                'rowOrder': nextList.length,
              },
            },
            coalesceKey: null,
            label: 'Add "${newCustomer.name}"',
          ),
          if (villageRow != null)
            (
              actionType: 'rowOrder',
              payload: {
                'orderedIds': nextList.map((c) => c.id).toList(),
              },
              coalesceKey: 'row-order',
              label: 'Route order',
            ),
        ];

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: mutations,
    );
    _toast(
      _tr(
        'Added ${newCustomer.name}.',
        '${newCustomer.name} జోడించబడ్డారు.',
      ),
    );
  }

  Future<void> addVillage({
    required String villageName,
    required bool insertAtBeginning,
  }) async {
    final trimmed = villageName.trim();
    if (trimmed.isEmpty) return;

    final id = 'VILLAGE-${DateTime.now().millisecondsSinceEpoch}';
    final divider = LedgerCustomer(
      id: id,
      rowId: _uniqueRowId(id),
      name: trimmed,
      villageName: trimmed,
      villageId: id,
      isVillageDivider: true,
      rowOrder: insertAtBeginning ? 1 : state.snapshot.customers.length + 1,
    );

    final nextList = insertAtBeginning
        ? [divider, ...state.snapshot.customers]
        : [...state.snapshot.customers, divider];
    final nextSnapshot = state.snapshot.copyWith(customers: nextList);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'addCustomer',
          payload: {
            'customer': {
              'id': divider.id,
              'name': divider.name,
              'phone': '',
              'disbursed': 0,
              'originalAmount': 0,
              'disbursedDate': '',
              'startWeekId': state.snapshot.weeks.isNotEmpty
                  ? state.snapshot.weeks.first.id
                  : 'week_1',
              'isVillageDivider': true,
              'villageName': trimmed,
              'villageId': id,
              'rowOrder': nextList.length,
            },
          },
          coalesceKey: null,
          label: 'Add village "$trimmed"',
        ),
        if (insertAtBeginning)
          (
            actionType: 'rowOrder',
            payload: {'orderedIds': nextList.map((c) => c.id).toList()},
            coalesceKey: 'row-order',
            label: 'Route order',
          ),
      ],
    );
    _toast(
      _tr(
        'Added village "$trimmed".',
        '"$trimmed" గ్రామం జోడించబడింది.',
      ),
    );
  }

  Future<void> renameVillage({
    required String dividerRowId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final list = state.snapshot.customers;
    final divIdx = list.indexWhere(
      (c) =>
          c.isVillageDivider &&
          (c.rowId == dividerRowId || c.id == dividerRowId),
    );
    if (divIdx < 0) return;
    final divider = list[divIdx];
    if (divider.villageName == trimmed && divider.name == trimmed) return;

    final updated = List<LedgerCustomer>.from(list);
    updated[divIdx] = divider.copyWith(name: trimmed, villageName: trimmed);
    for (var i = divIdx + 1; i < updated.length; i++) {
      if (updated[i].isVillageDivider) break;
      updated[i] = updated[i].copyWith(villageName: trimmed);
    }

    final nextSnapshot = state.snapshot.copyWith(customers: updated);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'customerField',
          payload: {
            'customerId': divider.id,
            'field': 'villageName',
            'value': trimmed,
            'isVillageDivider': true,
          },
          coalesceKey: 'field:${divider.id}:villageName',
          label: 'Rename village to "$trimmed"',
        ),
      ],
    );
    _toast(
      _tr(
        'Renamed village to "$trimmed".',
        'గ్రామం పేరు "$trimmed" గా మారింది.',
      ),
    );
  }

  Future<void> moveCustomerToVillage({
    required String customerRowId,
    required String targetVillageRowId,
  }) async {
    final list = state.snapshot.customers;
    final customer = list.cast<LedgerCustomer?>().firstWhere(
      (c) => c?.rowId == customerRowId || c?.id == customerRowId,
      orElse: () => null,
    );
    if (customer == null || customer.isVillageDivider) return;

    final targetDivider = targetVillageRowId == '__top__'
        ? null
        : list.cast<LedgerCustomer?>().firstWhere(
            (c) =>
                c != null &&
                c.isVillageDivider &&
                (c.rowId == targetVillageRowId || c.id == targetVillageRowId),
            orElse: () => null,
          );

    final targetName = targetDivider?.villageName ?? '';
    final moved = customer.copyWith(
      villageName: targetName,
      villageId: targetDivider?.villageId ?? targetDivider?.id,
      clearVillageId: targetDivider == null,
    );

    final remaining = list.where((c) => c.rowId != customer.rowId).toList();
    if (targetDivider == null) {
      remaining.insert(0, moved);
    } else {
      final divIdx = remaining.indexWhere(
        (c) => c.rowId == targetDivider.rowId,
      );
      if (divIdx < 0) {
        remaining.add(moved);
      } else {
        var insertAt = divIdx + 1;
        while (insertAt < remaining.length &&
            !remaining[insertAt].isVillageDivider) {
          insertAt++;
        }
        remaining.insert(insertAt, moved);
      }
    }

    final nextSnapshot = state.snapshot.copyWith(customers: remaining);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'customerField',
          payload: {
            'customerId': customer.id,
            'field': 'villageName',
            'value': targetName,
            'isVillageDivider': false,
          },
          coalesceKey: 'field:${customer.id}:villageName',
          label: 'Village for "${customer.name}"',
        ),
        (
          actionType: 'rowOrder',
          payload: {'orderedIds': remaining.map((c) => c.id).toList()},
          coalesceKey: 'row-order',
          label: 'Route order',
        ),
      ],
    );
    _toast(
      targetName.isEmpty
          ? _tr(
              'Moved ${customer.name} to General.',
              '${customer.name} సాధారణ జాబితాలోకి మార్చబడ్డారు.',
            )
          : _tr(
              'Moved ${customer.name} to $targetName.',
              '${customer.name} — $targetName లోకి మార్చబడ్డారు.',
            ),
    );
  }

  Future<void> moveRow({
    required String rowId,
    required int delta,
    List<String>? visibleRowIds,
  }) async {
    final list = List<LedgerCustomer>.from(state.snapshot.customers);
    final idx = list.indexWhere((c) => c.rowId == rowId);
    if (idx < 0 || delta == 0) return;

    final item = list[idx];
    final mutations =
        <
          ({
            String actionType,
            Map<String, dynamic> payload,
            String? coalesceKey,
            String label,
          })
        >[];

    if (item.isVillageDivider) {
      // Move the entire contiguous village section block up or down cleanly.
      var blockEnd = idx + 1;
      while (blockEnd < list.length && !list[blockEnd].isVillageDivider) {
        blockEnd++;
      }
      final block = list.sublist(idx, blockEnd);

      if (delta < 0) {
        if (idx == 0) return;
        var prevDivIdx = idx - 1;
        while (prevDivIdx > 0 && !list[prevDivIdx].isVillageDivider) {
          prevDivIdx--;
        }
        list
          ..removeRange(idx, blockEnd)
          ..insertAll(prevDivIdx, block);
      } else {
        if (blockEnd >= list.length) return;
        var nextBlockEnd = blockEnd + 1;
        while (nextBlockEnd < list.length &&
            !list[nextBlockEnd].isVillageDivider) {
          nextBlockEnd++;
        }
        final nextBlock = list.sublist(blockEnd, nextBlockEnd);
        list
          ..removeRange(blockEnd, nextBlockEnd)
          ..insertAll(idx, nextBlock);
      }
    } else {
      int targetIdx;
      if (visibleRowIds != null && visibleRowIds.isNotEmpty) {
        final vIdx = visibleRowIds.indexOf(rowId);
        if (vIdx < 0) return;
        final targetVisIdx = vIdx + delta;
        if (targetVisIdx < 0 || targetVisIdx >= visibleRowIds.length) return;
        targetIdx = list.indexWhere(
          (c) => c.rowId == visibleRowIds[targetVisIdx],
        );
        if (targetIdx < 0) return;
      } else {
        targetIdx = idx + delta;
        if (targetIdx < 0 || targetIdx >= list.length) return;
      }

      list.removeAt(idx);
      final clamped = targetIdx.clamp(0, list.length);
      list.insert(clamped, item);

      // Recompute owning village after reorder in case customer crossed a divider.
      var ownerName = '';
      String? ownerId;
      for (var i = clamped - 1; i >= 0; i--) {
        if (list[i].isVillageDivider) {
          ownerName = list[i].villageName.isNotEmpty
              ? list[i].villageName
              : list[i].name;
          ownerId = list[i].villageId ?? list[i].id;
          break;
        }
      }
      if (ownerName != item.villageName || ownerId != item.villageId) {
        list[clamped] = item.copyWith(
          villageName: ownerName,
          villageId: ownerId,
          clearVillageId: ownerId == null,
        );
        mutations.add((
          actionType: 'customerField',
          payload: {
            'customerId': item.id,
            'field': 'villageName',
            'value': ownerName,
            'isVillageDivider': false,
          },
          coalesceKey: 'field:${item.id}:villageName',
          label: 'Village for "${item.name}"',
        ));
      }
    }

    mutations.add((
      actionType: 'rowOrder',
      payload: {'orderedIds': list.map((c) => c.id).toList()},
      coalesceKey: 'row-order',
      label: 'Route order',
    ));

    final nextSnapshot = state.snapshot.copyWith(customers: list);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: mutations,
    );
  }

  Future<void> renewCustomer({
    required LedgerCustomer customer,
    required double newAmount,
    required String newDate,
    required String renewedAtWeek,
  }) async {
    final todayStr = WeekDateUtils.formatDmy(DateTime.now());
    final villageName = customer.villageName.isNotEmpty
        ? customer.villageName
        : LedgerCalculator.resolveVillageName(
            state.snapshot.customers,
            customer.rowId,
          );
    final totalRepaid = LedgerCalculator.totalPaid(customer);
    final finalBalance = LedgerCalculator.balanceDue(customer);

    final archiveRecord = ArchivedLoan(
      id: 'ARC-${DateTime.now().millisecondsSinceEpoch}-${customer.id}',
      originalId: customer.id,
      name: customer.name,
      phone: customer.phone,
      villageName: villageName,
      villageId: customer.villageId,
      disbursed: customer.disbursed,
      originalAmount: customer.originalAmount > 0
          ? customer.originalAmount
          : customer.disbursed,
      totalRepaid: totalRepaid,
      finalBalance: finalBalance,
      status: LedgerCalculator.statusOf(customer),
      reason: 'Loan Renewed',
      dateArchived: todayStr,
      payments: Map<String, double>.from(customer.payments),
    );

    final mergedPast = <String, double>{
      ...customer.pastCyclePayments,
      ...customer.payments,
    };

    final updatedCustomers = state.snapshot.customers
        .map((c) {
          if (c.rowId != customer.rowId) return c;
          final reset = c.copyWith(
            disbursed: newAmount,
            originalAmount: newAmount,
            disbursedDate: newDate.trim().isNotEmpty
                ? newDate.trim()
                : todayStr,
            renewedAtWeek: renewedAtWeek,
            pastCyclePayments: mergedPast,
            payments: const {},
            carriedPaid: 0,
          );
          final adjPaid = LedgerCalculator.customerAdjustmentTotal(
            state.snapshot.adjustments,
            reset,
            state.snapshot.weeks,
          );
          return reset.copyWith(adjustmentPaid: adjPaid);
        })
        .toList(growable: false);

    final nextSnapshot = state.snapshot.copyWith(
      customers: updatedCustomers,
      archive: [archiveRecord, ...state.snapshot.archive],
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'renewCustomer',
          payload: {
            'customerId': customer.id,
            'newAmount': newAmount,
            'newDate': newDate.trim().isNotEmpty ? newDate.trim() : todayStr,
            'renewedAtWeek': renewedAtWeek,
            'pastCyclePayments': mergedPast,
            'archiveRecord': {
              'id': archiveRecord.id,
              'originalId': archiveRecord.originalId,
              'name': archiveRecord.name,
              'phone': archiveRecord.phone,
              'villageName': archiveRecord.villageName,
              'villageId': archiveRecord.villageId,
              'disbursed': archiveRecord.disbursed,
              'originalAmount': archiveRecord.originalAmount,
              'totalRepaid': archiveRecord.totalRepaid,
              'finalBalance': archiveRecord.finalBalance,
              'status': archiveRecord.status,
              'dateArchived': archiveRecord.dateArchived,
              'reason': archiveRecord.reason,
              'payments': archiveRecord.payments,
            },
          },
          coalesceKey: null,
          label: 'Renew loan for "${customer.name}"',
        ),
      ],
    );
    _toast(
      _tr(
        'Renewed ${customer.name} with ${CurrencyFormatter.formatInr(newAmount)}.',
        '${customer.name} లోన్ ${CurrencyFormatter.formatInr(newAmount)} కు పునరుద్ధరించబడింది.',
      ),
    );
  }

  Future<void> deleteCustomerToArchive({
    required LedgerCustomer customer,
    required String reason,
  }) async {
    final todayStr = WeekDateUtils.formatDmy(DateTime.now());
    final villageName = customer.villageName.isNotEmpty
        ? customer.villageName
        : LedgerCalculator.resolveVillageName(
            state.snapshot.customers,
            customer.rowId,
          );

    if (customer.isVillageDivider) {
      final remaining = state.snapshot.customers
          .where((c) => c.rowId != customer.rowId)
          .toList(growable: false);
      final nextSnapshot = state.snapshot.copyWith(customers: remaining);
      emit(state.copyWith(snapshot: nextSnapshot));

      await _repository.commitSnapshotMutation(
        tenantEmail: state.tenantEmail,
        updatedSnapshot: nextSnapshot,
        outboxMutations: [
          (
            actionType: 'deleteCustomer',
            payload: {'customerId': customer.id},
            coalesceKey: null,
            label: 'Delete village "${customer.name}"',
          ),
        ],
      );
      _toast(
        _tr(
          'Deleted village "${customer.name}".',
          '"${customer.name}" గ్రామం తొలగించబడింది.',
        ),
      );
      return;
    }

    final arc = ArchivedLoan(
      id: 'ARC-DEL-${DateTime.now().millisecondsSinceEpoch}-${customer.id}',
      originalId: customer.id,
      name: customer.name,
      phone: customer.phone,
      villageName: villageName,
      villageId: customer.villageId,
      disbursed: customer.disbursed,
      originalAmount: customer.originalAmount > 0
          ? customer.originalAmount
          : customer.disbursed,
      totalRepaid: LedgerCalculator.totalPaid(customer),
      finalBalance: LedgerCalculator.balanceDue(customer),
      status: 'Deleted',
      reason: reason.trim().isNotEmpty
          ? reason.trim()
          : 'Customer deleted by user',
      dateArchived: todayStr,
      payments: Map<String, double>.from(customer.payments),
    );

    final remaining = state.snapshot.customers
        .where((c) => c.rowId != customer.rowId)
        .toList(growable: false);
    final nextSnapshot = state.snapshot.copyWith(
      customers: remaining,
      archive: [arc, ...state.snapshot.archive],
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'deleteCustomer',
          payload: {
            'customerId': customer.id,
            'archiveRecord': {
              'id': arc.id,
              'originalId': arc.originalId,
              'name': arc.name,
              'phone': arc.phone,
              'villageName': arc.villageName,
              'villageId': arc.villageId,
              'disbursed': arc.disbursed,
              'originalAmount': arc.originalAmount,
              'totalRepaid': arc.totalRepaid,
              'finalBalance': arc.finalBalance,
              'status': arc.status,
              'reason': arc.reason,
              'dateArchived': arc.dateArchived,
              'payments': arc.payments,
            },
          },
          coalesceKey: null,
          label: 'Delete "${customer.name}"',
        ),
      ],
    );
    _toast(
      _tr(
        'Deleted ${customer.name} and saved to archive.',
        '${customer.name} ఆర్కైవ్‌లో భద్రపరచబడ్డారు.',
      ),
    );
  }

  Future<void> batchArchive({required bool paidOffOnly}) async {
    final todayStr = WeekDateUtils.formatDmy(DateTime.now());
    final archived = <ArchivedLoan>[];

    for (final c in state.snapshot.customers) {
      if (c.isVillageDivider || c.isArchived) continue;
      final bal = LedgerCalculator.balanceDue(c);
      final paidOff = bal <= 0;
      if (!paidOffOnly || paidOff) {
        archived.add(
          ArchivedLoan(
            id: 'ARC-${DateTime.now().millisecondsSinceEpoch}-${c.id}',
            originalId: c.id,
            name: c.name,
            phone: c.phone,
            villageName: c.villageName,
            villageId: c.villageId,
            disbursed: c.disbursed,
            originalAmount: c.originalAmount > 0
                ? c.originalAmount
                : c.disbursed,
            totalRepaid: LedgerCalculator.totalPaid(c),
            finalBalance: bal,
            status: paidOff ? 'Paid Off' : 'Active',
            reason: paidOff ? 'Loan Completed / Paid Off' : 'Batch Archived',
            dateArchived: todayStr,
            payments: Map<String, double>.from(c.payments),
          ),
        );
      }
    }

    if (archived.isEmpty) {
      _toast(
        _tr(
          'No eligible customers to archive.',
          'ఆర్కైవ్ చేయడానికి అర్హులైన కస్టమర్లు లేరు.',
        ),
      );
      return;
    }

    final updatedCustomers = state.snapshot.customers
        .map((c) {
          if (c.isVillageDivider) return c;
          final paidOff = LedgerCalculator.balanceDue(c) <= 0;
          if (!paidOffOnly || paidOff) {
            return c.copyWith(isArchived: true);
          }
          return c;
        })
        .toList(growable: false);

    final nextSnapshot = state.snapshot.copyWith(
      customers: updatedCustomers,
      archive: [...archived, ...state.snapshot.archive],
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'archiveLoans',
          payload: {
            'loans': archived
                .map(
                  (a) => {
                    'id': a.id,
                    'originalId': a.originalId,
                    'name': a.name,
                    'phone': a.phone,
                    'villageName': a.villageName,
                    'villageId': a.villageId,
                    'disbursed': a.disbursed,
                    'originalAmount': a.originalAmount,
                    'totalPaid': a.totalRepaid,
                    'balance': a.finalBalance,
                    'status': a.status,
                    'reason': a.reason,
                    'dateArchived': a.dateArchived,
                    'payments': a.payments,
                  },
                )
                .toList(),
          },
          coalesceKey: null,
          label: 'Archive ${archived.length} loan(s)',
        ),
      ],
    );
    _toast(
      _tr(
        'Archived ${archived.length} loan(s).',
        '${archived.length} లోన్లు ఆర్కైవ్ చేయబడ్డాయి.',
      ),
    );
  }

  Future<void> restoreArchivedLoan(ArchivedLoan loan) async {
    final remainingArchive = state.snapshot.archive
        .where((a) => a.id != loan.id)
        .toList(growable: false);

    final restoredId = loan.originalId.isNotEmpty ? loan.originalId : loan.id;
    // Remove any pre-existing archived duplicate placeholder before restoring.
    final nextList = state.snapshot.customers
        .where(
          (c) =>
              !(c.isArchived &&
                  (c.id == restoredId || c.id == loan.originalId)),
        )
        .toList();

    final dividerIdx = nextList.indexWhere(
      (c) =>
          c.isVillageDivider &&
          ((loan.villageId != null && c.villageId == loan.villageId) ||
              (loan.villageName.isNotEmpty &&
                  c.villageName.toLowerCase() ==
                      loan.villageName.toLowerCase())),
    );
    final owningDivider = dividerIdx >= 0 ? nextList[dividerIdx] : null;

    final restored = LedgerCustomer(
      id: restoredId,
      rowId: _uniqueRowId(restoredId),
      name: loan.name,
      phone: loan.phone,
      disbursed: loan.disbursed,
      originalAmount: loan.originalAmount > 0
          ? loan.originalAmount
          : loan.disbursed,
      villageName: owningDivider?.villageName ?? loan.villageName,
      villageId: owningDivider?.villageId ?? loan.villageId,
      startWeekId: state.snapshot.weeks.isNotEmpty
          ? state.snapshot.weeks.first.id
          : null,
      rowOrder: nextList.length + 1,
      payments: Map<String, double>.from(loan.payments),
    );

    if (dividerIdx >= 0) {
      var insertAt = dividerIdx + 1;
      while (insertAt < nextList.length &&
          !nextList[insertAt].isVillageDivider) {
        insertAt++;
      }
      nextList.insert(insertAt, restored);
    } else {
      nextList.add(restored);
    }

    final nextSnapshot = state.snapshot.copyWith(
      customers: nextList,
      archive: remainingArchive,
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    final validWeekIds = state.snapshot.weeks.map((w) => w.id).toSet();
    final mutations =
        <
          ({
            String actionType,
            Map<String, dynamic> payload,
            String? coalesceKey,
            String label,
          })
        >[
          (
            actionType: 'addCustomer',
            payload: {
              'customer': {
                'id': restored.id,
                'name': restored.name,
                'phone': restored.phone,
                'disbursed': restored.disbursed,
                'originalAmount': restored.originalAmount,
                'disbursedDate': restored.disbursedDate,
                'startWeekId': restored.startWeekId,
                'villageName': restored.villageName,
                'villageId': restored.villageId,
                'rowOrder': nextSnapshot.customers.length,
              },
            },
            coalesceKey: null,
            label: 'Restore "${restored.name}"',
          ),
          for (final entry in restored.payments.entries)
            if (entry.value > 0 && validWeekIds.contains(entry.key))
              (
                actionType: 'payment',
                payload: {
                  'customerId': restored.id,
                  'weekId': entry.key,
                  'amount': entry.value,
                },
                coalesceKey: 'payment:${restored.id}:${entry.key}',
                label: 'Payment for restored "${restored.name}"',
              ),
          if (dividerIdx >= 0)
            (
              actionType: 'rowOrder',
              payload: {'orderedIds': nextList.map((c) => c.id).toList()},
              coalesceKey: 'row-order',
              label: 'Route order',
            ),
          (
            actionType: 'deleteArchived',
            payload: {'archiveId': loan.id},
            coalesceKey: null,
            label: 'Remove archive copy of "${restored.name}"',
          ),
        ];

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: mutations,
    );
    _toast(
      _tr(
        'Restored ${loan.name} to active tracker.',
        '${loan.name} యాక్టివ్ జాబితాలోకి పునరుద్ధరించబడ్డారు.',
      ),
    );
  }

  Future<void> deleteArchivedLoan(ArchivedLoan loan) async {
    final remaining = state.snapshot.archive
        .where((a) => a.id != loan.id)
        .toList(growable: false);
    final nextSnapshot = state.snapshot.copyWith(archive: remaining);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'deleteArchived',
          payload: {'archiveId': loan.id},
          coalesceKey: null,
          label: 'Delete archive record "${loan.name}"',
        ),
      ],
    );
    _toast(
      _tr(
        'Removed archive record for ${loan.name}.',
        '${loan.name} ఆర్కైవ్ రికార్డ్ తొలగించబడింది.',
      ),
    );
  }

  Future<void> addWeek({
    required String label,
    required String date,
  }) async {
    final colIndex = state.snapshot.weeks.length + 1;
    final week = LedgerWeek(
      id: 'week_${DateTime.now().millisecondsSinceEpoch}',
      colIndex: colIndex,
      label: label.trim(),
      date: date.trim(),
    );

    final nextSnapshot = state.snapshot.copyWith(
      weeks: [...state.snapshot.weeks, week],
    );
    emit(
      state.copyWith(
        snapshot: nextSnapshot,
        selectedCollectWeekId: week.id,
        selectedCashWeekId: week.id,
      ),
    );

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'addWeek',
          payload: {
            'week': {
              'id': week.id,
              'label': week.label,
              'date': week.date,
              'colIndex': week.colIndex,
            },
          },
          coalesceKey: null,
          label: 'Add column "${week.label}"',
        ),
      ],
    );
    _toast(
      _tr(
        'Added ${week.label}.',
        '${week.label} జోడించబడింది.',
      ),
    );
  }

  Future<void> deleteLatestWeek() async {
    final weeks = state.snapshot.weeks;
    if (weeks.length <= 1) {
      _toast(
        _tr(
          'Cannot delete the last remaining week.',
          'చివరి వారాన్ని తొలగించలేము.',
        ),
      );
      return;
    }
    final latest = weeks.last;
    if (LedgerCalculator.isWeekInClosedPeriod(
      latest,
      weeks.length - 1,
      state.snapshot.periods,
    )) {
      _toast(
        _tr(
          '"${latest.label}" belongs to a closed period.',
          '"${latest.label}" ముగిసిన కాలానికి చెందినది.',
        ),
      );
      return;
    }

    final remaining = weeks.sublist(0, weeks.length - 1);
    final nextSnapshot = state.snapshot.copyWith(weeks: remaining);
    emit(
      state.copyWith(
        snapshot: nextSnapshot,
        selectedCollectWeekId: remaining.last.id,
        selectedCashWeekId: remaining.last.id,
      ),
    );

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'deleteWeek',
          payload: {'weekId': latest.id},
          coalesceKey: null,
          label: 'Delete column "${latest.label}"',
        ),
      ],
    );
    _toast(
      _tr(
        'Removed ${latest.label}.',
        '${latest.label} తొలగించబడింది.',
      ),
    );
  }

  Future<void> recalculateWeekOneDate(DateTime newWeekOneDate) async {
    if (state.hasClosedPeriods) {
      _toast(
        _tr(
          'Week dates are fixed once a period has been closed.',
          'కాలం ముగిసిన తర్వాత వారం తేదీలను మార్చలేము.',
        ),
      );
      return;
    }
    final weeks = state.snapshot.weeks;
    if (weeks.isEmpty) return;

    final shiftedDates = WeekDateUtils.recalculateWeeklyDates(
      newWeekOneDate,
      weeks.length,
    );
    final updatedWeeks = [
      for (var i = 0; i < weeks.length; i++)
        weeks[i].copyWith(date: shiftedDates[i]),
    ];

    final nextSnapshot = state.snapshot.copyWith(weeks: updatedWeeks);
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'weekDates',
          payload: {
            'weeks': updatedWeeks
                .map(
                  (w) => {
                    'id': w.id,
                    'colIndex': w.colIndex,
                    'label': w.label,
                    'date': w.date,
                  },
                )
                .toList(),
          },
          coalesceKey: 'week-dates',
          label: 'Week dates',
        ),
      ],
    );
    _toast(
      _tr(
        'Updated Week 1 to ${shiftedDates.first}.',
        'వారం 1 తేదీ ${shiftedDates.first} కు మారింది.',
      ),
    );
  }

  Future<void> updateReconciliation({
    required String weekId,
    required double? prevCash,
    required double expenses,
    required double amountGiven,
    required double salaries,
    String? notes,
  }) async {
    final existing = state.snapshot.weeklyReconciliation[weekId];
    final effectiveNotes = notes ?? existing?.notes ?? '';
    final updatedEntry = WeeklyReconEntry(
      weekId: weekId,
      prevCash: prevCash,
      expenses: expenses,
      amountGiven: amountGiven,
      salaries: salaries,
      notes: effectiveNotes,
      collectionsSnapshot: existing?.collectionsSnapshot,
    );

    final nextMap = Map<String, WeeklyReconEntry>.from(
      state.snapshot.weeklyReconciliation,
    )..[weekId] = updatedEntry;
    final nextSnapshot = state.snapshot.copyWith(weeklyReconciliation: nextMap);
    emit(state.copyWith(snapshot: nextSnapshot));

    final weekLabel = state.snapshot.weeks
        .firstWhere(
          (w) => w.id == weekId,
          orElse: () =>
              LedgerWeek(id: weekId, colIndex: 0, label: weekId, date: ''),
        )
        .label;

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'recon',
          payload: {
            'weekId': weekId,
            'values': {
              'prevCash': prevCash,
              'expenses': expenses,
              'amountGiven': amountGiven,
              'salaries': salaries,
              'notes': effectiveNotes,
            },
          },
          coalesceKey: 'recon:$weekId',
          label: 'Cash settlement for $weekLabel',
        ),
      ],
    );
    _toast(
      _tr(
        'Saved cash settlement for $weekLabel.',
        '$weekLabel నగదు లెక్క సేవ్ అయ్యింది.',
      ),
    );
  }

  Future<void> saveLenderProfile(LenderProfile profile) async {
    final nextSnapshot = state.snapshot.copyWith(lenderProfile: profile);
    emit(state.copyWith(snapshot: nextSnapshot));
    await _preferences.writeLenderProfileCache(
      state.tenantEmail,
      profile.toJson(),
    );

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'lenderProfile',
          payload: profile.toJson(),
          coalesceKey: 'lender-profile',
          label: 'Lender profile',
        ),
      ],
    );
    _toast(
      _tr(
        'Lender details saved.',
        'లెండర్ వివరాలు సేవ్ అయ్యాయి.',
      ),
    );
  }

  Future<void> addAdjustment({
    required String weekId,
    required String kind,
    required double amount,
    required String reason,
    required String createdBy,
    String? customerId,
    int? refPeriodNo,
    String? refWeekId,
  }) async {
    final adj = LedgerAdjustment(
      id: 'ADJ-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(999)}',
      weekId: weekId,
      customerId: kind == 'payment' ? customerId : null,
      kind: kind,
      amount: amount,
      reason: reason.trim(),
      refPeriodNo: refPeriodNo,
      refWeekId: refWeekId,
      createdBy: createdBy,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );

    final nextAdjustments = [...state.snapshot.adjustments, adj];
    final updatedCustomers = LedgerCalculator.attachAdjustmentTotals(
      state.snapshot.customers,
      nextAdjustments,
      state.snapshot.weeks,
    );
    final nextSnapshot = state.snapshot.copyWith(
      customers: updatedCustomers,
      adjustments: nextAdjustments,
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'addAdjustment',
          payload: {
            'adjustment': {
              'id': adj.id,
              'weekId': adj.weekId,
              'customerId': adj.customerId,
              'kind': adj.kind,
              'amount': adj.amount,
              'reason': adj.reason,
              'refPeriodNo': adj.refPeriodNo,
              'refWeekId': adj.refWeekId,
              'createdBy': adj.createdBy,
            },
          },
          coalesceKey: null,
          label: 'Correction (${CurrencyFormatter.formatInr(amount)})',
        ),
      ],
    );
    _toast(
      _tr(
        'Correction recorded.',
        'సవరణ నమోదైంది.',
      ),
    );
  }

  Future<void> deleteAdjustment(LedgerAdjustment adj) async {
    final nextAdjustments = state.snapshot.adjustments
        .where((a) => a.id != adj.id)
        .toList(growable: false);
    final updatedCustomers = LedgerCalculator.attachAdjustmentTotals(
      state.snapshot.customers,
      nextAdjustments,
      state.snapshot.weeks,
    );
    final nextSnapshot = state.snapshot.copyWith(
      customers: updatedCustomers,
      adjustments: nextAdjustments,
    );
    emit(state.copyWith(snapshot: nextSnapshot));

    await _repository.commitSnapshotMutation(
      tenantEmail: state.tenantEmail,
      updatedSnapshot: nextSnapshot,
      outboxMutations: [
        (
          actionType: 'deleteAdjustment',
          payload: {'id': adj.id},
          coalesceKey: null,
          label: 'Remove correction',
        ),
      ],
    );
    _toast(
      _tr(
        'Correction removed.',
        'సవరణ తొలగించబడింది.',
      ),
    );
  }

  String _uniqueRowId(String id) =>
      'row-$id-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(9999)}';

  void _toast(String message) {
    emit(
      state.copyWith(
        toastMessage: message,
        toastNonce: state.toastNonce + 1,
      ),
    );
  }
}
