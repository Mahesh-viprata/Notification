import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/upi_qr_sheet.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('UpiPaymentUri', () {
    test('validates standard Indian UPI VPAs', () {
      expect(UpiPaymentUri.isValidUpiId('mahesh@okaxis'), isTrue);
      expect(UpiPaymentUri.isValidUpiId('sunday.collect_01@ybl'), isTrue);
      expect(UpiPaymentUri.isValidUpiId(''), isFalse);
      expect(UpiPaymentUri.isValidUpiId('not-a-vpa'), isFalse);
      expect(UpiPaymentUri.isValidUpiId('has space@upi'), isFalse);
      expect(UpiPaymentUri.isValidUpiId('@upi'), isFalse);
    });

    test(
      'builds spec-compliant upi://pay URI with clean amount formatting',
      () {
        final wholeUri = UpiPaymentUri.build(
          upiId: 'mahesh@okaxis',
          payeeName: 'Sunday Collect',
          amount: 500,
          transactionNote: 'Ravi (C001) - Week 3',
        );
        expect(wholeUri.scheme, 'upi');
        expect(wholeUri.host, 'pay');
        expect(wholeUri.queryParameters['pa'], 'mahesh@okaxis');
        expect(wholeUri.queryParameters['pn'], 'Sunday Collect');
        expect(wholeUri.queryParameters['am'], '500');
        expect(wholeUri.queryParameters['cu'], 'INR');
        expect(wholeUri.queryParameters['tn'], 'Ravi (C001) - Week 3');

        final decimalUri = UpiPaymentUri.build(
          upiId: 'mahesh@okaxis',
          payeeName: '',
          amount: 250.5,
        );
        expect(decimalUri.queryParameters['pn'], 'FinRoute Collect');
        expect(decimalUri.queryParameters['am'], '250.50');

        final openAmtUri = UpiPaymentUri.build(
          upiId: 'mahesh@okaxis',
          payeeName: 'Sunday Collect',
          amount: 0,
        );
        expect(openAmtUri.queryParameters.containsKey('am'), isFalse);
      },
    );
  });

  group('UpiQrSheet widget', () {
    const customer = LedgerCustomer(
      rowId: 'c1',
      id: 'C001',
      name: 'Ravi Kumar',
      phone: '9876543210',
      disbursed: 5000,
    );

    testWidgets(
      'prompts for UPI ID once, persists it, then shows scannable QR code',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = AppPreferences(await SharedPreferences.getInstance());

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(const Locale('en')),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: UpiQrSheet(
                  accountEmail: 'operator@example.com',
                  businessName: 'Sunday Collect',
                  customer: customer,
                  initialAmount: 500,
                  activeWeekLabel: 'Week 3',
                  preferences: prefs,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially shows UPI ID setup form.
        expect(find.text('Save & show QR'), findsOneWidget);
        expect(find.byType(QrImageView), findsNothing);

        // Invalid UPI ID shows validation error.
        await tester.enterText(find.byType(TextFormField), 'invalid-upi');
        await tester.tap(find.text('Save & show QR'));
        await tester.pumpAndSettle();
        expect(find.textContaining('valid UPI ID'), findsOneWidget);

        // Valid UPI ID saves and renders live QR pad.
        await tester.enterText(find.byType(TextFormField), 'sunday@okaxis');
        await tester.tap(find.text('Save & show QR'));
        await tester.pumpAndSettle();

        expect(prefs.getOperatorUpiId('operator@example.com'), 'sunday@okaxis');
        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.text('Sunday Collect'), findsOneWidget);
        expect(find.text('sunday@okaxis'), findsOneWidget);
        expect(find.text('₹ 500'), findsOneWidget);
        expect(find.text('Open UPI app'), findsOneWidget);
      },
    );
  });
}
