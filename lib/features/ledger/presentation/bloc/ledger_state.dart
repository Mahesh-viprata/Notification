import 'package:equatable/equatable.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';

enum LedgerViewMode { cards, matrix }

class LedgerState extends Equatable {
  LedgerState({
    this.tenantEmail = '',
    this.snapshot = const LedgerSnapshot(),
    this.isInitialLoading = true,
    this.isRefreshing = false,
    this.hasLoadedOnce = false,
    this.selectedCollectWeekId,
    this.selectedCashWeekId,
    this.searchQuery = '',
    this.villageFilter = 'all',
    this.statusFilter = CustomerStatusFilter.all,
    this.ledgerViewMode = LedgerViewMode.cards,
    this.reorderMode = false,
    this.periodSnoozedUntilMs = 0,
    this.errorMessage,
    this.toastMessage,
    this.toastNonce = 0,
    this.sessionAuthFailed = false,
  });

  final String tenantEmail;
  final LedgerSnapshot snapshot;
  final bool isInitialLoading;
  final bool isRefreshing;
  final bool hasLoadedOnce;
  final String? selectedCollectWeekId;
  final String? selectedCashWeekId;
  final String searchQuery;
  final String villageFilter;
  final CustomerStatusFilter statusFilter;
  final LedgerViewMode ledgerViewMode;
  final bool reorderMode;
  final int periodSnoozedUntilMs;
  final String? errorMessage;
  final String? toastMessage;
  final int toastNonce;
  final bool sessionAuthFailed;

  bool get hasClosedPeriods => snapshot.periods.isNotEmpty;

  late final List<LedgerWeek> openWeeks = LedgerCalculator.openPeriodWeeks(
    snapshot.weeks,
    snapshot.periods,
  );

  late final ReconciliationSummary fullReconciliation =
      LedgerCalculator.computeReconciliation(
        weeks: snapshot.weeks,
        customers: snapshot.customers,
        reconMap: snapshot.weeklyReconciliation,
        archive: snapshot.archive,
        adjustments: snapshot.adjustments,
      );

  late final ReconciliationSummary openReconciliation = () {
    final full = fullReconciliation;
    if (!hasClosedPeriods) return full;
    final openIds = openWeeks.map((w) => w.id).toSet();
    final filtered = full.computedWeeks
        .where((w) => openIds.contains(w.weekId))
        .toList();
    double sum(double Function(ComputedWeekCash) sel) =>
        filtered.fold<double>(0, (acc, w) => acc + sel(w));
    return ReconciliationSummary(
      computedWeeks: filtered,
      grandTotalCollections: sum((w) => w.collections),
      grandTotalExpenses: sum((w) => w.expenses),
      grandTotalGiven: sum((w) => w.amountGiven),
      grandTotalSalaries: sum((w) => w.salaries),
      rollingCash: full.rollingCash,
    );
  }();

  late final LedgerKpis kpis = LedgerCalculator.computeKpis(
    snapshot.customers,
    fullReconciliation,
  );

  late final List<VillageOption> villages = LedgerCalculator.extractVillages(
    snapshot.customers,
  );

  late final List<LedgerCustomer> filteredCustomers =
      LedgerCalculator.filterCustomers(
        customers: snapshot.customers,
        openWeeks: openWeeks,
        hasClosedPeriods: hasClosedPeriods,
        searchQuery: searchQuery,
        statusFilter: statusFilter,
        villageFilter: villageFilter,
      );

  /// Full unfiltered customer + village list scoped to the active open period
  /// (used for PDF/CSV exports even while the user has a search filter active).
  late final List<LedgerCustomer> openPeriodExportCustomers =
      LedgerCalculator.filterCustomers(
        customers: snapshot.customers,
        openWeeks: openWeeks,
        hasClosedPeriods: hasClosedPeriods,
      );

  late final LedgerWeek? activeCollectWeek = () {
    final weeks = openWeeks;
    if (weeks.isEmpty) return null;
    if (selectedCollectWeekId != null) {
      for (final w in weeks) {
        if (w.id == selectedCollectWeekId) return w;
      }
    }
    return weeks.last;
  }();

  late final LedgerWeek? previousCollectWeek = () {
    final weeks = snapshot.weeks;
    final active = activeCollectWeek;
    if (active == null) return null;
    final idx = weeks.indexWhere((w) => w.id == active.id);
    return idx > 0 ? weeks[idx - 1] : null;
  }();

  late final LedgerWeek? activeCashWeek = () {
    final weeks = openWeeks;
    if (weeks.isEmpty) return null;
    if (selectedCashWeekId != null) {
      for (final w in weeks) {
        if (w.id == selectedCashWeekId) return w;
      }
    }
    return weeks.last;
  }();

  late final PeriodDueInfo periodDue = LedgerCalculator.computePeriodDue(
    weeks: snapshot.weeks,
    periods: snapshot.periods,
    periodMonths: snapshot.periodMonths,
  );

  bool get shouldShowPeriodReminder =>
      periodDue.due &&
      snapshot.periodsSupported &&
      DateTime.now().millisecondsSinceEpoch > periodSnoozedUntilMs;

  LedgerState copyWith({
    String? tenantEmail,
    LedgerSnapshot? snapshot,
    bool? isInitialLoading,
    bool? isRefreshing,
    bool? hasLoadedOnce,
    String? selectedCollectWeekId,
    String? selectedCashWeekId,
    String? searchQuery,
    String? villageFilter,
    CustomerStatusFilter? statusFilter,
    LedgerViewMode? ledgerViewMode,
    bool? reorderMode,
    int? periodSnoozedUntilMs,
    String? errorMessage,
    bool clearError = false,
    String? toastMessage,
    int? toastNonce,
    bool? sessionAuthFailed,
  }) {
    return LedgerState(
      tenantEmail: tenantEmail ?? this.tenantEmail,
      snapshot: snapshot ?? this.snapshot,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
      selectedCollectWeekId:
          selectedCollectWeekId ?? this.selectedCollectWeekId,
      selectedCashWeekId: selectedCashWeekId ?? this.selectedCashWeekId,
      searchQuery: searchQuery ?? this.searchQuery,
      villageFilter: villageFilter ?? this.villageFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      ledgerViewMode: ledgerViewMode ?? this.ledgerViewMode,
      reorderMode: reorderMode ?? this.reorderMode,
      periodSnoozedUntilMs: periodSnoozedUntilMs ?? this.periodSnoozedUntilMs,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      toastMessage: toastMessage ?? this.toastMessage,
      toastNonce: toastNonce ?? this.toastNonce,
      sessionAuthFailed: sessionAuthFailed ?? this.sessionAuthFailed,
    );
  }

  @override
  List<Object?> get props => [
    tenantEmail,
    snapshot,
    isInitialLoading,
    isRefreshing,
    hasLoadedOnce,
    selectedCollectWeekId,
    selectedCashWeekId,
    searchQuery,
    villageFilter,
    statusFilter,
    ledgerViewMode,
    reorderMode,
    periodSnoozedUntilMs,
    errorMessage,
    toastMessage,
    toastNonce,
    sessionAuthFailed,
  ];
}
