import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Three-tab Periods management screen matching `PeriodsModal`:
/// 1. Previous periods (with 600s signed-URL PDF/CSV/JSON downloads)
/// 2. Cash book (every week's cash by year, closed weeks marked locked)
/// 3. Corrections (signed `adjustments` CRUD for closed-period fixes)
class PeriodsScreen extends StatefulWidget {
  const PeriodsScreen({super.key});

  @override
  State<PeriodsScreen> createState() => _PeriodsScreenState();
}

class _PeriodsScreenState extends State<PeriodsScreen> {
  int _tabIndex = 0;
  String _selectedYear = 'all';
  String? _fromMonth;
  String? _toMonth;
  String? _openingPath;

  String? _monthKey(String displayDate) {
    final parsed = WeekDateUtils.parseFlexibleDate(displayDate);
    if (parsed == null) return null;
    final m = parsed.month.toString().padLeft(2, '0');
    return '${parsed.year}-$m';
  }

  String _formatMonthChip(String ym) {
    final parts = ym.split('-');
    if (parts.length != 2) return ym;
    final yr = int.tryParse(parts[0]);
    final mo = int.tryParse(parts[1]);
    if (yr == null || mo == null || mo < 1 || mo > 12) return ym;
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${names[mo - 1]} $yr';
  }

