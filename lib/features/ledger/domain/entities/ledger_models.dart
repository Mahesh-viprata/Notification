import 'package:equatable/equatable.dart';

class LedgerWeek extends Equatable {
  const LedgerWeek({
    required this.id,
    required this.colIndex,
    required this.label,
    required this.date,
  });

  final String id;
  final int colIndex;
  final String label;
  final String date; // DD/MM/YYYY

  LedgerWeek copyWith({
    String? id,
    int? colIndex,
    String? label,
    String? date,
  }) {
    return LedgerWeek(
      id: id ?? this.id,
      colIndex: colIndex ?? this.colIndex,
      label: label ?? this.label,
      date: date ?? this.date,
    );
  }

  @override
  List<Object?> get props => [id, colIndex, label, date];
}

class LedgerCustomer extends Equatable {
  const LedgerCustomer({
    required this.id,
    required this.rowId,
    required this.name,
    this.phone = '',
    this.disbursed = 0,
    this.originalAmount = 0,
    this.disbursedDate = '',
    this.startWeekId,
    this.isVillageDivider = false,
    this.villageName = '',
    this.villageId,
    this.rowOrder = 0,
    this.renewedAtWeek,
    this.pastCyclePayments = const {},
    this.isArchived = false,
    this.carriedPaid = 0,
    this.adjustmentPaid = 0,
    this.payments = const {},
  });

  final String id;
  final String rowId;
  final String name;
  final String phone;

  /// Total payable amount for the current loan cycle (`customers.disbursed`).
  final double disbursed;

  /// Original sanctioned principal (`customers.original_amount`).
  final double originalAmount;

  /// Display date `DD/MM/YYYY`.
  final String disbursedDate;
  final String? startWeekId;
  final bool isVillageDivider;
  final String villageName;
  final String? villageId;
  final int rowOrder;
  final String? renewedAtWeek;
  final Map<String, double> pastCyclePayments;
  final bool isArchived;
  final double carriedPaid;
  final double adjustmentPaid;
  final Map<String, double> payments;

  double paymentForWeek(String? weekId) =>
      weekId == null ? 0 : (payments[weekId] ?? 0);

  LedgerCustomer copyWith({
    String? id,
    String? rowId,
    String? name,
    String? phone,
    double? disbursed,
    double? originalAmount,
    String? disbursedDate,
    String? startWeekId,
    bool? isVillageDivider,
    String? villageName,
    String? villageId,
    bool clearVillageId = false,
    int? rowOrder,
    String? renewedAtWeek,
    Map<String, double>? pastCyclePayments,
    bool? isArchived,
    double? carriedPaid,
    double? adjustmentPaid,
    Map<String, double>? payments,
  }) {
    return LedgerCustomer(
      id: id ?? this.id,
      rowId: rowId ?? this.rowId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      disbursed: disbursed ?? this.disbursed,
      originalAmount: originalAmount ?? this.originalAmount,
      disbursedDate: disbursedDate ?? this.disbursedDate,
      startWeekId: startWeekId ?? this.startWeekId,
      isVillageDivider: isVillageDivider ?? this.isVillageDivider,
      villageName: villageName ?? this.villageName,
      villageId: clearVillageId ? null : (villageId ?? this.villageId),
      rowOrder: rowOrder ?? this.rowOrder,
      renewedAtWeek: renewedAtWeek ?? this.renewedAtWeek,
      pastCyclePayments: pastCyclePayments ?? this.pastCyclePayments,
      isArchived: isArchived ?? this.isArchived,
      carriedPaid: carriedPaid ?? this.carriedPaid,
      adjustmentPaid: adjustmentPaid ?? this.adjustmentPaid,
      payments: payments ?? this.payments,
    );
  }

  @override
  List<Object?> get props => [
    id,
    rowId,
    name,
    phone,
    disbursed,
    originalAmount,
    disbursedDate,
    startWeekId,
    isVillageDivider,
    villageName,
    villageId,
    rowOrder,
    renewedAtWeek,
    pastCyclePayments,
    isArchived,
    carriedPaid,
    adjustmentPaid,
    payments,
  ];
}

class WeeklyReconEntry extends Equatable {
  const WeeklyReconEntry({
    required this.weekId,
    this.prevCash,
    this.expenses = 0,
    this.amountGiven = 0,
    this.salaries = 0,
    this.notes = '',
    this.collectionsSnapshot,
  });

  final String weekId;
  final double? prevCash;
  final double expenses;
  final double amountGiven;
  final double salaries;
  final String notes;
  final double? collectionsSnapshot;

  WeeklyReconEntry copyWith({
    double? prevCash,
    bool clearPrevCash = false,
    double? expenses,
    double? amountGiven,
    double? salaries,
    String? notes,
    double? collectionsSnapshot,
  }) {
    return WeeklyReconEntry(
      weekId: weekId,
      prevCash: clearPrevCash ? null : (prevCash ?? this.prevCash),
      expenses: expenses ?? this.expenses,
      amountGiven: amountGiven ?? this.amountGiven,
      salaries: salaries ?? this.salaries,
      notes: notes ?? this.notes,
      collectionsSnapshot: collectionsSnapshot ?? this.collectionsSnapshot,
    );
  }

