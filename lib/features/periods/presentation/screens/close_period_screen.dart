import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:printing/printing.dart';

/// Multi-step safe wizard for closing a 4-month period:
/// 1. Requires 0 pending outbox items (offers Sync Now if offline/unsent)
/// 2. Displays reconciled totals, weekly cash & customer balances for review
/// 3. Generates & uploads PDF, CSV, JSON to `period-reports` and invokes
///    `finroute_close_period` RPC.
class ClosePeriodScreen extends StatefulWidget {
  const ClosePeriodScreen({super.key});

  @override
  State<ClosePeriodScreen> createState() => _ClosePeriodScreenState();
}

class _ClosePeriodScreenState extends State<ClosePeriodScreen> {
  String? _endWeekId;
  bool _includeCsv = true;
  bool _checkedFigures = false;
  bool _closing = false;
  String? _progressLabel;
  String? _errorMessage;
  PeriodCloseOutcome? _completedOutcome;

  Future<void> _executeClose(
    BuildContext context,
    LedgerState ledgerState,
    PeriodCloseReport report,
  ) async {
    final syncCubit = context.read<SyncCubit>();
    final ledgerCubit = context.read<LedgerCubit>();
    final session = context.read<AuthBloc>().state.session;
    final profileName = ledgerState.snapshot.lenderProfile.businessName.trim();
    final businessName = profileName.isNotEmpty
        ? profileName
        : (session?.displayBusinessName ?? 'FinRoute Ledger');
    final email = session?.email ?? '';

    final isTelugu = context.isTelugu;
    setState(() {
      _closing = true;
      _errorMessage = null;
      _progressLabel = isTelugu
          ? 'సింక్ స్థితిని తనిఖీ చేస్తోంది…'
          : 'Checking sync status…';
    });

    try {
      final remaining = await syncCubit.flushNow();
      if (remaining > 0) {
        setState(() {
          _closing = false;
          _errorMessage = isTelugu
              ? '$remaining మార్పులు ఇంకా పెండింగ్‌లో ఉన్నాయి. కాలాన్ని మూసే ముందు సింక్ చేయండి.'
              : '$remaining unsent change(s) still pending. Please sync before closing.';
        });
        return;
      }

      final outcome = await sl<PeriodCloseService>().closePeriod(
        report: report,
        snapshot: ledgerState.snapshot,
        businessName: businessName,
        email: email,
        includeCsv: _includeCsv,
        isTelugu: isTelugu,
        onStep: (label) {
          if (mounted) setState(() => _progressLabel = label);
        },
      );

      if (!mounted) return;
      await ledgerCubit.refreshFromCloud();
      if (!mounted) return;
      setState(() {
        _closing = false;
        _completedOutcome = outcome;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _closing = false;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final p = context.palette;

    return FinRouteGlassBackdrop(
      child: Scaffold(
        backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
        appBar: AppBar(
          title: Text(l10n.periodsCloseCurrent),
          flexibleSpace: p.isGlass
              ? const FinRouteGlassAppBarBackground()
              : null,
        ),
        body: BlocBuilder<SyncCubit, SyncStatusSnapshot>(
          builder: (context, sync) {
            return BlocBuilder<LedgerCubit, LedgerState>(
              builder: (context, state) {
                if (_completedOutcome != null) {
                  return _buildSuccessView(context, _completedOutcome!);
                }

                if (!state.snapshot.periodsSupported) {
                  return AppEmptyState(
                    icon: LucideIcons.calendarRange,
                    title: isTelugu
                        ? 'కాలాల అప్‌డేట్ అవసరం'
                        : 'Periods update required',
                    description: isTelugu
                        ? 'ఈ డేటాబేస్‌కు 4 నెలల కాలాల అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు. మీ అడ్మినిస్ట్రేటర్‌ను అడగండి.'
                        : 'Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006.',
                  );
                }

                final openWeeks = state.openWeeks;
                if (openWeeks.isEmpty) {
                  return AppEmptyState(
                    icon: LucideIcons.calendar,
                    title: isTelugu
                        ? 'మూసివేయడానికి వారాలు లేవు'
                        : 'No open weeks to close',
                    description: l10n.quickCollectAddWeekFirst,
                  );
                }

                final effectiveEndId =
                    (_endWeekId != null &&
                        openWeeks.any((w) => w.id == _endWeekId))
                    ? _endWeekId!
                    : openWeeks.last.id;

                final report = PeriodCloseService.buildCloseReport(
                  snapshot: state.snapshot,
                  fullReconciliation: state.fullReconciliation,
                  endWeekId: effectiveEndId,
                );

                final outflows =
                    report.totalExpenses +
                    report.totalGiven +
                    report.totalSalaries;
                final blockedByOutbox = sync.hasUnsent || sync.authBlocked;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                  children: [
                    Text(
                      isTelugu
                          ? 'సంఖ్యలను సరిచూసి కాలాన్ని మూసివేయండి. నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యి ఈ వారాలు లాక్ అవుతాయి.'
                          : 'Check the figures, then close. Permanent PDF, CSV, and JSON reports are saved privately and these weeks become locked.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),

                    // Outbox 0-pending gate
                    if (blockedByOutbox) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.waitingSoft,
                          borderRadius: AppRadii.card,
                          border: Border.all(color: p.waitingBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTelugu
                                  ? '${sync.pendingCount} మార్పులు ఇంకా సింక్ కాలేదు. ముందుగా సింక్ చేయండి.'
                                  : '${sync.pendingCount} unsent change(s) must sync before closing this period.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: p.waitingDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            FinRouteButton(
                              label: isTelugu
                                  ? 'ఇప్పుడే సింక్ చేయండి'
                                  : 'Sync now & continue',
                              icon: LucideIcons.refreshCw,
                              compact: true,
                              isLoading: sync.isSending,
                              onPressed: () => unawaited(
                                context.read<SyncCubit>().retryNow(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Period end week selector
                    FinRouteCard(
                      child: FinRoutePickerField<String>(
                        label: isTelugu
                            ? 'ఈ కాలం చివరి వారం'
                            : 'Last week of Period ${report.periodNo}',
                        prefixIcon: LucideIcons.calendar,
                        value: effectiveEndId,
                        enabled: !_closing,
                        searchHint: isTelugu
                            ? 'వారం వెతకండి...'
                            : 'Search week...',
                        options: [
                          for (var i = openWeeks.length - 1; i >= 0; i--)
                            FinRoutePickerOption<String>(
                              value: openWeeks[i].id,
                              label: openWeeks[i].label,
                              subtitle: openWeeks[i].date.isNotEmpty
                                  ? openWeeks[i].date
                                  : null,
                              icon: LucideIcons.calendar,
                            ),
                        ],
                        onChanged: _closing
                            ? null
                            : (v) => setState(() => _endWeekId = v),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Reconciled Totals Summary Card (Royal Aurora Hero + Adaptive Grid)
                    Container(
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: AppRadii.hero,
                        border: Border.all(color: context.palette.rule),
                        boxShadow: context.palette.cardShadow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              gradient: AppColors.vaultGradient,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.cashNetClosing,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: AppColors.vaultMuted,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          CurrencyFormatter.formatInr(
                                            report.closingCash,
                                          ),
                                          style: AppTypography.amount(
                                            context,
                                            fontSize: 22,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      l10n.kpiTotalCollections,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppColors.vaultMuted,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatInr(
                                        report.totalCollections,
                                      ),
                                      style: AppTypography.amount(
                                        context,
                                        color: AppColors.vaultEmerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _CloseStatCell(
                                    label: isTelugu
                                        ? 'ప్రారంభ నగదు'
                                        : 'Opening cash',
                                    value: CurrencyFormatter.formatInr(
                                      report.openingCash,
                                    ),
                                  ),
                                ),
                                const VerticalDivider(width: 1),
                                Expanded(
                                  child: _CloseStatCell(
                                    label: isTelugu
                                        ? 'ఖర్చులు + లోన్లు + జీతాలు'
                                        : 'Expenses + loans + salaries',
                                    value: CurrencyFormatter.formatInr(
                                      outflows,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _CloseStatCell(
                                    label: isTelugu
                                        ? 'రిపోర్టులో కస్టమర్లు'
                                        : 'Customers in report',
                                    value: '${report.rows.length}',
                                  ),
                                ),
                                const VerticalDivider(width: 1),
                                Expanded(
                                  child: _CloseStatCell(
                                    label: l10n.kpiBalanceDue,
                                    value: CurrencyFormatter.formatInr(
                                      report.totalOutstanding,
                                    ),
                                    color: AppColors.dangerDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Expandable customer preview
                    FinRouteCard(
                      padding: EdgeInsets.zero,
                      child: ExpansionTile(
                        shape: const Border(),
                        title: Text(
                          isTelugu
                              ? 'కస్టమర్ల బ్యాలెన్స్ (${report.rows.length})'
                              : 'Customer balances (${report.rows.length})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        children: [
                          const Divider(height: 1),
                          for (final r in report.rows.take(25))
                            ListTile(
                              dense: true,
                              title: Text(
                                r.customer.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                l10n.closePeriodPaidThisPeriod(
                                  CurrencyFormatter.formatInr(r.paidInPeriod),
                                ),
                              ),
                              trailing: Text(
                                CurrencyFormatter.formatInr(r.balance),
                                style: AppTypography.amount(
                                  context,
                                  fontSize: 13.5,
                                  color: r.balance > 0
                                      ? AppColors.dangerDark
                                      : AppColors.paidDark,
                                ),
                              ),
                            ),
                          if (report.rows.length > 25)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                l10n.closePeriodMoreCustomers(
                                  report.rows.length - 25,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    FinRouteCard(
                      elevated: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FinRouteCheckboxRow(
                            value: _includeCsv,
                            onChanged: _closing
                                ? null
                                : (v) => setState(() => _includeCsv = v),
                            label: Text(
                              isTelugu
                                  ? 'PDF & JSON తో పాటు Excel (CSV) ఫైల్ సేవ్ చేయండి'
                                  : 'Save Excel spreadsheet (CSV) alongside PDF & JSON',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FinRouteCheckboxRow(
                            value: _checkedFigures,
                            onChanged: _closing
                                ? null
                                : (v) => setState(() => _checkedFigures = v),
                            label: Text(
                              isTelugu
                                  ? 'నేను పై సంఖ్యలను సరిచూశాను. ఈ కాలాన్ని మూసివేయడానికి సిద్ధంగా ఉన్నాను.'
                                  : 'I have checked these figures and am ready to lock this period.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.dangerSoft,
                          borderRadius: AppRadii.input,
                          border: Border.all(color: p.dangerBorder),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: p.dangerDark,
                              ),
                        ),
                      ),
                    ],

                    if (_closing && _progressLabel != null) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _progressLabel!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: AppSpacing.xl),
                    if (!blockedByOutbox && !_checkedFigures && !_closing) ...[
                      Text(
                        l10n.closePeriodUnlockHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: p.slate,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FinRouteButton(
                      label: isTelugu
                          ? 'కాలం ${report.periodNo} మూసివేయండి'
                          : 'Close Period ${report.periodNo}',
                      icon: LucideIcons.lock,
                      expand: true,
                      isLoading: _closing,
                      onPressed:
                          (blockedByOutbox || !_checkedFigures || _closing)
                          ? null
                          : () => unawaited(
                              _executeClose(context, state, report),
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context, PeriodCloseOutcome outcome) {
    final isTelugu = context.isTelugu;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            LucideIcons.circleCheck,
            size: 52,
            color: AppColors.paid,
          ),
          const SizedBox(height: 16),
          Text(
            outcome.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            isTelugu
                ? 'నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యాయి మరియు ఈ కాలం లాక్ చేయబడింది.'
                : 'Reports are stored privately under Periods and these weeks are now locked.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          FinRouteButton(
            label: isTelugu ? 'PDF రిపోర్ట్ షేర్ చేయండి' : 'Share PDF report',
            icon: LucideIcons.fileText,
            expand: true,
            onPressed: () => unawaited(
              Printing.sharePdf(
                bytes: outcome.pdfBytes,
                filename: 'FinRoute_${outcome.title.replaceAll(' ', '_')}.pdf',
              ),
            ),
          ),
          const SizedBox(height: 10),
          FinRouteButton(
            label: context.l10n.actionClose,
            variant: FinRouteButtonVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _CloseStatCell extends StatelessWidget {
  const _CloseStatCell({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.amount(
              context,
              color: color ?? context.palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
