import 'dart:convert';
import 'dart:io';

import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/utils/csv_escaper.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Generates Excel-safe UTF-8 BOM CSV files, A4 Landscape Telugu-safe PDF
/// reports, and complete 12-table JSON tenant backups (`finroute-tenant-backup` v1).
class LedgerExportService {
  LedgerExportService(this._tenantManager);

  final TenantSupabaseManager _tenantManager;

  static const String backupFormat = 'finroute-tenant-backup';
  static const int _backupPageSize = 1000;
  static const List<String> backupTables = [
    'tenant_settings',
    'villages',
    'weeks',
    'customers',
    'payments',
    'weekly_reconciliation',
    'loan_archive',
    'audit_logs',
    'adjustments',
    'periods',
    'change_log',
    'finroute_schema_version',
  ];

  static Object _csvAmount(double value) {
    final safe = value.isFinite ? value : 0.0;
    if ((safe - safe.roundToDouble()).abs() > 0.001) {
      return double.parse(safe.toStringAsFixed(2));
    }
    return safe.round();
  }

  static String _pdfInr(double value) {
    final safe = value.isFinite ? value : 0.0;
    if ((safe - safe.roundToDouble()).abs() > 0.001) {
      return CurrencyFormatter.formatDecimalInr(safe);
    }
    return CurrencyFormatter.formatInr(safe);
  }

  /// Builds an Excel-safe UTF-8 BOM CSV document of the active ledger and
  /// weekly cash settlement matching `exportCSV.js`.
  static String buildLedgerCsv({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required ReconciliationSummary reconciliation,
    String? reportTitle,
  }) {
    final rows = <List<Object?>>[
      [
        reportTitle ?? '$businessName — Weekly Collection Ledger',
        'Generated ${WeekDateUtils.formatDmy(DateTime.now())}',
      ],
      const <Object?>[],
      [
        'Customer ID',
        'Customer Name',
        'Village',
        'Phone',
        'Given Date',
        'Original Capital (₹)',
        'Total Payable (₹)',
        for (final w in weeks)
          w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label,
        'Total Paid (₹)',
        'Remaining Due (₹)',
        'Status',
      ],
    ];

    var totalCapital = 0.0;
    var totalPayable = 0.0;
    var totalPaidSum = 0.0;
    var totalDueSum = 0.0;
    final weekSums = <String, double>{for (final w in weeks) w.id: 0};

    var secCapital = 0.0;
    var secPayable = 0.0;
    var secPaid = 0.0;
    var secDue = 0.0;
    var secCount = 0;
    final secWeekSums = <String, double>{for (final w in weeks) w.id: 0};
    var hasVillages = false;
    var currentVillage = '';

    void flushVillageSubtotal() {
      if (!hasVillages || secCount == 0) return;
      rows.add([
        'VILLAGE TOTAL',
        if (currentVillage.isEmpty) 'General' else currentVillage,
        '',
        '',
        '',
        _csvAmount(secCapital),
        _csvAmount(secPayable),
        for (final w in weeks) _csvAmount(secWeekSums[w.id] ?? 0),
        _csvAmount(secPaid),
        _csvAmount(secDue),
        '',
      ]);
      secCapital = 0;
      secPayable = 0;
      secPaid = 0;
      secDue = 0;
      secCount = 0;
      for (final w in weeks) {
        secWeekSums[w.id] = 0;
      }
    }

    for (final c in customers) {
      if (c.isVillageDivider) {
        flushVillageSubtotal();
        hasVillages = true;
        currentVillage = c.villageName.isNotEmpty ? c.villageName : c.name;
        rows.add(['VILLAGE', currentVillage]);
        continue;
      }
      if (c.isArchived) continue;
      final capital = c.originalAmount > 0 ? c.originalAmount : c.disbursed;
      final paid = LedgerCalculator.totalPaid(c);
      final due = LedgerCalculator.balanceDue(c);
      final status = LedgerCalculator.statusOf(c);
      final village = c.villageName.isNotEmpty ? c.villageName : currentVillage;

      totalCapital += capital;
      totalPayable += c.disbursed;
      totalPaidSum += paid;
      totalDueSum += due;
      secCapital += capital;
      secPayable += c.disbursed;
      secPaid += paid;
      secDue += due;
      secCount++;
      for (final w in weeks) {
        final wAmt = c.paymentForWeek(w.id);
        weekSums[w.id] = (weekSums[w.id] ?? 0) + wAmt;
        secWeekSums[w.id] = (secWeekSums[w.id] ?? 0) + wAmt;
      }

      rows.add([
        c.id,
        c.name,
        village,
        c.phone,
        c.disbursedDate,
        _csvAmount(capital),
        _csvAmount(c.disbursed),
        for (final w in weeks) _csvAmount(c.paymentForWeek(w.id)),
        _csvAmount(paid),
        _csvAmount(due),
        status,
      ]);
    }
    flushVillageSubtotal();

    rows
      ..add([
        'TOTALS',
        '',
        '',
        '',
        '',
        _csvAmount(totalCapital),
        _csvAmount(totalPayable),
        for (final w in weeks) _csvAmount(weekSums[w.id] ?? 0),
        _csvAmount(totalPaidSum),
        _csvAmount(totalDueSum),
        '',
      ])
      ..add(const <Object?>[])
      ..add(['WEEKLY CASH SETTLEMENT'])
      ..add([
        'Week',
        'Date',
        'Opening Cash (₹)',
        'Collections (₹)',
        'Expenses (₹)',
        'Loans Given (₹)',
        'Salaries (₹)',
        'Net Cash in Hand (₹)',
      ]);

    for (final w in reconciliation.computedWeeks) {
      rows.add([
        w.label,
        w.date,
        _csvAmount(w.prevCash),
        _csvAmount(w.collections),
        _csvAmount(w.expenses),
        _csvAmount(w.amountGiven),
        _csvAmount(w.salaries),
        _csvAmount(w.netCash),
      ]);
    }

    return CsvEscaper.encodeDocument(rows);
  }

