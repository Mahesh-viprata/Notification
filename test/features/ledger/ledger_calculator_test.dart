import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LedgerCalculator', () {
    test('computes totalPaid, balanceDue, status, and KPIs accurately', () {
      const weeks = [
        LedgerWeek(id: 'w1', colIndex: 1, label: 'Week 1', date: '01/03/2026'),
        LedgerWeek(id: 'w2', colIndex: 2, label: 'Week 2', date: '08/03/2026'),
      ];
      const customers = [
        LedgerCustomer(
          id: 'VIL-1',
          rowId: 'r-vil-1',
          name: 'Rampuram',
          villageName: 'Rampuram',
          isVillageDivider: true,
        ),
        LedgerCustomer(
          id: 'CUST-101',
          rowId: 'r-101',
          name: 'Ramesh',
          villageName: 'Rampuram',
          disbursed: 12000,
          originalAmount: 10000,
          payments: {'w1': 1000, 'w2': 1500},
          carriedPaid: 500,
        ),
        LedgerCustomer(
          id: 'CUST-102',
          rowId: 'r-102',
          name: 'Sita',
          villageName: 'Rampuram',
          disbursed: 6000,
          originalAmount: 5000,
          payments: {'w1': 3000, 'w2': 3000},
        ),
      ];

      expect(LedgerCalculator.totalPaid(customers[1]), 3000);
      expect(LedgerCalculator.balanceDue(customers[1]), 9000);
      expect(LedgerCalculator.statusOf(customers[1]), 'Active');

      expect(LedgerCalculator.totalPaid(customers[2]), 6000);
      expect(LedgerCalculator.balanceDue(customers[2]), 0);
      expect(LedgerCalculator.statusOf(customers[2]), 'Paid Off');

      final recon = LedgerCalculator.computeReconciliation(
        weeks: weeks,
        customers: customers,
        reconMap: const {
          'w1': WeeklyReconEntry(
            weekId: 'w1',
            prevCash: 10000,
            expenses: 500,
            amountGiven: 2000,
            salaries: 1000,
          ),
          'w2': WeeklyReconEntry(
            weekId: 'w2',
            expenses: 200,
            salaries: 800,
          ),
        },
        archive: const [],
        adjustments: const [],
      );

      // w1: 10000 + (1000+3000) - 500 - 2000 - 1000 = 10500
      expect(recon.computedWeeks[0].collections, 4000);
      expect(recon.computedWeeks[0].netCash, 10500);
      // w2: prev auto carries 10500 + (1500+3000) - 200 - 0 - 800 = 14000
      expect(recon.computedWeeks[1].prevCash, 10500);
      expect(recon.computedWeeks[1].hasCustomPrev, isFalse);
      expect(recon.computedWeeks[1].netCash, 14000);
      expect(recon.rollingCash, 14000);

      final kpis = LedgerCalculator.computeKpis(customers, recon);
      expect(kpis.originalCapital, 15000);
      expect(kpis.totalPayable, 18000);
      expect(kpis.totalCollections, 9000);
      expect(kpis.balanceDue, 9000);
      expect(kpis.netCashInHand, 14000);
      expect(kpis.activeCount, 1);
      expect(kpis.paidOffCount, 1);
    });

    test(
      'applies customer payment adjustments only from renewedAtWeek onward',
      () {
        const weeks = [
          LedgerWeek(
            id: 'w1',
            colIndex: 1,
            label: 'Week 1',
            date: '01/03/2026',
          ),
          LedgerWeek(
            id: 'w2',
            colIndex: 2,
            label: 'Week 2',
            date: '08/03/2026',
          ),
          LedgerWeek(
            id: 'w3',
            colIndex: 3,
            label: 'Week 3',
            date: '15/03/2026',
          ),
        ];
        const customer = LedgerCustomer(
          id: 'CUST-101',
          rowId: 'r-101',
          name: 'Ramesh',
          disbursed: 10000,
          renewedAtWeek: 'w2',
        );
        const adjustments = [
          LedgerAdjustment(
            id: 'a1',
            weekId: 'w1',
            customerId: 'CUST-101',
            kind: 'payment',
            amount: 500,
            reason: 'Old cycle',
          ),
          LedgerAdjustment(
            id: 'a2',
            weekId: 'w2',
            customerId: 'CUST-101',
            kind: 'payment',
            amount: 300,
            reason: 'Correction',
          ),
          LedgerAdjustment(
            id: 'a3',
            weekId: 'w3',
            customerId: 'CUST-101',
            kind: 'payment',
            amount: -100,
            reason: 'Reversal',
          ),
        ];

        expect(
          LedgerCalculator.customerAdjustmentTotal(
            adjustments,
            customer,
            weeks,
          ),
          200,
        );
      },
    );

    test('detects 4-month / 17-week period due accurately', () {
      final weeks16 = List.generate(
        16,
        (i) => LedgerWeek(
          id: 'w${i + 1}',
          colIndex: i + 1,
          label: 'Week ${i + 1}',
          date: '01/01/2026',
        ),
      );

      final notDueYet = LedgerCalculator.computePeriodDue(
        weeks: weeks16,
        periods: const [],
        today: DateTime(2026, 4, 15),
      );
      expect(notDueYet.due, isFalse);

      final dueByDate = LedgerCalculator.computePeriodDue(
        weeks: weeks16,
        periods: const [],
        today: DateTime(2026, 5),
      );
      expect(dueByDate.due, isTrue);

      final weeks17 = [
        ...weeks16,
        const LedgerWeek(
          id: 'w17',
          colIndex: 17,
          label: 'Week 17',
          date: '23/04/2026',
        ),
      ];
      final dueByCount = LedgerCalculator.computePeriodDue(
        weeks: weeks17,
        periods: const [],
        today: DateTime(2026, 4, 24),
      );
      expect(dueByCount.due, isTrue);
    });

    test('generates next sequential CUST-NNN ID starting at CUST-101', () {
      expect(LedgerCalculator.nextCustomerId(const []), 'CUST-101');
      expect(
        LedgerCalculator.nextCustomerId(const [
          LedgerCustomer(id: 'CUST-101', rowId: '1', name: 'A'),
          LedgerCustomer(id: 'CUST-105', rowId: '2', name: 'B'),
        ]),
        'CUST-106',
      );
    });

    test('groups customers into village sections with totals', () {
      const customers = [
        LedgerCustomer(
          id: 'CUST-101',
          rowId: 'r1',
          name: 'Top General',
          disbursed: 5000,
          payments: {'w1': 500},
        ),
        LedgerCustomer(
          id: 'VIL-1',
          rowId: 'v1',
          name: 'Kovvur',
          villageName: 'Kovvur',
          isVillageDivider: true,
        ),
        LedgerCustomer(
          id: 'CUST-102',
          rowId: 'r2',
          name: 'Lakshmi',
          villageName: 'Kovvur',
          disbursed: 10000,
          payments: {'w1': 1000},
        ),
      ];

      final sections = LedgerCalculator.groupByVillage(
        customers: customers,
        selectedWeekId: 'w1',
        generalLabel: 'General',
      );

      expect(sections.length, 2);
      expect(sections[0].name, 'General');
      expect(sections[0].weekCollected, 500);
      expect(sections[1].name, 'Kovvur');
      expect(sections[1].weekCollected, 1000);
      expect(sections[1].balanceDue, 9000);
    });

    test('excludes isArchived rows from KPIs and filterCustomers', () {
      const customers = [
        LedgerCustomer(
          id: 'CUST-101',
          rowId: 'r1',
          name: 'Active One',
          disbursed: 10000,
          originalAmount: 8000,
          payments: {'w1': 2000},
        ),
        LedgerCustomer(
          id: 'CUST-102',
          rowId: 'r2',
          name: 'Archived Ghost',
          disbursed: 5000,
          originalAmount: 4000,
          payments: {'w1': 5000},
          isArchived: true,
        ),
      ];
      final kpis = LedgerCalculator.computeKpis(
        customers,
        const ReconciliationSummary(),
      );
      expect(kpis.totalPayable, 10000);
      expect(kpis.originalCapital, 8000);
      expect(kpis.balanceDue, 8000);
      expect(kpis.activeCount, 1);

      final filtered = LedgerCalculator.filterCustomers(
        customers: customers,
        openWeeks: const [],
        hasClosedPeriods: false,
      );
      expect(filtered.map((c) => c.id), ['CUST-101']);
    });

    test('weekCollections uses exact customer IDs (CUST-1 vs CUST-10)', () {
      const cust1 = LedgerCustomer(
        id: 'CUST-1',
        rowId: 'r1',
        name: 'One',
        disbursed: 5000,
        payments: {'w1': 300},
      );
      const cust10Archive = ArchivedLoan(
        id: 'CUST-10__arch_1',
        originalId: 'CUST-10',
        name: 'Ten',
        payments: {'w1': 9000},
      );
      const cust1Archive = ArchivedLoan(
        id: 'CUST-1__arch_1',
        originalId: 'CUST-1',
        name: 'One Previous',
        payments: {'w1': 500},
      );

      final sumW1 = LedgerCalculator.weekCollections(
        const [cust1],
        'w1',
        const [cust10Archive, cust1Archive],
      );
      expect(sumW1, 800);
    });
  });
}
