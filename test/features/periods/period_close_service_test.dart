import 'dart:convert';

import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PeriodCloseService', () {
    const weeks = [
      LedgerWeek(id: 'w1', colIndex: 1, label: 'Week 1', date: '01/11/2026'),
      LedgerWeek(id: 'w2', colIndex: 2, label: 'Week 2', date: '08/11/2026'),
    ];
    const customers = [
      LedgerCustomer(
        id: 'CUST-101',
        rowId: 'r1',
        name: 'Lakshmi',
        disbursed: 12000,
        originalAmount: 10000,
        payments: {'w1': 2000, 'w2': 1000},
      ),
    ];
    const snapshot = LedgerSnapshot(
      weeks: weeks,
      customers: customers,
      weeklyReconciliation: {
        'w1': WeeklyReconEntry(weekId: 'w1', prevCash: 5000, expenses: 500),
        'w2': WeeklyReconEntry(weekId: 'w2', salaries: 1000),
      },
      periodsSupported: true,
    );

    test(
      'computes period close report figures and archive JSON + SHA-256 cleanly',
      () {
        final recon = LedgerCalculator.computeReconciliation(
          weeks: snapshot.weeks,
          customers: snapshot.customers,
          reconMap: snapshot.weeklyReconciliation,
          archive: snapshot.archive,
          adjustments: snapshot.adjustments,
        );

        final report = PeriodCloseService.buildCloseReport(
          snapshot: snapshot,
          fullReconciliation: recon,
          endWeekId: 'w2',
        );

        expect(report.periodNo, 1);
        expect(report.weekIds, ['w1', 'w2']);
        expect(report.openingCash, 5000);
        expect(report.totalCollections, 3000);
        expect(report.totalExpenses, 500);
        expect(report.totalSalaries, 1000);
        expect(report.closingCash, 6500);
        expect(report.totalOutstanding, 9000);
        expect(report.rows.length, 1);
        expect(report.rows.first.paidInPeriod, 3000);
        expect(report.rows.first.balance, 9000);

        final jsonStr = PeriodCloseService.buildPeriodArchiveJson(
          report: report,
          snapshot: snapshot,
          tenantMeta: const {
            'email': 'op@finroute.site',
            'businessName': 'Test',
          },
        );
        final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
        expect(parsed['format'], 'finroute-period-archive');
        expect(parsed['formatVersion'], 1);
        expect((parsed['period'] as Map)['periodNo'], 1);

        final digest = PeriodCloseService.sha256Hex(jsonStr);
        expect(digest.length, 64);
        expect(digest, PeriodCloseService.sha256Hex(jsonStr));
      },
    );

    test(
      'buildPeriodScopedCustomers includes only active period borrowers and prunes empty village dividers',
      () {
        const divEmpty = LedgerCustomer(
          id: 'VIL-1',
          rowId: 'v1',
          name: 'Empty Village',
          villageName: 'Empty Village',
          isVillageDivider: true,
        );
        const divActive = LedgerCustomer(
          id: 'VIL-2',
          rowId: 'v2',
          name: 'Active Village',
          villageName: 'Active Village',
          isVillageDivider: true,
        );
        const custInPeriod = LedgerCustomer(
          id: 'CUST-101',
          rowId: 'r1',
          name: 'Lakshmi',
          villageName: 'Active Village',
          disbursed: 12000,
          payments: {'w1': 1500, 'w2': 500, 'w3': 1000},
        );
        const custOut = LedgerCustomer(
          id: 'CUST-102',
          rowId: 'r2',
          name: 'Excluded',
          villageName: 'Empty Village',
          disbursed: 5000,
          payments: {'w1': 5000},
        );
        const custArchived = LedgerCustomer(
          id: 'CUST-103',
          rowId: 'r3',
          name: 'Archived',
          villageName: 'Active Village',
          disbursed: 8000,
          isArchived: true,
        );

        final scoped = PeriodCloseService.buildPeriodScopedCustomers(
          const [divEmpty, custOut, divActive, custInPeriod, custArchived],
          const [
            PeriodCustomerRow(
              customer: custInPeriod,
              payable: 12000,
              paidBefore: 2000,
              paidInPeriod: 1000,
              balance: 9000,
            ),
            PeriodCustomerRow(
              customer: custArchived,
              payable: 8000,
              paidBefore: 0,
              paidInPeriod: 0,
              balance: 8000,
            ),
          ],
        );

        expect(scoped.map((c) => c.id), ['VIL-2', 'CUST-101']);
      },
    );
  });
}
