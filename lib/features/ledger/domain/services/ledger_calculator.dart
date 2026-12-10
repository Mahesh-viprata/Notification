import 'dart:math' as math;

import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';

enum CustomerStatusFilter { all, active, paidOff }

/// Pure financial & route calculation engine matching FinRoute's production
/// web app (`useLedgerCalculations.js`, `periods.js`, `customerNormalization.js`).
abstract final class LedgerCalculator {
  /// Total paid by a customer = sum(payments) + carriedPaid + adjustmentPaid.
  static double totalPaid(LedgerCustomer customer) {
    if (customer.isVillageDivider) return 0;
    var sum = 0.0;
    for (final amount in customer.payments.values) {
      sum += amount;
    }
    return sum + customer.carriedPaid + customer.adjustmentPaid;
  }

  /// Remaining due = max(0, totalPayable - totalPaid).
  static double balanceDue(LedgerCustomer customer) {
    if (customer.isVillageDivider) return 0;
    return math.max(0, customer.disbursed - totalPaid(customer));
  }

  /// Exact web status rule: `Archived` | `Paid Off` | `Active`.
  static String statusOf(LedgerCustomer customer) {
    if (customer.isVillageDivider) return '';
    if (customer.isArchived) return 'Archived';
    return balanceDue(customer) <= 0 ? 'Paid Off' : 'Active';
  }

  /// Computes customer-level adjustment sum for payment corrections from
  /// `renewedAtWeek` onward.
  static double customerAdjustmentTotal(
    List<LedgerAdjustment> adjustments,
    LedgerCustomer customer,
    List<LedgerWeek> weeks,
  ) {
    if (customer.isVillageDivider) return 0;
    final weekCols = <String, int>{};
    for (var i = 0; i < weeks.length; i++) {
      final col = weeks[i].colIndex > 0 ? weeks[i].colIndex : i + 1;
      weekCols[weeks[i].id] = col;
    }
    final renewedCol = customer.renewedAtWeek != null
        ? weekCols[customer.renewedAtWeek]
        : null;

    var sum = 0.0;
    for (final adj in adjustments) {
      if (adj.kind != 'payment' || adj.customerId != customer.id) continue;
      if (renewedCol != null) {
        final adjCol = weekCols[adj.weekId] ?? 1 << 30;
        if (adjCol < renewedCol) continue;
      }
      sum += adj.amount;
    }
    return sum;
  }

  /// Attaches `adjustmentPaid` onto every customer row.
  static List<LedgerCustomer> attachAdjustmentTotals(
    List<LedgerCustomer> customers,
    List<LedgerAdjustment> adjustments,
    List<LedgerWeek> weeks,
  ) {
    return customers
        .map((c) {
          if (c.isVillageDivider) return c;
          final adjTotal = customerAdjustmentTotal(adjustments, c, weeks);
          if (c.adjustmentPaid == adjTotal) return c;
          return c.copyWith(adjustmentPaid: adjTotal);
        })
        .toList(growable: false);
  }

  /// Normalizes village dividers and drops empty duplicate rows without ID/phone/payments.
  static List<LedgerCustomer> normalizeCustomers(
    List<LedgerCustomer> rawCustomers,
  ) {
    String cleanName(String s) =>
        s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

    bool hasValidId(LedgerCustomer c) => c.id.isNotEmpty && c.id != 'CUST-';

    bool isEmptyDuplicate(LedgerCustomer c) {
      if (c.isVillageDivider) return false;
      final hasPayments = c.payments.values.any((v) => v > 0);
      return !hasValidId(c) &&
          c.phone.isEmpty &&
          c.disbursed <= 0 &&
          !hasPayments;
    }

    final realNames = rawCustomers
        .where((c) => hasValidId(c) && c.phone.isNotEmpty && c.name.isNotEmpty)
        .map((c) => cleanName(c.name))
        .toSet();

    final filtered = rawCustomers
        .where(
          (c) =>
              !(isEmptyDuplicate(c) &&
                  c.name.isNotEmpty &&
                  realNames.contains(cleanName(c.name))),
        )
        .toList();

    final seenIds = <String>{};
    var currentVillageName = '';
    String? currentVillageId;

    return List<LedgerCustomer>.generate(filtered.length, (i) {
      final c = filtered[i];
      var id = c.id;
      if (id.isEmpty || id == 'CUST-' || seenIds.contains(id)) {
        id = 'CUST-${i + 1}';
      }
      seenIds.add(id);

      final isDivider =
          c.isVillageDivider ||
          id.startsWith('VILLAGE-') ||
          c.name.contains('VILLAGE:');
      if (isDivider) {
        currentVillageName = (c.villageName.isNotEmpty ? c.villageName : c.name)
            .replaceAll('📍 VILLAGE:', '')
            .replaceAll('VILLAGE:', '')
            .trim();
        currentVillageId =
            c.villageId ??
            (!id.startsWith('CUST-') ? id : null) ??
            'VIL-${i + 1}';
      }

      final vName = isDivider
          ? currentVillageName
          : (c.villageName.isNotEmpty ? c.villageName : currentVillageName);
      final vId = isDivider
          ? currentVillageId
          : (c.villageId ?? currentVillageId);

      return c.copyWith(
        id: id,
        isVillageDivider: isDivider,
        villageName: vName,
        villageId: vId,
        originalAmount: c.originalAmount > 0 ? c.originalAmount : c.disbursed,
      );
    });
  }

