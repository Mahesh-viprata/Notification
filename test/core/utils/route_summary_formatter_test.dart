import 'package:finroute_collect/core/utils/route_summary_formatter.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const week = LedgerWeek(
    id: 'w2',
    colIndex: 1,
    label: 'Week 2',
    date: '14/06/2026',
  );

  const sections = <VillageSection>[
    VillageSection(
      id: 'v1',
      rowId: 'v1',
      name: 'Rampuram',
      isDefault: false,
      customers: [
        LedgerCustomer(
          rowId: 'c1',
          id: 'C001',
          name: 'Ravi Kumar',
          phone: '9876543210',
          disbursed: 10000,
          payments: {'w2': 1000},
        ),
        LedgerCustomer(
          rowId: 'c2',
          id: 'C002',
          name: 'Lakshmi',
          phone: '9876543211',
          disbursed: 5000,
        ),
      ],
      weekCollected: 1000,
      totalPaid: 1000,
      balanceDue: 14000,
    ),
    VillageSection(
      id: 'v2',
      rowId: 'v2',
      name: 'Kothapeta',
      isDefault: false,
      customers: [
        LedgerCustomer(
          rowId: 'c3',
          id: 'C003',
          name: 'Suresh',
          phone: '9876543212',
          disbursed: 8000,
          payments: {'w2': 800},
        ),
      ],
      weekCollected: 800,
      totalPaid: 800,
      balanceDue: 7200,
    ),
  ];

  const kpis = LedgerKpis(
    originalCapital: 20000,
    totalPayable: 23000,
    totalCollections: 1800,
    balanceDue: 21200,
    netCashInHand: 4800,
    activeCount: 3,
  );

  group('RouteSummaryFormatter', () {
    test('formats clean English end-of-day route summary with villages', () {
      final text = RouteSummaryFormatter.buildSummary(
        businessName: 'Sunday Collect',
        activeWeek: week,
        sections: sections,
        kpis: kpis,
        isTelugu: false,
      );

      expect(text, contains('Sunday Collect — Collection Summary'));
      expect(text, contains('Week 2 (14/06/2026)'));
      expect(text, contains('Collected this week: ₹ 1,800'));
      expect(text, contains('Paid: 2 / 3 (1 pending)'));
      expect(text, contains('Rampuram: ₹ 1,000 (1/2 paid)'));
      expect(text, contains('Kothapeta: ₹ 800 (1/1 paid)'));
      expect(text, contains('Balance due: ₹ 21,200'));
      expect(text, contains('Net cash in hand: ₹ 4,800'));
      expect(text, contains('Active loans: 3 | Paid off: 0'));
    });

    test('formats clean Telugu end-of-day route summary with villages', () {
      final text = RouteSummaryFormatter.buildSummary(
        businessName: 'Sunday Collect',
        activeWeek: week,
        sections: sections,
        kpis: kpis,
        isTelugu: true,
      );

      expect(text, contains('Sunday Collect — వసూలు సారాంశం'));
      expect(text, contains('ఈ వారం వసూలు: ₹ 1,800'));
      expect(text, contains('చెల్లించినవారు: 2 / 3 (1 మిగిలాయి)'));
      expect(text, contains('గ్రామాల వారీగా:'));
      expect(text, contains('Rampuram: ₹ 1,000 (1/2)'));
      expect(text, contains('మిగిలిన బాకీ: ₹ 21,200'));
      expect(text, contains('చేతిలో నగదు: ₹ 4,800'));
    });
  });
}
