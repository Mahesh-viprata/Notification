import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

/// Signature Sunday Quick-Collect screen built for fast one-handed field entry.
///
/// Features:
/// - Calm week header card with week picker, live paid counter, and total
/// - Instant search + scrollable village chips + status filter
/// - Village-grouped borrower cards with `Last wk` & `Clear` presets
/// - Auto-advancing focus + emerald settled confirmation tint on save
class QuickCollectTab extends StatefulWidget {
  const QuickCollectTab({
    required this.businessName,
    required this.onOpenCustomerSheet,
    required this.onOpenAddCustomer,
    required this.onOpenAddWeek,
    required this.onOpenRenewCustomer,
    super.key,
  });

  final String businessName;
  final ValueChanged<LedgerCustomer> onOpenCustomerSheet;
  final void Function({String? villageRowId, String? villageName})
  onOpenAddCustomer;
  final VoidCallback onOpenAddWeek;
  final ValueChanged<LedgerCustomer> onOpenRenewCustomer;

  @override
  State<QuickCollectTab> createState() => _QuickCollectTabState();
}

class _QuickCollectTabState extends State<QuickCollectTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<int, FocusNode> _cardFocusNodes = {};
  bool _unpaidOnlyThisWeek = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (final node in _cardFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusNodeFor(int flatIndex) {
    return _cardFocusNodes.putIfAbsent(flatIndex, FocusNode.new);
  }

  void _focusNext(int currentIndex, int totalCount) {
    final nextIdx = currentIndex + 1;
    if (nextIdx >= totalCount) {
      FocusScope.of(context).unfocus();
      return;
    }
    final nextNode = _cardFocusNodes[nextIdx];
    if (nextNode != null && nextNode.canRequestFocus) {
      nextNode.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _showWeekPicker(
    BuildContext context,
    List<LedgerWeek> weeks,
    String? selectedId,
  ) {
    final isTelugu = context.isTelugu;
    unawaited(
      showAppBottomSheet<void>(
        context: context,
        title: isTelugu ? 'వారం ఎంచుకోండి' : 'Select collection week',
        builder: (sheetCtx) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = weeks.length - 1; i >= 0; i--) ...[
                _WeekOptionTile(
                  week: weeks[i],
                  selected: weeks[i].id == selectedId,
                  onTap: () {
                    context.read<LedgerCubit>().selectCollectWeek(weeks[i].id);
                    Navigator.of(sheetCtx).pop();
                  },
                ),
                if (i > 0) const SizedBox(height: 8),
              ],
              const SizedBox(height: AppSpacing.md),
              FinRouteButton(
                label: context.l10n.actionAddWeek,
                variant: FinRouteButtonVariant.secondary,
                icon: Icons.add_rounded,
                expand: true,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  widget.onOpenAddWeek();
                },
              ),
            ],
          );
        },
      ),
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

        final openWeeks = state.openWeeks;
        final activeWeek = state.activeCollectWeek;
        final prevWeek = state.previousCollectWeek;

        if (openWeeks.isEmpty || activeWeek == null) {
          return RefreshIndicator(
            onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                AppEmptyState(
                  icon: Icons.calendar_today_outlined,
                  title: l10n.quickCollectTitle,
                  description: l10n.quickCollectAddWeekFirst,
                  actionLabel: l10n.actionAddWeek,
                  onAction: widget.onOpenAddWeek,
                ),
              ],
            ),
          );
        }

        final filtered = state.filteredCustomers;
        final sections = LedgerCalculator.groupByVillage(
          customers: filtered,
          selectedWeekId: activeWeek.id,
          generalLabel: l10n.quickCollectGeneral,
        );

        // Flatten list entries for smooth lazy SliverList.builder rendering.
        // Always compute Hero progress metrics across the full week route first,
        // then optionally filter visible rows to unpaid borrowers this week.
        final flatEntries = <_CollectListItem>[];
        var paidCount = 0;
        var totalBorrowers = 0;
        var totalWeekCollected = 0.0;
        var visibleCardIndex = 0;

        for (final section in sections) {
          final visibleCustomers = <LedgerCustomer>[];
          for (final cust in section.customers) {
            final amt = cust.paymentForWeek(activeWeek.id);
            if (amt > 0) paidCount++;
            totalWeekCollected += amt;
            totalBorrowers++;
            if (!_unpaidOnlyThisWeek || amt <= 0) {
              visibleCustomers.add(cust);
            }
          }

          if (visibleCustomers.isEmpty) continue;
          final showSectionHeader = !section.isDefault || sections.length > 1;
          if (showSectionHeader) {
            flatEntries.add(_CollectSectionHeaderItem(section));
          }
          for (final cust in visibleCustomers) {
            flatEntries.add(_CollectCustomerItem(cust, visibleCardIndex));
            visibleCardIndex++;
          }
        }

        if (_searchCtrl.text != state.searchQuery) {
          _searchCtrl.value = TextEditingValue(
            text: state.searchQuery,
            selection: TextSelection.collapsed(
              offset: state.searchQuery.length,
            ),
          );
        }

        final villages = state.villages;
        final progress = totalBorrowers > 0
            ? (paidCount / totalBorrowers).clamp(0.0, 1.0)
            : 0.0;

        return RefreshIndicator(
          color: AppColors.routeBlue,
          onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Week Summary Hero Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: FinRouteCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          widget.businessName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: AppColors.slate,
                                              ),
                                        ),
                                      ),
                                      if (state
                                          .snapshot
                                          .lenderProfile
                                          .collectionDay
                                          .trim()
                                          .isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.routeBlueSoft,
                                            borderRadius: AppRadii.badge,
                                          ),
                                          child: Text(
                                            state
                                                .snapshot
                                                .lenderProfile
                                                .collectionDay
                                                .trim(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  fontSize: 10.5,
                                                  color:
                                                      AppColors.routeBlueDark,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  InkWell(
                                    onTap: () => _showWeekPicker(
                                      context,
                                      openWeeks,
                                      activeWeek.id,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              activeWeek.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    color: AppColors.ink,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (activeWeek.date.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceSubtle,
                                                borderRadius: AppRadii.badge,
                                              ),
                                              child: Text(
                                                activeWeek.date,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: AppColors.slate,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 20,
                                            color: AppColors.routeBlue,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: widget.onOpenAddWeek,
                              icon: const Icon(Icons.add_rounded, size: 20),
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.routeBlueSoft,
                                foregroundColor: AppColors.routeBlue,
                                minimumSize: const Size(38, 38),
                              ),
                              tooltip: l10n.actionAddWeek,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.formatDecimalInr(
                                    totalWeekCollected,
                                  ),
                                  style: AppTypography.amount(
                                    context,
                                    fontSize: 24,
                                    color: totalWeekCollected > 0
                                        ? AppColors.paid
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: paidCount > 0
                                    ? AppColors.paidSoft
                                    : AppColors.surfaceSubtle,
                                borderRadius: AppRadii.badge,
                              ),
                              child: Text(
                                l10n.quickCollectPaidCount(
                                  paidCount,
                                  totalBorrowers,
                                ),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: paidCount > 0
                                          ? AppColors.paidDark
                                          : AppColors.slate,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: AppRadii.badge,
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: AppColors.surfaceSubtle,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.paid,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Search & Filter Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (v) => context
                                    .read<LedgerCubit>()
                                    .setSearchQuery(v),
                                style: Theme.of(context).textTheme.bodyMedium,
                                decoration: InputDecoration(
                                  hintText: l10n.toolbarSearchPlaceholder,
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 19,
                                    color: AppColors.slate,
                                  ),
                                  suffixIcon: state.searchQuery.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            context
                                                .read<LedgerCubit>()
                                                .setSearchQuery('');
                                          },
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                          ),
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusCycleButton(
                            filter: state.statusFilter,
                            onSelected: (f) =>
                                context.read<LedgerCubit>().setStatusFilter(f),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _FilterChipPill(
                              label: l10n.quickCollectUnpaid,
                              icon: Icons.pending_actions_outlined,
                              selected: _unpaidOnlyThisWeek,
                              onTap: () => setState(
                                () =>
                                    _unpaidOnlyThisWeek = !_unpaidOnlyThisWeek,
                              ),
                            ),
                            if (villages.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              _FilterChipPill(
                                label: l10n.toolbarAllVillages,
                                selected: state.villageFilter == 'all',
                                onTap: () => context
                                    .read<LedgerCubit>()
                                    .setVillageFilter('all'),
                              ),
                              for (final v in villages) ...[
                                const SizedBox(width: 6),
                                _FilterChipPill(
                                  label: v.name,
                                  icon: Icons.location_on_outlined,
                                  selected: state.villageFilter == v.rowId,
                                  onTap: () {
                                    final next = state.villageFilter == v.rowId
                                        ? 'all'
                                        : v.rowId;
                                    context
                                        .read<LedgerCubit>()
                                        .setVillageFilter(next);
                                  },
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Borrower cards or empty state
              if (flatEntries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.tableNoCustomersFound,
                    description: isTelugu
                        ? 'వేరే పేరు లేదా గ్రామాన్ని ఎంచుకోండి, లేదా కొత్త కస్టమర్‌ను చేర్చండి.'
                        : 'Try clearing your search or add a new borrower to this route.',
                    actionLabel: l10n.actionAddCustomer,
                    onAction: () => widget.onOpenAddCustomer(),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  sliver: SliverList.builder(
                    itemCount: flatEntries.length,
                    itemBuilder: (context, idx) {
                      final entry = flatEntries[idx];
                      if (entry is _CollectSectionHeaderItem) {
                        return _VillageSectionBanner(
                          section: entry.section,
                          onAddCustomer: entry.section.rowId != null
                              ? () => widget.onOpenAddCustomer(
                                  villageRowId: entry.section.rowId,
                                  villageName: entry.section.name,
                                )
                              : null,
                        );
                      }
                      final custItem = entry as _CollectCustomerItem;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _QuickPaymentCard(
                          key: ValueKey<String>(
                            '${custItem.customer.rowId}_${activeWeek.id}',
                          ),
                          customer: custItem.customer,
                          activeWeek: activeWeek,
                          previousWeek: prevWeek,
                          focusNode: _focusNodeFor(custItem.flatIndex),
                          onSavePayment: (amount) {
                            unawaited(
                              context.read<LedgerCubit>().updatePayment(
                                customerRowId: custItem.customer.rowId,
                                weekId: activeWeek.id,
                                amount: amount,
                              ),
                            );
                          },
                          onAdvanceFocus: () => _focusNext(
                            custItem.flatIndex,
                            visibleCardIndex,
                          ),
                          onCall:
                              PhoneFormatter.hasDialablePhone(
                                custItem.customer.phone,
                              )
                              ? () => unawaited(
                                  launchUrl(
                                    Uri(
                                      scheme: 'tel',
                                      path: PhoneFormatter.digitsOnly(
                                        custItem.customer.phone,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                          onOpenDetails: () =>
                              widget.onOpenCustomerSheet(custItem.customer),
                          onRenew: () =>
                              widget.onOpenRenewCustomer(custItem.customer),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

sealed class _CollectListItem {
  const _CollectListItem();
}

final class _CollectSectionHeaderItem extends _CollectListItem {
  const _CollectSectionHeaderItem(this.section);
  final VillageSection section;
}

final class _CollectCustomerItem extends _CollectListItem {
  const _CollectCustomerItem(this.customer, this.flatIndex);
  final LedgerCustomer customer;
  final int flatIndex;
}

class _VillageSectionBanner extends StatelessWidget {
  const _VillageSectionBanner({
    required this.section,
    this.onAddCustomer,
  });

  final VillageSection section;
  final VoidCallback? onAddCustomer;

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.cycleIndigoSoft,
          borderRadius: AppRadii.input,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 15,
              color: AppColors.cycleIndigo,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      section.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.cycleIndigoDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.badge,
                    ),
                    child: Text(
                      '${section.customers.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.cycleIndigo,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isTelugu ? 'వారం' : 'Wk'}: ${CurrencyFormatter.formatInr(section.weekCollected)}',
                  style: AppTypography.amount(
                    context,
                    fontSize: 11.5,
                    color: AppColors.paidDark,
                  ),
                ),
                Text(
                  '${isTelugu ? 'బాకీ' : 'Due'}: ${CurrencyFormatter.formatInr(section.balanceDue)}',
                  style: AppTypography.amount(
                    context,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dangerDark,
                  ),
                ),
              ],
            ),
            if (onAddCustomer != null) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: onAddCustomer,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 16,
                    color: AppColors.cycleIndigo,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickPaymentCard extends StatefulWidget {
  const _QuickPaymentCard({
    required this.customer,
    required this.activeWeek,
    required this.previousWeek,
    required this.focusNode,
    required this.onSavePayment,
    required this.onAdvanceFocus,
    required this.onOpenDetails,
    required this.onRenew,
    this.onCall,
    super.key,
  });

  final LedgerCustomer customer;
  final LedgerWeek activeWeek;
  final LedgerWeek? previousWeek;
  final FocusNode focusNode;
  final ValueChanged<double> onSavePayment;
  final VoidCallback onAdvanceFocus;
  final VoidCallback? onCall;
  final VoidCallback onOpenDetails;
  final VoidCallback onRenew;

  @override
  State<_QuickPaymentCard> createState() => _QuickPaymentCardState();
}

class _QuickPaymentCardState extends State<_QuickPaymentCard> {
  late final TextEditingController _ctrl;

  double get _currentWeekPaid => widget.customer.paymentForWeek(
    widget.activeWeek.id,
  );

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: CurrencyFormatter.formatEditable(_currentWeekPaid),
    );
  }

  @override
  void didUpdateWidget(covariant _QuickPaymentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAmt = oldWidget.customer.paymentForWeek(oldWidget.activeWeek.id);
    final newAmt = _currentWeekPaid;
    if (oldAmt != newAmt && !widget.focusNode.hasFocus) {
      _ctrl.text = CurrencyFormatter.formatEditable(newAmt);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commit(double amount, {bool advance = false}) {
    final safe = amount < 0 ? 0.0 : amount;
    if (safe != _currentWeekPaid) {
      unawaited(HapticFeedback.lightImpact());
      widget.onSavePayment(safe);
    }
    if (advance) {
      widget.onAdvanceFocus();
    }
  }

  void _applyPreset(double amount) {
    _ctrl.text = CurrencyFormatter.formatEditable(amount);
    _commit(amount, advance: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final balance = LedgerCalculator.balanceDue(widget.customer);
    final isPaidOff = LedgerCalculator.statusOf(widget.customer) == 'Paid Off';
    final paidThisWeek = _currentWeekPaid > 0;
    final prevWeekAmt = widget.customer.paymentForWeek(widget.previousWeek?.id);
    final clearAmount = balance + _currentWeekPaid;

    final showLastWk = prevWeekAmt > 0 && prevWeekAmt != _currentWeekPaid;
    final showClear =
        clearAmount > 0 &&
        clearAmount != prevWeekAmt &&
        clearAmount != _currentWeekPaid;

    return FinRouteCard(
      padding: const EdgeInsets.all(14),
      backgroundColor: paidThisWeek ? AppColors.paidSoft : AppColors.surface,
      borderColor: paidThisWeek ? AppColors.paidBorder : AppColors.rule,
      elevated: !paidThisWeek,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Name + ID + Balance / Status
          InkWell(
            onTap: widget.onOpenDetails,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.customer.name.isNotEmpty
                                  ? widget.customer.name
                                  : widget.customer.id,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.slateMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            widget.customer.id,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.slate,
                            ),
                          ),
                          if (widget.onCall != null) ...[
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: widget.onCall,
                              borderRadius: BorderRadius.circular(6),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.call_outlined,
                                  size: 14,
                                  color: AppColors.routeBlue,
                                ),
                              ),
                            ),
                          ],
                          if (paidThisWeek) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 13,
                              color: AppColors.paid,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              CurrencyFormatter.formatInr(_currentWeekPaid),
                              style: AppTypography.amount(
                                context,
                                fontSize: 11.5,
                                color: AppColors.paidDark,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.formatInr(balance),
                      style: AppTypography.amount(
                        context,
                        fontSize: 15.5,
                        color: balance > 0 ? AppColors.danger : AppColors.paid,
                      ),
                    ),
                    const SizedBox(height: 3),
                    StatusPill(
                      tone: isPaidOff
                          ? LoanStatusTone.paidOff
                          : LoanStatusTone.active,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Input + Save & Next row
          Row(
            children: [
              Expanded(
                child: FinRouteAmountField(
                  controller: _ctrl,
                  focusNode: widget.focusNode,
                  highlightedPaid: paidThisWeek,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (raw) {
                    _commit(double.tryParse(raw.trim()) ?? 0, advance: true);
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: FinRouteButton(
                  label: l10n.actionSaveAndNext,
                  compact: true,
                  onPressed: () {
                    _commit(
                      double.tryParse(_ctrl.text.trim()) ?? 0,
                      advance: true,
                    );
                  },
                ),
              ),
            ],
          ),

          // Quick-fill preset chips & Paid Off renew action
          if (showLastWk || showClear || isPaidOff) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (showLastWk)
                  _PresetChip(
                    label: l10n.quickCollectLastWeek(
                      CurrencyFormatter.formatInr(prevWeekAmt),
                    ),
                    fg: AppColors.routeBlueDark,
                    bg: AppColors.routeBlueSoft,
                    onTap: () => _applyPreset(prevWeekAmt),
                  ),
                if (showClear)
                  _PresetChip(
                    label: l10n.quickCollectClear(
                      CurrencyFormatter.formatInr(clearAmount),
                    ),
                    fg: AppColors.paidDark,
                    bg: AppColors.paidSoft,
                    onTap: () => _applyPreset(clearAmount),
                  ),
                if (isPaidOff)
                  _PresetChip(
                    label: l10n.actionRenewLoan,
                    icon: Icons.autorenew_rounded,
                    fg: AppColors.waitingDark,
                    bg: AppColors.waitingSoft,
                    onTap: widget.onRenew,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.fg,
    required this.bg,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color fg;
  final Color bg;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.badge,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          borderRadius: AppRadii.badge,
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.rule,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: selected ? Colors.white : AppColors.slate,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? Colors.white : AppColors.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCycleButton extends StatelessWidget {
  const _StatusCycleButton({
    required this.filter,
    required this.onSelected,
  });

  final CustomerStatusFilter filter;
  final ValueChanged<CustomerStatusFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = filter != CustomerStatusFilter.all;
    final label = switch (filter) {
      CustomerStatusFilter.all => l10n.toolbarAllStatuses,
      CustomerStatusFilter.active => l10n.statusActive,
      CustomerStatusFilter.paidOff => l10n.statusPaidOff,
    };

    return PopupMenuButton<CustomerStatusFilter>(
      initialValue: filter,
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: CustomerStatusFilter.all,
          child: Text(l10n.toolbarAllStatuses),
        ),
        PopupMenuItem(
          value: CustomerStatusFilter.active,
          child: Text(l10n.toolbarActiveOnly),
        ),
        PopupMenuItem(
          value: CustomerStatusFilter.paidOff,
          child: Text(l10n.toolbarPaidOffOnly),
        ),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.routeBlueSoft : AppColors.surface,
          borderRadius: AppRadii.input,
          border: Border.all(
            color: active ? AppColors.routeBlue : AppColors.ruleStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_rounded,
              size: 16,
              color: active ? AppColors.routeBlue : AppColors.slate,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: active ? AppColors.routeBlue : AppColors.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekOptionTile extends StatelessWidget {
  const _WeekOptionTile({
    required this.week,
    required this.selected,
    required this.onTap,
  });

  final LedgerWeek week;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.input,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.routeBlueSoft : AppColors.paper,
          borderRadius: AppRadii.input,
          border: Border.all(
            color: selected ? AppColors.routeBlue : AppColors.rule,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                week.date.isNotEmpty
                    ? '${week.label} (${week.date})'
                    : week.label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: selected ? AppColors.routeBlueDark : AppColors.ink,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: AppColors.routeBlue,
              ),
          ],
        ),
      ),
    );
  }
}
