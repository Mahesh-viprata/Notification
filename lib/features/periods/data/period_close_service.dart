import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeriodCustomerRow {
  const PeriodCustomerRow({
    required this.customer,
    required this.payable,
    required this.paidBefore,
    required this.paidInPeriod,
    required this.balance,
  });

  final LedgerCustomer customer;
  final double payable;
  final double paidBefore;
  final double paidInPeriod;
  final double balance;
}

class PeriodCloseReport {
  const PeriodCloseReport({
    required this.periodNo,
    required this.rangeWeeks,
    required this.weekIds,
    required this.rows,
    required this.cashRows,
    required this.collectionsByWeek,
    required this.startDate,
    required this.endDate,
    required this.openingCash,
    required this.totalCollections,
    required this.totalExpenses,
    required this.totalGiven,
    required this.totalSalaries,
    required this.closingCash,
    required this.totalOutstanding,
  });

  final int periodNo;
  final List<LedgerWeek> rangeWeeks;
  final List<String> weekIds;
  final List<PeriodCustomerRow> rows;
  final List<ComputedWeekCash> cashRows;
  final Map<String, double> collectionsByWeek;
  final String startDate;
  final String endDate;
  final double openingCash;
  final double totalCollections;
  final double totalExpenses;
  final double totalGiven;
  final double totalSalaries;
  final double closingCash;
  final double totalOutstanding;

  Map<String, dynamic> toTotalsJson() => {
    'startDate': startDate,
    'endDate': endDate,
    'weekCount': rangeWeeks.length,
    'customerCount': rows.length,
    'openingCash': openingCash,
    'collections': totalCollections,
    'expenses': totalExpenses,
    'amountGiven': totalGiven,
    'salaries': totalSalaries,
    'closingCash': closingCash,
    'outstandingBalance': totalOutstanding,
  };
}

class PeriodCloseOutcome {
  const PeriodCloseOutcome({
    required this.title,
    required this.pdfPath,
    required this.jsonPath,
    required this.sheetPath,
    required this.pdfBytes,
    required this.csvContent,
    required this.jsonContent,
  });

  final String title;
  final String pdfPath;
  final String jsonPath;
  final String? sheetPath;
  final Uint8List pdfBytes;
  final String? csvContent;
  final String jsonContent;
}

/// Handles 4-month period reporting, `period-reports` signed URLs, and the
/// atomic `finroute_close_period` RPC matching `periodClose-28Z4N7I-.js` 1:1.
class PeriodCloseService {
  PeriodCloseService({
    required TenantSupabaseManager tenantManager,
    required LedgerExportService exportService,
  }) : _tenantManager = tenantManager,
       _exportService = exportService;

  final TenantSupabaseManager _tenantManager;
  final LedgerExportService _exportService;

  static const String storageBucket = 'period-reports';
  static const String archiveFormat = 'finroute-period-archive';

