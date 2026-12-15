import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/security/app_lock_cubit.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:finroute_collect/core/utils/route_summary_formatter.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:finroute_collect/features/auth/presentation/widgets/change_password_sheet.dart';
import 'package:finroute_collect/features/cash/presentation/widgets/weekly_cash_tab.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_form_sheets.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/customer_quick_sheet.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/ledger_directory_tab.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/quick_collect_tab.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/route_management_sheets.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/sync_status_bar.dart';
import 'package:finroute_collect/features/tour/presentation/screens/guided_tour_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mobile-native 4-tab operator shell (`Collect`, `Ledger`, `Cash`, `More`)
/// featuring a clean logo-only AppBar, live sync status pill & outbox drawer,
/// 4-month period reminder banner, and all interactive route workflows.
class LedgerShellScreen extends StatefulWidget {
  const LedgerShellScreen({super.key});

  @override
  State<LedgerShellScreen> createState() => _LedgerShellScreenState();
}

class _LedgerShellScreenState extends State<LedgerShellScreen> {
  int _selectedIndex = 0;
  final Set<int> _mountedTabs = <int>{0};
  final List<ScrollController> _tabScrollControllers =
      List<ScrollController>.generate(
        4,
        (_) => ScrollController(),
      );
  DateTime? _lastBackPressAt;
  bool _forcedPromptShown = false;
  String? _busyExportKey;
  String? _dismissedPlanDateOverride;

