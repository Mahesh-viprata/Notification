import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Enterprise Treasury Weekly Cash Settlement & Cash Book screen.
class WeeklyCashTab extends StatefulWidget {
  const WeeklyCashTab({this.scrollController, super.key});

  final ScrollController? scrollController;

  @override
  State<WeeklyCashTab> createState() => _WeeklyCashTabState();
}

class _WeeklyCashTabState extends State<WeeklyCashTab> {
  bool _showCashBook = false;
  String? _loadedWeekId;
  bool _customPrevEnabled = false;
  double? _lastRawPrev;
  double _lastRawExpenses = 0;
  double _lastRawGiven = 0;
  double _lastRawSalaries = 0;
  String _lastRawNotes = '';

  final _weekScrollCtrl = ScrollController();
  final Map<String, GlobalKey> _weekChipKeys = {};
  final _prevCashCtrl = TextEditingController();
  final _expensesCtrl = TextEditingController();
  final _givenCtrl = TextEditingController();
  final _salariesCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _prevFocus = FocusNode();
  final _expensesFocus = FocusNode();
  final _givenFocus = FocusNode();
  final _salariesFocus = FocusNode();
  final _notesFocus = FocusNode();

  bool get _anyFocused =>
      _prevFocus.hasFocus ||
      _expensesFocus.hasFocus ||
      _givenFocus.hasFocus ||
      _salariesFocus.hasFocus ||
      _notesFocus.hasFocus;

