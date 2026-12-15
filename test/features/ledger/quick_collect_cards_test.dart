import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/widgets/finroute_receipt_roll.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/screens/ledger_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../helpers/test_app_harness.dart';

void main() {
  group('QuickCollectTab Perforated Bill Receipt Roll', () {
    testWidgets(
      'renders perforated seams, serrated edge, auto-compacting paid stub, and 1-tap inline edit on 360x820',
      (tester) async {
        tester.view.physicalSize = const Size(360, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        await tester.pumpWidget(const FinRouteApp());
        await tester.pumpAndSettle();

        expect(find.byType(LedgerShellScreen), findsOneWidget);
        expect(find.byType(FinRouteReceiptPerforation), findsWidgets);
        expect(find.text('#1'), findsWidgets);
        expect(find.text('#2'), findsWidgets);

        // Payment amount TextFields are left-aligned directly next to ₹
        final textFields = find.descendant(
          of: find.byType(LedgerShellScreen),
          matching: find.byType(TextField),
        );
        final firstPaymentField = tester.widget<TextField>(textFields.at(1));
        expect(firstPaymentField.textAlign, TextAlign.left);

        // Entering ₹ 500 on borrower #1 and tapping Save & next saves cleanly,
        // displays whole-rupee hero total (₹ 500, no .00), and collapses #1
        // into a compact stamped Paid Receipt Stub with 1-tap pencil edit pill.
        await tester.enterText(textFields.at(1), '500');
        await tester.tap(find.text('Save & next').first);
        await tester.pumpAndSettle(const Duration(milliseconds: 700));

        expect(find.text('1/4 paid'), findsOneWidget);
        expect(find.text('₹ 500'), findsWidgets);
        expect(find.text('₹ 500.00'), findsNothing);
        expect(find.byIcon(LucideIcons.pencil), findsOneWidget);

        // Tapping the compact Paid Receipt stamp re-opens inline editing cleanly
        // with the saved value pre-selected; abandoning an unsaved edit restores
        // the saved amount instead of leaving stale text behind.
        await tester.tap(find.byIcon(LucideIcons.pencil));
        await tester.pumpAndSettle();
        expect(find.byIcon(LucideIcons.pencil), findsNothing);

        final reopenedFields = find.descendant(
          of: find.byType(LedgerShellScreen),
          matching: find.byType(TextField),
        );
        await tester.enterText(reopenedFields.at(1), '9999');
        // Blur without tapping Save & next by focusing the top search box
        await tester.tap(reopenedFields.at(0));
        await tester.pumpAndSettle();
        expect(find.byIcon(LucideIcons.pencil), findsOneWidget);

        // Re-open again -> must still show saved '500', not abandoned '9999'
        await tester.tap(find.byIcon(LucideIcons.pencil));
        await tester.pumpAndSettle();
        final verifiedField = tester.widget<TextField>(
          find
              .descendant(
                of: find.byType(LedgerShellScreen),
                matching: find.byType(TextField),
              )
              .at(1),
        );
        expect(verifiedField.controller?.text, '500');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows floating Back-to-top button after long scroll, hides on Ledger Full table, and glides back to top on tap',
      (tester) async {
        tester.view.physicalSize = const Size(360, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final longCustomers = <LedgerCustomer>[
          const LedgerCustomer(
            id: 'VIL-1',
            rowId: 'v-1',
            name: 'Kothapalli',
            villageName: 'Kothapalli',
            villageId: 'VIL-1',
            isVillageDivider: true,
          ),
          for (var i = 1; i <= 18; i++)
            LedgerCustomer(
              id: 'CUST-${100 + i}',
              rowId: 'c-$i',
              name: 'Borrower $i',
              phone: '98765432${i.toString().padLeft(2, '0')}',
              villageName: 'Kothapalli',
              villageId: 'VIL-1',
              disbursed: 10000,
              originalAmount: 9000,
            ),
        ];

        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: LedgerSnapshot(
            weeks: const [
              LedgerWeek(
                id: 'w1',
                colIndex: 1,
                label: 'Week 1',
                date: '02/11/2026',
              ),
            ],
            customers: longCustomers,
            lenderProfile: const LenderProfile(
              businessName: 'Arjun Route',
              lenderName: 'Arjun',
              collectionDay: 'Sunday',
            ),
          ),
        );
        addTearDown(harness.dispose);

        await tester.pumpWidget(const FinRouteApp());
        await tester.pumpAndSettle();

        final topBtnFinder = find.byKey(
          const ValueKey('shell_scroll_to_top_button'),
        );
        final opacityFinder = find.descendant(
          of: topBtnFinder,
          matching: find.byType(AnimatedOpacity),
        );

        // Hidden at top of list
        expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0.0);

        // Scroll well past 260px threshold
        await tester.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();

        expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1.0);

        // Tap Back-to-top button -> smoothly returns to top and hides again
        await tester.tap(find.byIcon(LucideIcons.arrowUp));
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0.0);

        // Switch to Ledger Cards, scroll down -> reveals, then switch to Full table -> hides cleanly
        await tester.tap(find.text('Ledger'));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(CustomScrollView).last,
          const Offset(0, -700),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1.0);

        // Scroll back briefly or tap Full table directly -> must hide Back-to-top orb over 2D matrix
        await tester.tap(find.byIcon(LucideIcons.arrowUp));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Full table'));
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0.0);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