  /// Builds print-ready A4 Landscape HTML for native WebView PDF rendering via
  /// `Printing.convertHtml` so complex Telugu glyphs shape natively via
  /// Android HarfBuzz / iOS CoreText.
  static String buildLedgerReportHtml({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required LedgerKpis kpis,
    required ReconciliationSummary reconciliation,
    String? subtitle,
    String? logoBase64,
  }) {
    String esc(String input) => input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');

    final buf = StringBuffer()
      ..writeln('<!DOCTYPE html><html><head><meta charset="utf-8" />')
      ..writeln('''
<style>
  @page { size: A4 landscape; margin: 10mm; }
  body { font-family: "Noto Sans Telugu", "Inter", system-ui, -apple-system, sans-serif; color: #0F172A; font-size: 10px; margin: 0; }
  .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1.5px solid #E2E8F0; padding-bottom: 8px; margin-bottom: 10px; }
  .brand { display: flex; align-items: center; gap: 10px; }
  .brand img { height: 26px; }
  .title { font-size: 15px; font-weight: 700; margin: 0; }
  .sub { color: #64748B; font-size: 10px; margin-top: 2px; }
  .kpis { display: grid; grid-template-columns: repeat(5, 1fr); gap: 6px; margin-bottom: 12px; }
  .kpi { border: 1px solid #E2E8F0; border-radius: 6px; padding: 6px 8px; background: #F8FAFC; }
  .kpi-label { color: #64748B; font-size: 8.5px; }
  .kpi-val { font-size: 12px; font-weight: 700; font-variant-numeric: tabular-nums; margin-top: 2px; }
  .green { color: #059669; }
  .red { color: #DC2626; }
  table { width: 100%; border-collapse: collapse; margin-bottom: 12px; }
  th, td { border: 1px solid #E2E8F0; padding: 4px 5px; text-align: left; font-variant-numeric: tabular-nums; }
  th { background: #F1F5F9; font-weight: 700; font-size: 8.5px; }
  .num { text-align: right; white-space: nowrap; }
  .village td { background: #EEF2FF; color: #3730A3; font-weight: 700; }
  .totals td { background: #0F172A; color: #FFFFFF; font-weight: 700; }
  h3 { font-size: 11.5px; margin: 10px 0 6px; }
</style>
</head><body>
''')
      ..writeln('<div class="header"><div class="brand">');
    if (logoBase64 != null && logoBase64.isNotEmpty) {
      buf.writeln(
        '<img src="data:image/png;base64,$logoBase64" alt="FinRoute" />',
      );
    }
    buf
      ..writeln('<div><div class="title">${esc(businessName)}</div>')
      ..writeln(
        '<div class="sub">${esc(subtitle ?? 'Weekly Collection Ledger')} — Generated ${WeekDateUtils.formatDmy(DateTime.now())}</div></div></div>',
      )
      ..writeln(
        '<div class="sub">${kpis.activeCount} Active  |  ${kpis.paidOffCount} Paid Off</div></div>',
      )
      // KPI bar
      ..writeln('<div class="kpis">')
      ..writeln(
        '<div class="kpi"><div class="kpi-label">Original Capital</div><div class="kpi-val">${esc(CurrencyFormatter.formatInr(kpis.originalCapital))}</div></div>',
      )
      ..writeln(
        '<div class="kpi"><div class="kpi-label">Total Payable</div><div class="kpi-val">${esc(CurrencyFormatter.formatInr(kpis.totalPayable))}</div></div>',
      )
      ..writeln(
        '<div class="kpi"><div class="kpi-label">Total Collections</div><div class="kpi-val green">${esc(CurrencyFormatter.formatInr(kpis.totalCollections))}</div></div>',
      )
      ..writeln(
        '<div class="kpi"><div class="kpi-label">Balance Due</div><div class="kpi-val red">${esc(CurrencyFormatter.formatInr(kpis.balanceDue))}</div></div>',
      )
      ..writeln(
        '<div class="kpi"><div class="kpi-label">Net Cash in Hand</div><div class="kpi-val">${esc(CurrencyFormatter.formatInr(kpis.netCashInHand))}</div></div>',
      )
      ..writeln('</div>')
      // Customer ledger table
      ..writeln('<table><thead><tr>')
      ..writeln('<th>#</th><th>ID</th><th>Customer Name</th>')
      ..writeln('<th class="num">Payable</th>');
    for (final w in weeks) {
      buf.writeln(
        '<th class="num">${esc(w.label)}<br/><span style="font-weight:400;color:#64748B">${esc(w.date)}</span></th>',
      );
    }
    buf.writeln(
      '<th class="num">Paid</th><th class="num">Balance</th><th>Status</th></tr></thead><tbody>',
    );

    final colSpan = 7 + weeks.length;
    var rowNum = 0;
    var sumPayable = 0.0;
    var sumPaid = 0.0;
    var sumDue = 0.0;
    final weekTotals = <String, double>{for (final w in weeks) w.id: 0};

    var secPayable = 0.0;
    var secPaid = 0.0;
    var secDue = 0.0;
    var secCount = 0;
    var currentVillageName = '';
    var hasVillages = false;
    final secWeekTotals = <String, double>{for (final w in weeks) w.id: 0};

    void flushHtmlVillageSubtotal() {
      if (!hasVillages || secCount == 0) return;
      final vLabel = currentVillageName.isEmpty
          ? 'General'
          : currentVillageName;
      buf
        ..writeln(
          '<tr class="village"><td colspan="3">Village Subtotal — ${esc(vLabel)} ($secCount)</td>',
        )
        ..writeln('<td class="num">${esc(_pdfInr(secPayable))}</td>');
      for (final w in weeks) {
        buf.writeln(
          '<td class="num">${esc(_pdfInr(secWeekTotals[w.id] ?? 0))}</td>',
        );
      }
      buf
        ..writeln('<td class="num green">${esc(_pdfInr(secPaid))}</td>')
        ..writeln('<td class="num">${esc(_pdfInr(secDue))}</td>')
        ..writeln('<td></td></tr>');
      secPayable = 0;
      secPaid = 0;
      secDue = 0;
      secCount = 0;
      for (final w in weeks) {
        secWeekTotals[w.id] = 0;
      }
    }

    for (final c in customers) {
      if (c.isVillageDivider) {
        flushHtmlVillageSubtotal();
        hasVillages = true;
        final vName = c.villageName.isNotEmpty ? c.villageName : c.name;
        currentVillageName = vName;
        buf.writeln(
          '<tr class="village"><td colspan="$colSpan">${esc(vName)}</td></tr>',
        );
        continue;
      }
      if (c.isArchived) continue;
      rowNum++;
      final paid = LedgerCalculator.totalPaid(c);
      final due = LedgerCalculator.balanceDue(c);
      final status = LedgerCalculator.statusOf(c);
      sumPayable += c.disbursed;
      sumPaid += paid;
      sumDue += due;
      secPayable += c.disbursed;
      secPaid += paid;
      secDue += due;
      secCount++;

      buf
        ..writeln('<tr>')
        ..writeln('<td>$rowNum</td>')
        ..writeln('<td>${esc(c.id)}</td>')
        ..writeln('<td>${esc(c.name)}</td>')
        ..writeln(
          '<td class="num">${esc(_pdfInr(c.disbursed))}</td>',
        );
      for (final w in weeks) {
        final amt = c.paymentForWeek(w.id);
        weekTotals[w.id] = (weekTotals[w.id] ?? 0) + amt;
        secWeekTotals[w.id] = (secWeekTotals[w.id] ?? 0) + amt;
        buf.writeln(
          '<td class="num">${amt > 0 ? esc(_pdfInr(amt)) : '—'}</td>',
        );
      }
      buf
        ..writeln(
          '<td class="num green">${esc(_pdfInr(paid))}</td>',
        )
        ..writeln(
          '<td class="num ${due > 0 ? 'red' : 'green'}">${esc(_pdfInr(due))}</td>',
        )
        ..writeln('<td>${esc(status)}</td></tr>');
    }
    flushHtmlVillageSubtotal();

    // Totals row
    buf
      ..writeln('<tr class="totals"><td colspan="3">Totals ($rowNum)</td>')
      ..writeln(
        '<td class="num">${esc(_pdfInr(sumPayable))}</td>',
      );
    for (final w in weeks) {
      buf.writeln(
        '<td class="num">${esc(_pdfInr(weekTotals[w.id] ?? 0))}</td>',
      );
    }
    buf
      ..writeln(
        '<td class="num">${esc(_pdfInr(sumPaid))}</td>',
      )
      ..writeln(
        '<td class="num">${esc(_pdfInr(sumDue))}</td>',
      )
      ..writeln('<td></td></tr></tbody></table>');

    // Weekly Cash Settlement table
    if (reconciliation.computedWeeks.isNotEmpty) {
      buf
        ..writeln('<h3>Weekly Cash Settlement</h3>')
        ..writeln(
          '<table><thead><tr><th>Week</th><th>Date</th><th class="num">Opening</th><th class="num">Collections</th><th class="num">Expenses</th><th class="num">Loans Given</th><th class="num">Salaries</th><th class="num">Net Cash</th></tr></thead><tbody>',
        );
      for (final w in reconciliation.computedWeeks) {
        buf
          ..write('<tr><td>${esc(w.label)}</td><td>${esc(w.date)}</td>')
          ..write(
            '<td class="num">${esc(_pdfInr(w.prevCash))}</td>',
          )
          ..write(
            '<td class="num green">${esc(_pdfInr(w.collections))}</td>',
          )
          ..write(
            '<td class="num">${esc(_pdfInr(w.expenses))}</td>',
          )
          ..write(
            '<td class="num">${esc(_pdfInr(w.amountGiven))}</td>',
          )
          ..write(
            '<td class="num">${esc(_pdfInr(w.salaries))}</td>',
          )
          ..writeln(
            '<td class="num"><strong>${esc(_pdfInr(w.netCash))}</strong></td></tr>',
          );
      }
      buf.writeln('</tbody></table>');
    }

    buf.writeln('</body></html>');
    return buf.toString();
  }

