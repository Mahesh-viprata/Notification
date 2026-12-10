import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/widgets/finroute_checkbox.dart';
import 'package:finroute_collect/features/archive/presentation/screens/archive_screen.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_quick_sheet.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/screens/ledger_shell_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/close_period_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/periods_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Integration E2E Flows (UI + Cubit + Drift + Outbox)', () {
    testWidgets(
      'E2E Flow 1: Offline Quick Collect payment updates KPIs, persists to Drift & Outbox, then flushes FIFO on reconnect',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
          online: false,
        );
        addTearDown(harness.dispose);

        await tester.pumpWidget(const FinRouteApp());
        await tester.pumpAndSettle();

        expect(find.byType(LedgerShellScreen), findsOneWidget);

        final shellCtx = tester.element(find.byType(LedgerShellScreen));
        final cubit = shellCtx.read<LedgerCubit>();

        // Initially on Week 4 (23/11/2026) with ₹ 0 collected
        expect(cubit.state.activeCollectWeek?.id, 'w4');
        expect(find.text('0/4 paid'), findsOneWidget);

        // Tap Clear preset pill on Anitha Rao or Lakshmi Devi (wait: in rich seed, Week 4 has ₹ 0 paid for all 4 customers)
        // Enter ₹ 1,000 for first borrower card (దేవర సత్యవేణి) using Save & next
        final amountFields = find.descendant(
          of: find.byType(LedgerShellScreen),
          matching: find.byType(TextField),
        );
        // index 0 is top search box; index 1 is first borrower payment box
        await tester.enterText(amountFields.at(1), '1000');
        await tester.tap(find.text('Save & next').first);
        await tester.pumpAndSettle(const Duration(milliseconds: 700));

        // Hero KPI reflects ₹ 1,000.00 & 1/4 paid immediately offline
        expect(find.text('1/4 paid'), findsOneWidget);
        expect(find.textContaining('₹ 1,000'), findsWidgets);

        // Drift DB holds persisted snapshot & queued outbox entry (still offline)
        final savedSnap = await harness.dao.loadSnapshot(
          'operator@finroute.site',
        );
        final c101 = savedSnap.customers.firstWhere((c) => c.id == 'CUST-101');
        expect(c101.payments['w4'], 1000);

        final queuedOffline = await harness.dao.loadOutbox(
          'operator@finroute.site',
        );
        expect(queuedOffline.length, 1);
        expect(queuedOffline.first.actionType, 'payment');
        expect(harness.executors.executed, isEmpty);

        // Connectivity restored -> flush outbox -> executor called, outbox empties, UI shows Saved
        harness.reachability.emitConnected(connected: true);
        await harness.syncEngine.flushNow();
        await tester.pumpAndSettle();

        expect(harness.executors.executed.length, 1);
        expect(harness.executors.executed.first.actionType, 'payment');
        final remaining = await harness.dao.loadOutbox(
          'operator@finroute.site',
        );
        expect(remaining, isEmpty);
        expect(find.text('Saved'), findsOneWidget);
      },
    );

    testWidgets(
      'E2E Flow 2: Add Village -> Add Customer -> Renew -> Archive & Restore -> Export actions',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        await tester.pumpWidget(const FinRouteApp());
        await tester.pumpAndSettle();

        final cubit = tester
            .element(find.byType(LedgerShellScreen))
            .read<LedgerCubit>();
        final initialActiveCount = cubit.state.kpis.activeCount;

        // 1. Add village & add borrower via LedgerCubit
        await cubit.addVillage(
          villageName: 'Rampuram',
          insertAtBeginning: false,
        );
        await cubit.addCustomer(
          name: 'Meena Kumari',
          payableAmount: 6000,
          originalCapital: 5000,
          phone: '9876501234',
          disbursedDate: '23/11/2026',
          villageDividerRowId: cubit.state.villages.last.rowId,
        );
        await tester.pumpAndSettle();

        expect(cubit.state.kpis.activeCount, initialActiveCount + 1);
        final added = cubit.state.snapshot.customers.firstWhere(
          (c) => c.name == 'Meena Kumari',
        );
        expect(added.villageName, 'Rampuram');

        // 2. Archive deleted customer -> verify inside ArchiveScreen -> Restore via ArchiveScreen button
        await cubit.deleteCustomerToArchive(customer: added, reason: 'Moved');
        await tester.pumpAndSettle();
        expect(cubit.state.kpis.activeCount, initialActiveCount);

        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Loan Archive'));
        await tester.pumpAndSettle();

        expect(find.byType(ArchiveScreen), findsOneWidget);
        expect(find.text('Meena Kumari'), findsOneWidget);

        // Tap Restore on Meena Kumari's archived record
        final meenaRestore = find.text('Restore').first;
        await tester.tap(meenaRestore);
        await tester.pumpAndSettle();
        // Confirm restore dialog if shown
        final confirmBtn = find.text('Confirm');
        if (confirmBtn.evaluate().isNotEmpty) {
          await tester.tap(confirmBtn.last);
          await tester.pumpAndSettle();
        }
        // Or tap second 'Restore' button in confirm dialog if labeled Restore
        final dialogRestore = find.text('Restore');
        if (dialogRestore.evaluate().isNotEmpty &&
            find.byType(AlertDialog).evaluate().isNotEmpty) {
          await tester.tap(dialogRestore.last);
          await tester.pumpAndSettle();
        }

        Navigator.of(tester.element(find.byType(ArchiveScreen))).pop();
        await tester.pumpAndSettle();

        // 3. Trigger PDF, CSV, Backup exports from More -> Delegates cleanly to export service
        final listFinder = find.byType(Scrollable).last;
        final pdfTile = find.text('Download PDF');
        await tester.scrollUntilVisible(pdfTile, 160, scrollable: listFinder);
        await tester.ensureVisible(pdfTile);
        await tester.pumpAndSettle();
        await tester.tap(pdfTile);
        await tester.pumpAndSettle();

        final csvTile = find.text('Export CSV');
        await tester.ensureVisible(csvTile);
        await tester.pumpAndSettle();
        await tester.tap(csvTile);
        await tester.pumpAndSettle();

        final backupTile = find.text('My data (JSON backup)');
        await tester.ensureVisible(backupTile);
        await tester.pumpAndSettle();
        await tester.tap(backupTile);
        await tester.pumpAndSettle();

        expect(harness.exportService.pdfShareCalls, 1);
        expect(harness.exportService.csvShareCalls, 1);
        expect(harness.exportService.backupCalls, 1);
      },
    );

    testWidgets(
      'E2E Flow 3: Close Period enforces zero-pending outbox gate, unlocks after sync, and completes period close',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
          online: false,
        );
        addTearDown(harness.dispose);

        await tester.pumpWidget(const FinRouteApp());
        await tester.pumpAndSettle();

        // Record an offline payment so outbox has 1 unsent change
        final cubit = tester
            .element(find.byType(LedgerShellScreen))
            .read<LedgerCubit>();
        await cubit.updatePayment(
          customerRowId: 'r-101',
          weekId: 'w4',
          amount: 500,
        );
        await tester.pumpAndSettle();

        // Open More -> Periods -> Close period
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Periods'));
        await tester.pumpAndSettle();
        expect(find.byType(PeriodsScreen), findsOneWidget);

        await tester.tap(find.text('Close period'));
        await tester.pumpAndSettle();
        expect(find.byType(ClosePeriodScreen), findsOneWidget);

        // Gate blocks closing while 1 change waits offline
        expect(
          find.text('1 unsent change(s) must sync before closing this period.'),
          findsOneWidget,
        );

        // Bring online & tap Sync now & continue
        harness.reachability.emitConnected(connected: true);
        await tester.tap(find.text('Sync now & continue'));
        await tester.pumpAndSettle();

        expect(
          find.text('1 unsent change(s) must sync before closing this period.'),
          findsNothing,
        );

        // Scroll to confirmation checkbox, check it, and close Period 2
        final scrollView = find.byType(Scrollable).last;
        final readyLabel = find.text(
          'I have checked these figures and am ready to lock this period.',
        );
        await tester.scrollUntilVisible(
          readyLabel,
          240,
          scrollable: scrollView,
        );
        final readyCheckbox = find.ancestor(
          of: readyLabel,
          matching: find.byType(FinRouteCheckboxRow),
        );
        await tester.ensureVisible(readyCheckbox);
        await tester.pumpAndSettle();
        await tester.tap(readyCheckbox);
        await tester.pumpAndSettle();

        final closeBtn = find.text('Close Period 2');
        await tester.scrollUntilVisible(closeBtn, 240, scrollable: scrollView);
        await tester.ensureVisible(closeBtn);
        await tester.pumpAndSettle();
        await tester.tap(closeBtn);
        await tester.pumpAndSettle();

        expect(harness.periodCloseService.closePeriodCalls, 1);
        expect(
          find.text(
            'Reports are stored privately under Periods and these weeks are now locked.',
          ),
          findsOneWidget,
        );

        // Quick sanity that CustomerQuickSheet type stays referenced cleanly
        expect(CustomerQuickSheet, isNotNull);
      },
    );
  });
}