  @override
  void dispose() {
    _weekScrollCtrl.dispose();
    _prevCashCtrl.dispose();
    _expensesCtrl.dispose();
    _givenCtrl.dispose();
    _salariesCtrl.dispose();
    _notesCtrl.dispose();
    _prevFocus.dispose();
    _expensesFocus.dispose();
    _givenFocus.dispose();
    _salariesFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  void _syncControllers(LedgerState state, ComputedWeekCash computed) {
    final raw = state.snapshot.weeklyReconciliation[computed.weekId];
    final rawPrev = raw?.prevCash;
    final rawExp = raw?.expenses ?? 0;
    final rawGiven = raw?.amountGiven ?? 0;
    final rawSal = raw?.salaries ?? 0;
    final rawNotes = raw?.notes ?? '';

    final weekChanged = _loadedWeekId != computed.weekId;
    final externalChanged =
        !_anyFocused &&
        (rawPrev != _lastRawPrev ||
            rawExp != _lastRawExpenses ||
            rawGiven != _lastRawGiven ||
            rawSal != _lastRawSalaries ||
            rawNotes != _lastRawNotes);

    if (!weekChanged && !externalChanged) return;

    _loadedWeekId = computed.weekId;
    _lastRawPrev = rawPrev;
    _lastRawExpenses = rawExp;
    _lastRawGiven = rawGiven;
    _lastRawSalaries = rawSal;
    _lastRawNotes = rawNotes;
    _customPrevEnabled = rawPrev != null;
    _prevCashCtrl.text = CurrencyFormatter.formatEditable(
      rawPrev ?? computed.prevCash,
    );
    _expensesCtrl.text = CurrencyFormatter.formatEditable(rawExp);
    _givenCtrl.text = CurrencyFormatter.formatEditable(rawGiven);
    _salariesCtrl.text = CurrencyFormatter.formatEditable(rawSal);
    _notesCtrl.text = rawNotes;

    if (weekChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final targetCtx = _weekChipKeys[computed.weekId]?.currentContext;
        if (targetCtx != null) {
          unawaited(
            Scrollable.ensureVisible(
              targetCtx,
              alignment: 1,
              duration: const Duration(milliseconds: 180),
            ),
          );
        } else if (_weekScrollCtrl.hasClients) {
          final weeks = state.openWeeks;
          final idx = weeks.indexWhere((w) => w.id == computed.weekId);
          if (idx >= 0 && weeks.length > 1) {
            final target =
                (idx / (weeks.length - 1)) *
                _weekScrollCtrl.position.maxScrollExtent;
            _weekScrollCtrl.jumpTo(target);
          }
        }
      });
    }
  }

  Future<void> _saveSettlement(BuildContext context, String weekId) async {
    FocusScope.of(context).unfocus();
    final prev = _customPrevEnabled
        ? (double.tryParse(_prevCashCtrl.text.trim()) ?? 0)
        : null;
    final exp = double.tryParse(_expensesCtrl.text.trim()) ?? 0;
    final given = double.tryParse(_givenCtrl.text.trim()) ?? 0;
    final sal = double.tryParse(_salariesCtrl.text.trim()) ?? 0;
    final notes = _notesCtrl.text.trim();

    await context.read<LedgerCubit>().updateReconciliation(
      weekId: weekId,
      prevCash: prev,
      expenses: exp,
      amountGiven: given,
      salaries: sal,
      notes: notes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    return BlocBuilder<LedgerCubit, LedgerState>(
      builder: (context, state) {
        if (state.isInitialLoading && state.snapshot.isEmpty) {
          return const LedgerSkeletonView();
        }

        final recon = state.openReconciliation;
        final weeks = state.openWeeks;
        final activeWeek = state.activeCashWeek;

        if (weeks.isEmpty || activeWeek == null) {
          return AppEmptyState(
            icon: LucideIcons.wallet,
            title: l10n.cashTitle,
            description: l10n.quickCollectAddWeekFirst,
          );
        }

        final computed = recon.forWeek(activeWeek.id);
        if (computed != null) {
          _syncControllers(state, computed);
        }

        final livePrev = _customPrevEnabled
            ? (double.tryParse(_prevCashCtrl.text.trim()) ?? 0)
            : (computed?.prevCash ?? 0);
        final liveCollections = computed?.collections ?? 0;
        final liveExp = double.tryParse(_expensesCtrl.text.trim()) ?? 0;
        final liveGiven = double.tryParse(_givenCtrl.text.trim()) ?? 0;
        final liveSal = double.tryParse(_salariesCtrl.text.trim()) ?? 0;
        final totalOutflow = liveExp + liveGiven + liveSal;
        final liveNet = livePrev + liveCollections - totalOutflow;

        final p = context.palette;
        final hideAmounts = context.isPrivacyMode;
        return RefreshIndicator(
          color: p.accent,
          onRefresh: () async {
            _loadedWeekId = null;
            await context.read<LedgerCubit>().refreshFromCloud();
          },
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 134),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Clean single-line Treasury header + Weekly | Cash book toggle
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTelugu ? 'నగదు' : 'Treasury',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          isTelugu
                              ? 'వారపు నగదు లెక్క'
                              : 'Weekly cash settlement',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: p.slateMuted,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FinRouteSegmentedControl<bool>(
                    height: 36,
                    selectedValue: _showCashBook,
                    onChanged: (v) => setState(() => _showCashBook = v),
                    options: [
                      FinRouteSegmentOption<bool>(
                        value: false,
                        label: isTelugu ? 'వారం' : 'Weekly',
                      ),
                      FinRouteSegmentOption<bool>(
                        value: true,
                        label: l10n.periodsCashBook,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_showCashBook)
                _CashBookList(summary: recon)
              else ...[
                // Week timeline pills
                SizedBox(
                  height: 34,
                  child: SingleChildScrollView(
                    controller: _weekScrollCtrl,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      children: [
                        for (var idx = 0; idx < weeks.length; idx++) ...[
                          if (idx > 0) const SizedBox(width: 8),
                          Builder(
                            builder: (context) {
                              final w = weeks[idx];
                              final selected = w.id == activeWeek.id;
                              final key = _weekChipKeys.putIfAbsent(
                                w.id,
                                GlobalKey.new,
                              );
                              return InkWell(
                                key: key,
                                onTap: () {
                                  _loadedWeekId = null;
                                  context.read<LedgerCubit>().selectCashWeek(
                                    w.id,
                                  );
                                },
                                borderRadius: AppRadii.badge,
                                child: AnimatedContainer(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 170),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: selected
                                        ? AppColors.primaryActionGradient
                                        : null,
                                    color: selected ? null : p.surface,
                                    borderRadius: AppRadii.badge,
                                    border: Border.all(
                                      color: selected
                                          ? Colors.transparent
                                          : p.rule,
                                    ),
                                    boxShadow: selected
                                        ? AppColors.pillShadow
                                        : null,
                                  ),
                                  child: Text(
                                    w.date.isNotEmpty
                                        ? '${w.label}  ${w.date}'
                                        : w.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: selected
                                              ? Colors.white
                                              : p.inkSecondary,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Brushed Obsidian Treasury Waterfall Vault
                // Swipe left/right to step between collection weeks.
                GestureDetector(
                  onHorizontalDragEnd: weeks.length > 1
                      ? (details) {
                          final vx = details.primaryVelocity ?? 0;
                          if (vx.abs() < 240) return;
                          final curIdx = weeks.indexWhere(
                            (w) => w.id == activeWeek.id,
                          );
                          if (curIdx < 0) return;
                          final nextIdx = curIdx + (vx > 0 ? -1 : 1);
                          if (nextIdx < 0 || nextIdx >= weeks.length) return;
                          unawaited(HapticFeedback.selectionClick());
                          _loadedWeekId = null;
                          context.read<LedgerCubit>().selectCashWeek(
                            weeks[nextIdx].id,
                          );
                        }
                      : null,
                  child: FinRouteVaultCard(
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                    accentGlow: AppColors.vaultEmerald,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.cashNetClosing,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: AppColors.vaultMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                            const VaultPrivacyToggleButton(size: 28),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (liveNet < 0
                                            ? AppColors.danger
                                            : AppColors.vaultEmerald)
                                        .withValues(alpha: 0.16),
                                borderRadius: AppRadii.badge,
                                border: Border.all(
                                  color:
                                      (liveNet < 0
                                              ? AppColors.danger
                                              : AppColors.vaultEmerald)
                                          .withValues(alpha: 0.42),
                                ),
                              ),
                              child: Text(
                                liveNet < 0
                                    ? (isTelugu ? 'లోటు' : 'Deficit')
                                    : (isTelugu ? 'సమతుల్యం' : 'In hand'),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: liveNet < 0
                                          ? const Color(0xFFFDA4AF)
                                          : AppColors.vaultEmerald,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: AnimatedRupeeText(
                            amount: liveNet,
                            decimal: true,
                            fontSize: 29,
                            color: liveNet < 0
                                ? const Color(0xFFFCA5A5)
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 13),
                        // 3-way Live Accounting Formula Strip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.vaultSurface,
                            borderRadius: AppRadii.input,
                            border: Border.all(color: AppColors.vaultBorder),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MiniStat(
                                    label: isTelugu ? 'ప్రారంభం' : 'Opening',
                                    value: hideAmounts
                                        ? '₹ ••••'
                                        : CurrencyFormatter.formatInr(
                                            livePrev,
                                          ),
                                    valueColor: Colors.white,
                                    onDark: true,
                                  ),
                                ),
                                const VerticalDivider(
                                  width: 14,
                                  thickness: 1,
                                  color: AppColors.vaultBorder,
                                ),
                                Expanded(
                                  child: _MiniStat(
                                    label: isTelugu ? '+ వసూళ్లు' : '+ Inflow',
                                    value: hideAmounts
                                        ? '₹ ••••'
                                        : CurrencyFormatter.formatInr(
                                            liveCollections,
                                          ),
                                    valueColor: AppColors.vaultEmerald,
                                    onDark: true,
                                  ),
                                ),
                                const VerticalDivider(
                                  width: 14,
                                  thickness: 1,
                                  color: AppColors.vaultBorder,
                                ),
                                Expanded(
                                  child: _MiniStat(
                                    label: isTelugu ? '− ఖర్చులు' : '− Outflow',
                                    value: hideAmounts
                                        ? '₹ ••••'
                                        : CurrencyFormatter.formatInr(
                                            totalOutflow,
                                          ),
                                    valueColor: totalOutflow > 0
                                        ? AppColors.champagneLight
                                        : AppColors.vaultMuted,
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
                const SizedBox(height: 14),

                // Enterprise Invoice-Style Outflow Ledger Sheet
                FinRouteGroupedCard(
                  dividerIndent: 58,
                  children: [
                    // Opening balance override row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FinRouteCheckboxRow(
                            value: _customPrevEnabled,
                            onChanged: (v) {
                              setState(() {
                                _customPrevEnabled = v;
                                if (!v && computed != null) {
                                  _prevCashCtrl.text =
                                      CurrencyFormatter.formatEditable(
                                        computed.prevCash,
                                      );
                                }
                              });
                            },
                            label: Text(
                              isTelugu
                                  ? 'మునుపటి నగదును మాన్యువల్‌గా మార్చు'
                                  : 'Override previous cash manually',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: p.inkSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          FinRouteAnimatedReveal(
                            visible: _customPrevEnabled,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  FinRouteAmountField(
                                    label: l10n.cashPreviousInHand,
                                    controller: _prevCashCtrl,
                                    focusNode: _prevFocus,
                                    allowNegative: true,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                  if (computed != null) ...[
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () {
                                          setState(() {
                                            _customPrevEnabled = false;
                                            _prevCashCtrl.text =
                                                CurrencyFormatter.formatEditable(
                                                  computed.prevCash,
                                                );
                                          });
                                        },
                                        icon: const Icon(
                                          LucideIcons.rotateCcw,
                                          size: 13.5,
                                        ),
                                        label: Text(l10n.cashResetManual),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          minimumSize: const Size(0, 30),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Line item 1: Expenses
                    _TreasuryLineItemRow(
                      icon: LucideIcons.receipt,
                      iconColor: p.waiting,
                      iconBg: p.waitingSoft,
                      label: l10n.cashExpenses,
                      subtitle: isTelugu ? 'తగ్గింపు' : 'Deduction',
                      controller: _expensesCtrl,
                      focusNode: _expensesFocus,
                      onChanged: () => setState(() {}),
                    ),

                    // Line item 2: Loans given
                    _TreasuryLineItemRow(
                      icon: LucideIcons.banknoteArrowUp,
                      iconColor: p.accent,
                      iconBg: p.accentSoft,
                      label: l10n.cashAmountGiven,
                      subtitle: isTelugu ? 'కొత్త లోన్లు' : 'Disbursement',
                      controller: _givenCtrl,
                      focusNode: _givenFocus,
                      onChanged: () => setState(() {}),
                    ),

                    // Line item 3: Salaries
                    _TreasuryLineItemRow(
                      icon: LucideIcons.users,
                      iconColor: p.violet,
                      iconBg: p.villageTint,
                      label: l10n.cashSalaries,
                      subtitle: isTelugu ? 'సిబ్బంది' : 'Payroll',
                      controller: _salariesCtrl,
                      focusNode: _salariesFocus,
                      onChanged: () => setState(() {}),
                    ),

                    // Notes row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: FinRouteTextField(
                        label: l10n.cashNotesLabel,
                        hintText: l10n.cashNotesHint,
                        controller: _notesCtrl,
                        focusNode: _notesFocus,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                FinRouteButton(
                  label: isTelugu
                      ? 'నగదు లెక్క సేవ్ చేయండి'
                      : 'Save cash settlement',
                  icon: LucideIcons.check,
                  expand: true,
                  onPressed: () =>
                      unawaited(_saveSettlement(context, activeWeek.id)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TreasuryLineItemRow extends StatelessWidget {
  const _TreasuryLineItemRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.subtitle,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String subtitle;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          FinRouteIconBadge(
            icon: icon,
            color: iconColor,
            backgroundColor: iconBg,
            size: 34,
            iconSize: 16,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: p.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: p.slateMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 122,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: p.surfaceInput,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.ruleStrong),
            ),
            child: Row(
              children: [
                Text(
                  '₹',
                  style: AppTypography.amount(
                    context,
                    fontSize: 13.5,
                    color: p.slate,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    textAlign: TextAlign.right,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}$'),
                      ),
                    ],
                    style: AppTypography.amount(
                      context,
                      fontSize: 14.5,
                      color: p.ink,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      hintText: '0',
                      hintStyle: AppTypography.amount(
                        context,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: p.slateMuted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (_) => onChanged(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CashBookList extends StatelessWidget {
  const _CashBookList({required this.summary});

  final ReconciliationSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final p = context.palette;

    return Column(
      children: [
        FinRouteVaultCard(
          padding: const EdgeInsets.all(16),
          accentGlow: AppColors.vaultEmerald,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: l10n.kpiTotalCollections,
                      value: CurrencyFormatter.formatInr(
                        summary.grandTotalCollections,
                      ),
                      valueColor: AppColors.vaultEmerald,
                      onDark: true,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: l10n.cashNetClosing,
                      value: CurrencyFormatter.formatInr(summary.rollingCash),
                      valueColor: summary.rollingCash < 0
                          ? const Color(0xFFFCA5A5)
                          : Colors.white,
                      onDark: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.vaultSurface,
                  borderRadius: AppRadii.input,
                  border: Border.all(color: AppColors.vaultBorder),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label: isTelugu ? 'ఖర్చులు' : 'Expenses',
                          value: CurrencyFormatter.formatInr(
                            summary.grandTotalExpenses,
                          ),
                          valueColor: Colors.white,
                          onDark: true,
                        ),
                      ),
                      const VerticalDivider(
                        width: 14,
                        thickness: 1,
                        color: AppColors.vaultBorder,
                      ),
                      Expanded(
                        child: _MiniStat(
                          label: isTelugu ? 'ఇచ్చిన లోన్లు' : 'Loans given',
                          value: CurrencyFormatter.formatInr(
                            summary.grandTotalGiven,
                          ),
                          valueColor: Colors.white,
                          onDark: true,
                        ),
                      ),
                      const VerticalDivider(
                        width: 14,
                        thickness: 1,
                        color: AppColors.vaultBorder,
                      ),
                      Expanded(
                        child: _MiniStat(
                          label: isTelugu ? 'జీతాలు' : 'Salaries',
                          value: CurrencyFormatter.formatInr(
                            summary.grandTotalSalaries,
                          ),
                          valueColor: Colors.white,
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
        const SizedBox(height: 12),
        CashFlowOverviewChart(
          weeks: summary.computedWeeks,
          title: isTelugu ? 'వారపు నగదు ప్రవాహం' : 'Weekly cash flow',
          inflowLabel: isTelugu ? 'వసూళ్లు' : 'Inflow',
          outflowLabel: isTelugu ? 'ఖర్చులు' : 'Outflow',
        ),
        const SizedBox(height: 12),
        if (summary.computedWeeks.isNotEmpty)
          FinRouteGroupedCard(
            children: [
              for (final w in summary.computedWeeks.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                                  w.label,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (w.date.isNotEmpty)
                                  Text(
                                    w.date,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 10.5,
                                          color: p.slateMuted,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                CurrencyFormatter.formatInr(w.netCash),
                                style: AppTypography.amount(
                                  context,
                                  fontSize: 15,
                                  color: w.netCash < 0 ? p.danger : p.ink,
                                ),
                              ),
                              Text(
                                isTelugu ? 'ముగింపు' : 'Closing',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: p.slateMuted,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _FlowPill(
                            label: isTelugu ? 'ప్రారంభం' : 'Open',
                            value: CurrencyFormatter.formatInr(w.prevCash),
                            fg: p.inkSecondary,
                            bg: p.surfaceSubtle,
                          ),
                          _FlowPill(
                            label: isTelugu ? 'వసూళ్లు' : '+ In',
                            value: CurrencyFormatter.formatInr(w.collections),
                            fg: p.paidDark,
                            bg: p.paidSoft,
                          ),
                          if ((w.expenses + w.amountGiven + w.salaries) > 0)
                            _FlowPill(
                              label: isTelugu ? 'ఖర్చులు' : '− Out',
                              value: CurrencyFormatter.formatInr(
                                w.expenses + w.amountGiven + w.salaries,
                              ),
                              fg: p.waitingDark,
                              bg: p.waitingSoft,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _FlowPill extends StatelessWidget {
  const _FlowPill({
    required this.label,
    required this.value,
    required this.fg,
    required this.bg,
  });

  final String label;
  final String value;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $value',
        style: AppTypography.amount(
          context,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.valueColor,
    this.onDark = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 10.5,
            color: onDark ? AppColors.vaultMuted : p.slate,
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
              fontSize: 14.5,
              color: valueColor ?? (onDark ? Colors.white : p.ink),
            ),
          ),
        ),
      ],
    );
  }
}