  /// Gross collections for a single week including renewed/past-cycle snapshots.
  static double weekCollections(
    List<LedgerCustomer> customers,
    String weekId,
    List<ArchivedLoan> archive,
  ) {
    var total = 0.0;
    for (final c in customers) {
      if (c.isVillageDivider) continue;
      final current = c.payments[weekId] ?? 0;
      var past = c.pastCyclePayments[weekId] ?? 0;
      if (past == 0 && archive.isNotEmpty) {
        final lowerName = c.name.trim().toLowerCase();
        for (final a in archive) {
          final matches =
              (a.originalId.isNotEmpty && a.originalId == c.id) ||
              a.id == c.id ||
              (a.name.trim().isNotEmpty &&
                  a.name.trim().toLowerCase() == lowerName);
          if (matches && a.payments.containsKey(weekId)) {
            past = a.payments[weekId] ?? 0;
            break;
          }
        }
      }
      total += current + past;
    }
    return total;
  }

  /// Computes full rolling weekly cash reconciliation across all weeks.
  static ReconciliationSummary computeReconciliation({
    required List<LedgerWeek> weeks,
    required List<LedgerCustomer> customers,
    required Map<String, WeeklyReconEntry> reconMap,
    required List<ArchivedLoan> archive,
    required List<LedgerAdjustment> adjustments,
  }) {
    final adjByWeek = <String, Map<String, double>>{};
    for (final adj in adjustments) {
      final bucket = adjByWeek.putIfAbsent(
        adj.weekId,
        () => {'payment': 0, 'expenses': 0, 'amount_given': 0, 'salaries': 0},
      );
      if (bucket.containsKey(adj.kind)) {
        bucket[adj.kind] = (bucket[adj.kind] ?? 0) + adj.amount;
      }
    }

    var rollingCash = 0.0;
    var grandCollections = 0.0;
    var grandExpenses = 0.0;
    var grandGiven = 0.0;
    var grandSalaries = 0.0;
    final computed = <ComputedWeekCash>[];

    for (final w in weeks) {
      final entry = reconMap[w.id] ?? WeeklyReconEntry(weekId: w.id);
      final adj =
          adjByWeek[w.id] ??
          const {
            'payment': 0.0,
            'expenses': 0.0,
            'amount_given': 0.0,
            'salaries': 0.0,
          };

      final frozen = entry.collectionsSnapshot != null;
      final collections = frozen
          ? entry.collectionsSnapshot!
          : weekCollections(customers, w.id, archive) + (adj['payment'] ?? 0);
      final hasCustomPrev = entry.prevCash != null;
      final prevCash = hasCustomPrev ? entry.prevCash! : rollingCash;
      final expenses = entry.expenses + (adj['expenses'] ?? 0);
      final amountGiven = entry.amountGiven + (adj['amount_given'] ?? 0);
      final salaries = entry.salaries + (adj['salaries'] ?? 0);
      final netCash =
          prevCash + collections - expenses - amountGiven - salaries;

      rollingCash = netCash;
      grandCollections += collections;
      grandExpenses += expenses;
      grandGiven += amountGiven;
      grandSalaries += salaries;

      computed.add(
        ComputedWeekCash(
          weekId: w.id,
          label: w.label,
          date: w.date,
          hasCustomPrev: hasCustomPrev,
          prevCash: prevCash,
          rawPrevCash: entry.prevCash,
          collections: collections,
          collectionsFrozen: frozen,
          expenses: expenses,
          amountGiven: amountGiven,
          salaries: salaries,
          netCash: netCash,
        ),
      );
    }

    return ReconciliationSummary(
      computedWeeks: computed,
      grandTotalCollections: grandCollections,
      grandTotalExpenses: grandExpenses,
      grandTotalGiven: grandGiven,
      grandTotalSalaries: grandSalaries,
      rollingCash: rollingCash,
    );
  }