  /// Renders the ledger PDF using native OS WebView (`Printing.convertHtml`)
  /// with automatic pure-Dart fallback if the host platform doesn't support HTML conversion.
  Future<Uint8List> generateLedgerPdfBytes({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required LedgerKpis kpis,
    required ReconciliationSummary reconciliation,
    String? subtitle,
  }) async {
    String? logoBase64;
    try {
      final data = await rootBundle.load('assets/finroute_logo.png');
      logoBase64 = base64Encode(data.buffer.asUint8List());
    } on Object catch (_) {
      logoBase64 = null;
    }

    final html = buildLedgerReportHtml(
      businessName: businessName,
      customers: customers,
      weeks: weeks,
      kpis: kpis,
      reconciliation: reconciliation,
      subtitle: subtitle,
      logoBase64: logoBase64,
    );

    try {
      // Uses OS WebView HTML-to-PDF conversion so Android HarfBuzz / iOS
      // CoreText shapes complex Telugu conjunct clusters natively.
      // ignore: deprecated_member_use
      final bytes = await Printing.convertHtml(
        format: PdfPageFormat.a4.landscape,
        html: html,
      );
      if (bytes.isNotEmpty) return bytes;
    } on Object catch (_) {
      // Fall back to pure-Dart PDF builder below.
    }

    return buildPureDartPdfBytes(
      businessName: businessName,
      customers: customers,
      weeks: weeks,
      kpis: kpis,
      reconciliation: reconciliation,
      subtitle: subtitle,
    );
  }