  /// Pure calculation of all figures for closing open weeks up through
  /// [endWeekId].
  static PeriodCloseReport buildCloseReport({
    required LedgerSnapshot snapshot,
    required ReconciliationSummary fullReconciliation,
    required String endWeekId,
  }) {
    final openWeeks = LedgerCalculator.openPeriodWeeks(
      snapshot.weeks,
      snapshot.periods,
    );
    final endIdx = openWeeks.indexWhere((w) => w.id == endWeekId);
    final rangeWeeks = endIdx >= 0
        ? openWeeks.sublist(0, endIdx + 1)
        : openWeeks;
    final weekIds = rangeWeeks.map((w) => w.id).toList(growable: false);
    final weekIdSet = weekIds.toSet();

    final cashRows = fullReconciliation.computedWeeks
        .where((w) => weekIdSet.contains(w.weekId))
        .toList(growable: false);

    final openingCash = cashRows.isNotEmpty ? cashRows.first.prevCash : 0.0;
    final closingCash = cashRows.isNotEmpty ? cashRows.last.netCash : 0.0;
    final totalCollections = cashRows.fold<double>(
      0,
      (acc, w) => acc + w.collections,
    );
    final totalExpenses = cashRows.fold<double>(
      0,
      (acc, w) => acc + w.expenses,
    );
    final totalGiven = cashRows.fold<double>(
      0,
      (acc, w) => acc + w.amountGiven,
    );
    final totalSalaries = cashRows.fold<double>(
      0,
      (acc, w) => acc + w.salaries,
    );

    final collectionsByWeek = <String, double>{
      for (final w in cashRows) w.weekId: w.collections,
    };

    final rows = <PeriodCustomerRow>[];
    var totalOutstanding = 0.0;

    for (final c in snapshot.customers) {
      if (c.isVillageDivider) continue;
      final paidInPeriod = weekIds.fold<double>(
        0,
        (acc, wid) => acc + (c.payments[wid] ?? 0),
      );
      final totalPaid = LedgerCalculator.totalPaid(c);
      final paidBefore = (totalPaid - paidInPeriod).clamp(0.0, double.infinity);
      final balance = LedgerCalculator.balanceDue(c);

      final hasActivity = paidInPeriod > 0 || balance > 0;
      if (!hasActivity) continue;

      totalOutstanding += balance;
      rows.add(
        PeriodCustomerRow(
          customer: c,
          payable: c.disbursed,
          paidBefore: paidBefore,
          paidInPeriod: paidInPeriod,
          balance: balance,
        ),
      );
    }

    final nextPeriodNo = snapshot.periods.isEmpty
        ? 1
        : snapshot.periods
                  .map((p) => p.periodNo)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    return PeriodCloseReport(
      periodNo: nextPeriodNo,
      rangeWeeks: rangeWeeks,
      weekIds: weekIds,
      rows: rows,
      cashRows: cashRows,
      collectionsByWeek: collectionsByWeek,
      startDate: rangeWeeks.isNotEmpty ? rangeWeeks.first.date : '',
      endDate: rangeWeeks.isNotEmpty ? rangeWeeks.last.date : '',
      openingCash: openingCash,
      totalCollections: totalCollections,
      totalExpenses: totalExpenses,
      totalGiven: totalGiven,
      totalSalaries: totalSalaries,
      closingCash: closingCash,
      totalOutstanding: totalOutstanding,
    );
  }

  /// Pure `finroute-period-archive` v1 JSON builder matching web `periodClose.js`.
  static String buildPeriodArchiveJson({
    required PeriodCloseReport report,
    required LedgerSnapshot snapshot,
    required Map<String, dynamic> tenantMeta,
  }) {
    final weekSet = report.weekIds.toSet();
    Map<String, double> filterPayments(Map<String, double> src) => {
      for (final e in src.entries)
        if (weekSet.contains(e.key)) e.key: e.value,
    };

    final scopedRecon = <String, dynamic>{
      for (final e in snapshot.weeklyReconciliation.entries)
        if (weekSet.contains(e.key))
          e.key: {
            'prevCash': e.value.prevCash,
            'expenses': e.value.expenses,
            'amountGiven': e.value.amountGiven,
            'salaries': e.value.salaries,
            'notes': e.value.notes,
          },
    };

    final scopedAdj = snapshot.adjustments
        .where((a) => weekSet.contains(a.weekId))
        .map(
          (a) => {
            'id': a.id,
            'weekId': a.weekId,
            'customerId': a.customerId,
            'kind': a.kind,
            'amount': a.amount,
            'reason': a.reason,
            'createdBy': a.createdBy,
            'createdAt': a.createdAt,
          },
        )
        .toList(growable: false);

    return const JsonEncoder.withIndent(' ').convert({
      'format': archiveFormat,
      'formatVersion': 1,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'tenant': tenantMeta,
      'period': {
        'periodNo': report.periodNo,
        'startWeekId': report.weekIds.first,
        'endWeekId': report.weekIds.last,
        'startDate': report.startDate,
        'endDate': report.endDate,
        'weeks': report.rangeWeeks
            .map(
              (w) => {
                'id': w.id,
                'label': w.label,
                'date': w.date,
                'colIndex': w.colIndex,
              },
            )
            .toList(growable: false),
      },
      'totals': report.toTotalsJson(),
      'weeklyCash': report.cashRows
          .map(
            (w) => {
              'weekId': w.weekId,
              'label': w.label,
              'date': w.date,
              'prevCash': w.prevCash,
              'collections': w.collections,
              'expenses': w.expenses,
              'amountGiven': w.amountGiven,
              'salaries': w.salaries,
              'netCash': w.netCash,
            },
          )
          .toList(growable: false),
      'weeklyReconciliation': scopedRecon,
      'customers': report.rows
          .map(
            (r) => {
              'id': r.customer.id,
              'name': r.customer.name,
              'phone': r.customer.phone,
              'village': r.customer.villageName,
              'disbursedDate': r.customer.disbursedDate,
              'originalAmount': r.customer.originalAmount > 0
                  ? r.customer.originalAmount
                  : r.customer.disbursed,
              'payable': r.payable,
              'paidBeforePeriod': r.paidBefore,
              'paidInPeriod': r.paidInPeriod,
              'balanceAtClose': r.balance,
              'renewedAtWeek': r.customer.renewedAtWeek,
              'payments': filterPayments(r.customer.payments),
              'pastCyclePayments': filterPayments(r.customer.pastCyclePayments),
            },
          )
          .toList(growable: false),
      'adjustments': scopedAdj,
    });
  }

