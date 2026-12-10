import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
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
  bool _forcedPromptShown = false;
  String? _busyExportKey;
  String? _dismissedPlanDateOverride;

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
            builder: (context, ledgerState) {
              final profileBusiness = ledgerState
                  .snapshot
                  .lenderProfile
                  .businessName
                  .trim();
              final businessName = profileBusiness.isNotEmpty
                  ? profileBusiness
                  : (session?.displayBusinessName ?? l10n.appTitle);

              return Scaffold(
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  titleSpacing: 16,
                  // Logo-only AppBar branding per explicit operator preference.
                  title: const FinRouteLogo(height: 30),
                  actions: [
                    BlocBuilder<SyncCubit, SyncStatusSnapshot>(
                      builder: (context, sync) => _HeaderSyncPill(
                        sync: sync,
                        onTap: () =>
                            unawaited(UnsentChangesSheet.show(context)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const LanguageToggle(),
                    const SizedBox(width: 12),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(2),
                    child: ledgerState.isRefreshing
                        ? const LinearProgressIndicator(
                            minHeight: 2,
                            backgroundColor: AppColors.rule,
                            color: AppColors.routeBlue,
                          )
                        : Container(
                            height: 1,
                            color: AppColors.rule,
                          ),
                  ),
                ),
                body: Column(
                  children: [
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
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: [
                          QuickCollectTab(
                            businessName: businessName,
                            onOpenCustomerSheet: _openCustomerQuickSheet,
                            onOpenAddCustomer: _openAddCustomer,
                            onOpenAddWeek: () =>
                                unawaited(AddWeekSheet.show(context)),
                            onOpenRenewCustomer: (c) => unawaited(
                              RenewLoanSheet.show(context, customer: c),
                            ),
                          ),
                          LedgerDirectoryTab(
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
                            onExportPdf: () => unawaited(
                              _runExport(
                                'pdf',
                                () => sl<LedgerExportService>().sharePdfReport(
                                  businessName: businessName,
                                  customers:
                                      ledgerState.openPeriodExportCustomers,
                                  weeks: ledgerState.openWeeks,
                                  kpis: ledgerState.kpis,
                                  reconciliation:
                                      ledgerState.openReconciliation,
                                ),
                              ),
                            ),
                            onExportCsv: () => unawaited(
                              _runExport(
                                'csv',
                                () => sl<LedgerExportService>().shareCsvExport(
                                  businessName: businessName,
                                  customers:
                                      ledgerState.openPeriodExportCustomers,
                                  weeks: ledgerState.openWeeks,
                                  reconciliation:
                                      ledgerState.openReconciliation,
                                ),
                              ),
                            ),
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
                              context.read<LedgerCubit>().selectCashWeek(
                                weekId,
                              );
                              setState(() => _selectedIndex = 2);
                            },
                          ),
                          const WeeklyCashTab(),
                          _MoreTab(
                            session: session,
                            businessName: businessName,
                            ledgerState: ledgerState,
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
                              _confirmDeleteLatestWeek(ledgerState),
                            ),
                            onOpenEditWeekOneDate: () =>
                                unawaited(EditWeekOneDateSheet.show(context)),
                            onOpenBatchArchive: () => unawaited(
                              BatchArchiveRenewSheet.show(context),
                            ),
                            busyExportKey: _busyExportKey,
                            onExportPdf: () => unawaited(
                              _runExport(
                                'pdf',
                                () => sl<LedgerExportService>().sharePdfReport(
                                  businessName: businessName,
                                  customers:
                                      ledgerState.openPeriodExportCustomers,
                                  weeks: ledgerState.openWeeks,
                                  kpis: ledgerState.kpis,
                                  reconciliation:
                                      ledgerState.openReconciliation,
                                ),
                              ),
                            ),
                            onExportCsv: () => unawaited(
                              _runExport(
                                'csv',
                                () => sl<LedgerExportService>().shareCsvExport(
                                  businessName: businessName,
                                  customers:
                                      ledgerState.openPeriodExportCustomers,
                                  weeks: ledgerState.openWeeks,
                                  reconciliation:
                                      ledgerState.openReconciliation,
                                ),
                              ),
                            ),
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
                        ],
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.rule)),
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) {
                      if (index != _selectedIndex) {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() => _selectedIndex = index);
                      }
                    },
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.bolt_outlined),
                        selectedIcon: const Icon(Icons.bolt_rounded),
                        label: l10n.navCollect,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.receipt_long_outlined),
                        selectedIcon: const Icon(Icons.receipt_long_rounded),
                        label: l10n.navLedger,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        selectedIcon: const Icon(
                          Icons.account_balance_wallet_rounded,
                        ),
                        label: l10n.navCash,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.menu_rounded),
                        selectedIcon: const Icon(Icons.menu_open_rounded),
                        label: l10n.navMore,
                      ),
                    ],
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
    final bg = isExpired ? AppColors.dangerSoft : AppColors.waitingSoft;
    final border = isExpired ? AppColors.dangerBorder : AppColors.waitingBorder;
    final fg = isExpired ? AppColors.dangerDark : AppColors.waitingDark;
    final iconColor = isExpired ? AppColors.danger : AppColors.waiting;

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
                  Icons.warning_amber_rounded,
                  size: 18,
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
                  child: Icon(Icons.close_rounded, size: 16, color: fg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FinRouteButton(
                label: l10n.planRenewNow,
                icon: Icons.chat_bubble_outline_rounded,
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
    final startLabel = periodDue.startDate != null
        ? WeekDateUtils.formatDmy(periodDue.startDate!)
        : '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.routeBlueSoft,
        border: Border(bottom: BorderSide(color: AppColors.ruleStrong)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.event_available_rounded,
                  size: 18,
                  color: AppColors.routeBlue,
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
                    color: AppColors.routeBlueDark,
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
    required this.ledgerState,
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
  });

  final OperatorSession? session;
  final String businessName;
  final LedgerState ledgerState;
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
    final profile = ledgerState.snapshot.lenderProfile;
    final kpis = ledgerState.kpis;
    final archiveCount = ledgerState.snapshot.archive.length;
    final periodCount = ledgerState.snapshot.periods.length;
    final villageCount = ledgerState.villages.length;
    final weekCount = ledgerState.openWeeks.length;

    return RefreshIndicator(
      color: AppColors.routeBlue,
      onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
      child: ListView(
        key: const ValueKey('more_tab_list'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          // Business Profile Card (tappable to edit lender details)
          FinRouteCard(
            onTap: onOpenLenderProfile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.routeBlueSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: AppColors.routeBlue,
                        size: 22,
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
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.lenderName.isNotEmpty
                                ? profile.lenderName
                                : (session?.email ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.slate,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _RouteStatPill(
                        label: l10n.kpiActiveLoans,
                        value: '${kpis.activeCount}',
                      ),
                    ),
                    Expanded(
                      child: _RouteStatPill(
                        label: l10n.statusPaidOff,
                        value: '${kpis.paidOffCount}',
                        color: AppColors.paidDark,
                      ),
                    ),
                    Expanded(
                      child: _RouteStatPill(
                        label: isTelugu ? 'గ్రామాలు' : 'Villages',
                        value: '$villageCount',
                      ),
                    ),
                    Expanded(
                      child: _RouteStatPill(
                        label: isTelugu ? 'వారాలు' : 'Weeks',
                        value: '$weekCount',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(
            label: isTelugu ? 'రికార్డులు & నివేదికలు' : 'Records & history',
          ),
          const SizedBox(height: 8),
          FinRouteCard(
            padding: EdgeInsets.zero,
            elevated: false,
            child: Column(
              children: [
                _MoreTile(
                  icon: Icons.inventory_2_outlined,
                  label: l10n.navArchive,
                  badgeCount: archiveCount > 0 ? archiveCount : null,
                  onTap: () => unawaited(context.push(AppRoutes.archive)),
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.calendar_view_month_outlined,
                  label: l10n.actionPeriods,
                  badgeCount: periodCount > 0 ? periodCount : null,
                  onTap: () => unawaited(context.push(AppRoutes.periods)),
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.history_rounded,
                  label: l10n.actionHistory,
                  onTap: () => unawaited(context.push(AppRoutes.history)),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(label: isTelugu ? 'రూట్ నిర్వహణ' : 'Route setup'),
          const SizedBox(height: 8),
          FinRouteCard(
            padding: EdgeInsets.zero,
            elevated: false,
            child: Column(
              children: [
                _MoreTile(
                  icon: Icons.person_add_alt_1_outlined,
                  label: l10n.actionAddCustomer,
                  onTap: onOpenAddCustomer,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.add_location_alt_outlined,
                  label: l10n.actionAddVillage,
                  onTap: onOpenAddVillage,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.add_box_outlined,
                  label: l10n.actionAddWeek,
                  onTap: onOpenAddWeek,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.date_range_outlined,
                  label: isTelugu
                      ? 'వారం 1 తేదీని మార్చండి'
                      : 'Edit Week 1 date',
                  onTap: onOpenEditWeekOneDate,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.remove_circle_outline_rounded,
                  label: l10n.actionDeleteWeek,
                  onTap: onDeleteLatestWeek,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.archive_outlined,
                  label: l10n.actionArchiveRenew,
                  onTap: onOpenBatchArchive,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(
            label: isTelugu ? 'ఎగుమతులు & బ్యాకప్' : 'Exports & backup',
          ),
          const SizedBox(height: 8),
          FinRouteCard(
            padding: EdgeInsets.zero,
            elevated: false,
            child: Column(
              children: [
                _MoreTile(
                  icon: Icons.picture_as_pdf_outlined,
                  label: l10n.actionExportPdf,
                  isBusy: busyExportKey == 'pdf',
                  onTap: onExportPdf,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.table_view_outlined,
                  label: l10n.actionExportCsv,
                  isBusy: busyExportKey == 'csv',
                  onTap: onExportCsv,
                ),
                const Divider(height: 1, indent: 52),
                _MoreTile(
                  icon: Icons.download_for_offline_outlined,
                  label: l10n.actionMyData,
                  isBusy: busyExportKey == 'backup',
                  onTap: onExportBackup,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(label: isTelugu ? 'ఖాతా & సింక్' : 'Account & sync'),
          const SizedBox(height: 8),
          BlocBuilder<SyncCubit, SyncStatusSnapshot>(
            builder: (context, sync) {
              return FinRouteCard(
                padding: EdgeInsets.zero,
                elevated: false,
                child: Column(
                  children: [
                    _MoreTile(
                      icon: Icons.cloud_sync_outlined,
                      label: isTelugu
                          ? 'సింక్ & ఆఫ్‌లైన్ క్యూ'
                          : 'Sync & offline queue',
                      badgeCount: sync.pendingCount > 0
                          ? sync.pendingCount
                          : null,
                      badgeDanger: sync.failedCount > 0 || sync.authBlocked,
                      onTap: onOpenSyncQueue,
                    ),
                    const Divider(height: 1, indent: 52),
                    _MoreTile(
                      icon: Icons.refresh_rounded,
                      label: l10n.actionSyncNow,
                      onTap: onRefreshCloud,
                    ),
                    const Divider(height: 1, indent: 52),
                    _MoreTile(
                      icon: Icons.menu_book_outlined,
                      label: l10n.actionGuide,
                      onTap: onOpenGuide,
                    ),
                    const Divider(height: 1, indent: 52),
                    _MoreTile(
                      icon: Icons.storefront_outlined,
                      label: l10n.actionLenderDetails,
                      onTap: onOpenLenderProfile,
                    ),
                    if (onChangePassword != null) ...[
                      const Divider(height: 1, indent: 52),
                      _MoreTile(
                        icon: Icons.key_rounded,
                        label: l10n.actionPassword,
                        onTap: onChangePassword!,
                      ),
                    ],
                    if (kDebugMode) ...[
                      const Divider(height: 1, indent: 52),
                      _MoreTile(
                        icon: Icons.palette_outlined,
                        label: l10n.debugWidgetGallery,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.debugGallery)),
                      ),
                    ],
                    const Divider(height: 1, indent: 52),
                    _MoreTile(
                      icon: Icons.logout_rounded,
                      label: l10n.navLogout,
                      destructive: true,
                      onTap: onSignOut,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.slate,
          fontWeight: FontWeight.w600,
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
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.amount(context, color: color ?? AppColors.ink),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount,
    this.badgeDanger = false,
    this.isBusy = false,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool badgeDanger;
  final bool isBusy;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.danger : AppColors.ink;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: destructive ? AppColors.dangerSoft : AppColors.paper,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          icon,
          size: 18,
          color: destructive ? AppColors.danger : AppColors.inkSecondary,
        ),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: isBusy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badgeCount != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeDanger
                          ? AppColors.dangerSoft
                          : AppColors.routeBlueSoft,
                      borderRadius: AppRadii.badge,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppTypography.amount(
                        context,
                        fontSize: 11.5,
                        color: badgeDanger
                            ? AppColors.dangerDark
                            : AppColors.routeBlueDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                if (!destructive)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppColors.slateMuted,
                  ),
              ],
            ),
      onTap: isBusy ? null : onTap,
    );
  }
}
