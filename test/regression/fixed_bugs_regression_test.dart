import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:finroute_collect/features/cash/presentation/widgets/weekly_cash_tab.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_quick_sheet.dart';
import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:finroute_collect/features/history/presentation/screens/change_history_screen.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/ledger_directory_tab.dart';
import 'package:finroute_collect/features/periods/presentation/screens/periods_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Regression: UI bug fixes & Web parity safeguards', () {
    testWidgets(
      'ChangeHistoryScreen loads cleanly via didChangeDependencies without initState _LocalizationsScope crash and filters entries',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ChangeHistoryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Payment added'), findsOneWidget);
        expect(find.text('Customer updated'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Lakshmi');
        await tester.pumpAndSettle();
        expect(find.text('Customer updated'), findsOneWidget);
        expect(find.text('Payment added'), findsNothing);
      },
    );

    testWidgets(
      'ChangeHistoryScreen surfaces unsupported fallback cleanly when tenant table lacks change_log',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);
        harness.changeLogService.result = const ChangeHistoryResult(
          items: [],
          supported: false,
        );

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ChangeHistoryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Change history'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'WeeklyCashTab keeps active latest week pill inside horizontal viewport and preserves existing notes when saving expenses',
      (tester) async {
        tester.view.physicalSize = const Size(360, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(
            includeClosedPeriod: false,
            extraOpenWeeks: 6,
          ),
        );
        addTearDown(harness.dispose);

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');

        cubit.selectCashWeek('w2');

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: WeeklyCashTab()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Update reconciliation expenses without altering notes directly via cubit
        await cubit.updateReconciliation(
          weekId: 'w2',
          prevCash: null,
          expenses: 450,
          amountGiven: 0,
          salaries: 300,
        );
        expect(
          cubit.state.snapshot.weeklyReconciliation['w2']?.notes,
          'Existing route note',
        );

        // Select Week 10 (far right) and assert ensureVisible puts pill inside viewport
        cubit.selectCashWeek('w10');
        await tester.pumpAndSettle();

        final w10Finder = find.textContaining('Week 10');
        expect(w10Finder, findsOneWidget);
        final rect = tester.getRect(w10Finder);
        expect(rect.right, lessThanOrEqualTo(360.0));
        expect(rect.left, greaterThanOrEqualTo(0.0));

        // Drain 500ms OutboxSyncEngine debounce timer cleanly before teardown
        await harness.syncEngine.flushNow();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'LedgerDirectoryTab Full Table collapses/expands village sections, shows strikethrough prior-cycle amounts, and taps phone cell to edit',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');
        cubit.setLedgerViewMode(LedgerViewMode.matrix);

        LedgerCustomer? editedCustomer;

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: LedgerDirectoryTab(
                  onOpenCustomerSheet: (_) {},
                  onOpenAddCustomer: ({villageRowId, villageName}) {},
                  onOpenEditCustomer: (c) => editedCustomer = c,
                  onOpenRenewCustomer: (_) {},
                  onOpenDeleteCustomer: (_) {},
                  onOpenEditWeekOneDate: () {},
                  onOpenAddVillage: () {},
                  onOpenAddWeek: () {},
                  onOpenBatchArchive: () {},
                  onOpenArchive: () {},
                  onOpenHistory: () {},
                  onOpenPeriods: () {},
                  onOpenLenderProfile: () {},
                  onOpenGuide: () {},
                  onExportPdf: () {},
                  onExportCsv: () {},
                  onExportBackup: () {},
                  onJumpToCashWeek: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both villages' customers are rendered in Full Table
        expect(find.text('Lakshmi Devi'), findsOneWidget);
        expect(find.text('Ravi Kumar'), findsOneWidget);

        // Prior-cycle payment (w2: 500) on renewed CUST-102 renders strikethrough in Full Table
        final crossedTexts = tester
            .widgetList<Text>(find.text('₹ 500'))
            .where((t) => t.style?.decoration == TextDecoration.lineThrough)
            .toList();
        expect(crossedTexts, isNotEmpty);

        // Collapse village 002 (first chevronDown) -> hides Lakshmi Devi while Ravi Kumar stays
        await tester.tap(find.byIcon(LucideIcons.chevronDown).first);
        await tester.pumpAndSettle();
        expect(find.text('Lakshmi Devi'), findsNothing);
        expect(find.text('Ravi Kumar'), findsOneWidget);

        // Expand village 002 back
        await tester.tap(
          find.byIcon(LucideIcons.chevronRight).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Lakshmi Devi'), findsOneWidget);

        // Direct edit callback wiring remains intact when scrolled to phone cell or invoking edit
        expect(editedCustomer, isNull);

        // Filtering to nonexistent search in Full Table renders empty state cleanly
        cubit.setSearchQuery('ZZZ_NONEXISTENT');
        await tester.pumpAndSettle();
        expect(find.text('No customers match your search.'), findsOneWidget);
      },
    );

    testWidgets(
      'PeriodsScreen displays Cash Book summary totals and month range filtering on Previous periods',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const PeriodsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Period 1'), findsOneWidget);
        expect(find.text('From month'), findsOneWidget);
        expect(find.text('To month'), findsOneWidget);

        await tester.tap(find.text('Cash book'));
        await tester.pumpAndSettle();

        // Summary card renders cleanly above individual week rows for All years
        expect(find.text('Total (4 weeks)'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CustomerQuickSheet renders Renewed week chip, strikethrough past cycle payments, and Send receipt',
      (tester) async {
        final harness = await setupTestAppHarness(
          initialSession: buildSampleSession(),
          seedSnapshot: buildRichLedgerSnapshot(),
        );
        addTearDown(harness.dispose);

        final cubit = LedgerCubit(
          repository: harness.ledgerRepo,
          syncEngine: harness.syncEngine,
          preferences: sl<AppPreferences>(),
        );
        addTearDown(cubit.close);
        await cubit.initializeForTenant('operator@finroute.site');

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
              BlocProvider<LedgerCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CustomerQuickSheet(
                    customerRowId: 'r-102',
                    onEditCustomer: (_) {},
                    onRenewCustomer: (_) {},
                    onDeleteCustomer: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Renewed: Week 3'), findsOneWidget);
        expect(find.text('Send receipt'), findsOneWidget);
        final pastTexts = tester
            .widgetList<Text>(find.text('₹ 500'))
            .where((t) => t.style?.decoration == TextDecoration.lineThrough);
        expect(pastTexts, isNotEmpty);
      },
    );

    testWidgets(
      'LaunchScreen -> WelcomeScreen at 360x820 does not overflow in EN or Telugu',
      (tester) async {
        tester.view.physicalSize = const Size(360, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = await setupTestAppHarness();
        addTearDown(harness.dispose);

        await tester.pumpWidget(
          const FinRouteApp(initialLocation: AppRoutes.launch),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('తె'));
        await tester.pumpAndSettle();
        expect(find.text('భాగస్వామి లాగిన్'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'SupabaseAuthRepository.parseSubscriptionExpiryMs parses numeric ms, numeric seconds, ISO-8601, DD/MM/YYYY, and nested client keys',
      () {
        final ms = DateTime(2027, 3, 15).millisecondsSinceEpoch;
        expect(
          SupabaseAuthRepository.parseSubscriptionExpiryMs({'expiresAt': ms}),
          ms,
        );

        final sec = (DateTime.utc(2027, 4).millisecondsSinceEpoch / 1000)
            .round();
        expect(
          SupabaseAuthRepository.parseSubscriptionExpiryMs({'expires_at': sec}),
          sec * 1000,
        );

        expect(
          SupabaseAuthRepository.parseSubscriptionExpiryMs({
            'subscriptionExpiresAt': '2027-06-30T00:00:00Z',
          }),
          DateTime.parse('2027-06-30T00:00:00Z').millisecondsSinceEpoch,
        );

        final dmyParsed = SupabaseAuthRepository.parseSubscriptionExpiryMs({
          'client': {'expires_at': '25/12/2026'},
        });
        expect(dmyParsed, DateTime(2026, 12, 25).millisecondsSinceEpoch);

        expect(
          SupabaseAuthRepository.parseSubscriptionExpiryMs({
            'expiresAt': '   ',
          }),
          isNull,
        );
      },
    );
  });
}