  /// Computes the 5 KPI metrics from the customer list and rolling cash.
  static LedgerKpis computeKpis(
    List<LedgerCustomer> customers,
    ReconciliationSummary reconciliation,
  ) {
    var originalCapital = 0.0;
    var totalPayable = 0.0;
    var totalCollections = 0.0;
    var totalBalance = 0.0;
    var activeCount = 0;
    var paidOffCount = 0;

    for (final c in customers) {
      if (c.isVillageDivider || c.isArchived) continue;
      final paid = totalPaid(c);
      final bal = balanceDue(c);
      originalCapital += c.originalAmount > 0 ? c.originalAmount : c.disbursed;
      totalPayable += c.disbursed;
      totalCollections += paid;
      totalBalance += bal;
      if (bal <= 0) {
        paidOffCount++;
      } else {
        activeCount++;
      }
    }

    return LedgerKpis(
      originalCapital: originalCapital,
      totalPayable: totalPayable,
      totalCollections: totalCollections,
      balanceDue: totalBalance,
      netCashInHand: reconciliation.rollingCash,
      activeCount: activeCount,
      paidOffCount: paidOffCount,
    );
  }

  /// Returns only open-period weeks after the last closed period.
  static List<LedgerWeek> openPeriodWeeks(
    List<LedgerWeek> weeks,
    List<ClosedPeriod> periods,
  ) {
    if (periods.isEmpty) return weeks;
    final maxEndCol = periods.fold<int>(
      0,
      (maxCol, p) => p.endCol > maxCol ? p.endCol : maxCol,
    );
    if (maxEndCol <= 0) return weeks;
    final startIdx = weeks.indexWhere(
      (w) => (w.colIndex > 0 ? w.colIndex : weeks.indexOf(w) + 1) > maxEndCol,
    );
    if (startIdx == -1) return const [];
    return weeks.sublist(startIdx);
  }

  static bool isWeekInClosedPeriod(
    LedgerWeek week,
    int index,
    List<ClosedPeriod> periods,
  ) {
    final col = week.colIndex > 0 ? week.colIndex : index + 1;
    return periods.any((p) => col >= p.startCol && col <= p.endCol);
  }

  /// Evaluates the 4-month / 17-week period reminder rule (`getPeriodDue`).
  static PeriodDueInfo computePeriodDue({
    required List<LedgerWeek> weeks,
    required List<ClosedPeriod> periods,
    int periodMonths = 4,
    DateTime? today,
  }) {
    final open = openPeriodWeeks(weeks, periods);
    if (open.isEmpty) return const PeriodDueInfo();
    final startDate = WeekDateUtils.parseFlexibleDate(open.first.date);
    if (startDate == null) return PeriodDueInfo(openWeekCount: open.length);
    final dueDate = WeekDateUtils.addMonthsClamped(startDate, periodMonths);
    final now = today ?? DateTime.now();
    return PeriodDueInfo(
      due: !now.isBefore(dueDate) || open.length >= 17,
      startDate: startDate,
      dueDate: dueDate,
      openWeekCount: open.length,
    );
  }

  /// Extracts village divider options in ledger order.
  static List<VillageOption> extractVillages(List<LedgerCustomer> customers) {
    return customers
        .where((c) => c.isVillageDivider)
        .map(
          (c) => VillageOption(
            rowId: c.rowId,
            id: c.id,
            name: c.villageName.isNotEmpty
                ? c.villageName
                : (c.name.isNotEmpty ? c.name : 'Village'),
          ),
        )
        .toList(growable: false);
  }

  /// Resolves the village name owning a customer row.
  static String resolveVillageName(
    List<LedgerCustomer> customers,
    String rowIdOrId,
  ) {
    var currentVillage = '';
    for (final c in customers) {
      if (c.isVillageDivider) {
        currentVillage = (c.villageName.isNotEmpty ? c.villageName : c.name)
            .replaceAll('📍 VILLAGE:', '')
            .replaceAll('VILLAGE:', '')
            .trim();
      }
      if (c.rowId == rowIdOrId || c.id == rowIdOrId) {
        return c.villageName.isNotEmpty ? c.villageName : currentVillage;
      }
    }
    return '';
  }

