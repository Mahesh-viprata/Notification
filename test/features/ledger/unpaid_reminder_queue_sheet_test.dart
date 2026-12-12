import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const week2 = LedgerWeek(
    id: 'w2',
    colIndex: 1,
    label: 'Week 2',
    date: '14/06/2026',
  );
  const week1 = LedgerWeek(
    id: 'w1',
    colIndex: 0,
    label: 'Week 1',
    date: '07/06/2026',
  );

  const unpaid = <LedgerCustomer>[
    LedgerCustomer(
      rowId: 'c1',
      id: 'C001',
      name: 'Ravi Kumar',
      phone: '9876543210',
      disbursed: 5000,
      payments: {'w1': 500},
    ),
    LedgerCustomer(
      rowId: 'c2',
      id: 'C002',
      name: 'Lakshmi Devi',
      phone: '9876543211',
      disbursed: 3000,
    ),
  ];

  Widget buildApp({Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      theme: AppTheme.light(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: UnpaidReminderQueueSheet(
            unpaidCustomers: unpaid,
            activeWeek: week2,
            previousWeek: week1,
          ),
        ),
      ),
    );
  }

  group('UnpaidReminderQueueSheet', () {
    testWidgets('steps through unpaid borrowers and completes cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('1 of 2 unpaid'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('₹ 4,500'), findsOneWidget);
      expect(find.text('₹ 500'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('2 of 2 unpaid'), findsOneWidget);
      expect(find.text('Lakshmi Devi'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('All caught up'), findsOneWidget);
    });

    testWidgets('renders localized Telugu copy cleanly', (tester) async {
      await tester.pumpWidget(buildApp(locale: const Locale('te')));
      await tester.pumpAndSettle();

      expect(find.text('1 / 2 మిగిలినవారు'), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('దాటవేయి'), findsOneWidget);
    });
  });
}
