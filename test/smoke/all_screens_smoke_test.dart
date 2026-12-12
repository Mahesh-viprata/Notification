import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/features/archive/presentation/screens/archive_screen.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_quick_sheet.dart';
import 'package:finroute_collect/features/history/presentation/screens/change_history_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/close_period_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/periods_screen.dart';
import 'package:finroute_collect/features/tour/presentation/screens/guided_tour_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app_harness.dart';

void main() {
  Future<void> runFullShellSmoke(
    WidgetTester tester, {
    required Size viewport,
    required bool startInTelugu,
  }) async {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final harness = await setupTestAppHarness(
      initialSession: buildSampleSession(),
      seedSnapshot: buildRichLedgerSnapshot(),
      initialPrefs: startInTelugu
          ? {'finroute_preferred_language': 'te'}
          : const {},
    );
    addTearDown(harness.dispose);

    await tester.pumpWidget(const FinRouteApp());
    await tester.pumpAndSettle();

    // 1. Collect tab renders active hero & borrower cards
    expect(find.text('Sunday Collect'), findsOneWidget);
    expect(find.text('దేవర సత్యవేణి'), findsOneWidget);

    // Filter Unpaid this week and switch back
    final unpaidChip = find.text(
      startInTelugu ? 'ఈ వారం చెల్లించనివి' : 'Unpaid this week',
    );
    expect(unpaidChip, findsOneWidget);
    await tester.tap(unpaidChip);
    await tester.pumpAndSettle();
    await tester.tap(unpaidChip);
    await tester.pumpAndSettle();

    // Open & close CustomerQuickSheet from Collect card
    await tester.tap(find.text('దేవర సత్యవేణి').first);
    await tester.pumpAndSettle();
    expect(find.byType(CustomerQuickSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(CustomerQuickSheet))).pop();
    await tester.pumpAndSettle();

    // 2. Switch to Ledger tab -> Cards view + Full table view
    await tester.tap(find.text(startInTelugu ? 'లెడ్జర్' : 'Ledger'));
    await tester.pumpAndSettle();
    expect(
      find.text(startInTelugu ? 'కార్డులు' : 'Cards'),
      findsOneWidget,
    );
    expect(
      find.text(startInTelugu ? 'పూర్తి పట్టిక' : 'Full table'),
      findsOneWidget,
    );

    await tester.tap(find.text(startInTelugu ? 'పూర్తి పట్టిక' : 'Full table'));
    await tester.pumpAndSettle();
    expect(find.text('CUST-101'), findsOneWidget);

    await tester.tap(find.text(startInTelugu ? 'కార్డులు' : 'Cards'));
    await tester.pumpAndSettle();

    // 3. Switch to Cash tab + toggle Cash book summary
    await tester.tap(find.text(startInTelugu ? 'నగదు' : 'Cash'));
    await tester.pumpAndSettle();
    final cashBookToggle = find.text(
      startInTelugu ? 'నగదు పుస్తకం' : 'Cash book',
    );
    await tester.tap(cashBookToggle);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(startInTelugu ? 'వారం' : 'Weekly'),
    );
    await tester.pumpAndSettle();

    // 4. Switch to More tab -> verify Guide & secondary screens
    await tester.tap(find.text(startInTelugu ? 'మరిన్ని' : 'More'));
    await tester.pumpAndSettle();

    final moreScrollable = find.descendant(
      of: find.byKey(const ValueKey('more_tab_list')),
      matching: find.byType(Scrollable),
    );

    // 4a. Guided Tour sheet
    final guideFinder = find.text(startInTelugu ? 'గైడ్' : 'Guide');
    await tester.scrollUntilVisible(
      guideFinder,
      200,
      scrollable: moreScrollable,
    );
    await tester.ensureVisible(guideFinder);
    await tester.pumpAndSettle();
    await tester.tap(guideFinder);
    await tester.pumpAndSettle();
    expect(find.byType(GuidedTourSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(GuidedTourSheet))).pop();
    await tester.pumpAndSettle();

    // Scroll back up to Records section
    final archiveFinder = find.text(
      startInTelugu ? 'ముగిసిన లోన్లు' : 'Loan Archive',
    );
    await tester.scrollUntilVisible(
      archiveFinder,
      -300,
      scrollable: moreScrollable,
    );
    await tester.ensureVisible(archiveFinder);
    await tester.pumpAndSettle();

    // 4b. ArchiveScreen
    await tester.tap(archiveFinder);
    await tester.pumpAndSettle();
    expect(find.byType(ArchiveScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(ArchiveScreen))).pop();
    await tester.pumpAndSettle();

    // 4c. PeriodsScreen (all 3 tabs) + ClosePeriodScreen
    final periodsFinder = find.text(startInTelugu ? 'కాలాలు' : 'Periods');
    await tester.ensureVisible(periodsFinder);
    await tester.pumpAndSettle();
    await tester.tap(periodsFinder);
    await tester.pumpAndSettle();
    expect(find.byType(PeriodsScreen), findsOneWidget);

    await tester.tap(find.text(startInTelugu ? 'నగదు పుస్తకం' : 'Cash book'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(startInTelugu ? 'సవరణలు (1)' : 'Corrections (1)'),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.text(startInTelugu ? 'మూసివేయి' : 'Close period'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ClosePeriodScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(ClosePeriodScreen))).pop();
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.byType(PeriodsScreen))).pop();
    await tester.pumpAndSettle();

    // 4d. ChangeHistoryScreen
    final historyFinder = find.text(
      startInTelugu ? 'మార్పుల చరిత్ర' : 'Change history',
    );
    await tester.ensureVisible(historyFinder);
    await tester.pumpAndSettle();
    await tester.tap(historyFinder);
    await tester.pumpAndSettle();
    expect(find.byType(ChangeHistoryScreen), findsOneWidget);
    expect(find.text('Payment added'), findsOneWidget);
    Navigator.of(tester.element(find.byType(ChangeHistoryScreen))).pop();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'Smoke: compact 360x820 viewport traverses every primary tab, modal sheet & screen in English without errors or overflow',
    (tester) async {
      await runFullShellSmoke(
        tester,
        viewport: const Size(360, 820),
        startInTelugu: false,
      );
    },
  );

  testWidgets(
    'Smoke: compact 360x820 viewport traverses every primary tab & screen in Telugu (తెలుగు) without errors or overflow',
    (tester) async {
      await runFullShellSmoke(
        tester,
        viewport: const Size(360, 820),
        startInTelugu: true,
      );
    },
  );

  testWidgets(
    'Smoke: standard 412x915 viewport traverses every primary tab & screen cleanly',
    (tester) async {
      await runFullShellSmoke(
        tester,
        viewport: const Size(412, 915),
        startInTelugu: false,
      );
    },
  );

  testWidgets(
    'Smoke: Design System Gallery route renders without overflow on 360x820',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final harness = await setupTestAppHarness();
      addTearDown(harness.dispose);

      await tester.pumpWidget(
        const FinRouteApp(initialLocation: AppRoutes.debugGallery),
      );
      await tester.pumpAndSettle();

      expect(find.text('Design system gallery'), findsOneWidget);
      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();
      expect(find.text('మిగిలిన బకాయి'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Smoke: Liquid Glass Light & Dark modes and frosted pickers render cleanly on 360x820',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final harness = await setupTestAppHarness(
        initialSession: buildSampleSession(),
        seedSnapshot: buildRichLedgerSnapshot(),
        initialPrefs: const {
          'finroute_theme_mode': 'light',
          'finroute_ui_style': 'normal',
        },
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      // Switch to More -> Preferences & account and toggle Normal -> Glass & Light -> Dark
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final moreScrollable = find.descendant(
        of: find.byKey(const ValueKey('more_tab_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Change password'),
        220,
        scrollable: moreScrollable,
      );
      await tester.drag(
        find.byKey(const ValueKey('more_tab_list')),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();

      expect(find.text('Classic'), findsOneWidget);
      await tester.tap(find.text('Glass'));
      await tester.pumpAndSettle();
      expect(find.text('Liquid Glass'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(find.text('Midnight Glass'), findsOneWidget);

      // Verify Collect + frosted Status filter sheet + Week picker in Glass Dark
      await tester.tap(find.text('Collect'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('All statuses').first);
      await tester.pumpAndSettle();
      expect(find.text('Filter by status'), findsOneWidget);
      await tester.tap(find.text('Active loans only'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Week').first);
      await tester.pumpAndSettle();
      expect(find.text('Select collection week'), findsOneWidget);
      await tester.tap(find.text('Week 3'));
      await tester.pumpAndSettle();

      // Traverse Ledger & Cash in Glass Dark
      await tester.tap(find.text('Ledger'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cash'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