  @override
  void dispose() {
    for (final ctrl in _tabScrollControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _scrollTabToTop(int index) {
    if (index < 0 || index >= _tabScrollControllers.length) return;
    final ctrl = _tabScrollControllers[index];
    if (!ctrl.hasClients || ctrl.positions.length != 1 || ctrl.offset <= 4) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      ctrl.jumpTo(0);
    } else {
      unawaited(
        ctrl.animateTo(
          0,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _selectTab(int index) {
    if (_selectedIndex == index && _mountedTabs.contains(index)) {
      _scrollTabToTop(index);
      return;
    }
    setState(() {
      _mountedTabs.add(index);
      _selectedIndex = index;
    });
  }

  void _handleBackNavigation() {
    if (_selectedIndex != 0) {
      unawaited(HapticFeedback.selectionClick());
      _selectTab(0);
      return;
    }
    final now = DateTime.now();
    if (_lastBackPressAt != null &&
        now.difference(_lastBackPressAt!) < const Duration(seconds: 2)) {
      unawaited(SystemNavigator.pop());
      return;
    }
    _lastBackPressAt = now;
    final isTelugu = context.isTelugu;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            isTelugu
                ? 'నిష్క్రమించడానికి మరోసారి బ్యాక్ నొక్కండి'
                : 'Press back again to exit',
          ),
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeShowForcedPasswordChange();
  }

  void _maybeShowForcedPasswordChange() {
    final authState = context.read<AuthBloc>().state;
    if (authState.status == AuthStatus.passwordChangeRequired &&
        authState.session != null &&
        !_forcedPromptShown) {
      _forcedPromptShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          ChangePasswordSheet.show(
            context,
            session: authState.session!,
            forced: true,
          ),
        );
      });
    }
  }

  void _openCustomerQuickSheet(LedgerCustomer customer) {
    unawaited(
      CustomerQuickSheet.show(
        context,
        customer: customer,
        onEditCustomer: (c) => unawaited(
          AddEditCustomerSheet.showEdit(context, customer: c),
        ),
        onRenewCustomer: (c) => unawaited(
          RenewLoanSheet.show(context, customer: c),
        ),
        onDeleteCustomer: (c) => unawaited(
          DeleteCustomerSheet.show(context, customer: c),
        ),
      ),
    );
  }

  void _openAddCustomer({String? villageRowId, String? villageName}) {
    unawaited(
      AddEditCustomerSheet.showAdd(
        context,
        initialVillageRowId: villageRowId,
        initialVillageName: villageName,
      ),
    );
  }

  Future<void> _confirmDeleteLatestWeek(LedgerState ledgerState) async {
    final weeks = ledgerState.snapshot.weeks;
    if (weeks.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'చివరి వారాన్ని తొలగించలేము.'
                : 'Cannot delete the last remaining week.',
          ),
        ),
      );
      return;
    }

    final latest = weeks.last;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.l10n.actionDeleteWeek,
      message: context.isTelugu
          ? '"${latest.label}" (${latest.date}) ను తొలగించాలా?'
          : 'Delete "${latest.label}" (${latest.date}) from your tracker?',
      confirmLabel: context.l10n.actionDelete,
      isDestructive: true,
    );
    if (confirmed && mounted) {
      await context.read<LedgerCubit>().deleteLatestWeek();
    }
  }

  Future<void> _runExport(
    String key,
    Future<void> Function() task, {
    String? successMessage,
  }) async {
    if (_busyExportKey != null) return;
    setState(() => _busyExportKey = key);
    try {
      await task();
      if (mounted && successMessage != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(successMessage),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.isTelugu
                    ? 'ఎగుమతి విఫలమైంది: $error'
                    : 'Export failed: $error',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _busyExportKey = null);
    }
  }

  Future<void> _openRenewWhatsApp({
    required String businessName,
    required String email,
    required String expiryLabel,
  }) async {
    final msg =
        'Hello FinRoute Support, I would like to renew the FinRoute Collect plan for $businessName ($email, ends $expiryLabel).';
    await launchUrl(
      Uri.https('wa.me', '/918978388567', {'text': msg}),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _confirmSignOut() async {
    final l10n = context.l10n;
    final pendingCount = context.read<SyncCubit>().state.pendingCount;
    final hasUnsent = pendingCount > 0;

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: hasUnsent ? l10n.signOutUnsentTitle : l10n.navLogout,
      message: hasUnsent
          ? l10n.signOutUnsentMessage(pendingCount)
          : (context.isTelugu
                ? 'మీరు ఖాతా నుండి లాగౌట్ అవ్వాలనుకుంటున్నారా?'
                : 'Sign out of this device? You can sign back in anytime.'),
      confirmLabel: l10n.navLogout,
      isDestructive: true,
    );
    if (confirmed && mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MultiBlocListener(
      listeners: [
        BlocListener<LedgerCubit, LedgerState>(
          listenWhen: (prev, curr) =>
              curr.toastNonce != prev.toastNonce && curr.toastMessage != null,
          listener: (context, state) {
            final msg = state.toastMessage;
            if (msg == null || msg.isEmpty) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(msg),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
          },
        ),
        BlocListener<LedgerCubit, LedgerState>(
          listenWhen: (prev, curr) =>
              curr.sessionAuthFailed && !prev.sessionAuthFailed,
          listener: (context, state) {
            context.read<AuthBloc>().add(
              AuthSessionRevoked(
                state.errorMessage ??
                    (context.isTelugu
                        ? 'మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి.'
                        : 'Your session expired. Please sign in again.'),
              ),
            );
          },
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final session = authState.session;

          return BlocBuilder<LedgerCubit, LedgerState>(
            buildWhen: (prev, curr) =>
                prev.snapshot.lenderProfile.businessName !=
                    curr.snapshot.lenderProfile.businessName ||
                prev.isRefreshing != curr.isRefreshing ||
                prev.shouldShowPeriodReminder !=
                    curr.shouldShowPeriodReminder ||
                prev.periodDue != curr.periodDue,
            builder: (context, ledgerState) {
              final profileBusiness = ledgerState
                  .snapshot
                  .lenderProfile
                  .businessName
                  .trim();
              final businessName = profileBusiness.isNotEmpty
                  ? profileBusiness
                  : (session?.displayBusinessName ?? l10n.appTitle);

              final p = context.palette;

              final tabStage = _AnimatedTabStage(
                index: _selectedIndex,
                children: [
                  RepaintBoundary(
                    child: QuickCollectTab(
                      businessName: businessName,
                      scrollController: _tabScrollControllers[0],
                      onOpenCustomerSheet: _openCustomerQuickSheet,
                      onOpenAddCustomer: _openAddCustomer,
                      onOpenAddWeek: () =>
                          unawaited(AddWeekSheet.show(context)),
                      onOpenRenewCustomer: (c) => unawaited(
                        RenewLoanSheet.show(context, customer: c),
                      ),
                    ),
                  ),
                  if (_mountedTabs.contains(1))
                    RepaintBoundary(
                      child: LedgerDirectoryTab(
                        scrollController: _tabScrollControllers[1],
                        onOpenCustomerSheet: _openCustomerQuickSheet,
                        onOpenAddCustomer: _openAddCustomer,
                        onOpenEditCustomer: (c) => unawaited(
                          AddEditCustomerSheet.showEdit(
                            context,
                            customer: c,
                          ),
                        ),
                        onOpenRenewCustomer: (c) => unawaited(
                          RenewLoanSheet.show(context, customer: c),
                        ),
                        onOpenDeleteCustomer: (c) => unawaited(
                          DeleteCustomerSheet.show(context, customer: c),
                        ),
                        onOpenEditWeekOneDate: () =>
                            unawaited(EditWeekOneDateSheet.show(context)),
                        onOpenAddVillage: () =>
                            unawaited(AddVillageSheet.show(context)),
                        onOpenAddWeek: () =>
                            unawaited(AddWeekSheet.show(context)),
                        onOpenBatchArchive: () => unawaited(
                          BatchArchiveRenewSheet.show(context),
                        ),
                        onOpenArchive: () =>
                            unawaited(context.push(AppRoutes.archive)),
                        onOpenHistory: () =>
                            unawaited(context.push(AppRoutes.history)),
                        onOpenPeriods: () =>
                            unawaited(context.push(AppRoutes.periods)),
                        onOpenLenderProfile: () => unawaited(
                          LenderProfileSheet.show(
                            context,
                            accountEmail: session?.email ?? '',
                            subscriptionExpiresAtMs:
                                session?.subscriptionExpiresAtMs,
                          ),
                        ),
                        onOpenGuide: () => unawaited(
                          GuidedTourSheet.show(
                            context,
                            accountEmail: session?.email ?? '',
                          ),
                        ),
                        busyExportKey: _busyExportKey,
                        onExportPdf: () {
                          final s = context.read<LedgerCubit>().state;
                          unawaited(
                            _runExport(
                              'pdf',
                              () => sl<LedgerExportService>().sharePdfReport(
                                businessName: businessName,
                                customers: s.openPeriodExportCustomers,
                                weeks: s.openWeeks,
                                kpis: s.kpis,
                                reconciliation: s.openReconciliation,
                              ),
                            ),
                          );
                        },
                        onExportCsv: () {
                          final s = context.read<LedgerCubit>().state;
                          unawaited(
                            _runExport(
                              'csv',
                              () => sl<LedgerExportService>().shareCsvExport(
                                businessName: businessName,
                                customers: s.openPeriodExportCustomers,
                                weeks: s.openWeeks,
                                reconciliation: s.openReconciliation,
                              ),
                            ),
                          );
                        },
                        onExportBackup: () => unawaited(
                          _runExport(
                            'backup',
                            () => sl<LedgerExportService>()
                                .exportAndShareFullBackup(
                                  email: session?.email ?? '',
                                  businessName: businessName,
                                  clientName: session?.clientName ?? '',
                                ),
                          ),
                        ),
                        onJumpToCashWeek: (weekId) {
                          context.read<LedgerCubit>().selectCashWeek(weekId);
                          _selectTab(2);
                        },
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  if (_mountedTabs.contains(2))
                    RepaintBoundary(
                      child: WeeklyCashTab(
                        scrollController: _tabScrollControllers[2],
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  if (_mountedTabs.contains(3))
                    RepaintBoundary(
                      child: _MoreTab(
                        scrollController: _tabScrollControllers[3],
                        session: session,
                        businessName: businessName,
                        onOpenLenderProfile: () => unawaited(
                          LenderProfileSheet.show(
                            context,
                            accountEmail: session?.email ?? '',
                            subscriptionExpiresAtMs:
                                session?.subscriptionExpiresAtMs,
                          ),
                        ),
                        onOpenAddCustomer: _openAddCustomer,
                        onOpenAddVillage: () =>
                            unawaited(AddVillageSheet.show(context)),
                        onOpenAddWeek: () =>
                            unawaited(AddWeekSheet.show(context)),
                        onDeleteLatestWeek: () => unawaited(
                          _confirmDeleteLatestWeek(
                            context.read<LedgerCubit>().state,
                          ),
                        ),
                        onOpenEditWeekOneDate: () =>
                            unawaited(EditWeekOneDateSheet.show(context)),
                        onOpenBatchArchive: () => unawaited(
                          BatchArchiveRenewSheet.show(context),
                        ),
                        busyExportKey: _busyExportKey,
                        onExportPdf: () {
                          final s = context.read<LedgerCubit>().state;
                          unawaited(
                            _runExport(
                              'pdf',
                              () => sl<LedgerExportService>().sharePdfReport(
                                businessName: businessName,
                                customers: s.openPeriodExportCustomers,
                                weeks: s.openWeeks,
                                kpis: s.kpis,
                                reconciliation: s.openReconciliation,
                              ),
                            ),
                          );
                        },
                        onExportCsv: () {
                          final s = context.read<LedgerCubit>().state;
                          unawaited(
                            _runExport(
                              'csv',
                              () => sl<LedgerExportService>().shareCsvExport(
                                businessName: businessName,
                                customers: s.openPeriodExportCustomers,
                                weeks: s.openWeeks,
                                reconciliation: s.openReconciliation,
                              ),
                            ),
                          );
                        },
                        onExportBackup: () => unawaited(
                          _runExport(
                            'backup',
                            () => sl<LedgerExportService>()
                                .exportAndShareFullBackup(
                                  email: session?.email ?? '',
                                  businessName: businessName,
                                  clientName: session?.clientName ?? '',
                                ),
                          ),
                        ),
                        onOpenGuide: () => unawaited(
                          GuidedTourSheet.show(
                            context,
                            accountEmail: session?.email ?? '',
                          ),
                        ),
                        onOpenSyncQueue: () =>
                            unawaited(UnsentChangesSheet.show(context)),
                        onRefreshCloud: () => unawaited(
                          context.read<LedgerCubit>().refreshFromCloud(),
                        ),
                        onChangePassword:
                            session != null && session.deviceSessionManaged
                            ? () => unawaited(
                                ChangePasswordSheet.show(
                                  context,
                                  session: session,
                                ),
                              )
                            : null,
                        onSignOut: () => unawaited(_confirmSignOut()),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              );

              final statusBanners = <Widget>[
                SyncStatusBar(
                  onOpenDetails: () =>
                      unawaited(UnsentChangesSheet.show(context)),
                ),
                _buildPlanExpiryBanner(
                  context,
                  session: session,
                  businessName: businessName,
                ),
                if (ledgerState.shouldShowPeriodReminder)
                  _PeriodReminderBanner(
                    periodDue: ledgerState.periodDue,
                    onReviewAndClose: () =>
                        unawaited(context.push(AppRoutes.closePeriod)),
                    onSnooze: () => unawaited(
                      context.read<LedgerCubit>().snoozePeriodReminder(),
                    ),
                  ),
              ];

              return PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) {
                    _handleBackNavigation();
                  }
                },
                child: FinRouteGlassBackdrop(
                  child: Scaffold(
                    backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
                    extendBody: true,
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      titleSpacing: 14,
                      backgroundColor: p.isGlass ? Colors.transparent : null,
                      flexibleSpace: p.isGlass
                          ? const FinRouteGlassAppBarBackground()
                          : null,
                      // Logo-only AppBar branding per explicit operator preference.
                      title: const FinRouteLogo(height: 28),
                      actions: [
                        BlocBuilder<SyncCubit, SyncStatusSnapshot>(
                          builder: (context, sync) => _HeaderSyncPill(
                            sync: sync,
                            onTap: () =>
                                unawaited(UnsentChangesSheet.show(context)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const ThemeModeButton(),
                        const SizedBox(width: 6),
                        const LanguageToggle(),
                        const SizedBox(width: 12),
                      ],
                      bottom: PreferredSize(
                        preferredSize: const Size.fromHeight(2),
                        child: ledgerState.isRefreshing
                            ? LinearProgressIndicator(
                                minHeight: 2,
                                backgroundColor: p.isGlass
                                    ? Colors.transparent
                                    : p.rule,
                                color: p.accent,
                              )
                            : Container(
                                height: 1,
                                color: p.isGlass ? Colors.transparent : p.rule,
                              ),
                      ),
                    ),
                    body: Column(
                      children: [
                        ...statusBanners,
                        Expanded(
                          key: const ValueKey('shell_tab_expanded'),
                          child: tabStage,
                        ),
                      ],
                    ),
                    floatingActionButton: FinRouteScrollToTopButton(
                      key: const ValueKey('shell_scroll_to_top_button'),
                      controller: _tabScrollControllers[_selectedIndex],
                      enabled:
                          !(_selectedIndex == 1 &&
                              ledgerState.ledgerViewMode ==
                                  LedgerViewMode.matrix),
                      tooltip: context.isTelugu
                          ? 'పైకి వెళ్ళండి'
                          : 'Back to top',
                      onTap: () => _scrollTabToTop(_selectedIndex),
                    ),
                    bottomNavigationBar: FloatingGlassDock(
                      selectedIndex: _selectedIndex,
                      onSelected: _selectTab,
                      items: [
                        FloatingDockItem(
                          icon: LucideIcons.zap,
                          label: l10n.navCollect,
                        ),
                        FloatingDockItem(
                          icon: LucideIcons.bookOpen,
                          label: l10n.navLedger,
                        ),
                        FloatingDockItem(
                          icon: LucideIcons.wallet,
                          label: l10n.navCash,
                        ),
                        FloatingDockItem(
                          icon: LucideIcons.layoutGrid,
                          label: l10n.navMore,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPlanExpiryBanner(
    BuildContext context, {
    required OperatorSession? session,
    required String businessName,
  }) {
    final expMs = session?.subscriptionExpiresAtMs;
    if (expMs == null || expMs <= 0) return const SizedBox.shrink();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime.fromMillisecondsSinceEpoch(expMs);
    final expDay = DateTime(exp.year, exp.month, exp.day);
    final daysLeft = expDay.difference(today).inDays;
    if (daysLeft > 7) return const SizedBox.shrink();

    final todayIso = WeekDateUtils.formatIsoDate(today);
    final email = session?.email ?? '';
    final dismissedDate =
        _dismissedPlanDateOverride ??
        sl<AppPreferences>().getPlanBannerDismissedDate(email);
    if (dismissedDate == todayIso) return const SizedBox.shrink();

    final expiryLabel = WeekDateUtils.formatDmy(expDay);
    final isExpired = daysLeft < 0;
    final l10n = context.l10n;
    final p = context.palette;
    final bg = isExpired ? p.dangerSoft : p.waitingSoft;
    final border = isExpired ? p.dangerBorder : p.waitingBorder;
    final fg = isExpired ? p.dangerDark : p.waitingDark;
    final iconColor = isExpired ? p.danger : p.waiting;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.triangleAlert,
                  size: 17,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isExpired
                      ? l10n.planExpiredBanner(expiryLabel)
                      : l10n.planExpiringBanner(daysLeft, expiryLabel),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() => _dismissedPlanDateOverride = todayIso);
                  unawaited(
                    sl<AppPreferences>().setPlanBannerDismissedDate(
                      email,
                      todayIso,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(LucideIcons.x, size: 15, color: fg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FinRouteButton(
                label: l10n.planRenewNow,
                icon: LucideIcons.messageCircle,
                compact: true,
                onPressed: () => unawaited(
                  _openRenewWhatsApp(
                    businessName: businessName,
                    email: email,
                    expiryLabel: expiryLabel,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FinRouteButton(
                label: l10n.planDismissToday,
                variant: FinRouteButtonVariant.ghost,
                compact: true,
                onPressed: () {
                  setState(() => _dismissedPlanDateOverride = todayIso);
                  unawaited(
                    sl<AppPreferences>().setPlanBannerDismissedDate(
                      email,
                      todayIso,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Zero-`saveLayer` instant state-preserving tab stage combining `IndexedStack`
/// offstage preservation with per-tab `RepaintBoundary` isolation so switching
/// tabs stays locked at 60fps while the Floating Liquid Glass Dock droplet glides.
class _AnimatedTabStage extends StatelessWidget {
  const _AnimatedTabStage({
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: index,
      children: children,
    );
  }
}

class _HeaderSyncPill extends StatelessWidget {
  const _HeaderSyncPill({
    required this.sync,
    required this.onTap,
  });

  final SyncStatusSnapshot sync;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    final SyncVisualState visualState;
    final String label;

    if (sync.authBlocked || sync.failedCount > 0) {
      visualState = SyncVisualState.attention;
      final n = sync.failedCount > 0 ? sync.failedCount : sync.pendingCount;
      label = isTelugu ? '$n దోషం' : '$n failed';
    } else if (sync.isSending) {
      visualState = SyncVisualState.syncing;
      label = l10n.syncSaving(sync.pendingCount);
    } else if (sync.pendingCount > 0) {
      visualState = SyncVisualState.waiting;
      label = l10n.syncWaitingShort(sync.pendingCount);
    } else {
      visualState = SyncVisualState.saved;
      label = isTelugu ? 'సేవ్ ✓' : 'Saved';
    }

    return SyncStatusPill(
      state: visualState,
      label: label,
      onTap: onTap,
    );
  }
}

class _PeriodReminderBanner extends StatelessWidget {
  const _PeriodReminderBanner({
    required this.periodDue,
    required this.onReviewAndClose,
    required this.onSnooze,
  });

  final PeriodDueInfo periodDue;
  final VoidCallback onReviewAndClose;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final startLabel = periodDue.startDate != null
        ? WeekDateUtils.formatDmy(periodDue.startDate!)
        : '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: p.accentSoft,
        border: Border(bottom: BorderSide(color: p.accentBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  LucideIcons.calendarDays,
                  size: 17,
                  color: p.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.periodsReminderBanner(
                    startLabel,
                    periodDue.openWeekCount,
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: p.accentDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              FinRouteButton(
                label: l10n.periodsReviewAndClose,
                compact: true,
                onPressed: onReviewAndClose,
              ),
              const SizedBox(width: 8),
              FinRouteButton(
                label: l10n.periodsRemindNextSunday,
                variant: FinRouteButtonVariant.ghost,
                compact: true,
                onPressed: onSnooze,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoreTab extends StatelessWidget {
  const _MoreTab({
    required this.session,
    required this.businessName,
    required this.onOpenLenderProfile,
    required this.onOpenAddCustomer,
    required this.onOpenAddVillage,
    required this.onOpenAddWeek,
    required this.onDeleteLatestWeek,
    required this.onOpenEditWeekOneDate,
    required this.onOpenBatchArchive,
    required this.busyExportKey,
    required this.onExportPdf,
    required this.onExportCsv,
    required this.onExportBackup,
    required this.onOpenGuide,
    required this.onOpenSyncQueue,
    required this.onRefreshCloud,
    required this.onChangePassword,
    required this.onSignOut,
    this.scrollController,
  });

  final ScrollController? scrollController;
  final OperatorSession? session;
  final String businessName;
  final VoidCallback onOpenLenderProfile;
  final VoidCallback onOpenAddCustomer;
  final VoidCallback onOpenAddVillage;
  final VoidCallback onOpenAddWeek;
  final VoidCallback onDeleteLatestWeek;
  final VoidCallback onOpenEditWeekOneDate;
  final VoidCallback onOpenBatchArchive;
  final String? busyExportKey;
  final VoidCallback onExportPdf;
  final VoidCallback onExportCsv;
  final VoidCallback onExportBackup;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenSyncQueue;
  final VoidCallback onRefreshCloud;
  final VoidCallback? onChangePassword;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final textTheme = Theme.of(context).textTheme;
    final p = context.palette;

    return BlocBuilder<LedgerCubit, LedgerState>(
      buildWhen: (prev, curr) => prev.snapshot != curr.snapshot,
      builder: (context, ledgerState) {
        final profile = ledgerState.snapshot.lenderProfile;
        final kpis = ledgerState.kpis;
        final archiveCount = ledgerState.snapshot.archive.length;
        final periodCount = ledgerState.snapshot.periods.length;
        final villageCount = ledgerState.villages.length;
        final weekCount = ledgerState.openWeeks.length;
        final recovery = kpis.totalPayable > 0
            ? (kpis.totalCollections / kpis.totalPayable).clamp(0.0, 1.0)
            : 0.0;
        final recoveryPct = (recovery * 100).round();

        return RefreshIndicator(
          color: p.accent,
          onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
          child: ListView(
            key: const ValueKey('more_tab_list'),
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 118),
            children: [
              // 1. Flagship Obsidian Gold Pass (Normal) / Crystal Liquid Glass Pass (Glass)
              FinRoutePressScale(
                child: FinRouteVaultCard(
                  gradient: p.isGlass ? null : AppColors.profileCardGradient,
                  accentGlow: AppColors.goldMid,
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                  onTap: onOpenLenderProfile,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Embossed Obsidian & Brushed Gold Monogram Crest
                          Container(
                            width: 44,
                            height: 44,
                            padding: const EdgeInsets.all(1.2),
                            decoration: BoxDecoration(
                              gradient: AppColors.goldRimGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.goldMid.withValues(
                                    alpha: 0.22,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF1F222B),
                                    Color(0xFF0E1016),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12.8),
                              ),
                              child: Text(
                                _businessInitials(businessName),
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.goldHighlight,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  businessName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2.5),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        profile.lenderName.isNotEmpty
                                            ? profile.lenderName
                                            : (session?.email ?? ''),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppColors.vaultMuted,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (profile.collectionDay
                                        .trim()
                                        .isNotEmpty) ...[
                                      const SizedBox(width: 7),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.goldMid.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius: AppRadii.badge,
                                          border: Border.all(
                                            color: AppColors.goldHighlight
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Text(
                                          profile.collectionDay.trim(),
                                          style: textTheme.labelSmall?.copyWith(
                                            fontSize: 10,
                                            color: AppColors.goldHighlight,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldMid.withValues(alpha: 0.14),
                              borderRadius: AppRadii.badge,
                              border: Border.all(
                                color: AppColors.goldHighlight.withValues(
                                  alpha: 0.42,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.pencil,
                                  size: 12,
                                  color: AppColors.goldHighlight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.actionEdit,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.goldHighlight,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isTelugu
                                  ? 'రికవరీ పురోగతి'
                                  : 'Portfolio recovery',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.vaultMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldMid.withValues(alpha: 0.16),
                              borderRadius: AppRadii.badge,
                              border: Border.all(
                                color: AppColors.goldHighlight.withValues(
                                  alpha: 0.42,
                                ),
                              ),
                            ),
                            child: Text(
                              '$recoveryPct%',
                              style: AppTypography.amount(
                                context,
                                fontSize: 11,
                                color: AppColors.goldHighlight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedProgressBar(
                        value: recovery,
                        height: 5.5,
                        gradient: AppColors.goldBarGradient,
                        trackColor: Colors.white.withValues(alpha: 0.10),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xA608090D),
                          borderRadius: AppRadii.input,
                          border: Border.all(
                            color: AppColors.goldHighlight.withValues(
                              alpha: 0.22,
                            ),
                          ),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              Expanded(
                                child: _RouteStatPill(
                                  label: l10n.kpiActiveLoans,
                                  value: '${kpis.activeCount}',
                                  onDark: true,
                                ),
                              ),
                              VerticalDivider(
                                width: 14,
                                thickness: 1,
                                color: AppColors.goldHighlight.withValues(
                                  alpha: 0.18,
                                ),
                              ),
                              Expanded(
                                child: _RouteStatPill(
                                  label: l10n.statusPaidOff,
                                  value: '${kpis.paidOffCount}',
                                  color: AppColors.vaultEmerald,
                                  onDark: true,
                                ),
                              ),
                              VerticalDivider(
                                width: 14,
                                thickness: 1,
                                color: AppColors.goldHighlight.withValues(
                                  alpha: 0.18,
                                ),
                              ),
                              Expanded(
                                child: _RouteStatPill(
                                  label: isTelugu ? 'గ్రామాలు' : 'Villages',
                                  value: '$villageCount',
                                  color: AppColors.goldHighlight,
                                  onDark: true,
                                ),
                              ),
                              VerticalDivider(
                                width: 14,
                                thickness: 1,
                                color: AppColors.goldHighlight.withValues(
                                  alpha: 0.18,
                                ),
                              ),
                              Expanded(
                                child: _RouteStatPill(
                                  label: isTelugu ? 'వారాలు' : 'Weeks',
                                  value: '$weekCount',
                                  onDark: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 2. Open-Canvas Circular Quick Actions (Revolut / Wise / Apple Pay signature)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _QuickCircleAction(
                        icon: LucideIcons.userPlus,
                        label: isTelugu ? 'కస్టమర్' : 'Customer',
                        accent: p.accent,
                        bg: p.accentSoft,
                        onTap: onOpenAddCustomer,
                      ),
                    ),
                    Expanded(
                      child: _QuickCircleAction(
                        icon: LucideIcons.mapPinPlus,
                        label: isTelugu ? 'గ్రామం' : 'Village',
                        accent: p.violet,
                        bg: p.villageTint,
                        onTap: onOpenAddVillage,
                      ),
                    ),
                    Expanded(
                      child: _QuickCircleAction(
                        icon: LucideIcons.calendarPlus,
                        label: l10n.actionAddWeek,
                        accent: p.paid,
                        bg: p.paidSoft,
                        onTap: onOpenAddWeek,
                      ),
                    ),
                    Expanded(
                      child: _QuickCircleAction(
                        icon: LucideIcons.refreshCw,
                        label: l10n.actionSyncNow,
                        accent: p.waiting,
                        bg: p.waitingSoft,
                        onTap: onRefreshCloud,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              _SectionLabel(
                label: isTelugu ? 'రికార్డులు & ఆడిట్' : 'Records & audit',
              ),
              const SizedBox(height: 7),

              // 3. Executive Ledger Statements Card (2-line hierarchy + live badges)
              BlocBuilder<SyncCubit, SyncStatusSnapshot>(
                builder: (context, sync) {
                  final hasSyncIssue = sync.failedCount > 0 || sync.authBlocked;
                  final syncPending = sync.pendingCount > 0;
                  return FinRouteGroupedCard(
                    dividerIndent: 64,
                    children: [
                      _ExecutiveRowTile(
                        icon: LucideIcons.archive,
                        title: l10n.navArchive,
                        subtitle: isTelugu
                            ? 'ముగిసిన, పునరుద్ధరించిన & తొలగించిన లోన్లు'
                            : 'Completed, renewed & deleted loans',
                        accent: p.violet,
                        accentSoft: p.villageTint,
                        pillText: archiveCount > 0 ? '$archiveCount' : null,
                        onTap: () => unawaited(context.push(AppRoutes.archive)),
                      ),
                      _ExecutiveRowTile(
                        icon: LucideIcons.calendarRange,
                        title: l10n.actionPeriods,
                        subtitle: isTelugu
                            ? '4 నెలల సైకిల్స్, నగదు పుస్తకం & సవరణలు'
                            : '4-month cycles, cash book & locks',
                        accent: p.accent,
                        accentSoft: p.accentSoft,
                        pillText: periodCount > 0 ? '$periodCount' : null,
                        onTap: () => unawaited(context.push(AppRoutes.periods)),
                      ),
                      _ExecutiveRowTile(
                        icon: LucideIcons.history,
                        title: l10n.actionHistory,
                        subtitle: isTelugu
                            ? 'మార్పులు & చెల్లింపుల లైవ్ ఆడిట్ ట్రైల్'
                            : 'Live audit trail of edits & payments',
                        accent: p.paid,
                        accentSoft: p.paidSoft,
                        onTap: () => unawaited(context.push(AppRoutes.history)),
                      ),
                      _ExecutiveRowTile(
                        icon: LucideIcons.cloud,
                        title: isTelugu
                            ? 'సింక్ & ఆఫ్‌లైన్ క్యూ'
                            : 'Sync & offline queue',
                        subtitle: hasSyncIssue
                            ? (isTelugu
                                  ? 'సమస్యను పరిశీలించి మళ్ళీ ప్రయత్నించండి'
                                  : 'Action required to finish syncing')
                            : (syncPending
                                  ? (isTelugu
                                        ? '${sync.pendingCount} మార్పులు అప్‌లోడ్ కావాల్సి ఉంది'
                                        : '${sync.pendingCount} pending cloud updates')
                                  : (isTelugu
                                        ? 'అన్ని మార్పులు సేవ్ అయ్యాయి'
                                        : 'All changes saved to cloud')),
                        accent: hasSyncIssue
                            ? p.danger
                            : (syncPending ? p.waiting : p.paid),
                        accentSoft: hasSyncIssue
                            ? p.dangerSoft
                            : (syncPending ? p.waitingSoft : p.paidSoft),
                        pillText: hasSyncIssue
                            ? (isTelugu ? 'దోషం' : 'Issue')
                            : (syncPending
                                  ? '${sync.pendingCount}'
                                  : (isTelugu ? 'సేవ్' : 'Synced')),
                        pillColor: hasSyncIssue
                            ? p.dangerDark
                            : (syncPending ? p.waitingDark : p.paidDark),
                        pillBg: hasSyncIssue
                            ? p.dangerSoft
                            : (syncPending ? p.waitingSoft : p.paidSoft),
                        onTap: onOpenSyncQueue,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              _SectionLabel(
                label: isTelugu ? 'నివేదికలు & బ్యాకప్' : 'Reports & exports',
              ),
              const SizedBox(height: 8),

              // 4. Asymmetric Editorial 1 + 2 Reports Deck (Featured PDF + CSV/JSON)
              _FeaturedReportCard(
                formatTag: isTelugu ? 'షేర్' : 'WA',
                icon: LucideIcons.share2,
                trailingIcon: LucideIcons.send,
                title: isTelugu
                    ? 'రోజువారీ వసూలు సారాంశం'
                    : 'Share route summary',
                subtitle: isTelugu
                    ? 'ఈ వారం వసూలు & గ్రామాల వివరాలు'
                    : 'End-of-day collection & village totals',
                accent: p.paid,
                accentSoft: p.paidSoft,
                isBusy: false,
                onTap: () => unawaited(
                  RouteSummaryFormatter.shareSummary(
                    businessName: businessName,
                    activeWeek: ledgerState.activeCollectWeek,
                    customers: ledgerState.openPeriodExportCustomers,
                    kpis: kpis,
                    generalLabel: l10n.quickCollectGeneral,
                    isTelugu: isTelugu,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _FeaturedReportCard(
                formatTag: 'PDF',
                icon: LucideIcons.fileText,
                title: l10n.actionExportPdf,
                subtitle: isTelugu
                    ? 'ప్రింట్ చేయదగిన లెడ్జర్ & నగదు నివేదిక'
                    : 'Printable ledger & cash report',
                accent: p.danger,
                accentSoft: p.dangerSoft,
                isBusy: busyExportKey == 'pdf',
                onTap: onExportPdf,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SecondaryReportCard(
                      formatTag: 'CSV',
                      icon: LucideIcons.fileSpreadsheet,
                      title: l10n.actionExportCsv,
                      subtitle: isTelugu
                          ? 'స్ప్రెడ్‌షీట్ ఫైల్'
                          : 'Excel & Sheets',
                      accent: p.paid,
                      accentSoft: p.paidSoft,
                      isBusy: busyExportKey == 'csv',
                      onTap: onExportCsv,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SecondaryReportCard(
                      formatTag: 'JSON',
                      icon: LucideIcons.download,
                      title: l10n.actionMyData,
                      subtitle: isTelugu
                          ? 'పూర్తి బ్యాకప్'
                          : 'Full route backup',
                      accent: p.accent,
                      accentSoft: p.accentSoft,
                      isBusy: busyExportKey == 'backup',
                      onTap: onExportBackup,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              _SectionLabel(
                label: isTelugu ? 'రూట్ నిర్వహణ' : 'Route tools',
              ),
              const SizedBox(height: 8),

              // 5. Compact Route Controls Card
              FinRouteGroupedCard(
                dividerIndent: 64,
                children: [
                  _ExecutiveRowTile(
                    icon: LucideIcons.calendarDays,
                    title: isTelugu
                        ? 'వారం 1 తేదీని మార్చండి'
                        : 'Edit Week 1 date',
                    subtitle: isTelugu
                        ? 'అన్ని వారపు తేదీలను +7 రోజులతో అప్‌డేట్ చేస్తుంది'
                        : 'Recalculate all weekly dates by +7 days',
                    accent: p.waiting,
                    accentSoft: p.waitingSoft,
                    onTap: onOpenEditWeekOneDate,
                  ),
                  _ExecutiveRowTile(
                    icon: LucideIcons.refreshCw,
                    title: l10n.actionArchiveRenew,
                    subtitle: isTelugu
                        ? 'చెల్లించిన లోన్లను ఒకేసారి ఆర్కైవ్ లేదా పునరుద్ధరించండి'
                        : 'Batch archive or renew paid-off borrowers',
                    accent: p.violet,
                    accentSoft: p.villageTint,
                    onTap: onOpenBatchArchive,
                  ),
                  _ExecutiveRowTile(
                    icon: LucideIcons.calendarMinus,
                    title: l10n.actionDeleteWeek,
                    subtitle: isTelugu
                        ? 'చివరి వారపు కాలమ్‌ను తొలగించండి'
                        : 'Remove the most recent week column',
                    accent: p.danger,
                    accentSoft: p.dangerSoft,
                    destructiveTitle: true,
                    onTap: onDeleteLatestWeek,
                  ),
                ],
              ),

              const SizedBox(height: 20),
              _SectionLabel(
                label: isTelugu
                    ? 'ప్రాధాన్యతలు & ఖాతా'
                    : 'Preferences & account',
              ),
              const SizedBox(height: 8),

              // 6. Unified Preferences & Account Card
              FinRouteGroupedCard(
                dividerIndent: 64,
                children: [
                  _InlineThemeRow(isTelugu: isTelugu),
                  _InlineSurfaceStyleRow(isTelugu: isTelugu),
                  _InlinePrivacyRow(isTelugu: isTelugu),
                  _InlineAppLockRow(isTelugu: isTelugu),
                  _ExecutiveRowTile(
                    icon: LucideIcons.store,
                    title: l10n.actionLenderDetails,
                    subtitle: isTelugu
                        ? 'వ్యాపారం పేరు, ఆపరేటర్ & వసూలు రోజు'
                        : 'Business name, operator & collection day',
                    accent: p.accent,
                    accentSoft: p.accentSoft,
                    onTap: onOpenLenderProfile,
                  ),
                  _ExecutiveRowTile(
                    icon: LucideIcons.bookOpen,
                    title: l10n.actionGuide,
                    subtitle: isTelugu
                        ? 'త్వరిత గైడ్ & స్వైప్ షార్ట్‌కట్‌లు'
                        : 'Quick walkthrough & gesture shortcuts',
                    accent: p.violet,
                    accentSoft: p.villageTint,
                    onTap: onOpenGuide,
                  ),
                  if (onChangePassword != null)
                    _ExecutiveRowTile(
                      icon: LucideIcons.keyRound,
                      title: l10n.actionPassword,
                      subtitle: isTelugu
                          ? 'మీ లాగిన్ పాస్‌వర్డ్‌ను మార్చండి'
                          : 'Update operator sign-in password',
                      accent: p.waiting,
                      accentSoft: p.waitingSoft,
                      onTap: onChangePassword!,
                    ),
                  if (kDebugMode)
                    _ExecutiveRowTile(
                      icon: LucideIcons.palette,
                      title: l10n.debugWidgetGallery,
                      subtitle: 'Component & theme showcase',
                      accent: p.accent,
                      accentSoft: p.accentSoft,
                      onTap: () =>
                          unawaited(context.push(AppRoutes.debugGallery)),
                    ),
                ],
              ),

              const SizedBox(height: 16),
              // 7. Clean Subtle Crimson Sign-Out Capsule
              FinRoutePressScale(
                child: Material(
                  color: p.dangerSoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.card,
                    side: BorderSide(color: p.dangerBorder),
                  ),
                  child: InkWell(
                    onTap: onSignOut,
                    borderRadius: AppRadii.card,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.logOut, size: 16, color: p.danger),
                          const SizedBox(width: 8),
                          Text(
                            l10n.navLogout,
                            style: textTheme.labelLarge?.copyWith(
                              color: p.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  l10n.appTitle,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    color: p.slateMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Airy open-canvas circular quick action button (Revolut / Wise / Apple Pay style).
class _QuickCircleAction extends StatelessWidget {
  const _QuickCircleAction({
    required this.icon,
    required this.label,
    required this.accent,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FinRoutePressScale(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (p.isGlass)
                FinRouteGlassPill(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: bg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 17, color: accent),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: p.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.rule),
                    boxShadow: p.cardShadow,
                  ),
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: bg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 17, color: accent),
                    ),
                  ),
                ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: p.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Spacious 2-line executive statement/settings row with jewel icon badge,
/// subtitle description, and optional live pill status indicator.
class _ExecutiveRowTile extends StatelessWidget {
  const _ExecutiveRowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.accentSoft,
    required this.onTap,
    this.pillText,
    this.pillColor,
    this.pillBg,
    this.destructiveTitle = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color accentSoft;
  final VoidCallback onTap;
  final String? pillText;
  final Color? pillColor;
  final Color? pillBg;
  final bool destructiveTitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      splashColor: accent.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            FinRouteIconBadge(
              icon: icon,
              color: accent,
              backgroundColor: accentSoft,
              iconSize: 17.5,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: destructiveTitle ? p.danger : p.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: p.slateMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (pillText != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pillBg ?? accentSoft,
                  borderRadius: AppRadii.badge,
                  border: Border.all(
                    color: (pillColor ?? accent).withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  pillText!,
                  style: AppTypography.amount(
                    context,
                    fontSize: 11,
                    color: pillColor ?? accent,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 6),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: p.slateMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width featured export statement banner (top of the asymmetric 1 + 2 deck).
class _FeaturedReportCard extends StatelessWidget {
  const _FeaturedReportCard({
    required this.formatTag,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.accentSoft,
    required this.isBusy,
    required this.onTap,
    this.trailingIcon = LucideIcons.arrowDownToLine,
  });

  final String formatTag;
  final IconData icon;
  final IconData trailingIcon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color accentSoft;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return FinRoutePressScale(
      child: FinRouteGlassSurface(
        borderRadius: AppRadii.card,
        shadows: p.cardShadow,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: isBusy ? null : onTap,
            borderRadius: AppRadii.card,
            splashColor: accent.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  FinRouteIconBadge(
                    icon: icon,
                    color: accent,
                    backgroundColor: accentSoft,
                    size: 42,
                    iconSize: 19,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontSize: 14,
                                  color: p.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: accentSoft,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                formatTag,
                                style: AppTypography.amount(
                                  context,
                                  fontSize: 9.5,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2.5),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: p.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accentSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isBusy
                          ? SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accent,
                              ),
                            )
                          : Icon(
                              trailingIcon,
                              size: 16,
                              color: accent,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary statement card in the 1 + 2 editorial Reports deck.
class _SecondaryReportCard extends StatelessWidget {
  const _SecondaryReportCard({
    required this.formatTag,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.accentSoft,
    required this.isBusy,
    required this.onTap,
  });

  final String formatTag;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color accentSoft;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return FinRoutePressScale(
      child: FinRouteGlassSurface(
        borderRadius: AppRadii.card,
        shadows: p.cardShadow,
        child: SizedBox(
          height: 114,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: isBusy ? null : onTap,
              borderRadius: AppRadii.card,
              splashColor: accent.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentSoft,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            formatTag,
                            style: AppTypography.amount(
                              context,
                              fontSize: 10,
                              color: accent,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (isBusy)
                          SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accent,
                            ),
                          )
                        else
                          Icon(icon, size: 16, color: accent),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 12.5,
                        height: 1.2,
                        color: p.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: p.slateMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline Theme selector row fused cleanly inside the Preferences sheet.
class _InlineThemeRow extends StatelessWidget {
  const _InlineThemeRow({required this.isTelugu});

  final bool isTelugu;

  @override
  Widget build(BuildContext context) {
    ThemeCubit? themeCubit;
    try {
      themeCubit = context.watch<ThemeCubit>();
    } on Object {
      themeCubit = null;
    }
    if (themeCubit == null) return const SizedBox.shrink();

    final p = context.palette;
    final isDark = themeCubit.isDark;
    final isGlass = themeCubit.isGlass;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          FinRouteIconBadge(
            icon: isDark ? LucideIcons.moon : LucideIcons.sun,
            color: isDark ? AppColors.champagneLight : p.accent,
            backgroundColor: isDark ? p.waitingSoft : p.accentSoft,
            iconSize: 17.5,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTelugu ? 'యాప్ థీమ్' : 'Theme',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isDark
                      ? (isGlass
                            ? (isTelugu ? 'మిడ్‌నైట్ గ్లాస్' : 'Midnight Glass')
                            : (isTelugu
                                  ? 'అబ్సిడియన్ డార్క్'
                                  : 'Obsidian Dark'))
                      : (isGlass
                            ? (isTelugu ? 'డేలైట్ గ్లాస్' : 'Daylight Glass')
                            : (isTelugu ? 'ప్లాటినం లైట్' : 'Platinum Light')),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: p.slateMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FinRouteSegmentedControl<ThemeMode>(
            height: 34,
            selectedValue: isDark ? ThemeMode.dark : ThemeMode.light,
            onChanged: (mode) => unawaited(themeCubit!.setThemeMode(mode)),
            options: [
              FinRouteSegmentOption<ThemeMode>(
                value: ThemeMode.light,
                label: isTelugu ? 'లైట్' : 'Light',
                icon: LucideIcons.sun,
              ),
              FinRouteSegmentOption<ThemeMode>(
                value: ThemeMode.dark,
                label: isTelugu ? 'డార్క్' : 'Dark',
                icon: LucideIcons.moon,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Inline UI Surface Style switcher (`Normal` vs iPhone-style `Glass`).
class _InlineSurfaceStyleRow extends StatelessWidget {
  const _InlineSurfaceStyleRow({required this.isTelugu});

  final bool isTelugu;

  @override
  Widget build(BuildContext context) {
    ThemeCubit? themeCubit;
    try {
      themeCubit = context.watch<ThemeCubit>();
    } on Object {
      themeCubit = null;
    }
    if (themeCubit == null) return const SizedBox.shrink();

    final p = context.palette;
    final isGlass = themeCubit.isGlass;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          FinRouteIconBadge(
            icon: isGlass ? LucideIcons.sparkles : LucideIcons.layers,
            color: isGlass ? p.accent : p.violet,
            backgroundColor: isGlass ? p.accentSoft : p.villageTint,
            iconSize: 17.5,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTelugu ? 'UI శైలి' : 'UI style',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isGlass
                      ? (isTelugu ? 'లిక్విడ్ గ్లాస్' : 'Liquid Glass')
                      : (isTelugu ? 'సాధారణ' : 'Classic'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: p.slateMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FinRouteSegmentedControl<UiSurfaceStyle>(
            height: 34,
            selectedValue: themeCubit.surfaceStyle,
            onChanged: (style) => unawaited(themeCubit!.setSurfaceStyle(style)),
            options: [
              FinRouteSegmentOption<UiSurfaceStyle>(
                value: UiSurfaceStyle.normal,
                label: isTelugu ? 'సాధారణ' : 'Normal',
                icon: LucideIcons.layers,
              ),
              FinRouteSegmentOption<UiSurfaceStyle>(
                value: UiSurfaceStyle.glass,
                label: isTelugu ? 'గ్లాస్' : 'Glass',
                icon: LucideIcons.sparkles,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Inline Discreet / Privacy Mode switcher (`Show` vs `Hide` rupee totals).
class _InlinePrivacyRow extends StatelessWidget {
  const _InlinePrivacyRow({required this.isTelugu});

  final bool isTelugu;

  @override
  Widget build(BuildContext context) {
    PrivacyCubit? privacyCubit;
    try {
      privacyCubit = context.watch<PrivacyCubit>();
    } on Object {
      privacyCubit = null;
    }
    if (privacyCubit == null) return const SizedBox.shrink();

    final p = context.palette;
    final hidden = privacyCubit.state;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          FinRouteIconBadge(
            icon: hidden ? LucideIcons.eyeOff : LucideIcons.eye,
            color: hidden ? p.waiting : p.paid,
            backgroundColor: hidden ? p.waitingSoft : p.paidSoft,
            iconSize: 17.5,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTelugu ? 'ప్రైవసీ మోడ్' : 'Privacy mode',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hidden
                      ? (isTelugu ? 'మొత్తాలు దాచబడ్డాయి' : 'Totals masked')
                      : (isTelugu ? 'మొత్తాలు కనిపిస్తాయి' : 'Totals visible'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: p.slateMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FinRouteSegmentedControl<bool>(
            height: 34,
            selectedValue: hidden,
            onChanged: (v) => unawaited(privacyCubit!.setEnabled(enabled: v)),
            options: [
              FinRouteSegmentOption<bool>(
                value: false,
                label: isTelugu ? 'చూపు' : 'Show',
                icon: LucideIcons.eye,
              ),
              FinRouteSegmentOption<bool>(
                value: true,
                label: isTelugu ? 'దాచు' : 'Hide',
                icon: LucideIcons.eyeOff,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InlineAppLockRow extends StatelessWidget {
  const _InlineAppLockRow({required this.isTelugu});

  final bool isTelugu;

  Future<void> _toggle(
    BuildContext context,
    AppLockCubit cubit,
    bool enable,
  ) async {
    final reason = enable
        ? (isTelugu
              ? 'యాప్ లాక్ ఆన్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి'
              : 'Verify fingerprint or phone PIN to enable App Lock')
        : (isTelugu
              ? 'యాప్ లాక్ ఆఫ్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి'
              : 'Verify fingerprint or phone PIN to turn off App Lock');
    final outcome = await cubit.setEnabled(
      enabled: enable,
      localizedReason: reason,
    );
    if (!context.mounted) return;
    if (outcome == AppLockAuthOutcome.unavailable) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isTelugu
                  ? 'ముందుగా ఫోన్ సెట్టింగ్స్‌లో వేలిముద్ర లేదా స్క్రీన్ లాక్ సెట్ చేయండి.'
                  : 'Set up a fingerprint or screen lock in phone settings first.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLockCubit? lockCubit;
    try {
      lockCubit = context.watch<AppLockCubit>();
    } on Object {
      lockCubit = null;
    }
    if (lockCubit == null) return const SizedBox.shrink();

    final p = context.palette;
    final enabled = lockCubit.state.enabled;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          FinRouteIconBadge(
            icon: enabled
                ? LucideIcons.fingerprintPattern
                : LucideIcons.lockKeyholeOpen,
            color: enabled ? p.accent : p.slate,
            backgroundColor: enabled ? p.accentSoft : p.surfaceInput,
            iconSize: 17.5,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTelugu ? 'యాప్ లాక్' : 'App lock',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled
                      ? (isTelugu
                            ? 'వేలిముద్ర / ఫోన్ పిన్ ఆన్'
                            : 'Fingerprint & PIN active')
                      : (isTelugu
                            ? 'వేలిముద్ర / పిన్ రక్షణ'
                            : 'Fingerprint & PIN'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: p.slateMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FinRouteSegmentedControl<bool>(
            height: 34,
            selectedValue: enabled,
            onChanged: (v) => unawaited(_toggle(context, lockCubit!, v)),
            options: [
              FinRouteSegmentOption<bool>(
                value: false,
                label: isTelugu ? 'ఆఫ్' : 'Off',
              ),
              FinRouteSegmentOption<bool>(
                value: true,
                label: isTelugu ? 'ఆన్' : 'On',
                icon: LucideIcons.fingerprintPattern,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _businessInitials(String raw) {
  final parts = raw
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'FR';
  if (parts.length == 1) {
    final chars = parts.first.characters;
    return chars.take(2).toString().toUpperCase();
  }
  return '${parts[0].characters.first}${parts[1].characters.first}'
      .toUpperCase();
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: p.inkSecondary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

class _RouteStatPill extends StatelessWidget {
  const _RouteStatPill({
    required this.label,
    required this.value,
    this.color,
    this.onDark = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.amount(
            context,
            fontSize: 15,
            color: color ?? (onDark ? Colors.white : p.ink),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              color: onDark ? AppColors.vaultMuted : p.slate,
            ),
          ),
        ),
      ],
    );
  }
}