  /// Pure-Dart PDF fallback using bundled Inter + NotoSansTelugu fonts.
  static Future<Uint8List> buildPureDartPdfBytes({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required LedgerKpis kpis,
    required ReconciliationSummary reconciliation,
    String? subtitle,
  }) async {
    final interRegular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
    );
    final interBold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-Bold.ttf'),
    );
    final teluguRegular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansTelugu-Regular.ttf'),
    );

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: interRegular,
        bold: interBold,
        fontFallback: [teluguRegular],
      ),
    );

    final activeBorrowers = customers
        .where((c) => !c.isVillageDivider && !c.isArchived)
        .toList();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => [
          pw.Text(
            businessName,
            style: const pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '${subtitle ?? 'Weekly Collection Ledger'} — ${WeekDateUtils.formatDmy(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _pdfStat('Original Capital', kpis.originalCapital),
              _pdfStat('Total Payable', kpis.totalPayable),
              _pdfStat('Total Collections', kpis.totalCollections),
              _pdfStat('Balance Due', kpis.balanceDue),
              _pdfStat('Net Cash', kpis.netCashInHand),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headerStyle: const pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8),
            headers: [
              'ID',
              'Customer',
              'Payable',
              for (final w in weeks) w.label,
              'Paid',
              'Balance',
              'Status',
            ],
            data: activeBorrowers.map((c) {
              return [
                c.id,
                c.name,
                _pdfInr(c.disbursed),
                for (final w in weeks)
                  c.paymentForWeek(w.id) > 0
                      ? _pdfInr(c.paymentForWeek(w.id))
                      : '-',
                _pdfInr(LedgerCalculator.totalPaid(c)),
                _pdfInr(LedgerCalculator.balanceDue(c)),
                LedgerCalculator.statusOf(c),
              ];
            }).toList(),
          ),
          if (reconciliation.computedWeeks.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'Weekly Cash Settlement',
              style: const pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headerStyle: const pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: const [
                'Week',
                'Date',
                'Opening Cash',
                'Collections',
                'Expenses',
                'Loans Given',
                'Salaries',
                'Net Cash',
              ],
              data: reconciliation.computedWeeks
                  .map(
                    (w) => [
                      w.label,
                      w.date,
                      _pdfInr(w.prevCash),
                      _pdfInr(w.collections),
                      _pdfInr(w.expenses),
                      _pdfInr(w.amountGiven),
                      _pdfInr(w.salaries),
                      _pdfInr(w.netCash),
                    ],
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfStat(String label, double value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
        ),
        pw.Text(
          CurrencyFormatter.formatInr(value),
          style: const pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Future<void> sharePdfReport({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required LedgerKpis kpis,
    required ReconciliationSummary reconciliation,
    String? subtitle,
  }) async {
    final bytes = await generateLedgerPdfBytes(
      businessName: businessName,
      customers: customers,
      weeks: weeks,
      kpis: kpis,
      reconciliation: reconciliation,
      subtitle: subtitle,
    );
    final slug = _slugify(businessName);
    final dateSlug = WeekDateUtils.formatIsoDate(DateTime.now());
    final fileName = 'FinRoute_${slug}_$dateSlug.pdf';
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  Future<void> shareCsvExport({
    required String businessName,
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    required ReconciliationSummary reconciliation,
  }) async {
    final csv = buildLedgerCsv(
      businessName: businessName,
      customers: customers,
      weeks: weeks,
      reconciliation: reconciliation,
    );
    final dir = await getTemporaryDirectory();
    final slug = _slugify(businessName);
    final dateSlug = WeekDateUtils.formatIsoDate(DateTime.now());
    final file = File('${dir.path}/FinRoute_${slug}_$dateSlug.csv');
    await file.writeAsString(csv);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: '$businessName Ledger CSV',
      ),
    );
  }

  /// Paginates all 12 tenant tables in chunks of 1,000 rows matching
  /// `downloadBackup-Bxx45XXu.js`, saves the `finroute-tenant-backup` v1 JSON,
  /// and opens the native share sheet.
  Future<Map<String, int>> exportAndShareFullBackup({
    required String email,
    required String businessName,
    required String clientName,
  }) async {
    final client = _tenantManager.client;
    if (client == null) {
      throw StateError('Not connected to tenant database.');
    }

    final tables = <String, List<Map<String, dynamic>>>{};
    final rowCounts = <String, int>{};
    final missingTables = <String>[];

    for (final table in backupTables) {
      final rows = <Map<String, dynamic>>[];
      var isMissing = false;

      for (var from = 0; ; from += _backupPageSize) {
        try {
          final page = await client
              .from(table)
              .select()
              .range(from, from + _backupPageSize - 1)
              .timeout(const Duration(seconds: 25));

          final mapped = page
              .whereType<Map<dynamic, dynamic>>()
              .map(Map<String, dynamic>.from)
              .toList(growable: false);
          rows.addAll(mapped);
          if (mapped.length < _backupPageSize) break;
        } on PostgrestException catch (e) {
          if (e.code == '42P01' ||
              e.code == 'PGRST205' ||
              RegExp(
                'does not exist|could not find',
                caseSensitive: false,
              ).hasMatch(e.message)) {
            isMissing = true;
            missingTables.add(table);
            break;
          }
          rethrow;
        }
      }

      if (!isMissing) {
        tables[table] = rows;
        rowCounts[table] = rows.length;
      }
    }

    final now = DateTime.now().toUtc();
    final jsonText = buildBackupEnvelopeJson(
      email: email,
      businessName: businessName,
      clientName: clientName,
      tables: tables,
      rowCounts: rowCounts,
      missingTables: missingTables,
      createdAt: now,
    );

    final dir = await getTemporaryDirectory();
    final slug = _slugify(businessName.isNotEmpty ? businessName : clientName);
    final ts = now
        .toIso8601String()
        .replaceAll(RegExp(r'\.\d{3}Z$'), 'Z')
        .replaceAll(':', '-');
    final file = File('${dir.path}/finroute-backup-$slug-$ts.json');
    await file.writeAsString(jsonText);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'FinRoute Backup ($businessName)',
      ),
    );
    return rowCounts;
  }

  /// Pure JSON envelope builder matching `finroute-tenant-backup` v1.
  static String buildBackupEnvelopeJson({
    required String email,
    required String businessName,
    required String clientName,
    required Map<String, List<Map<String, dynamic>>> tables,
    required Map<String, int> rowCounts,
    required List<String> missingTables,
    DateTime? createdAt,
  }) {
    final ts = (createdAt ?? DateTime.now().toUtc()).toIso8601String();
    return const JsonEncoder.withIndent(' ').convert({
      'format': backupFormat,
      'formatVersion': 1,
      'createdAt': ts,
      'source': 'operator-download',
      'tenant': {
        'email': email,
        'businessName': businessName,
        'clientName': clientName,
      },
      'rowCounts': rowCounts,
      'missingTables': missingTables,
      'tables': tables,
    });
  }

  static String _slugify(String raw) {
    final cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    if (cleaned.isEmpty) return 'ledger';
    return cleaned.length > 40 ? cleaned.substring(0, 40) : cleaned;
  }
}