  @override
  List<Object?> get props => [
    weekId,
    prevCash,
    expenses,
    amountGiven,
    salaries,
    notes,
    collectionsSnapshot,
  ];
}

class ComputedWeekCash extends Equatable {
  const ComputedWeekCash({
    required this.weekId,
    required this.label,
    required this.date,
    required this.hasCustomPrev,
    required this.prevCash,
    required this.rawPrevCash,
    required this.collections,
    required this.collectionsFrozen,
    required this.expenses,
    required this.amountGiven,
    required this.salaries,
    required this.netCash,
  });

  final String weekId;
  final String label;
  final String date;
  final bool hasCustomPrev;
  final double prevCash;
  final double? rawPrevCash;
  final double collections;
  final bool collectionsFrozen;
  final double expenses;
  final double amountGiven;
  final double salaries;
  final double netCash;

  @override
  List<Object?> get props => [
    weekId,
    label,
    date,
    hasCustomPrev,
    prevCash,
    rawPrevCash,
    collections,
    collectionsFrozen,
    expenses,
    amountGiven,
    salaries,
    netCash,
  ];
}

class ReconciliationSummary extends Equatable {
  const ReconciliationSummary({
    this.computedWeeks = const [],
    this.grandTotalCollections = 0,
    this.grandTotalExpenses = 0,
    this.grandTotalGiven = 0,
    this.grandTotalSalaries = 0,
    this.rollingCash = 0,
  });

  final List<ComputedWeekCash> computedWeeks;
  final double grandTotalCollections;
  final double grandTotalExpenses;
  final double grandTotalGiven;
  final double grandTotalSalaries;
  final double rollingCash;

  ComputedWeekCash? forWeek(String weekId) {
    for (final w in computedWeeks) {
      if (w.weekId == weekId) return w;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    computedWeeks,
    grandTotalCollections,
    grandTotalExpenses,
    grandTotalGiven,
    grandTotalSalaries,
    rollingCash,
  ];
}

class ArchivedLoan extends Equatable {
  const ArchivedLoan({
    required this.id,
    required this.originalId,
    required this.name,
    this.phone = '',
    this.villageName = '',
    this.villageId,
    this.disbursed = 0,
    this.originalAmount = 0,
    this.totalRepaid = 0,
    this.finalBalance = 0,
    this.status = 'Paid Off',
    this.reason = '',
    this.dateArchived = '',
    this.payments = const {},
  });

  final String id;
  final String originalId;
  final String name;
  final String phone;
  final String villageName;
  final String? villageId;
  final double disbursed;
  final double originalAmount;
  final double totalRepaid;
  final double finalBalance;
  final String status;
  final String reason;
  final String dateArchived;
  final Map<String, double> payments;

  @override
  List<Object?> get props => [
    id,
    originalId,
    name,
    phone,
    villageName,
    villageId,
    disbursed,
    originalAmount,
    totalRepaid,
    finalBalance,
    status,
    reason,
    dateArchived,
    payments,
  ];
}

class ClosedPeriod extends Equatable {
  const ClosedPeriod({
    required this.id,
    required this.periodNo,
    required this.startWeekId,
    required this.endWeekId,
    required this.startCol,
    required this.endCol,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.totals = const {},
    this.pdfPath,
    this.sheetPath,
    this.jsonPath,
    this.pdfBytes,
    this.closedAt,
    this.closedBy = '',
    this.purgedAt,
  });

  final String id;
  final int periodNo;
  final String startWeekId;
  final String endWeekId;
  final int startCol;
  final int endCol;
  final String startDate;
  final String endDate;
  final String status;
  final Map<String, dynamic> totals;
  final String? pdfPath;
  final String? sheetPath;
  final String? jsonPath;
  final int? pdfBytes;
  final String? closedAt;
  final String closedBy;
  final String? purgedAt;

  @override
  List<Object?> get props => [
    id,
    periodNo,
    startWeekId,
    endWeekId,
    startCol,
    endCol,
    startDate,
    endDate,
    status,
    pdfPath,
    sheetPath,
    jsonPath,
  ];
}

class LedgerAdjustment extends Equatable {
  const LedgerAdjustment({
    required this.id,
    required this.weekId,
    required this.kind,
    required this.amount,
    required this.reason,
    this.customerId,
    this.refPeriodNo,
    this.refWeekId,
    this.createdBy = '',
    this.createdAt,
  });

  final String id;
  final String weekId;
  final String? customerId;
  final String kind; // payment | expenses | amount_given | salaries
  final double amount;
  final String reason;
  final int? refPeriodNo;
  final String? refWeekId;
  final String createdBy;
  final String? createdAt;

  @override
  List<Object?> get props => [
    id,
    weekId,
    customerId,
    kind,
    amount,
    reason,
    refPeriodNo,
    refWeekId,
    createdBy,
    createdAt,
  ];
}

class LenderProfile extends Equatable {
  const LenderProfile({
    this.businessName = '',
    this.lenderName = '',
    this.phone = '',
    this.collectionDay = '',
    this.notes = '',
  });

