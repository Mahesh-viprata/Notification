import 'dart:convert';

import 'package:finroute_collect/core/utils/csv_escaper.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const weeks = [
    LedgerWeek(id: 'w1', colIndex: 1, label: 'Week 1', date: '01/11/2026'),
    LedgerWeek(id: 'w2', colIndex: 2, label: 'Week 2', date: '08/11/2026'),
  ];
  const customers = [
    LedgerCustomer(
      id: 'VIL-1',
      rowId: 'v1',
      name: '002',
      villageName: '002',
      isVillageDivider: true,
    ),
    LedgerCustomer(
      id: 'CUST-403',
      rowId: 'c1',
      name: 'దేవర సత్యవేణి',
      phone: '9182580782',
      villageName: '002',
      disbursed: 12600,
      originalAmount: 9800,
      disbursedDate: '16/11/2025',
      payments: {'w1': 8400, 'w2': 1000},
    ),
    LedgerCustomer(
      id: 'CUST-404',
      rowId: 'c2',
      name: '=HYPERLINK("bad")',
      villageName: '002',
      disbursed: 5000,
      originalAmount: 4000,
      payments: {'w1': 5000},
    ),
  ];

  final recon = LedgerCalculator.computeReconciliation(
    weeks: weeks,
    customers: customers,
    reconMap: const {
      'w1': WeeklyReconEntry(weekId: 'w1', expenses: 400),
    },
    archive: const [],
    adjustments: const [],
  );
  final kpis = LedgerCalculator.computeKpis(customers, recon);

  group('LedgerExportService', () {
    test(
      'buildLedgerCsv includes UTF-8 BOM, Telugu names, formula escape, totals & cash settlement',
      () {
        final csv = LedgerExportService.buildLedgerCsv(
          businessName: 'Sunday Collect',
          customers: customers,
          weeks: weeks,
          reconciliation: recon,
        );

        expect(csv.startsWith(CsvEscaper.utf8Bom), isTrue);
        expect(csv, contains('దేవర సత్యవేణి'));
        expect(csv, contains('"\'=HYPERLINK(""bad"")"'));
        expect(csv, contains('"TOTALS"'));
        expect(csv, contains('"WEEKLY CASH SETTLEMENT"'));
        expect(csv, contains('"17600"'));
      },
    );

    test(
      'buildLedgerReportHtml escapes markup and includes KPIs and cash table',
      () {
        final html = LedgerExportService.buildLedgerReportHtml(
          businessName: 'Sunday <Collect>',
          customers: customers,
          weeks: weeks,
          kpis: kpis,
          reconciliation: recon,
        );

        expect(html, contains('Sunday &lt;Collect&gt;'));
        expect(html, contains('దేవర సత్యవేణి'));
        expect(html, contains('₹ 17,600'));
        expect(html, contains('Weekly Cash Settlement'));
      },
    );

    test(
      'buildBackupEnvelopeJson produces valid finroute-tenant-backup v1 JSON',
      () {
        final jsonStr = LedgerExportService.buildBackupEnvelopeJson(
          email: 'operator@finroute.site',
          businessName: 'Sunday Collect',
          clientName: 'Sai Manikanta',
          tables: const {
            'customers': [
              {'id': 'CUST-403', 'name': 'దేవర సత్యవేణి'},
            ],
          },
          rowCounts: const {'customers': 1},
          missingTables: const ['finroute_schema_version'],
          createdAt: DateTime.utc(2026, 12, 8),
        );

        final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
        expect(parsed['format'], 'finroute-tenant-backup');
        expect(parsed['formatVersion'], 1);
        expect(parsed['source'], 'operator-download');
        expect((parsed['rowCounts'] as Map)['customers'], 1);
        expect(parsed['missingTables'], contains('finroute_schema_version'));
      },
    );

    test(
      'buildPureDartPdfBytes produces valid PDF binary with Telugu fonts',
      () async {
        final bytes = await LedgerExportService.buildPureDartPdfBytes(
          businessName: 'Sunday Collect',
          customers: customers,
          weeks: weeks,
          kpis: kpis,
          reconciliation: recon,
        );

        expect(bytes.length, greaterThan(1000));
        expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
      },
    );

    test(
      'excludes archived customers and preserves fractional decimals + village subtotals',
      () {
        const custs = [
          ...customers,
          LedgerCustomer(
            id: 'CUST-999',
            rowId: 'c999',
            name: 'Archived Row',
            villageName: '002',
            disbursed: 50000,
            payments: {'w1': 5000},
            isArchived: true,
          ),
          LedgerCustomer(
            id: 'CUST-405',
            rowId: 'c3',
            name: 'Fractional Payer',
            villageName: '002',
            disbursed: 2000,
            originalAmount: 1500,
            payments: {'w1': 125.50},
          ),
        ];
        final r = LedgerCalculator.computeReconciliation(
          weeks: weeks,
          customers: custs,
          reconMap: const {},
          archive: const [],
          adjustments: const [],
        );

        final csv = LedgerExportService.buildLedgerCsv(
          businessName: 'Sunday Collect',
          customers: custs,
          weeks: weeks,
          reconciliation: r,
        );
        expect(csv, contains('"VILLAGE TOTAL"'));
        expect(csv, contains('"125.5"'));
        expect(csv, isNot(contains('Archived Row')));

        final html = LedgerExportService.buildLedgerReportHtml(
          businessName: 'Sunday Collect',
          customers: custs,
          weeks: weeks,
          kpis: LedgerCalculator.computeKpis(custs, r),
          reconciliation: r,
        );
        expect(html, contains('Village Subtotal — 002 (3)'));
        expect(html, contains('125.50'));
        expect(html, isNot(contains('Archived Row')));
      },
    );
  });
}
