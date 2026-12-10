import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChangeLogService.parseRow', () {
    test(
      'formats payment INSERT with customer name, week label, and INR amount',
      () {
        final item = ChangeLogService.parseRow(
          const {
            'id': 'cl-1',
            'table_name': 'payments',
            'action': 'INSERT',
            'record_id': 'CUST-403:week_1795434859379',
            'new_values': {'amount': 1000},
            'changed_by_email': 'operator@finroute.site',
            'changed_at': '2026-12-07T05:53:00Z',
          },
          customerNames: const {'CUST-403': 'దేవర సత్యవేణి'},
          weekLabels: const {'week_1795434859379': 'Week 2 (23/11/2026)'},
        );

        expect(item.title, 'Payment added');
        expect(item.subject, 'దేవర సత్యవేణి — Week 2 (23/11/2026)');
        expect(item.changes.length, 1);
        expect(item.changes.first.fromValue, '—');
        expect(item.changes.first.toValue, '₹ 1,000');
        expect(item.matchesQuery('సత్యవేణి'), isTrue);
        expect(item.matchesQuery('1,000'), isTrue);
        expect(item.matchesQuery('nonexistent'), isFalse);
      },
    );

    test('formats customer UPDATE diffs while skipping metadata columns', () {
      final item = ChangeLogService.parseRow(
        const {
          'id': 'cl-2',
          'table_name': 'customers',
          'action': 'UPDATE',
          'record_id': 'CUST-403',
          'old_values': {
            'name': 'Ramesh',
            'disbursed': 10000,
            'updated_at': '2026-12-01T00:00:00Z',
          },
          'new_values': {
            'name': 'Ramesh',
            'disbursed': 12600,
            'updated_at': '2026-12-07T00:00:00Z',
          },
          'changed_by_email': 'operator@finroute.site',
          'changed_at': '2026-12-07T06:00:00Z',
        },
      );

      expect(item.title, 'Customer updated');
      expect(item.changes.length, 1);
      expect(item.changes.first.label, 'Payable');
      expect(item.changes.first.fromValue, '₹ 10,000');
      expect(item.changes.first.toValue, '₹ 12,600');
    });

    test(
      'renders Telugu titles, labels, and booleans when isTelugu is true',
      () {
        final item = ChangeLogService.parseRow(
          const {
            'id': 'cl-3',
            'table_name': 'customers',
            'action': 'UPDATE',
            'record_id': 'CUST-403',
            'old_values': {
              'name': 'Ramesh',
              'is_archived': false,
              'disbursed': 8000,
            },
            'new_values': {
              'name': 'Ramesh',
              'is_archived': true,
              'disbursed': 9000,
            },
            'changed_by_email': 'operator@finroute.site',
            'changed_at': '2026-12-07T06:00:00Z',
          },
          isTelugu: true,
        );

        expect(item.title, 'కస్టమర్ సవరించబడింది');
        expect(
          item.changes.map((c) => c.label),
          containsAll(['ఆర్కైవ్ అయింది', 'చెల్లించాల్సినది']),
        );
        final archDiff = item.changes.firstWhere(
          (c) => c.label == 'ఆర్కైవ్ అయింది',
        );
        expect(archDiff.fromValue, 'కాదు');
        expect(archDiff.toValue, 'అవును');
      },
    );
  });
}