  final String businessName;
  final String lenderName;
  final String phone;
  final String collectionDay;
  final String notes;

  LenderProfile copyWith({
    String? businessName,
    String? lenderName,
    String? phone,
    String? collectionDay,
    String? notes,
  }) {
    return LenderProfile(
      businessName: businessName ?? this.businessName,
      lenderName: lenderName ?? this.lenderName,
      phone: phone ?? this.phone,
      collectionDay: collectionDay ?? this.collectionDay,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'businessName': businessName,
    'lenderName': lenderName,
    'phone': phone,
    'collectionDay': collectionDay,
    'notes': notes,
  };

  @override
  List<Object?> get props => [
    businessName,
    lenderName,
    phone,
    collectionDay,
    notes,
  ];
}

class VillageOption extends Equatable {
  const VillageOption({
    required this.rowId,
    required this.id,
    required this.name,
  });

  final String rowId;
  final String id;
  final String name;

  @override
  List<Object?> get props => [rowId, id, name];
}

class VillageSection extends Equatable {
  const VillageSection({
    required this.id,
    required this.rowId,
    required this.name,
    required this.isDefault,
    required this.customers,
    required this.weekCollected,
    required this.totalPaid,
    required this.balanceDue,
  });

  final String id;
  final String? rowId;
  final String name;
  final bool isDefault;
  final List<LedgerCustomer> customers;
  final double weekCollected;
  final double totalPaid;
  final double balanceDue;

  @override
  List<Object?> get props => [
    id,
    rowId,
    name,
    isDefault,
    customers,
    weekCollected,
    totalPaid,
    balanceDue,
  ];
}

class LedgerKpis extends Equatable {
  const LedgerKpis({
    this.originalCapital = 0,
    this.totalPayable = 0,
    this.totalCollections = 0,
    this.balanceDue = 0,
    this.netCashInHand = 0,
    this.activeCount = 0,
    this.paidOffCount = 0,
  });

  final double originalCapital;
  final double totalPayable;
  final double totalCollections;
  final double balanceDue;
  final double netCashInHand;
  final int activeCount;
  final int paidOffCount;

  int get totalCustomers => activeCount + paidOffCount;

  @override
  List<Object?> get props => [
    originalCapital,
    totalPayable,
    totalCollections,
    balanceDue,
    netCashInHand,
    activeCount,
    paidOffCount,
  ];
}

class PeriodDueInfo extends Equatable {
  const PeriodDueInfo({
    this.due = false,
    this.startDate,
    this.dueDate,
    this.openWeekCount = 0,
  });

  final bool due;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int openWeekCount;

  @override
  List<Object?> get props => [due, startDate, dueDate, openWeekCount];
}

class LedgerSnapshot extends Equatable {
  const LedgerSnapshot({
    this.weeks = const [],
    this.customers = const [],
    this.weeklyReconciliation = const {},
    this.archive = const [],
    this.periods = const [],
    this.adjustments = const [],
    this.periodsSupported = false,
    this.periodMonths = 4,
    this.periodsKept = 3,
    this.lenderProfile = const LenderProfile(),
    this.lastSyncedAt,
  });

  final List<LedgerWeek> weeks;
  final List<LedgerCustomer> customers;
  final Map<String, WeeklyReconEntry> weeklyReconciliation;
  final List<ArchivedLoan> archive;
  final List<ClosedPeriod> periods;
  final List<LedgerAdjustment> adjustments;
  final bool periodsSupported;
  final int periodMonths;
  final int periodsKept;
  final LenderProfile lenderProfile;
  final DateTime? lastSyncedAt;

  bool get isEmpty => customers.isEmpty && weeks.isEmpty && archive.isEmpty;

  LedgerSnapshot copyWith({
    List<LedgerWeek>? weeks,
    List<LedgerCustomer>? customers,
    Map<String, WeeklyReconEntry>? weeklyReconciliation,
    List<ArchivedLoan>? archive,
    List<ClosedPeriod>? periods,
    List<LedgerAdjustment>? adjustments,
    bool? periodsSupported,
    int? periodMonths,
    int? periodsKept,
    LenderProfile? lenderProfile,
    DateTime? lastSyncedAt,
  }) {
    return LedgerSnapshot(
      weeks: weeks ?? this.weeks,
      customers: customers ?? this.customers,
      weeklyReconciliation: weeklyReconciliation ?? this.weeklyReconciliation,
      archive: archive ?? this.archive,
      periods: periods ?? this.periods,
      adjustments: adjustments ?? this.adjustments,
      periodsSupported: periodsSupported ?? this.periodsSupported,
      periodMonths: periodMonths ?? this.periodMonths,
      periodsKept: periodsKept ?? this.periodsKept,
      lenderProfile: lenderProfile ?? this.lenderProfile,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => [
    weeks,
    customers,
    weeklyReconciliation,
    archive,
    periods,
    adjustments,
    periodsSupported,
    periodMonths,
    periodsKept,
    lenderProfile,
    lastSyncedAt,
  ];
}