  Future<void> _openPeriodFile(
    BuildContext context,
    String path, {
    bool download = false,
  }) async {
    setState(() => _openingPath = path);
    try {
      final url = await sl<PeriodCloseService>().createSignedReportUrl(
        path,
        download: download,
      );
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.isTelugu
                  ? 'నివేదిక లింక్‌ను తెరవడం సాధ్యం కాలేదు.'
                  : 'Could not open report link.',
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.isTelugu
                  ? 'ఫైల్ తెరవడం సాధ్యం కాలేదు: $error'
                  : 'Could not open file: $error',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _openingPath = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    return BlocBuilder<LedgerCubit, LedgerState>(
      builder: (context, state) {
        final periods = state.snapshot.periods;
        final adjustments = state.snapshot.adjustments;

        final p = context.palette;

        return FinRouteGlassBackdrop(
          child: Scaffold(
            backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
            appBar: AppBar(
              title: Text(l10n.periodsTitle),
              flexibleSpace: p.isGlass
                  ? const FinRouteGlassAppBarBackground()
                  : null,
              actions: [
                if (state.snapshot.periodsSupported &&
                    state.openWeeks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FinRouteButton(
                      label: isTelugu ? 'మూసివేయి' : 'Close period',
                      compact: true,
                      onPressed: () =>
                          unawaited(context.push(AppRoutes.closePeriod)),
                    ),
                  ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.periodsSubtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FinRouteSegmentedControl<int>(
                        expand: true,
                        selectedValue: _tabIndex,
                        onChanged: (idx) => setState(() => _tabIndex = idx),
                        options: [
                          FinRouteSegmentOption<int>(
                            value: 0,
                            label: isTelugu
                                ? 'కాలాలు (${periods.length})'
                                : 'Periods (${periods.length})',
                          ),
                          FinRouteSegmentOption<int>(
                            value: 1,
                            label: l10n.periodsCashBook,
                          ),
                          FinRouteSegmentOption<int>(
                            value: 2,
                            label: l10n.periodsCorrections(adjustments.length),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (_tabIndex) {
                    0 => _buildPreviousPeriodsTab(context, state),
                    1 => _buildCashBookTab(context, state),
                    _ => _buildCorrectionsTab(context, state),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreviousPeriodsTab(BuildContext context, LedgerState state) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final periods = [...state.snapshot.periods]
      ..sort((a, b) => b.periodNo.compareTo(a.periodNo));

    if (!state.snapshot.periodsSupported) {
      return AppEmptyState(
        icon: LucideIcons.calendarRange,
        title: isTelugu
            ? 'కాలాల ఫీచర్ అందుబాటులో లేదు'
            : 'Periods update needed',
        description: isTelugu
            ? 'ఈ డేటాబేస్‌కు 4 నెలల కాలాల అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు.'
            : 'Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006.',
      );
    }

    if (periods.isEmpty) {
      return AppEmptyState(
        icon: LucideIcons.calendarRange,
        title: l10n.periodsNoPeriods,
        description: isTelugu
            ? '4 నెలల కాలం పూర్తయ్యాక మీరు దాన్ని మూసి PDF, CSV, JSON రిపోర్టులను భద్రపరచవచ్చు.'
            : 'Once you close a 4-month period, its permanent PDF, spreadsheet, and JSON archive appear here.',
        actionLabel: state.openWeeks.isNotEmpty
            ? l10n.periodsCloseCurrent
            : null,
        onAction: state.openWeeks.isNotEmpty
            ? () => unawaited(context.push(AppRoutes.closePeriod))
            : null,
      );
    }

    final monthSet = <String>{};
    for (final p in periods) {
      final s = _monthKey(p.startDate);
      final e = _monthKey(p.endDate);
      if (s != null) monthSet.add(s);
      if (e != null) monthSet.add(e);
    }
    final monthOptions = monthSet.toList()..sort();

    final filteredPeriods = periods
        .where((p) {
          final startYm = _monthKey(p.startDate) ?? '';
          final endYm = _monthKey(p.endDate) ?? '';
          if (_fromMonth != null &&
              endYm.isNotEmpty &&
              endYm.compareTo(_fromMonth!) < 0) {
            return false;
          }
          if (_toMonth != null &&
              startYm.isNotEmpty &&
              startYm.compareTo(_toMonth!) > 0) {
            return false;
          }
          return true;
        })
        .toList(growable: false);

    return Column(
      children: [
        if (monthOptions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FinRoutePickerField<String?>(
                    compact: true,
                    label: l10n.periodsFromMonth,
                    sheetTitle: l10n.periodsFromMonth,
                    prefixIcon: LucideIcons.calendar,
                    value: _fromMonth,
                    options: [
                      FinRoutePickerOption<String?>(
                        value: null,
                        label: isTelugu ? 'అన్నీ' : 'Any',
                        icon: LucideIcons.sparkles,
                      ),
                      for (final ym in monthOptions)
                        FinRoutePickerOption<String?>(
                          value: ym,
                          label: _formatMonthChip(ym),
                          icon: LucideIcons.calendar,
                        ),
                    ],
                    onChanged: (v) => setState(() => _fromMonth = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FinRoutePickerField<String?>(
                    compact: true,
                    label: l10n.periodsToMonth,
                    sheetTitle: l10n.periodsToMonth,
                    prefixIcon: LucideIcons.calendar,
                    value: _toMonth,
                    options: [
                      FinRoutePickerOption<String?>(
                        value: null,
                        label: isTelugu ? 'అన్నీ' : 'Any',
                        icon: LucideIcons.sparkles,
                      ),
                      for (final ym in monthOptions)
                        FinRoutePickerOption<String?>(
                          value: ym,
                          label: _formatMonthChip(ym),
                          icon: LucideIcons.calendar,
                        ),
                    ],
                    onChanged: (v) => setState(() => _toMonth = v),
                  ),
                ),
                if (_fromMonth != null || _toMonth != null) ...[
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () => setState(() {
                      _fromMonth = null;
                      _toMonth = null;
                    }),
                    child: Text(l10n.periodsClearFilter),
                  ),
                ],
              ],
            ),
          ),
        Expanded(
          child: filteredPeriods.isEmpty
              ? AppEmptyState(
                  icon: LucideIcons.slidersHorizontal,
                  title: l10n.periodsNoRange,
                  description: isTelugu
                      ? 'వేరే నెలలను ఎంచుకోండి లేదా ఫిల్టర్ క్లియర్ చేయండి.'
                      : 'Choose another month range or clear the filter.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  itemCount: filteredPeriods.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final p = filteredPeriods[idx];
                    final collections =
                        (p.totals['collections'] as num?)?.toDouble() ?? 0;
                    final closingCash =
                        (p.totals['closingCash'] as num?)?.toDouble() ?? 0;

                    return FinRouteCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isTelugu
                                          ? 'కాలం ${p.periodNo}'
                                          : 'Period ${p.periodNo}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${p.startDate}  ->  ${p.endDate}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              StatusPill(
                                tone: LoanStatusTone.archived,
                                customLabel: p.status == 'purged'
                                    ? (isTelugu
                                          ? 'రిపోర్ట్ మాత్రమే'
                                          : 'Report only')
                                    : (isTelugu ? 'మూసివేయబడింది' : 'Closed'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _MetricInline(
                                  label: l10n.kpiTotalCollections,
                                  value: CurrencyFormatter.formatInr(
                                    collections,
                                  ),
                                  color: AppColors.paidDark,
                                ),
                              ),
                              Expanded(
                                child: _MetricInline(
                                  label: l10n.cashNetClosing,
                                  value: CurrencyFormatter.formatInr(
                                    closingCash,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (p.pdfPath != null && p.pdfPath!.isNotEmpty)
                                FinRouteButton(
                                  label: l10n.periodsViewPdf,
                                  icon: LucideIcons.fileText,
                                  variant: FinRouteButtonVariant.secondary,
                                  compact: true,
                                  isLoading: _openingPath == p.pdfPath,
                                  onPressed: () => unawaited(
                                    _openPeriodFile(context, p.pdfPath!),
                                  ),
                                ),
                              if (p.sheetPath != null &&
                                  p.sheetPath!.isNotEmpty)
                                FinRouteButton(
                                  label: l10n.periodsSpreadsheet,
                                  icon: LucideIcons.fileSpreadsheet,
                                  variant: FinRouteButtonVariant.secondary,
                                  compact: true,
                                  isLoading: _openingPath == p.sheetPath,
                                  onPressed: () => unawaited(
                                    _openPeriodFile(
                                      context,
                                      p.sheetPath!,
                                      download: true,
                                    ),
                                  ),
                                ),
                              if (p.jsonPath != null && p.jsonPath!.isNotEmpty)
                                FinRouteButton(
                                  label: l10n.periodsDataFile,
                                  icon: LucideIcons.braces,
                                  variant: FinRouteButtonVariant.secondary,
                                  compact: true,
                                  isLoading: _openingPath == p.jsonPath,
                                  onPressed: () => unawaited(
                                    _openPeriodFile(
                                      context,
                                      p.jsonPath!,
                                      download: true,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCashBookTab(BuildContext context, LedgerState state) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final fullRecon = state.fullReconciliation;
    final allWeeks = state.snapshot.weeks;

    if (fullRecon.computedWeeks.isEmpty) {
      return AppEmptyState(
        icon: LucideIcons.bookOpen,
        title: l10n.periodsCashBook,
        description: l10n.quickCollectAddWeekFirst,
      );
    }

    final years = <String>{};
    for (final w in fullRecon.computedWeeks) {
      final parsed = WeekDateUtils.parseFlexibleDate(w.date);
      if (parsed != null) years.add('${parsed.year}');
    }
    final sortedYears = years.toList()..sort((a, b) => b.compareTo(a));

    final visible = fullRecon.computedWeeks.where((w) {
      if (_selectedYear == 'all') return true;
      final parsed = WeekDateUtils.parseFlexibleDate(w.date);
      return parsed != null && '${parsed.year}' == _selectedYear;
    }).toList();

    var sumCol = 0.0;
    var sumOutflows = 0.0;
    for (final w in visible) {
      sumCol += w.collections;
      sumOutflows += w.expenses + w.amountGiven + w.salaries;
    }
    final closingNet = visible.isNotEmpty ? visible.last.netCash : 0.0;

    return Column(
      children: [
        if (sortedYears.length > 1)
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _YearChip(
                  label: isTelugu ? 'అన్ని సంవత్సరాలు' : 'All years',
                  selected: _selectedYear == 'all',
                  onTap: () => setState(() => _selectedYear = 'all'),
                ),
                for (final yr in sortedYears) ...[
                  const SizedBox(width: 8),
                  _YearChip(
                    label: yr,
                    selected: _selectedYear == yr,
                    onTap: () => setState(() => _selectedYear = yr),
                  ),
                ],
              ],
            ),
          ),
        if (visible.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: FinRouteVaultCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedYear == 'all'
                        ? (isTelugu
                              ? 'మొత్తం (${visible.length} వారాలు)'
                              : 'Total (${visible.length} weeks)')
                        : (isTelugu
                              ? '$_selectedYear మొత్తం (${visible.length} వారాలు)'
                              : 'Total $_selectedYear (${visible.length} weeks)'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.vaultMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricInline(
                          label: isTelugu ? 'వసూళ్లు' : 'Collections',
                          value: CurrencyFormatter.formatInr(sumCol),
                          color: AppColors.vaultEmerald,
                          onDark: true,
                        ),
                      ),
                      Expanded(
                        child: _MetricInline(
                          label: isTelugu ? 'ఖర్చులు + లోన్లు' : 'Outflows',
                          value: CurrencyFormatter.formatInr(sumOutflows),
                          color: Colors.white,
                          onDark: true,
                        ),
                      ),
                      Expanded(
                        child: _MetricInline(
                          label: isTelugu ? 'తుది నగదు' : 'Closing',
                          value: CurrencyFormatter.formatInr(closingNet),
                          color: closingNet < 0
                              ? const Color(0xFFFCA5A5)
                              : Colors.white,
                          onDark: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            child: visible.isEmpty
                ? const SizedBox.shrink()
                : FinRouteGroupedCard(
                    children: [
                      for (var idx = 0; idx < visible.length; idx++)
                        Builder(
                          builder: (context) {
                            final w = visible[visible.length - 1 - idx];
                            final weekIdx = allWeeks.indexWhere(
                              (x) => x.id == w.weekId,
                            );
                            final isLocked =
                                weekIdx >= 0 &&
                                LedgerCalculator.isWeekInClosedPeriod(
                                  allWeeks[weekIdx],
                                  weekIdx,
                                  state.snapshot.periods,
                                );

                            return Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (isLocked) ...[
                                        const Icon(
                                          LucideIcons.lock,
                                          size: 13.5,
                                          color: AppColors.slate,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Expanded(
                                        child: Text(
                                          w.date.isNotEmpty
                                              ? '${w.label}  (${w.date})'
                                              : w.label,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.formatInr(w.netCash),
                                        style: AppTypography.amount(
                                          context,
                                          color: w.netCash < 0
                                              ? context.palette.danger
                                              : context.palette.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricInline(
                                          label: isTelugu
                                              ? 'ప్రారంభం'
                                              : 'Opening',
                                          value: CurrencyFormatter.formatInr(
                                            w.prevCash,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: _MetricInline(
                                          label: isTelugu
                                              ? 'వసూళ్లు'
                                              : 'Collections',
                                          value: CurrencyFormatter.formatInr(
                                            w.collections,
                                          ),
                                          color: context.palette.paidDark,
                                        ),
                                      ),
                                      Expanded(
                                        child: _MetricInline(
                                          label: isTelugu
                                              ? 'ఖర్చులు + లోన్లు'
                                              : 'Outflows',
                                          value: CurrencyFormatter.formatInr(
                                            w.expenses +
                                                w.amountGiven +
                                                w.salaries,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCorrectionsTab(BuildContext context, LedgerState state) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final adjustments = [...state.snapshot.adjustments].reversed.toList();
    final openWeekIds = state.openWeeks.map((w) => w.id).toSet();
    final customerById = {
      for (final c in state.snapshot.customers) c.id: c.name,
    };
    final weekById = {
      for (final w in state.snapshot.weeks) w.id: w.label,
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: FinRouteButton(
            label: isTelugu ? 'సవరణ జోడించండి' : 'Add a correction',
            icon: LucideIcons.plus,
            expand: true,
            onPressed: state.openWeeks.isEmpty
                ? null
                : () => unawaited(_AddCorrectionSheet.show(context)),
          ),
        ),
        Expanded(
          child: adjustments.isEmpty
              ? AppEmptyState(
                  icon: LucideIcons.slidersHorizontal,
                  title: isTelugu ? 'సవరణలు ఇంకా లేవు' : 'No corrections yet',
                  description: isTelugu
                      ? 'మూసిన కాలంలోని మొత్తాన్ని దాన్ని తెరవకుండానే సవరణ ద్వారా సరిచేయవచ్చు.'
                      : 'Record signed adjustments for closed-period amounts without unlocking closed weeks.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  itemCount: adjustments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final adj = adjustments[idx];
                    final canDelete = openWeekIds.contains(adj.weekId);
                    final kindLabel = switch (adj.kind) {
                      'payment' => l10n.correctionPayment,
                      'expenses' => l10n.correctionExpenses,
                      'amount_given' => l10n.correctionLoansGiven,
                      'salaries' => l10n.correctionSalaries,
                      _ => adj.kind,
                    };
                    final customerName = adj.customerId != null
                        ? customerById[adj.customerId!]
                        : null;
                    final bookedWeek = weekById[adj.weekId] ?? adj.weekId;

                    return FinRouteCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  kindLabel,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              Text(
                                '${adj.amount >= 0 ? '+' : ''}${CurrencyFormatter.formatInr(adj.amount)}',
                                style: AppTypography.amount(
                                  context,
                                  color: adj.amount >= 0
                                      ? AppColors.paidDark
                                      : AppColors.dangerDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (customerName != null &&
                                  customerName.isNotEmpty)
                                customerName,
                              l10n.correctionBookedIn(bookedWeek),
                            ].join(' — '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (adj.reason.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              adj.reason,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          if (canDelete) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FinRouteButton(
                                label: l10n.actionDelete,
                                variant: FinRouteButtonVariant.ghost,
                                icon: LucideIcons.trash2,
                                compact: true,
                                onPressed: () => unawaited(
                                  context.read<LedgerCubit>().deleteAdjustment(
                                    adj,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _AddCorrectionSheet extends StatefulWidget {
  const _AddCorrectionSheet();

  static Future<void> show(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.isTelugu ? 'సవరణ జోడించండి' : 'Add a correction',
      subtitle: context.isTelugu
          ? 'తగ్గించడానికి మైనస్ (-) గుర్తు వాడండి.'
          : 'Use a minus sign (-) to reduce an amount.',
      builder: (_) => const _AddCorrectionSheet(),
    );
  }

  @override
  State<_AddCorrectionSheet> createState() => _AddCorrectionSheetState();
}

class _AddCorrectionSheetState extends State<_AddCorrectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  String _kind = 'payment';
  String? _customerId;
  String? _weekId;
  String? _refWeekId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<LedgerCubit>().state;
    if (state.openWeeks.isNotEmpty) {
      _weekId = state.openWeeks.last.id;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_kind == 'payment' && (_customerId == null || _customerId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.correctionChooseCustomer)),
      );
      return;
    }
    if (_weekId == null) return;

    final navigator = Navigator.of(context);
    final email = context.read<AuthBloc>().state.session?.email ?? '';
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;

    final snapshot = context.read<LedgerCubit>().state.snapshot;
    int? refPeriodNo;
    if (_refWeekId != null) {
      final wIdx = snapshot.weeks.indexWhere((w) => w.id == _refWeekId);
      if (wIdx >= 0) {
        final col = snapshot.weeks[wIdx].colIndex > 0
            ? snapshot.weeks[wIdx].colIndex
            : wIdx + 1;
        for (final p in snapshot.periods) {
          if (col >= p.startCol && col <= p.endCol) {
            refPeriodNo = p.periodNo;
            break;
          }
        }
      }
    }

    setState(() => _saving = true);
    await context.read<LedgerCubit>().addAdjustment(
      weekId: _weekId!,
      kind: _kind,
      amount: amt,
      reason: _reasonCtrl.text.trim(),
      customerId: _kind == 'payment' ? _customerId : null,
      refPeriodNo: refPeriodNo,
      refWeekId: _refWeekId,
      createdBy: email,
    );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<LedgerCubit>().state;
    final borrowers = state.snapshot.customers
        .where((c) => !c.isVillageDivider && !c.isArchived)
        .toList(growable: false);
    final openWeeks = state.openWeeks;
    final closedWeeks = <({String id, String label, String date})>[];
    for (var i = 0; i < state.snapshot.weeks.length; i++) {
      final w = state.snapshot.weeks[i];
      if (LedgerCalculator.isWeekInClosedPeriod(w, i, state.snapshot.periods)) {
        closedWeeks.add((id: w.id, label: w.label, date: w.date));
      }
    }

    final p = context.palette;
    final isTelugu = context.isTelugu;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRoutePickerField<String>(
            label: l10n.correctionTypeLabel,
            value: _kind,
            options: [
              FinRoutePickerOption<String>(
                value: 'payment',
                label: l10n.correctionPayment,
                icon: LucideIcons.indianRupee,
                iconColor: p.paid,
                iconBg: p.paidSoft,
              ),
              FinRoutePickerOption<String>(
                value: 'expenses',
                label: l10n.correctionExpenses,
                icon: LucideIcons.receipt,
                iconColor: p.waiting,
                iconBg: p.waitingSoft,
              ),
              FinRoutePickerOption<String>(
                value: 'amount_given',
                label: l10n.correctionLoansGiven,
                icon: LucideIcons.handCoins,
                iconColor: p.accent,
                iconBg: p.accentSoft,
              ),
              FinRoutePickerOption<String>(
                value: 'salaries',
                label: l10n.correctionSalaries,
                icon: LucideIcons.briefcase,
                iconColor: p.violet,
                iconBg: p.villageTint,
              ),
            ],
            onChanged: (v) => setState(() => _kind = v),
          ),
          if (_kind == 'payment') ...[
            const SizedBox(height: AppSpacing.md),
            FinRoutePickerField<String?>(
              label: l10n.tableCustomerName,
              requiredField: true,
              prefixIcon: LucideIcons.user,
              placeholder: isTelugu
                  ? 'కస్టమర్‌ను ఎంచుకోండి'
                  : 'Select borrower',
              searchHint: isTelugu
                  ? 'పేరు లేదా ID ద్వారా వెతకండి...'
                  : 'Search name or ID...',
              value: _customerId,
              options: [
                for (final c in borrowers)
                  FinRoutePickerOption<String?>(
                    value: c.id,
                    label: c.name.isNotEmpty ? c.name : c.id,
                    subtitle: c.id,
                    icon: LucideIcons.user,
                  ),
              ],
              onChanged: (v) => setState(() => _customerId = v),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FinRouteAmountField(
            label: '${l10n.historyActionUpdated} (₹) *',
            controller: _amountCtrl,
            allowNegative: true,
            validator: (v) {
              final parsed = double.tryParse(v?.trim() ?? '');
              if (parsed == null || parsed == 0) {
                return l10n.correctionAmountRequired;
              }
              return null;
            },
          ),
          if (openWeeks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            FinRoutePickerField<String>(
              label: l10n.correctionBookInWeek,
              prefixIcon: LucideIcons.calendar,
              value: _weekId ?? openWeeks.last.id,
              searchHint: isTelugu ? 'వారం వెతకండి...' : 'Search week...',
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
              onChanged: (v) => setState(() => _weekId = v),
            ),
          ],
          if (closedWeeks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            FinRoutePickerField<String?>(
              label: l10n.correctionCorrectsWeek,
              prefixIcon: LucideIcons.lock,
              value: _refWeekId,
              searchHint: isTelugu ? 'వారం వెతకండి...' : 'Search week...',
              options: [
                FinRoutePickerOption<String?>(
                  value: null,
                  label: l10n.correctionNoneSelected,
                  icon: LucideIcons.minus,
                ),
                for (var i = closedWeeks.length - 1; i >= 0; i--)
                  FinRoutePickerOption<String?>(
                    value: closedWeeks[i].id,
                    label: closedWeeks[i].label,
                    subtitle: closedWeeks[i].date.isNotEmpty
                        ? closedWeeks[i].date
                        : null,
                    icon: LucideIcons.lock,
                  ),
              ],
              onChanged: (v) => setState(() => _refWeekId = v),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: l10n.archiveReasonNotes,
            controller: _reasonCtrl,
            requiredField: true,
            maxLines: 2,
            hintText: l10n.correctionReasonHint,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.correctionReasonRequired
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          FinRouteButton(
            label: l10n.actionSave,
            expand: true,
            isLoading: _saving,
            onPressed: () => unawaited(_submit()),
          ),
        ],
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryActionGradient : null,
          color: selected ? null : context.palette.surface,
          borderRadius: AppRadii.badge,
          border: Border.all(
            color: selected ? Colors.transparent : context.palette.rule,
          ),
          boxShadow: selected ? AppColors.pillShadow : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? Colors.white : context.palette.inkSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MetricInline extends StatelessWidget {
  const _MetricInline({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: onDark ? AppColors.vaultMuted : context.palette.slate,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.amount(
              context,
              fontSize: 14,
              color: color ?? (onDark ? Colors.white : context.palette.ink),
            ),
          ),
        ),
      ],
    );
  }
}