  /// Applies search, village, status, and open-period scoping filters.
  static List<LedgerCustomer> filterCustomers({
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> openWeeks,
    required bool hasClosedPeriods,
    String searchQuery = '',
    CustomerStatusFilter statusFilter = CustomerStatusFilter.all,
    String villageFilter = 'all',
  }) {
    final q = searchQuery.trim().toLowerCase();
    var currentDividerKey = '__general__';

    final filtered = <LedgerCustomer>[];
    for (final c in customers) {
      if (c.isVillageDivider) {
        currentDividerKey = c.rowId;
        if (villageFilter != 'all' && currentDividerKey != villageFilter) {
          continue;
        }
        if (q.isEmpty ||
            c.villageName.toLowerCase().contains(q) ||
            c.name.toLowerCase().contains(q)) {
          filtered.add(c);
        }
        continue;
      }

      if (villageFilter != 'all' && currentDividerKey != villageFilter) {
        continue;
      }

      if (c.isArchived) continue;

      final st = statusOf(c);
      if (statusFilter == CustomerStatusFilter.active && st != 'Active') {
        continue;
      }
      if (statusFilter == CustomerStatusFilter.paidOff && st != 'Paid Off') {
        continue;
      }

      if (q.isNotEmpty) {
        final match =
            c.name.toLowerCase().contains(q) ||
            c.phone.toLowerCase().contains(q) ||
            c.id.toLowerCase().contains(q) ||
            c.villageName.toLowerCase().contains(q);
        if (!match) continue;
      }

      if (hasClosedPeriods && balanceDue(c) <= 0) {
        final activeInOpen = openWeeks.any(
          (w) => (c.payments[w.id] ?? 0) != 0 || c.renewedAtWeek == w.id,
        );
        if (!activeInOpen) continue;
      }

      filtered.add(c);
    }
    return filtered;
  }

  /// Groups filtered customers into village sections with week & balance sums.
  static List<VillageSection> groupByVillage({
    required List<LedgerCustomer> customers,
    required String? selectedWeekId,
    required String generalLabel,
  }) {
    final sections = <VillageSection>[];
    var currentId = 'general';
    String? currentRowId;
    var currentName = generalLabel;
    var isDefault = true;
    var items = <LedgerCustomer>[];
    var collected = 0.0;
    var paidSum = 0.0;
    var balSum = 0.0;

    void flush() {
      if (items.isNotEmpty || !isDefault) {
        sections.add(
          VillageSection(
            id: currentId,
            rowId: currentRowId,
            name: currentName,
            isDefault: isDefault,
            customers: List<LedgerCustomer>.unmodifiable(items),
            weekCollected: collected,
            totalPaid: paidSum,
            balanceDue: balSum,
          ),
        );
      }
    }

    for (final c in customers) {
      if (c.isVillageDivider) {
        flush();
        currentId = c.rowId;
        currentRowId = c.rowId;
        currentName = c.villageName.isNotEmpty
            ? c.villageName
            : (c.name.isNotEmpty ? c.name : 'Village');
        isDefault = false;
        items = <LedgerCustomer>[];
        collected = 0;
        paidSum = 0;
        balSum = 0;
        continue;
      }

      final wkAmt = c.paymentForWeek(selectedWeekId);
      final paid = totalPaid(c);
      final bal = balanceDue(c);
      collected += wkAmt;
      paidSum += paid;
      balSum += bal;
      items.add(c);
    }
    flush();

    return sections;
  }

  /// Generates the next sequential `CUST-NNN` ID (starting from `CUST-101`).
  static String nextCustomerId(List<LedgerCustomer> existing) {
    final ids = existing.map((c) => c.id.toUpperCase()).toSet();
    var maxNum = 100;
    final rx = RegExp(r'^CUST-(\d+)$');
    for (final id in ids) {
      final m = rx.firstMatch(id);
      if (m != null) {
        final n = int.tryParse(m.group(1)!) ?? 0;
        if (n > maxNum) maxNum = n;
      }
    }
    var candidate = 'CUST-${maxNum + 1}';
    while (ids.contains(candidate)) {
      maxNum++;
      candidate = 'CUST-${maxNum + 1}';
    }
    return candidate;
  }
}
