import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/utils/borrower_actions.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/route_summary_formatter.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Signature Sunday Quick-Collect screen built for fast one-handed field entry.
///
/// Features:
/// - Neo-Bank Royal Aurora command vault with animated radial progress ring,
///   week switcher, and live paid counter
/// - 1-swipe borrower gestures: swipe right for instant Quick Pay (+ Undo),
///   swipe left for Call, WhatsApp reminder, and Details
/// - Adaptive Light & Midnight Dark grouped borrower sheets with tactile
///   payment-saved emerald pulse
class QuickCollectTab extends StatefulWidget {
  const QuickCollectTab({
    required this.businessName,
    required this.onOpenCustomerSheet,
    required this.onOpenAddCustomer,
    required this.onOpenAddWeek,
    required this.onOpenRenewCustomer,
    this.scrollController,
    super.key,
  });

  final String businessName;
  final ScrollController? scrollController;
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
    for (var nextIdx = currentIndex + 1; nextIdx < totalCount; nextIdx++) {
      final nextNode = _cardFocusNodes[nextIdx];
      if (nextNode != null && nextNode.canRequestFocus) {
        nextNode.requestFocus();
        return;
      }
    }
    FocusScope.of(context).unfocus();
  }

  Future<void> _jumpToNextUnpaid({
    required int flatEntryIndex,
    required int cardIndex,
  }) async {
    unawaited(HapticFeedback.selectionClick());
    final node = _cardFocusNodes[cardIndex];
    if (node != null && node.context != null) {
      await Scrollable.ensureVisible(
        node.context!,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.25,
      );
      if (mounted && node.canRequestFocus) {
        node.requestFocus();
      }
      return;
    }
    final ctrl = widget.scrollController;
    if (ctrl != null && ctrl.hasClients) {
      final targetOffset = (210.0 + flatEntryIndex * 92.0).clamp(
        0.0,
        ctrl.position.maxScrollExtent,
      );
      await ctrl.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final builtNode = _cardFocusNodes[cardIndex];
        if (builtNode != null && builtNode.canRequestFocus) {
          builtNode.requestFocus();
        }
      });
    }
  }

  Future<void> _whatsAppReminder(
    BuildContext context,
    LedgerCustomer customer,
    LedgerWeek? prevWeek,
  ) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return;
    final due = LedgerCalculator.balanceDue(customer);
    final prevAmt = customer.paymentForWeek(prevWeek?.id);
    final msg = context.l10n.whatsappPaymentReminder(
      customer.name.isNotEmpty ? customer.name : customer.id,
      CurrencyFormatter.formatInr(prevAmt > 0 ? prevAmt : due),
      CurrencyFormatter.formatInr(due),
    );
    await launchUrl(
      Uri.https('wa.me', '/91$ten', {'text': msg}),
      mode: LaunchMode.externalApplication,
    );
  }

  void _handleSwipeQuickPay({
    required BuildContext context,
    required LedgerCustomer customer,
    required LedgerWeek activeWeek,
    required double previousAmount,
    required double nextAmount,
  }) {
    unawaited(HapticFeedback.mediumImpact());
    final cubit = context.read<LedgerCubit>();
    unawaited(
      cubit.updatePayment(
        customerRowId: customer.rowId,
        weekId: activeWeek.id,
        amount: nextAmount,
      ),
    );
    final isTelugu = context.isTelugu;
    final name = customer.name.isNotEmpty ? customer.name : customer.id;
    final amtLabel = CurrencyFormatter.formatInr(nextAmount);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isTelugu
                ? '$name కోసం $amtLabel సేవ్ అయింది'
                : 'Saved $amtLabel for $name',
          ),
          action: SnackBarAction(
            label: isTelugu ? 'వెనక్కి' : 'Undo',
            onPressed: () {
              unawaited(
                cubit.updatePayment(
                  customerRowId: customer.rowId,
                  weekId: activeWeek.id,
                  amount: previousAmount,
                ),
              );
            },
          ),
        ),
      );
  }

  void _handleInlineSaveWithReceipt({
    required BuildContext context,
    required LedgerCustomer customer,
    required LedgerWeek activeWeek,
    required double amount,
  }) {
    final prevPaid = customer.paymentForWeek(activeWeek.id);
    final updatedDue =
        (LedgerCalculator.balanceDue(customer) + prevPaid - amount).clamp(
          0.0,
          double.infinity,
        );
    unawaited(
      context.read<LedgerCubit>().updatePayment(
        customerRowId: customer.rowId,
        weekId: activeWeek.id,
        amount: amount,
      ),
    );
    if (amount <= 0) return;

    final isTelugu = context.isTelugu;
    final name = customer.name.isNotEmpty ? customer.name : customer.id;
    final amtLabel = CurrencyFormatter.formatInr(amount);
    final hasWhatsApp = PhoneFormatter.hasWhatsAppPhone(customer.phone);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isTelugu
                ? '$name కోసం $amtLabel సేవ్ అయింది'
                : 'Saved $amtLabel for $name',
          ),
          action: hasWhatsApp
              ? SnackBarAction(
                  label: isTelugu ? 'రసీదు' : 'Receipt',
                  onPressed: () {
                    unawaited(
                      BorrowerActions.launchWhatsAppReceipt(
                        context,
                        customer: customer,
                        paidAmount: amount,
                        weekDate: activeWeek.date,
                        balanceDueOverride: updatedDue,
                      ),
                    );
                  },
                )
              : null,
        ),
      );
  }

  void _stepCollectWeek(
    BuildContext context,
    List<LedgerWeek> openWeeks,
    LedgerWeek activeWeek,
    int delta,
  ) {
    if (openWeeks.length < 2) return;
    final idx = openWeeks.indexWhere((w) => w.id == activeWeek.id);
    if (idx < 0) return;
    final nextIdx = idx + delta;
    if (nextIdx < 0 || nextIdx >= openWeeks.length) return;
    unawaited(HapticFeedback.selectionClick());
    context.read<LedgerCubit>().selectCollectWeek(openWeeks[nextIdx].id);
  }

  Future<void> _showWeekPicker(
    BuildContext context,
    List<LedgerWeek> weeks,
    String? selectedId,
  ) async {
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final options = <FinRoutePickerOption<String>>[
      for (var i = weeks.length - 1; i >= 0; i--)
        FinRoutePickerOption<String>(
          value: weeks[i].id,
          label: weeks[i].label,
          subtitle: weeks[i].date.isNotEmpty ? weeks[i].date : null,
          icon: LucideIcons.calendar,
          iconColor: i == weeks.length - 1 ? p.accent : p.slate,
          iconBg: i == weeks.length - 1 ? p.accentSoft : p.surfaceSubtle,
          trailingText: i == weeks.length - 1
              ? (isTelugu ? 'తాజాది' : 'Latest')
              : null,
        ),
    ];

    final picked = await showFinRoutePickerSheet<String>(
      context: context,
      title: isTelugu ? 'వారం ఎంచుకోండి' : 'Select collection week',
      subtitle: isTelugu
          ? '${weeks.length} వసూలు వారాలు అందుబాటులో ఉన్నాయి'
          : '${weeks.length} collection weeks available',
      options: options,
      selectedValue: selectedId,
      hasSelection: selectedId != null,
      searchHint: isTelugu
          ? 'వారం లేదా తేదీ వెతకండి...'
          : 'Search week or date...',
      footer: Builder(
        builder: (sheetCtx) => FinRouteButton(
          label: context.l10n.actionAddWeek,
          variant: FinRouteButtonVariant.secondary,
          icon: LucideIcons.plus,
          expand: true,
          onPressed: () {
            Navigator.of(sheetCtx).pop();
            widget.onOpenAddWeek();
          },
        ),
      ),
    );

    if (picked != null && context.mounted) {
      context.read<LedgerCubit>().selectCollectWeek(picked.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final p = context.palette;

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
            color: p.accent,
            onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                AppEmptyState(
                  icon: LucideIcons.calendar,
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

        final flatEntries = <_CollectListItem>[];
        final unpaidWithWhatsApp = <LedgerCustomer>[];
        var paidCount = 0;
        var totalBorrowers = 0;
        var totalWeekCollected = 0.0;
        var visibleCardIndex = 0;
        int? firstUnpaidEntryIndex;
        int? firstUnpaidCardIndex;

        for (final section in sections) {
          final visibleCustomers = <LedgerCustomer>[];
          for (final cust in section.customers) {
            final amt = cust.paymentForWeek(activeWeek.id);
            if (amt > 0) {
              paidCount++;
            } else if (PhoneFormatter.hasWhatsAppPhone(cust.phone)) {
              unpaidWithWhatsApp.add(cust);
            }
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
          for (var i = 0; i < visibleCustomers.length; i++) {
            final cust = visibleCustomers[i];
            if (firstUnpaidCardIndex == null &&
                cust.paymentForWeek(activeWeek.id) <= 0) {
              firstUnpaidEntryIndex = flatEntries.length;
              firstUnpaidCardIndex = visibleCardIndex;
            }
            flatEntries.add(
              _CollectCustomerItem(
                cust,
                visibleCardIndex,
                orderInVillage: i + 1,
                isRollTop: i == 0 && !showSectionHeader,
                showTopPerforation: i > 0 || showSectionHeader,
                prevRowIsHeader: i == 0 && showSectionHeader,
                prevRowPaid:
                    i > 0 &&
                    visibleCustomers[i - 1].paymentForWeek(activeWeek.id) > 0,
                isLastInGroup: i == visibleCustomers.length - 1,
              ),
            );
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
          color: p.accent,
          onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
          child: SlidableAutoCloseBehavior(
            child: CustomScrollView(
              controller: widget.scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Signature Neo-Bank Royal Aurora Command Vault + Radial Ring
                // Swipe left/right to switch between open collection weeks.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: GestureDetector(
                      onHorizontalDragEnd: openWeeks.length > 1
                          ? (details) {
                              final vx = details.primaryVelocity ?? 0;
                              if (vx.abs() < 240) return;
                              _stepCollectWeek(
                                context,
                                openWeeks,
                                activeWeek,
                                vx > 0 ? -1 : 1,
                              );
                            }
                          : null,
                      child: FinRouteVaultCard(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Row(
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
                                                color: AppColors.vaultMuted,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                      if (state
                                          .snapshot
                                          .lenderProfile
                                          .collectionDay
                                          .trim()
                                          .isNotEmpty) ...[
                                        const SizedBox(width: 7),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.vaultSurface,
                                            borderRadius: AppRadii.badge,
                                            border: Border.all(
                                              color: AppColors.vaultBorder,
                                            ),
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
                                                  fontSize: 10,
                                                  color: AppColors.vaultSky,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () => unawaited(
                                      _showWeekPicker(
                                        context,
                                        openWeeks,
                                        activeWeek.id,
                                      ),
                                    ),
                                    borderRadius: AppRadii.badge,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.vaultSurface,
                                        borderRadius: AppRadii.badge,
                                        border: Border.all(
                                          color: AppColors.vaultBorder,
                                        ),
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
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (activeWeek.date.isNotEmpty) ...[
                                            const SizedBox(width: 6),
                                            Text(
                                              activeWeek.date,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: AppColors.vaultMuted,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ],
                                          const SizedBox(width: 4),
                                          const Icon(
                                            LucideIcons.chevronDown,
                                            size: 14,
                                            color: AppColors.vaultSky,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: AnimatedRupeeText(
                                      amount: totalWeekCollected,
                                      decimal: totalWeekCollected % 1 != 0,
                                      fontSize: 25,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: paidCount > 0
                                              ? AppColors.vaultEmerald
                                                    .withValues(
                                                      alpha: 0.14,
                                                    )
                                              : AppColors.vaultSurface,
                                          borderRadius: AppRadii.badge,
                                          border: Border.all(
                                            color: paidCount > 0
                                                ? AppColors.vaultEmerald
                                                      .withValues(alpha: 0.42)
                                                : AppColors.vaultBorder,
                                          ),
                                        ),
                                        child: Text(
                                          l10n.quickCollectPaidCount(
                                            paidCount,
                                            totalBorrowers,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: paidCount > 0
                                                    ? AppColors.vaultEmerald
                                                    : AppColors.vaultMuted,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      if (totalBorrowers > paidCount)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.vaultSurface,
                                            borderRadius: AppRadii.badge,
                                            border: Border.all(
                                              color: AppColors.vaultBorder,
                                            ),
                                          ),
                                          child: Text(
                                            isTelugu
                                                ? '${totalBorrowers - paidCount} మిగిలాయి'
                                                : '${totalBorrowers - paidCount} pending',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: AppColors.vaultMuted,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const VaultPrivacyToggleButton(size: 28),
                                    const SizedBox(width: 5),
                                    Material(
                                      color: AppColors.vaultSurface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: const BorderSide(
                                          color: AppColors.vaultBorder,
                                        ),
                                      ),
                                      child: InkWell(
                                        onTap: () => unawaited(
                                          RouteSummaryFormatter.shareSummary(
                                            businessName: widget.businessName,
                                            activeWeek: activeWeek,
                                            customers:
                                                state.openPeriodExportCustomers,
                                            kpis: state.kpis,
                                            generalLabel:
                                                l10n.quickCollectGeneral,
                                            isTelugu: isTelugu,
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Tooltip(
                                          message: isTelugu
                                              ? 'రోజు సారాంశం షేర్ చేయండి'
                                              : 'Share route summary',
                                          child: const SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: Icon(
                                              LucideIcons.share2,
                                              size: 13.5,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Material(
                                      color: AppColors.vaultSurface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: const BorderSide(
                                          color: AppColors.vaultBorder,
                                        ),
                                      ),
                                      child: InkWell(
                                        onTap: widget.onOpenAddWeek,
                                        borderRadius: BorderRadius.circular(10),
                                        child: Tooltip(
                                          message: l10n.actionAddWeek,
                                          child: const SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: Icon(
                                              LucideIcons.plus,
                                              size: 14.5,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                AuroraProgressRing(
                                  progress: progress,
                                  size: 54,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Search & Filter Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Builder(
                                builder: (ctx) {
                                  final isCompact =
                                      MediaQuery.sizeOf(ctx).width < 390;
                                  final searchHint = isCompact
                                      ? (isTelugu
                                            ? 'కస్టమర్ వెతకండి...'
                                            : 'Search borrower...')
                                      : l10n.toolbarSearchPlaceholder;
                                  return p.isGlass
                                      ? FinRouteGlassPill(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: SizedBox(
                                            height: 44,
                                            child: TextField(
                                              controller: _searchCtrl,
                                              onChanged: (v) => context
                                                  .read<LedgerCubit>()
                                                  .setSearchQuery(v),
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodyMedium,
                                              decoration: InputDecoration(
                                                filled: false,
                                                hintText: searchHint,
                                                prefixIcon: Icon(
                                                  LucideIcons.search,
                                                  size: 17,
                                                  color: p.slate,
                                                ),
                                                suffixIcon:
                                                    state.searchQuery.isNotEmpty
                                                    ? IconButton(
                                                        onPressed: () {
                                                          _searchCtrl.clear();
                                                          context
                                                              .read<
                                                                LedgerCubit
                                                              >()
                                                              .setSearchQuery(
                                                                '',
                                                              );
                                                        },
                                                        icon: Icon(
                                                          LucideIcons.x,
                                                          size: 16,
                                                          color: p.slate,
                                                        ),
                                                      )
                                                    : null,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 11,
                                                    ),
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                              ),
                                            ),
                                          ),
                                        )
                                      : SizedBox(
                                          height: 44,
                                          child: TextField(
                                            controller: _searchCtrl,
                                            onChanged: (v) => context
                                                .read<LedgerCubit>()
                                                .setSearchQuery(v),
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                            decoration: InputDecoration(
                                              filled: true,
                                              fillColor: p.surface,
                                              hintText: searchHint,
                                              prefixIcon: Icon(
                                                LucideIcons.search,
                                                size: 17,
                                                color: p.slate,
                                              ),
                                              suffixIcon:
                                                  state.searchQuery.isNotEmpty
                                                  ? IconButton(
                                                      onPressed: () {
                                                        _searchCtrl.clear();
                                                        context
                                                            .read<LedgerCubit>()
                                                            .setSearchQuery('');
                                                      },
                                                      icon: Icon(
                                                        LucideIcons.x,
                                                        size: 16,
                                                        color: p.slate,
                                                      ),
                                                    )
                                                  : null,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 10,
                                                  ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius: AppRadii.input,
                                                borderSide: BorderSide(
                                                  color: p.rule,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusCycleButton(
                              filter: state.statusFilter,
                              onSelected: (f) => context
                                  .read<LedgerCubit>()
                                  .setStatusFilter(f),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 34,
                          child: ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              stops: [0.0, 0.90, 1.0],
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.transparent,
                              ],
                            ).createShader(bounds),
                            blendMode: BlendMode.dstIn,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.only(right: 20),
                              children: [
                                _FilterChipPill(
                                  label: l10n.quickCollectUnpaid,
                                  icon: LucideIcons.clock,
                                  selected: _unpaidOnlyThisWeek,
                                  onTap: () => setState(
                                    () => _unpaidOnlyThisWeek =
                                        !_unpaidOnlyThisWeek,
                                  ),
                                ),
                                if (firstUnpaidEntryIndex != null &&
                                    firstUnpaidCardIndex != null) ...[
                                  const SizedBox(width: 6),
                                  _FilterChipPill(
                                    label: isTelugu
                                        ? 'తదుపరి బాకీ'
                                        : 'Next unpaid',
                                    icon: LucideIcons.arrowDownRight,
                                    selected: false,
                                    onTap: () => unawaited(
                                      _jumpToNextUnpaid(
                                        flatEntryIndex: firstUnpaidEntryIndex!,
                                        cardIndex: firstUnpaidCardIndex!,
                                      ),
                                    ),
                                  ),
                                ],
                                if (unpaidWithWhatsApp.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  _FilterChipPill(
                                    label: isTelugu
                                        ? 'రిమైండ్ (${unpaidWithWhatsApp.length})'
                                        : 'Remind (${unpaidWithWhatsApp.length})',
                                    icon: LucideIcons.send,
                                    selected: false,
                                    onTap: () => unawaited(
                                      UnpaidReminderQueueSheet.show(
                                        context,
                                        unpaidCustomers: unpaidWithWhatsApp,
                                        activeWeek: activeWeek,
                                        previousWeek: prevWeek,
                                      ),
                                    ),
                                  ),
                                ],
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
                                      icon: LucideIcons.mapPin,
                                      selected: state.villageFilter == v.rowId,
                                      onTap: () {
                                        final next =
                                            state.villageFilter == v.rowId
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
                        ),
                      ],
                    ),
                  ),
                ),

                // Swipeable Grouped Banking Ledger or empty state
                if (flatEntries.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: LucideIcons.search,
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
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 114),
                    sliver: SliverList.builder(
                      itemCount: flatEntries.length,
                      itemBuilder: (context, idx) {
                        final entry = flatEntries[idx];
                        if (entry is _CollectSectionHeaderItem) {
                          return _VillageEditorialHeader(
                            section: entry.section,
                            showSwipeHint: idx == 0,
                            onAddCustomer: entry.section.rowId != null
                                ? () => widget.onOpenAddCustomer(
                                    villageRowId: entry.section.rowId,
                                    villageName: entry.section.name,
                                  )
                                : null,
                          );
                        }
                        final custItem = entry as _CollectCustomerItem;
                        final cust = custItem.customer;
                        final currPaid = cust.paymentForWeek(activeWeek.id);
                        final prevPaid = cust.paymentForWeek(prevWeek?.id);
                        final due = LedgerCalculator.balanceDue(cust);
                        final swipePayAmt = prevPaid > 0
                            ? prevPaid
                            : (due > 0 ? due + currPaid : 0.0);

                        return _QuickPaymentRow(
                          key: ValueKey<String>(
                            '${cust.rowId}_${activeWeek.id}',
                          ),
                          customer: cust,
                          activeWeek: activeWeek,
                          previousWeek: prevWeek,
                          focusNode: _focusNodeFor(custItem.flatIndex),
                          orderInVillage: custItem.orderInVillage,
                          isRollTop: custItem.isRollTop,
                          showTopPerforation: custItem.showTopPerforation,
                          prevRowIsHeader: custItem.prevRowIsHeader,
                          prevRowPaid: custItem.prevRowPaid,
                          isLastInGroup: custItem.isLastInGroup,
                          swipeQuickPayAmount:
                              swipePayAmt > 0 && swipePayAmt != currPaid
                              ? swipePayAmt
                              : null,
                          onSwipeQuickPay:
                              swipePayAmt > 0 && swipePayAmt != currPaid
                              ? () => _handleSwipeQuickPay(
                                  context: context,
                                  customer: cust,
                                  activeWeek: activeWeek,
                                  previousAmount: currPaid,
                                  nextAmount: swipePayAmt,
                                )
                              : null,
                          onSavePayment: (amount) =>
                              _handleInlineSaveWithReceipt(
                                context: context,
                                customer: cust,
                                activeWeek: activeWeek,
                                amount: amount,
                              ),
                          onLongPress: () => unawaited(
                            BorrowerActions.showLongPressMenu(
                              context,
                              customer: cust,
                              activeWeek: activeWeek,
                              previousWeek: prevWeek,
                              onOpenDetails: () =>
                                  widget.onOpenCustomerSheet(cust),
                              onRenew: () => widget.onOpenRenewCustomer(cust),
                            ),
                          ),
                          onAdvanceFocus: () => _focusNext(
                            custItem.flatIndex,
                            visibleCardIndex,
                          ),
                          onCall: PhoneFormatter.hasDialablePhone(cust.phone)
                              ? () => unawaited(
                                  launchUrl(
                                    Uri(
                                      scheme: 'tel',
                                      path: PhoneFormatter.digitsOnly(
                                        cust.phone,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                          onWhatsApp:
                              PhoneFormatter.hasWhatsAppPhone(cust.phone)
                              ? () => unawaited(
                                  _whatsAppReminder(context, cust, prevWeek),
                                )
                              : null,
                          onOpenDetails: () => widget.onOpenCustomerSheet(cust),
                          onRenew: () => widget.onOpenRenewCustomer(cust),
                        );
                      },
                    ),
                  ),
              ],
            ),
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
  const _CollectCustomerItem(
    this.customer,
    this.flatIndex, {
    required this.orderInVillage,
    required this.isRollTop,
    required this.showTopPerforation,
    required this.prevRowIsHeader,
    required this.prevRowPaid,
    required this.isLastInGroup,
  });

  final LedgerCustomer customer;
  final int flatIndex;
  final int orderInVillage;
  final bool isRollTop;
  final bool showTopPerforation;
  final bool prevRowIsHeader;
  final bool prevRowPaid;
  final bool isLastInGroup;
}

class _VillageEditorialHeader extends StatelessWidget {
  const _VillageEditorialHeader({
    required this.section,
    this.showSwipeHint = false,
    this.onAddCustomer,
  });

  final VillageSection section;
  final bool showSwipeHint;
  final VoidCallback? onAddCustomer;

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final topRadius = Radius.circular(p.isGlass ? 20 : 16);
    final borderColor = FinRouteReceiptColors.rollBorder(p);
    final headerBg = FinRouteReceiptColors.headerSurface(p);

    return Padding(
      padding: EdgeInsets.only(top: showSwipeHint ? 8 : 2),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
        decoration: BoxDecoration(
          color: headerBg,
          borderRadius: BorderRadius.vertical(top: topRadius),
          border: Border(
            top: BorderSide(color: borderColor),
            left: BorderSide(color: borderColor),
            right: BorderSide(color: borderColor),
          ),
        ),
        child: Row(
          children: [
            Icon(
              LucideIcons.mapPin,
              size: 14,
              color: p.accent,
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
                        color: p.ink,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: AppRadii.badge,
                    ),
                    child: Text(
                      '${section.customers.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: p.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showSwipeHint) ...[
                    const SizedBox(width: 6),
                    Icon(
                      LucideIcons.arrowLeftRight,
                      size: 12,
                      color: p.slateMuted,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isTelugu ? 'వారం' : 'Wk'} ${CurrencyFormatter.formatInr(section.weekCollected)}',
                  style: AppTypography.amount(
                    context,
                    fontSize: 11,
                    color: p.paidDark,
                  ),
                ),
                Text(
                  '${isTelugu ? 'బాకీ' : 'Due'} ${CurrencyFormatter.formatInr(section.balanceDue)}',
                  style: AppTypography.amount(
                    context,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: p.slate,
                  ),
                ),
              ],
            ),
            if (onAddCustomer != null) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: onAddCustomer,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: p.isGlass ? p.glassSurface : p.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: borderColor),
                  ),
                  child: Icon(
                    LucideIcons.userPlus,
                    size: 13.5,
                    color: p.accent,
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

class _QuickPaymentRow extends StatefulWidget {
  const _QuickPaymentRow({
    required this.customer,
    required this.activeWeek,
    required this.previousWeek,
    required this.focusNode,
    required this.orderInVillage,
    required this.isRollTop,
    required this.showTopPerforation,
    required this.prevRowIsHeader,
    required this.prevRowPaid,
    required this.isLastInGroup,
    required this.onSavePayment,
    required this.onAdvanceFocus,
    required this.onOpenDetails,
    required this.onRenew,
    this.onLongPress,
    this.swipeQuickPayAmount,
    this.onSwipeQuickPay,
    this.onCall,
    this.onWhatsApp,
    super.key,
  });

  final LedgerCustomer customer;
  final LedgerWeek activeWeek;
  final LedgerWeek? previousWeek;
  final FocusNode focusNode;
  final int orderInVillage;
  final bool isRollTop;
  final bool showTopPerforation;
  final bool prevRowIsHeader;
  final bool prevRowPaid;
  final bool isLastInGroup;
  final double? swipeQuickPayAmount;
  final VoidCallback? onSwipeQuickPay;
  final ValueChanged<double> onSavePayment;
  final VoidCallback onAdvanceFocus;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback onOpenDetails;
  final VoidCallback onRenew;
  final VoidCallback? onLongPress;

  @override
  State<_QuickPaymentRow> createState() => _QuickPaymentRowState();
}

class _QuickPaymentRowState extends State<_QuickPaymentRow> {
  late final TextEditingController _ctrl;
  bool _justSavedPulse = false;
  bool _isFocused = false;
  bool _editingPaid = false;
  Timer? _pulseTimer;

  double get _currentWeekPaid => widget.customer.paymentForWeek(
    widget.activeWeek.id,
  );

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: CurrencyFormatter.formatEditable(_currentWeekPaid),
    );
    _isFocused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _QuickPaymentRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      widget.focusNode.addListener(_handleFocusChange);
      _isFocused = widget.focusNode.hasFocus;
    }
    final oldAmt = oldWidget.customer.paymentForWeek(oldWidget.activeWeek.id);
    final newAmt = _currentWeekPaid;
    if (oldAmt != newAmt && !widget.focusNode.hasFocus) {
      _ctrl.text = CurrencyFormatter.formatEditable(newAmt);
    }
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final focused = widget.focusNode.hasFocus;
    if (focused != _isFocused) {
      setState(() {
        _isFocused = focused;
        if (!focused) {
          if (_editingPaid) {
            _ctrl.text = CurrencyFormatter.formatEditable(_currentWeekPaid);
          }
          _editingPaid = false;
        }
      });
    }
  }

  void _openPaidInlineEditor() {
    unawaited(HapticFeedback.selectionClick());
    final currentText = CurrencyFormatter.formatEditable(_currentWeekPaid);
    _ctrl
      ..text = currentText
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: currentText.length,
      );
    setState(() => _editingPaid = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.focusNode.canRequestFocus) {
        widget.focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    _pulseTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _triggerSavedPulse() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _pulseTimer?.cancel();
    setState(() => _justSavedPulse = true);
    _pulseTimer = Timer(const Duration(milliseconds: 520), () {
      if (mounted) setState(() => _justSavedPulse = false);
    });
  }

  void _commit(double amount, {bool advance = false}) {
    final safe = amount < 0 ? 0.0 : amount;
    if (safe != _currentWeekPaid) {
      unawaited(HapticFeedback.lightImpact());
      _triggerSavedPulse();
      widget.onSavePayment(safe);
    }
    if (_editingPaid && mounted) {
      setState(() => _editingPaid = false);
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
    final isTelugu = context.isTelugu;
    final p = context.palette;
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

    final displayName = widget.customer.name.isNotEmpty
        ? widget.customer.name
        : widget.customer.id;

    final baseStubBg = p.isGlass ? p.glassSurface : p.surface;
    final paidStubBg = p.isGlass
        ? Color.alphaBlend(
            p.paid.withValues(alpha: p.isDark ? 0.19 : 0.13),
            p.glassSurface,
          )
        : p.paidRowTint;
    final stubBg = _justSavedPulse
        ? p.paidSoft
        : (paidThisWeek ? paidStubBg : baseStubBg);
    final borderColor = FinRouteReceiptColors.rollBorder(p);

    // Compact Stamped Paid Receipt (~66dp) unless operator tapped to edit.
    final compactPaidView = paidThisWeek && !_editingPaid && !_isFocused;

    final Widget stubContent;
    if (compactPaidView) {
      stubContent = DecoratedBox(
        decoration: BoxDecoration(color: stubBg),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 9, 13, 9),
            child: Row(
              children: [
                // Compact emerald Paid receipt stamp
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: p.paidSoft,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: p.paidBorder),
                  ),
                  child: Icon(
                    LucideIcons.check,
                    size: 15,
                    color: p.paid,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: widget.onOpenDetails,
                    onLongPress: widget.onLongPress,
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontSize: 14.5,
                                  color: p.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 13.5,
                              color: p.slateMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              '#${widget.orderInVillage}',
                              style: AppTypography.amount(
                                context,
                                fontSize: 10.5,
                                color: p.paidDark,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                widget.customer.id,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  color: p.slate,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (widget.onCall != null) ...[
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: widget.onCall,
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.all(2.5),
                                  child: Icon(
                                    LucideIcons.phone,
                                    size: 12,
                                    color: p.accent,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 1-tap Paid Stamp Pill -> expands inline editor
                    InkWell(
                      onTap: _openPaidInlineEditor,
                      borderRadius: AppRadii.badge,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: p.isDark ? p.paidSoft : p.surface,
                          borderRadius: AppRadii.badge,
                          border: Border.all(color: p.paidBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              CurrencyFormatter.formatInr(_currentWeekPaid),
                              style: AppTypography.amount(
                                context,
                                fontSize: 13,
                                color: p.paidDark,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              LucideIcons.pencil,
                              size: 10.5,
                              color: p.paid,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (isPaidOff)
                      InkWell(
                        onTap: widget.onRenew,
                        child: Text(
                          l10n.actionRenewLoan,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            color: p.waitingDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      Text(
                        '${isTelugu ? 'బాకీ' : 'Bal'} ${CurrencyFormatter.formatInr(balance)}',
                        style: AppTypography.amount(
                          context,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.slate,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      final railColor = _isFocused
          ? p.accent
          : (paidThisWeek
                ? p.paid
                : (isPaidOff ? p.waiting : Colors.transparent));

      stubContent = DecoratedBox(
        decoration: BoxDecoration(
          color: _isFocused && !paidThisWeek
              ? Color.alphaBlend(
                  p.accent.withValues(alpha: p.isDark ? 0.08 : 0.03),
                  stubBg,
                )
              : stubBg,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 9, 13, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Compact Stop Number + Borrower Name/Meta + Due Balance
                    InkWell(
                      onTap: widget.onOpenDetails,
                      onLongPress: widget.onLongPress,
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _isFocused
                                  ? p.accentSoft
                                  : (paidThisWeek
                                        ? p.paidSoft
                                        : p.surfaceSubtle),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: _isFocused
                                    ? p.accentBorder
                                    : (paidThisWeek
                                          ? p.paidBorder
                                          : Colors.transparent),
                              ),
                            ),
                            child: Text(
                              '#${widget.orderInVillage}',
                              style: AppTypography.amount(
                                context,
                                fontSize: 10.5,
                                color: _isFocused
                                    ? p.accent
                                    : (paidThisWeek ? p.paidDark : p.slate),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontSize: 14.5,
                                          color: p.ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      LucideIcons.chevronRight,
                                      size: 13.5,
                                      color: p.slateMuted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1.5),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.customer.id,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall?.copyWith(
                                          fontSize: 10.5,
                                          color: p.slate,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (widget.onCall != null) ...[
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: widget.onCall,
                                        borderRadius: BorderRadius.circular(6),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: p.accentSoft,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Icon(
                                            LucideIcons.phone,
                                            size: 11,
                                            color: p.accent,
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                CurrencyFormatter.formatInr(balance),
                                style: AppTypography.amount(
                                  context,
                                  fontSize: 15,
                                  color: balance > 0 ? p.ink : p.paid,
                                ),
                              ),
                              if (isPaidOff)
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: StatusPill(
                                    tone: LoanStatusTone.paidOff,
                                  ),
                                )
                              else
                                Text(
                                  isTelugu ? 'బాకీ' : 'Due',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: p.slateMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Row 2: Compact 38dp Inline Payment Capsule
                    Container(
                      height: 38,
                      padding: const EdgeInsets.only(left: 11, right: 3.5),
                      decoration: BoxDecoration(
                        color: _isFocused
                            ? (p.isDark ? p.surfaceInput : p.surface)
                            : (paidThisWeek ? p.paidSoft : p.surfaceInput),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _isFocused
                              ? p.accent
                              : (paidThisWeek ? p.paidBorder : p.ruleStrong),
                          width: _isFocused ? 1.4 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '₹',
                            style: AppTypography.amount(
                              context,
                              fontSize: 14.5,
                              color: _isFocused
                                  ? p.accent
                                  : (paidThisWeek ? p.paidDark : p.slate),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              focusNode: widget.focusNode,
                              textAlign: TextAlign.left,
                              textInputAction: TextInputAction.next,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}$'),
                                ),
                              ],
                              style: AppTypography.amount(
                                context,
                                fontSize: 15,
                                color: paidThisWeek ? p.paidDark : p.ink,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: false,
                                hintText: '0',
                                hintStyle: AppTypography.amount(
                                  context,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: p.slateMuted,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 6,
                                ),
                              ),
                              onSubmitted: (raw) {
                                _commit(
                                  double.tryParse(raw.trim()) ?? 0,
                                  advance: true,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Material(
                            color: paidThisWeek
                                ? p.paid
                                : (_isFocused
                                      ? p.accent
                                      : (p.isDark
                                            ? p.accentSoft
                                            : (p.isGlass
                                                  ? const Color(0xDE131824)
                                                  : p.ink))),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: paidThisWeek || _isFocused
                                  ? BorderSide.none
                                  : BorderSide(
                                      color: p.isDark
                                          ? p.accentBorder
                                          : (p.isGlass
                                                ? Colors.white.withValues(
                                                    alpha: 0.42,
                                                  )
                                                : Colors.transparent),
                                    ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                _commit(
                                  double.tryParse(_ctrl.text.trim()) ?? 0,
                                  advance: true,
                                );
                              },
                              child: Container(
                                height: 30,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      paidThisWeek
                                          ? LucideIcons.check
                                          : LucideIcons.arrowRight,
                                      size: 12.5,
                                      color: paidThisWeek || _isFocused
                                          ? Colors.white
                                          : (p.isDark
                                                ? p.accentDark
                                                : Colors.white),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      l10n.actionSaveAndNext,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 11,
                                        color: paidThisWeek || _isFocused
                                            ? Colors.white
                                            : (p.isDark
                                                  ? p.accentDark
                                                  : Colors.white),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (showLastWk || showClear || isPaidOff) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 5,
                        children: [
                          if (showLastWk)
                            _PresetChip(
                              label: l10n.quickCollectLastWeek(
                                CurrencyFormatter.formatInr(prevWeekAmt),
                              ),
                              fg: p.accentDark,
                              bg: p.accentSoft,
                              border: p.accentBorder,
                              onTap: () => _applyPreset(prevWeekAmt),
                            ),
                          if (showClear)
                            _PresetChip(
                              label: l10n.quickCollectClear(
                                CurrencyFormatter.formatInr(clearAmount),
                              ),
                              fg: p.paidDark,
                              bg: p.paidSoft,
                              border: p.paidBorder,
                              onTap: () => _applyPreset(clearAmount),
                            ),
                          if (isPaidOff)
                            _PresetChip(
                              label: l10n.actionRenewLoan,
                              icon: LucideIcons.refreshCw,
                              fg: p.waitingDark,
                              bg: p.waitingSoft,
                              border: p.waitingBorder,
                              onTap: widget.onRenew,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (railColor != Colors.transparent)
                Positioned(
                  left: 3.5,
                  top: 8,
                  bottom: 8,
                  width: 3,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: railColor,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final endActions = <Widget>[
      if (widget.onCall != null)
        SlidableAction(
          onPressed: (_) => widget.onCall?.call(),
          backgroundColor: AppColors.royalIndigo,
          foregroundColor: Colors.white,
          icon: LucideIcons.phone,
          label: l10n.actionCall,
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
      if (widget.onWhatsApp != null)
        SlidableAction(
          onPressed: (_) => widget.onWhatsApp?.call(),
          backgroundColor: AppColors.paid,
          foregroundColor: Colors.white,
          icon: LucideIcons.messageCircle,
          label: 'WA',
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
      SlidableAction(
        onPressed: (_) => widget.onOpenDetails(),
        backgroundColor: AppColors.auroraViolet,
        foregroundColor: Colors.white,
        icon: LucideIcons.chevronRight,
        label: isTelugu ? 'వివరాలు' : 'Info',
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
    ];

    final slidable = Slidable(
      key: ValueKey<String>(
        'slidable_collect_${widget.customer.rowId}_${widget.activeWeek.id}',
      ),
      groupTag: 'collect_rows',
      startActionPane:
          widget.onSwipeQuickPay != null && widget.swipeQuickPayAmount != null
          ? ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.34,
              children: [
                SlidableAction(
                  onPressed: (_) {
                    _triggerSavedPulse();
                    widget.onSwipeQuickPay?.call();
                  },
                  backgroundColor: AppColors.paid,
                  foregroundColor: Colors.white,
                  icon: LucideIcons.zap,
                  label: CurrencyFormatter.formatInr(
                    widget.swipeQuickPayAmount!,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
              ],
            )
          : null,
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: endActions.length == 3
            ? 0.62
            : (endActions.length == 2 ? 0.44 : 0.25),
        children: endActions,
      ),
      child: stubContent,
    );

    final topRadius = Radius.circular(p.isGlass ? 20 : 16);
    final prevPerfSurface = widget.prevRowIsHeader
        ? FinRouteReceiptColors.headerSurface(p)
        : (widget.prevRowPaid ? paidStubBg : baseStubBg);

    final rollBody = Container(
      decoration: BoxDecoration(
        color: stubBg,
        borderRadius: widget.isRollTop
            ? BorderRadius.vertical(top: topRadius)
            : BorderRadius.zero,
        border: Border(
          left: BorderSide(color: borderColor),
          right: BorderSide(color: borderColor),
          top: widget.isRollTop
              ? BorderSide(color: borderColor)
              : BorderSide.none,
        ),
      ),
      child: widget.isRollTop
          ? ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular((p.isGlass ? 20 : 16) - 1),
              ),
              child: slidable,
            )
          : ClipRect(child: slidable),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showTopPerforation)
          FinRouteReceiptPerforation(
            topSurfaceColor: prevPerfSurface,
            bottomSurfaceColor: stubBg,
          ),
        rollBody,
        if (widget.isLastInGroup) ...[
          FinRouteReceiptSerratedEdge(surfaceColor: stubBg),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.fg,
    required this.bg,
    required this.border,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color fg;
  final Color bg;
  final Color border;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.badge,
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 11.5, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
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
    final p = context.palette;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 13,
              color: selected ? AppColors.vaultSky : p.slate,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: selected ? Colors.white : p.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (p.isGlass) {
      return FinRouteGlassPill(
        borderRadius: AppRadii.badge,
        tintColor: selected
            ? AppColors.royalIndigo.withValues(alpha: 0.86)
            : p.glassSurface,
        rimTint: selected ? Colors.white : null,
        elevated: false,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.badge,
            child: Center(widthFactor: 1, child: content),
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryActionGradient : null,
          color: selected ? null : p.surface,
          borderRadius: AppRadii.badge,
          border: Border.all(
            color: selected ? Colors.transparent : p.rule,
          ),
          boxShadow: selected ? AppColors.pillShadow : null,
        ),
        child: content,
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

  Future<void> _openFilterSheet(BuildContext context) async {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final picked = await showFinRouteActionSheet<CustomerStatusFilter>(
      context: context,
      title: isTelugu ? 'స్థితి ద్వారా ఫిల్టర్ చేయండి' : 'Filter by status',
      selectedValue: filter,
      options: [
        FinRoutePickerOption<CustomerStatusFilter>(
          value: CustomerStatusFilter.all,
          label: l10n.toolbarAllStatuses,
          subtitle: isTelugu
              ? 'అన్ని యాక్టివ్ & పూర్తయిన లోన్లు'
              : 'Show active and paid-off borrowers',
          dotColor: p.accent,
        ),
        FinRoutePickerOption<CustomerStatusFilter>(
          value: CustomerStatusFilter.active,
          label: l10n.toolbarActiveOnly,
          subtitle: isTelugu
              ? 'ఇంకా బాకీ ఉన్న కస్టమర్లు మాత్రమే'
              : 'Borrowers with remaining balance',
          dotColor: p.waiting,
        ),
        FinRoutePickerOption<CustomerStatusFilter>(
          value: CustomerStatusFilter.paidOff,
          label: l10n.toolbarPaidOffOnly,
          subtitle: isTelugu
              ? 'పూర్తిగా చెల్లించిన లోన్లు మాత్రమే'
              : 'Loans settled in full',
          dotColor: p.paid,
        ),
      ],
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final active = filter != CustomerStatusFilter.all;
    final label = switch (filter) {
      CustomerStatusFilter.all => l10n.toolbarAllStatuses,
      CustomerStatusFilter.active => l10n.statusActive,
      CustomerStatusFilter.paidOff => l10n.statusPaidOff,
    };

    final triggerRadius = p.isGlass
        ? BorderRadius.circular(20)
        : AppRadii.input;
    final buttonRow = SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.slidersHorizontal,
              size: 14.5,
              color: active ? p.accent : p.slate,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: active ? p.accent : p.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronsUpDown,
              size: 13.5,
              color: active ? p.accent : p.slateMuted,
            ),
          ],
        ),
      ),
    );

    if (p.isGlass) {
      return FinRoutePressScale(
        child: FinRouteGlassPill(
          borderRadius: triggerRadius,
          tintColor: active ? p.accentSoft : p.glassSurface,
          rimTint: active ? p.accent : null,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => unawaited(_openFilterSheet(context)),
              borderRadius: triggerRadius,
              child: buttonRow,
            ),
          ),
        ),
      );
    }

    return FinRoutePressScale(
      child: Material(
        color: active ? p.accentSoft : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: triggerRadius,
          side: BorderSide(
            color: active ? p.accent : p.rule,
          ),
        ),
        child: InkWell(
          onTap: () => unawaited(_openFilterSheet(context)),
          borderRadius: triggerRadius,
          child: buttonRow,
        ),
      ),
    );
  }
}
