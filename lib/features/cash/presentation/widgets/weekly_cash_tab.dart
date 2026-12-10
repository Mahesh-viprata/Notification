import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Dedicated mobile-native Weekly Cash Settlement & Cash Book screen.
class WeeklyCashTab extends StatefulWidget {
  const WeeklyCashTab({super.key});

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
            icon: Icons.account_balance_wallet_outlined,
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
        final liveNet =
            livePrev + liveCollections - liveExp - liveGiven - liveSal;

        return RefreshIndicator(
          color: AppColors.routeBlue,
          onRefresh: () async {
            _loadedWeekId = null;
            await context.read<LedgerCubit>().refreshFromCloud();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Mode toggle: Settlement | Cash Book
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.cashTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: AppRadii.button,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TogglePill(
                          label: isTelugu ? 'వారం' : 'Weekly',
                          selected: !_showCashBook,
                          onTap: () => setState(() => _showCashBook = false),
                        ),
                        _TogglePill(
                          label: l10n.periodsCashBook,
                          selected: _showCashBook,
                          onTap: () => setState(() => _showCashBook = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_showCashBook)
                _CashBookList(summary: recon)
              else ...[
                // Week selector pills (automatically scrolled to keep active week visible)
                SizedBox(
                  height: 36,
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
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.ink
                                        : AppColors.surface,
                                    borderRadius: AppRadii.badge,
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.ink
                                          : AppColors.rule,
                                    ),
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
                                              : AppColors.inkSecondary,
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
                const SizedBox(height: 14),

                // Hero closing cash card
                FinRouteCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cashNetClosing,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.formatDecimalInr(liveNet),
                        style: AppTypography.amount(
                          context,
                          fontSize: 26,
                          color: liveNet < 0 ? AppColors.danger : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniStat(
                              label: l10n.cashPreviousInHand,
                              value: CurrencyFormatter.formatInr(livePrev),
                            ),
                          ),
                          Expanded(
                            child: _MiniStat(
                              label: '+ ${l10n.cashCollectionsReceived}',
                              value: CurrencyFormatter.formatInr(
                                liveCollections,
                              ),
                              valueColor: AppColors.paid,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Editable settlement breakdown form
                FinRouteCard(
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
                              ? 'మునుపటి నగదును మాన్యువల్‌గా సవరించండి'
                              : 'Override previous cash in hand manually',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.inkSecondary,
                                fontWeight: FontWeight.w500,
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
                                const SizedBox(height: 6),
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
                                      Icons.restore_rounded,
                                      size: 15,
                                    ),
                                    label: Text(l10n.cashResetManual),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      minimumSize: const Size(0, 32),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FinRouteAmountField(
                        label: '- ${l10n.cashExpenses}',
                        controller: _expensesCtrl,
                        focusNode: _expensesFocus,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      FinRouteAmountField(
                        label: '- ${l10n.cashAmountGiven}',
                        controller: _givenCtrl,
                        focusNode: _givenFocus,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      FinRouteAmountField(
                        label: '- ${l10n.cashSalaries}',
                        controller: _salariesCtrl,
                        focusNode: _salariesFocus,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      FinRouteTextField(
                        label: l10n.cashNotesLabel,
                        hintText: l10n.cashNotesHint,
                        controller: _notesCtrl,
                        focusNode: _notesFocus,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 18),
                      FinRouteButton(
                        label: isTelugu
                            ? 'నగదు లెక్క సేవ్ చేయండి'
                            : 'Save cash settlement',
                        icon: Icons.check_rounded,
                        expand: true,
                        onPressed: () =>
                            unawaited(_saveSettlement(context, activeWeek.id)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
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
    return Column(
      children: [
        FinRouteCard(
          padding: const EdgeInsets.all(14),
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
                      valueColor: AppColors.paid,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: l10n.cashNetClosing,
                      value: CurrencyFormatter.formatInr(summary.rollingCash),
                      valueColor: summary.rollingCash < 0
                          ? AppColors.danger
                          : AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: isTelugu ? 'ఖర్చులు' : 'Expenses',
                      value: CurrencyFormatter.formatInr(
                        summary.grandTotalExpenses,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: isTelugu ? 'ఇచ్చిన లోన్లు' : 'Loans given',
                      value: CurrencyFormatter.formatInr(
                        summary.grandTotalGiven,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: isTelugu ? 'జీతాలు' : 'Salaries',
                      value: CurrencyFormatter.formatInr(
                        summary.grandTotalSalaries,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final w in summary.computedWeeks.reversed) ...[
          FinRouteCard(
            padding: const EdgeInsets.all(14),
            elevated: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        w.date.isNotEmpty ? '${w.label}  (${w.date})' : w.label,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatInr(w.netCash),
                      style: AppTypography.amount(
                        context,
                        fontSize: 15,
                        color: w.netCash < 0 ? AppColors.danger : AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _KeyVal(
                      isTelugu ? 'ప్రారంభం' : 'Opening',
                      CurrencyFormatter.formatInr(w.prevCash),
                    ),
                    _KeyVal(
                      isTelugu ? 'వసూళ్లు' : 'Collections',
                      CurrencyFormatter.formatInr(w.collections),
                      color: AppColors.paidDark,
                    ),
                    _KeyVal(
                      isTelugu ? 'ఖర్చులు' : 'Expenses',
                      CurrencyFormatter.formatInr(w.expenses),
                    ),
                    _KeyVal(
                      isTelugu ? 'ఇచ్చినవి' : 'Loans given',
                      CurrencyFormatter.formatInr(w.amountGiven),
                    ),
                    _KeyVal(
                      isTelugu ? 'జీతాలు' : 'Salaries',
                      CurrencyFormatter.formatInr(w.salaries),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _KeyVal extends StatelessWidget {
  const _KeyVal(this.k, this.v, {this.color});

  final String k;
  final String v;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$k: $v',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: color ?? AppColors.slate,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.valueColor = AppColors.ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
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
            fontSize: 15.5,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? AppColors.ink : AppColors.slate,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