  /// Computes lowercase SHA-256 hex digest of UTF-8 [content].
  static String sha256Hex(String content) =>
      sha256.convert(utf8.encode(content)).toString();

  /// Filters [allCustomers] down to active borrowers included in [rows] plus
  /// the village divider rows that own them so period PDF/CSV tables match KPIs.
  static List<LedgerCustomer> buildPeriodScopedCustomers(
    List<LedgerCustomer> allCustomers,
    List<PeriodCustomerRow> rows,
  ) {
    final includedIds = rows.map((r) => r.customer.rowId).toSet();
    final out = <LedgerCustomer>[];
    LedgerCustomer? pendingDivider;
    for (final c in allCustomers) {
      if (c.isVillageDivider) {
        pendingDivider = c;
        continue;
      }
      if (c.isArchived || !includedIds.contains(c.rowId)) continue;
      if (pendingDivider != null) {
        out.add(pendingDivider);
        pendingDivider = null;
      }
      out.add(c);
    }
    return out;
  }

  /// Generates a 600-second signed URL from the private `period-reports` bucket.
  Future<String> createSignedReportUrl(
    String storagePath, {
    bool download = false,
    int expiresInSeconds = 600,
  }) async {
    final client = _tenantManager.client;
    if (client == null) {
      throw StateError('Not connected to tenant database.');
    }
    return client.storage
        .from(storageBucket)
        .createSignedUrl(
          storagePath,
          expiresInSeconds,
          download: download ? DownloadBehavior.withOriginalName : null,
        );
  }

  /// Executes the full period close workflow:
  /// 1. Builds PDF, optional CSV, and `finroute-period-archive` v1 JSON + SHA-256
  /// 2. Uploads artifacts to `period-reports` Storage bucket
  /// 3. Invokes `finroute_close_period` RPC to lock weeks and create period row.
  Future<PeriodCloseOutcome> closePeriod({
    required PeriodCloseReport report,
    required LedgerSnapshot snapshot,
    required String businessName,
    required String email,
    required bool includeCsv,
    required void Function(String stepLabel) onStep,
    bool isTelugu = false,
  }) async {
    final client = _tenantManager.client;
    if (client == null) {
      throw StateError('Not connected to your database.');
    }
    if (report.weekIds.isEmpty) {
      throw StateError('There are no open weeks to close.');
    }

    final title = isTelugu
        ? 'కాలం ${report.periodNo} (${report.startDate} నుండి ${report.endDate})'
        : 'Period ${report.periodNo} (${report.startDate} to ${report.endDate})';
    final startIso =
        WeekDateUtils.toIsoDate(report.startDate) ??
        WeekDateUtils.formatIsoDate(DateTime.now());
    final endIso =
        WeekDateUtils.toIsoDate(report.endDate) ??
        WeekDateUtils.formatIsoDate(DateTime.now());
    final ts = DateTime.now().millisecondsSinceEpoch;
    final folder = 'periods/P${report.periodNo}_${startIso}_${endIso}_$ts';

    final periodRecon = ReconciliationSummary(
      computedWeeks: report.cashRows,
      grandTotalCollections: report.totalCollections,
      grandTotalExpenses: report.totalExpenses,
      grandTotalGiven: report.totalGiven,
      grandTotalSalaries: report.totalSalaries,
      rollingCash: report.closingCash,
    );
    final periodCustomers = report.rows
        .map((r) => r.customer)
        .toList(growable: false);
    final scopedTableCustomers = buildPeriodScopedCustomers(
      snapshot.customers,
      report.rows,
    );
    final periodKpis = LedgerCalculator.computeKpis(
      periodCustomers,
      periodRecon,
    );

    onStep(isTelugu ? 'PDF నివేదిక తయారవుతోంది…' : 'Building the PDF report…');
    final pdfBytes = await _exportService.generateLedgerPdfBytes(
      businessName: businessName,
      customers: scopedTableCustomers,
      weeks: report.rangeWeeks,
      kpis: periodKpis,
      reconciliation: periodRecon,
      subtitle: title,
    );
    if (pdfBytes.isEmpty) {
      throw StateError(
        isTelugu
            ? 'PDF నివేదికను తయారు చేయడం సాధ్యం కాలేదు.'
            : 'The PDF report could not be created.',
      );
    }

    String? csvContent;
    if (includeCsv) {
      onStep(
        isTelugu ? 'స్ప్రెడ్‌షీట్ తయారవుతోంది…' : 'Building the spreadsheet…',
      );
      csvContent = LedgerExportService.buildLedgerCsv(
        businessName: businessName,
        customers: scopedTableCustomers,
        weeks: report.rangeWeeks,
        reconciliation: periodRecon,
        reportTitle: '$businessName — $title',
      );
    }

    onStep(
      isTelugu ? 'డేటా ఫైల్ తయారవుతోంది…' : 'Building the data file…',
    );
    final jsonContent = buildPeriodArchiveJson(
      report: report,
      snapshot: snapshot,
      tenantMeta: {
        'email': email,
        'businessName': businessName,
      },
    );
    final jsonDigest = sha256Hex(jsonContent);

    final pdfPath = '$folder/report.pdf';
    final jsonPath = '$folder/data.json';
    final sheetPath = csvContent != null ? '$folder/ledger.csv' : null;

    onStep(
      isTelugu
          ? 'ప్రైవేట్ స్టోరేజ్‌కు నివేదికలు అప్‌లోడ్ అవుతున్నాయి…'
          : 'Uploading reports to private storage…',
    );
    final storage = client.storage.from(storageBucket);
    await storage.uploadBinary(
      pdfPath,
      pdfBytes,
      fileOptions: const FileOptions(
        contentType: 'application/pdf',
      ),
    );
    await storage.uploadBinary(
      jsonPath,
      Uint8List.fromList(utf8.encode(jsonContent)),
      fileOptions: const FileOptions(
        contentType: 'application/json',
      ),
    );
    if (sheetPath != null && csvContent != null) {
      await storage.uploadBinary(
        sheetPath,
        Uint8List.fromList(utf8.encode(csvContent)),
        fileOptions: const FileOptions(
          contentType: 'text/csv',
        ),
      );
    }

    onStep(
      isTelugu ? 'కాలాన్ని లాక్ చేస్తోంది…' : 'Locking the period…',
    );
    await client.rpc<dynamic>(
      'finroute_close_period',
      params: {
        'p_end_week_id': report.weekIds.last,
        'p_collections': report.collectionsByWeek,
        'p_totals': report.toTotalsJson(),
        'p_files': {
          'pdf': pdfPath,
          'json': jsonPath,
          'sheet': sheetPath ?? '',
          'pdf_bytes': pdfBytes.length,
          'json_sha256': jsonDigest,
        },
      },
    );

    return PeriodCloseOutcome(
      title: title,
      pdfPath: pdfPath,
      jsonPath: jsonPath,
      sheetPath: sheetPath,
      pdfBytes: pdfBytes,
      csvContent: csvContent,
      jsonContent: jsonContent,
    );
  }
}
