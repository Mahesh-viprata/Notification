import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/borrower_actions.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:finroute_collect/features/ledger/presentation/widgets/route_management_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';
import 'package:url_launcher/url_launcher.dart';

/// Portfolio overview & route directory tab achieving full 1:1 parity with the
/// live web app:
/// - Ruled KPI summary panel (Original Capital, Payable, Collections, Balance, Net Cash)
/// - Horizontally scrollable Quick Actions bar (Add Customer/Week/Village, Archive, History, Periods, PDF, CSV, Backup, Lender, Guide)
/// - Instant search + Status filter + Village filter pills
/// - Rich collapsible village cards (Call/WhatsApp, Original Capital, Given Date, Renew, Village Rename/Move/Delete)
/// - Full 14-column Sticky 2D Spreadsheet Table (`Full Table`) with inline Actions (`↑ ↓ Renew Delete`), Call/WhatsApp links, Totals row, AND 6 aligned Weekly Cash Settlement footer rows!
class LedgerDirectoryTab extends StatefulWidget {
  const LedgerDirectoryTab({
    required this.onOpenCustomerSheet,
    required this.onOpenAddCustomer,
    required this.onOpenEditCustomer,
    required this.onOpenRenewCustomer,
    required this.onOpenDeleteCustomer,
    required this.onOpenEditWeekOneDate,
    required this.onOpenAddVillage,
    required this.onOpenAddWeek,
    required this.onOpenBatchArchive,
    required this.onOpenArchive,
    required this.onOpenHistory,
    required this.onOpenPeriods,
    required this.onOpenLenderProfile,
    required this.onOpenGuide,
    required this.onExportPdf,
    required this.onExportCsv,
    required this.onExportBackup,
    required this.onJumpToCashWeek,
    this.busyExportKey,
    this.scrollController,
    super.key,
  });

  final ScrollController? scrollController;
  final ValueChanged<LedgerCustomer> onOpenCustomerSheet;
  final void Function({String? villageRowId, String? villageName})
  onOpenAddCustomer;
  final ValueChanged<LedgerCustomer> onOpenEditCustomer;
  final ValueChanged<LedgerCustomer> onOpenRenewCustomer;
  final ValueChanged<LedgerCustomer> onOpenDeleteCustomer;
  final VoidCallback onOpenEditWeekOneDate;
  final VoidCallback onOpenAddVillage;
  final VoidCallback onOpenAddWeek;
  final VoidCallback onOpenBatchArchive;
  final VoidCallback onOpenArchive;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPeriods;
  final VoidCallback onOpenLenderProfile;
  final VoidCallback onOpenGuide;
  final VoidCallback onExportPdf;
  final VoidCallback onExportCsv;
  final VoidCallback onExportBackup;
  final ValueChanged<String> onJumpToCashWeek;
  final String? busyExportKey;

  @override
  State<LedgerDirectoryTab> createState() => _LedgerDirectoryTabState();
}

class _LedgerDirectoryTabState extends State<LedgerDirectoryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _collapsedVillages = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _callCustomer(BuildContext context, String phone) async {
    final digits = PhoneFormatter.digitsOnly(phone);
    if (digits.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: digits));
  }

  Future<void> _whatsAppCustomer(
    BuildContext context,
    LedgerCustomer customer,
    List<LedgerWeek> openWeeks,
  ) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return;

    var suggested = 0.0;
    for (var i = openWeeks.length - 1; i >= 0; i--) {
      final paid = customer.paymentForWeek(openWeeks[i].id);
      if (paid > 0) {
        suggested = paid;
        break;
      }
    }
    final due = LedgerCalculator.balanceDue(customer);
    final msg = context.l10n.whatsappPaymentReminder(
      customer.name.isNotEmpty ? customer.name : customer.id,
      CurrencyFormatter.formatInr(suggested > 0 ? suggested : due),
      CurrencyFormatter.formatInr(due),
    );
    await launchUrl(
      Uri.https('wa.me', '/91$ten', {'text': msg}),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _confirmDeleteVillage(
    BuildContext context,
    LedgerCustomer divider,
  ) async {
    final name = divider.villageName.isNotEmpty
        ? divider.villageName
        : divider.name;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.isTelugu
          ? 'గ్రామం శీర్షిక తొలగించు'
          : 'Delete village heading',
      message: context.isTelugu
          ? '"$name" శీర్షికను తొలగించాలా? దాని కింద ఉన్న కస్టమర్లు అలాగే ఉంటారు.'
          : 'Delete the "$name" village divider? Customers below it will stay in the ledger.',
      confirmLabel: context.l10n.actionDelete,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<LedgerCubit>().deleteCustomerToArchive(
        customer: divider,
        reason: 'Village divider deleted',
      );
    }
  }

  void _openCellPaymentEditor(
    BuildContext context,
    LedgerCustomer customer,
    LedgerWeek week,
    LedgerWeek? prevWeek,
  ) {
    final current = customer.paymentForWeek(week.id);
    final prevAmt = prevWeek != null
        ? customer.paymentForWeek(prevWeek.id)
        : 0.0;
    final clearAmt = LedgerCalculator.balanceDue(customer) + current;

    final ctrl = TextEditingController(
      text: CurrencyFormatter.formatEditable(current),
    );
    unawaited(
      showAppBottomSheet<void>(
        context: context,
        title: customer.name.isNotEmpty ? customer.name : customer.id,
        subtitle: week.date.isNotEmpty
            ? '${week.label} (${week.date})'
            : week.label,
        builder: (sheetCtx) {
          void saveAndClose(double amt) {
            unawaited(
              context.read<LedgerCubit>().updatePayment(
                customerRowId: customer.rowId,
                weekId: week.id,
                amount: amt < 0 ? 0 : amt,
              ),
            );
            Navigator.of(sheetCtx).pop();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinRouteAmountField(
                label: context.isTelugu
                    ? 'చెల్లింపు మొత్తం (₹)'
                    : 'Payment amount (₹)',
                controller: ctrl,
                highlightedPaid: current > 0,
                onSubmitted: (val) =>
                    saveAndClose(double.tryParse(val.trim()) ?? 0),
              ),
              if (prevAmt > 0 || clearAmt > 0) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (prevAmt > 0 && prevAmt != current)
                      ActionChip(
                        label: Text(
                          context.l10n.quickCollectLastWeek(
                            CurrencyFormatter.formatInr(prevAmt),
                          ),
                        ),
                        backgroundColor: context.palette.accentSoft,
                        labelStyle: TextStyle(
                          color: context.palette.accentDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onPressed: () => saveAndClose(prevAmt),
                      ),
                    if (clearAmt > 0 && clearAmt != current)
                      ActionChip(
                        label: Text(
                          context.l10n.quickCollectClear(
                            CurrencyFormatter.formatInr(clearAmt),
                          ),
                        ),
                        backgroundColor: context.palette.paidSoft,
                        labelStyle: TextStyle(
                          color: context.palette.paidDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onPressed: () => saveAndClose(clearAmt),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FinRouteButton(
                label: context.l10n.actionSave,
                expand: true,
                onPressed: () =>
                    saveAndClose(double.tryParse(ctrl.text.trim()) ?? 0),
              ),
            ],
          );
        },
      ).whenComplete(ctrl.dispose),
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

        final kpis = state.kpis;
        final openWeeks = state.openWeeks;
        final filtered = state.filteredCustomers;
        final villages = state.villages;
        final dividerByRowId = <String, LedgerCustomer>{
          for (final c in state.snapshot.customers)
            if (c.isVillageDivider) c.rowId: c,
        };

        if (_searchCtrl.text != state.searchQuery) {
          _searchCtrl.value = TextEditingValue(
            text: state.searchQuery,
            selection: TextSelection.collapsed(
              offset: state.searchQuery.length,
            ),
          );
        }

        final hasFilter =
            state.searchQuery.trim().isNotEmpty ||
            state.statusFilter != CustomerStatusFilter.all ||
            state.villageFilter != 'all';
        final visibleBorrowerRowIds = hasFilter
            ? filtered
                  .where((c) => !c.isVillageDivider)
                  .map((c) => c.rowId)
                  .toList()
            : null;

        if (state.ledgerViewMode == LedgerViewMode.matrix) {
          return Column(
            children: [
              _buildQuickActionsStrip(context, state, compact: true),
              _buildControlsBar(context, state, villages),
              Expanded(
                child: filtered.isEmpty
                    ? RefreshIndicator(
                        color: context.palette.accent,
                        onRefresh: () =>
                            context.read<LedgerCubit>().refreshFromCloud(),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: AppEmptyState(
                                icon: LucideIcons.bookOpen,
                                title: l10n.tableNoCustomersFound,
                                description: isTelugu
                                    ? 'కొత్త కస్టమర్‌ను చేర్చండి లేదా ఫిల్టర్ మార్చండి.'
                                    : 'Add your first borrower or adjust your search filters.',
                                actionLabel: l10n.actionAddCustomer,
                                onAction: () => widget.onOpenAddCustomer(),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _FullMatrixGrid(
                        customers: filtered,
                        weeks: openWeeks,
                        reconciliation: state.openReconciliation,
                        hasClosedPeriods: state.hasClosedPeriods,
                        collapsedVillageRowIds: _collapsedVillages,
                        onToggleVillageCollapse: (divider) {
                          setState(() {
                            if (_collapsedVillages.contains(divider.rowId)) {
                              _collapsedVillages.remove(divider.rowId);
                            } else {
                              _collapsedVillages.add(divider.rowId);
                            }
                          });
                        },
                        onTapCustomer: widget.onOpenCustomerSheet,
                        onTapEditCustomer: widget.onOpenEditCustomer,
                        onTapRenewCustomer: widget.onOpenRenewCustomer,
                        onTapDeleteCustomer: widget.onOpenDeleteCustomer,
                        onTapCall: (c) =>
                            unawaited(_callCustomer(context, c.phone)),
                        onTapWhatsApp: (c) => unawaited(
                          _whatsAppCustomer(context, c, openWeeks),
                        ),
                        onTapWeekCell: (c, w, prev) =>
                            _openCellPaymentEditor(context, c, w, prev),
                        onTapWeekOneDate: widget.onOpenEditWeekOneDate,
                        onMoveRow: (rowId, delta, {isDivider = false}) =>
                            unawaited(
                              context.read<LedgerCubit>().moveRow(
                                rowId: rowId,
                                delta: delta,
                                visibleRowIds: isDivider
                                    ? null
                                    : visibleBorrowerRowIds,
                              ),
                            ),
                        onRenameVillage: (divider) => unawaited(
                          RenameVillageSheet.show(
                            context,
                            dividerRowId: divider.rowId,
                            currentName: divider.villageName.isNotEmpty
                                ? divider.villageName
                                : divider.name,
                          ),
                        ),
                        onAddCustomerInVillage: (divider) =>
                            widget.onOpenAddCustomer(
                              villageRowId: divider.rowId,
                              villageName: divider.villageName.isNotEmpty
                                  ? divider.villageName
                                  : divider.name,
                            ),
                        onDeleteVillage: (divider) => unawaited(
                          _confirmDeleteVillage(context, divider),
                        ),
                        onTapCashWeek: widget.onJumpToCashWeek,
                      ),
              ),
            ],
          );
        }

        final sections = LedgerCalculator.groupByVillage(
          customers: filtered,
          selectedWeekId: state.activeCollectWeek?.id,
          generalLabel: l10n.quickCollectGeneral,
        );

        final flatEntries = <_DirectoryItem>[];
        for (final sec in sections) {
          final showHeader = !sec.isDefault || sections.length > 1;
          final collapsed = _collapsedVillages.contains(sec.id);
          if (showHeader) {
            flatEntries.add(_DirectorySectionItem(sec, collapsed: collapsed));
          }
          if (!collapsed) {
            for (var i = 0; i < sec.customers.length; i++) {
              final prevPaidOff =
                  i > 0 &&
                  LedgerCalculator.statusOf(sec.customers[i - 1]) == 'Paid Off';
              flatEntries.add(
                _DirectoryCustomerItem(
                  sec.customers[i],
                  orderInVillage: i + 1,
                  isRollTop: i == 0 && !showHeader,
                  showTopPerforation: i > 0 || showHeader,
                  prevRowIsHeader: i == 0 && showHeader,
                  prevRowPaidOff: prevPaidOff,
                  isLastInGroup: i == sec.customers.length - 1,
                ),
              );
            }
          }
        }

        return RefreshIndicator(
          color: context.palette.accent,
          onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
          child: SlidableAutoCloseBehavior(
            child: CustomScrollView(
              controller: widget.scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Ruled KPI Summary Panel with integrated Active / Paid Off counts
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: RuledSummaryPanel(
                      originalCapital: kpis.originalCapital,
                      totalPayable: kpis.totalPayable,
                      totalCollections: kpis.totalCollections,
                      balanceDue: kpis.balanceDue,
                      netCashInHand: kpis.netCashInHand,
                      activeCount: kpis.activeCount,
                      paidOffCount: kpis.paidOffCount,
                    ),
                  ),
                ),

                // Interactive Weekly Collection Trend Chart
                if (state.openReconciliation.computedWeeks.length >= 2)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: WeeklyCollectionTrendCard(
                        weeks: state.openReconciliation.computedWeeks,
                        title: isTelugu
                            ? 'వారపు వసూళ్ల ధోరణి'
                            : 'Weekly collections',
                        subtitle: isTelugu
                            ? 'వివరాలు చూడటానికి నొక్కండి'
                            : 'Tap any week to inspect',
                      ),
                    ),
                  ),

                // Quick Actions Ribbon (1-tap access to ALL web toolbar tools)
                SliverToBoxAdapter(
                  child: _buildQuickActionsStrip(context, state),
                ),

                // Controls & filters (Cards/Table, Archive pill, Search, Status, Villages)
                SliverToBoxAdapter(
                  child: _buildControlsBar(context, state, villages),
                ),

                if (flatEntries.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: LucideIcons.bookOpen,
                      title: l10n.tableNoCustomersFound,
                      description: isTelugu
                          ? 'కొత్త కస్టమర్‌ను చేర్చండి లేదా ఫిల్టర్ మార్చండి.'
                          : 'Add your first borrower or adjust your search filters.',
                      actionLabel: l10n.actionAddCustomer,
                      onAction: () => widget.onOpenAddCustomer(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 114),
                    sliver: SliverList.builder(
                      addAutomaticKeepAlives: false,
                      itemCount: flatEntries.length,
                      itemBuilder: (context, idx) {
                        final item = flatEntries[idx];
                        if (item is _DirectorySectionItem) {
                          final divider = item.section.rowId != null
                              ? dividerByRowId[item.section.rowId!]
                              : null;
                          return _CollapsibleVillageHeader(
                            section: item.section,
                            collapsed: item.collapsed,
                            onToggle: () {
                              setState(() {
                                if (item.collapsed) {
                                  _collapsedVillages.remove(item.section.id);
                                } else {
                                  _collapsedVillages.add(item.section.id);
                                }
                              });
                            },
                            onAddHere: item.section.rowId != null
                                ? () => widget.onOpenAddCustomer(
                                    villageRowId: item.section.rowId,
                                    villageName: item.section.name,
                                  )
                                : null,
                            onRename: divider != null
                                ? () => unawaited(
                                    RenameVillageSheet.show(
                                      context,
                                      dividerRowId: divider.rowId,
                                      currentName: item.section.name,
                                    ),
                                  )
                                : null,
                            onMoveUp: divider != null
                                ? () => unawaited(
                                    context.read<LedgerCubit>().moveRow(
                                      rowId: divider.rowId,
                                      delta: -1,
                                    ),
                                  )
                                : null,
                            onMoveDown: divider != null
                                ? () => unawaited(
                                    context.read<LedgerCubit>().moveRow(
                                      rowId: divider.rowId,
                                      delta: 1,
                                    ),
                                  )
                                : null,
                            onDelete: divider != null
                                ? () => unawaited(
                                    _confirmDeleteVillage(context, divider),
                                  )
                                : null,
                          );
                        }
                        final custItem = item as _DirectoryCustomerItem;
                        final cust = custItem.customer;
                        return _BorrowerDirectoryRow(
                          customer: cust,
                          openWeeks: openWeeks,
                          reorderMode: state.reorderMode,
                          orderInVillage: custItem.orderInVillage,
                          isRollTop: custItem.isRollTop,
                          showTopPerforation: custItem.showTopPerforation,
                          prevRowIsHeader: custItem.prevRowIsHeader,
                          prevRowPaidOff: custItem.prevRowPaidOff,
                          isLastInGroup: custItem.isLastInGroup,
                          onTap: () => widget.onOpenCustomerSheet(cust),
                          onLongPress: () => unawaited(
                            BorrowerActions.showLongPressMenu(
                              context,
                              customer: cust,
                              activeWeek: state.activeCollectWeek,
                              previousWeek: state.previousCollectWeek,
                              onOpenDetails: () =>
                                  widget.onOpenCustomerSheet(cust),
                              onEdit: () => widget.onOpenEditCustomer(cust),
                              onRenew: () => widget.onOpenRenewCustomer(cust),
                            ),
                          ),
                          onEdit: () => widget.onOpenEditCustomer(cust),
                          onCall: PhoneFormatter.hasDialablePhone(cust.phone)
                              ? () => unawaited(
                                  _callCustomer(context, cust.phone),
                                )
                              : null,
                          onWhatsApp:
                              PhoneFormatter.hasWhatsAppPhone(cust.phone)
                              ? () => unawaited(
                                  _whatsAppCustomer(context, cust, openWeeks),
                                )
                              : null,
                          onRenew: () => widget.onOpenRenewCustomer(cust),
                          onMoveUp: () => unawaited(
                            context.read<LedgerCubit>().moveRow(
                              rowId: cust.rowId,
                              delta: -1,
                              visibleRowIds: visibleBorrowerRowIds,
                            ),
                          ),
                          onMoveDown: () => unawaited(
                            context.read<LedgerCubit>().moveRow(
                              rowId: cust.rowId,
                              delta: 1,
                              visibleRowIds: visibleBorrowerRowIds,
                            ),
                          ),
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

  Widget _buildQuickActionsStrip(
    BuildContext context,
    LedgerState state, {
    bool compact = false,
  }) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final archiveCount = state.snapshot.archive.length;
    final busy = widget.busyExportKey;

    return Padding(
      padding: EdgeInsets.only(top: compact ? 6 : 0, bottom: 6),
      child: SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          children: [
            _QuickActionChip(
              icon: LucideIcons.userPlus,
              label: isTelugu ? 'కస్టమర్' : 'Add customer',
              primary: true,
              onTap: () => widget.onOpenAddCustomer(),
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.calendarPlus,
              label: l10n.actionAddWeek,
              onTap: widget.onOpenAddWeek,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.mapPinPlus,
              label: l10n.actionAddVillage,
              onTap: widget.onOpenAddVillage,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.archive,
              label: '${isTelugu ? 'ఆర్కైవ్' : 'Archive'} ($archiveCount)',
              onTap: widget.onOpenArchive,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.refreshCw,
              label: l10n.actionArchiveRenew,
              onTap: widget.onOpenBatchArchive,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.history,
              label: l10n.actionHistory,
              onTap: widget.onOpenHistory,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.calendarRange,
              label: l10n.actionPeriods,
              onTap: widget.onOpenPeriods,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.fileText,
              label: 'PDF',
              busy: busy == 'pdf',
              onTap: widget.onExportPdf,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.fileSpreadsheet,
              label: 'CSV',
              busy: busy == 'csv',
              onTap: widget.onExportCsv,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.download,
              label: isTelugu ? 'బ్యాకప్' : 'My data',
              busy: busy == 'backup',
              onTap: widget.onExportBackup,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.store,
              label: l10n.actionLenderDetails,
              onTap: widget.onOpenLenderProfile,
            ),
            const SizedBox(width: 8),
            _QuickActionChip(
              icon: LucideIcons.bookOpen,
              label: l10n.actionGuide,
              onTap: widget.onOpenGuide,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsBar(
    BuildContext context,
    LedgerState state,
    List<VillageOption> villages,
  ) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final isMatrix = state.ledgerViewMode == LedgerViewMode.matrix;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unified Command Toolbar: Cards/Full table + Reorder + Status Filter
          Row(
            children: [
              Expanded(
                child: FinRouteSegmentedControl<LedgerViewMode>(
                  height: 36,
                  expand: true,
                  selectedValue: state.ledgerViewMode,
                  onChanged: (mode) =>
                      context.read<LedgerCubit>().setLedgerViewMode(mode),
                  options: [
                    FinRouteSegmentOption<LedgerViewMode>(
                      value: LedgerViewMode.cards,
                      label: isTelugu ? 'కార్డులు' : 'Cards',
                      icon: LucideIcons.layoutList,
                    ),
                    FinRouteSegmentOption<LedgerViewMode>(
                      value: LedgerViewMode.matrix,
                      label: isTelugu ? 'పూర్తి పట్టిక' : 'Full table',
                      icon: LucideIcons.table2,
                    ),
                  ],
                ),
              ),
              if (!isMatrix) ...[
                const SizedBox(width: 7),
                IconButton(
                  onPressed: () =>
                      context.read<LedgerCubit>().toggleReorderMode(),
                  icon: Icon(
                    LucideIcons.arrowUpDown,
                    size: 15,
                    color: state.reorderMode
                        ? context.palette.accent
                        : context.palette.slate,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: state.reorderMode
                        ? context.palette.accentSoft
                        : (context.palette.isGlass
                              ? context.palette.glassSurface
                              : context.palette.surface),
                    side: BorderSide(
                      color: state.reorderMode
                          ? context.palette.accent
                          : (context.palette.isGlass
                                ? context.palette.glassBorder
                                : context.palette.rule),
                    ),
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                  ),
                  tooltip: isTelugu ? 'క్రమం మార్చు' : 'Reorder route',
                ),
              ],
              const SizedBox(width: 7),
              _LedgerStatusFilterButton(
                filter: state.statusFilter,
                onSelected: (f) =>
                    context.read<LedgerCubit>().setStatusFilter(f),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (context.palette.isGlass)
            FinRouteGlassPill(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) =>
                      context.read<LedgerCubit>().setSearchQuery(v),
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: l10n.toolbarSearchPlaceholder,
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: 16,
                      color: context.palette.slate,
                    ),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              context.read<LedgerCubit>().setSearchQuery('');
                            },
                            icon: Icon(
                              LucideIcons.x,
                              size: 15,
                              color: context.palette.slate,
                            ),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => context.read<LedgerCubit>().setSearchQuery(v),
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: context.palette.surface,
                  hintText: l10n.toolbarSearchPlaceholder,
                  prefixIcon: Icon(
                    LucideIcons.search,
                    size: 16,
                    color: context.palette.slate,
                  ),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            context.read<LedgerCubit>().setSearchQuery('');
                          },
                          icon: Icon(
                            LucideIcons.x,
                            size: 15,
                            color: context.palette.slate,
                          ),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadii.input,
                    borderSide: BorderSide(color: context.palette.rule),
                  ),
                ),
              ),
            ),
          if (villages.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _MiniChip(
                    label:
                        '${l10n.toolbarAllVillages} (${state.kpis.totalCustomers})',
                    selected: state.villageFilter == 'all',
                    onTap: () =>
                        context.read<LedgerCubit>().setVillageFilter('all'),
                  ),
                  for (final v in villages) ...[
                    const SizedBox(width: 6),
                    _MiniChip(
                      label: v.name,
                      selected: state.villageFilter == v.rowId,
                      onTap: () {
                        final next = state.villageFilter == v.rowId
                            ? 'all'
                            : v.rowId;
                        context.read<LedgerCubit>().setVillageFilter(next);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

sealed class _DirectoryItem {
  const _DirectoryItem();
}

final class _DirectorySectionItem extends _DirectoryItem {
  const _DirectorySectionItem(this.section, {required this.collapsed});
  final VillageSection section;
  final bool collapsed;
}

final class _DirectoryCustomerItem extends _DirectoryItem {
  const _DirectoryCustomerItem(
    this.customer, {
    required this.orderInVillage,
    required this.isRollTop,
    required this.showTopPerforation,
    required this.prevRowIsHeader,
    required this.prevRowPaidOff,
    required this.isLastInGroup,
  });

  final LedgerCustomer customer;
  final int orderInVillage;
  final bool isRollTop;
  final bool showTopPerforation;
  final bool prevRowIsHeader;
  final bool prevRowPaidOff;
  final bool isLastInGroup;
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = primary ? Colors.white : p.ink;
    final iconColor = primary ? AppColors.vaultSky : p.accent;

    return FinRoutePressScale(
      enabled: !busy,
      pressedScale: 0.96,
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: AppRadii.badge,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: primary ? AppColors.primaryActionGradient : null,
            color: primary ? null : (p.isGlass ? p.glassSurface : p.surface),
            borderRadius: AppRadii.badge,
            border: Border.all(
              color: primary
                  ? (p.isGlass
                        ? Colors.white.withValues(alpha: 0.42)
                        : Colors.transparent)
                  : (p.isGlass ? p.glassBorder : p.rule),
              width: p.isGlass ? 1.2 : 1.0,
            ),
            boxShadow: primary ? AppColors.pillShadow : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: iconColor,
                  ),
                )
              else
                Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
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

class _LedgerStatusFilterButton extends StatelessWidget {
  const _LedgerStatusFilterButton({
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
    final label = switch (filter) {
      CustomerStatusFilter.all => l10n.toolbarAllStatuses,
      CustomerStatusFilter.active => l10n.statusActive,
      CustomerStatusFilter.paidOff => l10n.statusPaidOff,
    };
    final active = filter != CustomerStatusFilter.all;

    return FinRoutePressScale(
      child: Material(
        color: active ? p.accentSoft : (p.isGlass ? p.glassSurface : p.surface),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.input,
          side: BorderSide(
            color: active ? p.accent : (p.isGlass ? p.glassBorder : p.rule),
          ),
        ),
        child: InkWell(
          onTap: () => unawaited(_openFilterSheet(context)),
          borderRadius: AppRadii.input,
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.slidersHorizontal,
                    size: 13.5,
                    color: active ? p.accent : p.slate,
                  ),
                  const SizedBox(width: 5),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 74),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        color: active ? p.accent : p.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    LucideIcons.chevronsUpDown,
                    size: 13,
                    color: active ? p.accent : p.slateMuted,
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

class _CollapsibleVillageHeader extends StatelessWidget {
  const _CollapsibleVillageHeader({
    required this.section,
    required this.collapsed,
    required this.onToggle,
    this.onAddHere,
    this.onRename,
    this.onMoveUp,
    this.onMoveDown,
    this.onDelete,
  });

  final VillageSection section;
  final bool collapsed;
  final VoidCallback onToggle;
  final VoidCallback? onAddHere;
  final VoidCallback? onRename;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final hasMenu = onRename != null || onMoveUp != null || onDelete != null;

    final isClosedCard = collapsed || section.customers.isEmpty;
    final radius = Radius.circular(p.isGlass ? 20 : 16);
    final borderColor = FinRouteReceiptColors.rollBorder(p);
    final headerBg = FinRouteReceiptColors.headerSurface(p);

    return Padding(
      padding: EdgeInsets.only(top: 6, bottom: isClosedCard ? 10 : 0),
      child: Container(
        decoration: BoxDecoration(
          color: headerBg,
          borderRadius: isClosedCard
              ? BorderRadius.all(radius)
              : BorderRadius.vertical(top: radius),
          border: isClosedCard
              ? Border.all(color: borderColor)
              : Border(
                  top: BorderSide(color: borderColor),
                  left: BorderSide(color: borderColor),
                  right: BorderSide(color: borderColor),
                ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onToggle,
            borderRadius: isClosedCard
                ? BorderRadius.all(radius)
                : BorderRadius.vertical(top: radius),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        collapsed
                            ? LucideIcons.chevronRight
                            : LucideIcons.chevronDown,
                        size: 16,
                        color: p.accent,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                section.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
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
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 11,
                                      color: p.accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onAddHere != null) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: onAddHere,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: p.isGlass ? p.glassSurface : p.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: p.isGlass ? p.glassBorder : p.rule,
                              ),
                            ),
                            child: Icon(
                              LucideIcons.userPlus,
                              size: 13.5,
                              color: p.accent,
                            ),
                          ),
                        ),
                      ],
                      if (hasMenu) ...[
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () => unawaited(_openVillageActions(context)),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: p.isGlass ? p.glassSurface : p.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: p.isGlass ? p.glassBorder : p.rule,
                              ),
                            ),
                            child: Icon(
                              LucideIcons.ellipsisVertical,
                              size: 15,
                              color: p.slate,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.only(left: 21),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 2,
                      children: [
                        Text(
                          '${isTelugu ? 'చెల్లింపు' : 'Paid'} ${CurrencyFormatter.formatInr(section.totalPaid)}',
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
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: p.slate,
                          ),
                        ),
                      ],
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

  Future<void> _openVillageActions(BuildContext context) async {
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final action = await showFinRouteActionSheet<String>(
      context: context,
      title: section.name,
      subtitle: isTelugu ? 'గ్రామ నిర్వహణ చర్యలు' : 'Village actions',
      options: [
        if (onRename != null)
          FinRoutePickerOption<String>(
            value: 'rename',
            label: isTelugu ? 'గ్రామం పేరు మార్చండి' : 'Rename village',
            icon: LucideIcons.pencil,
            iconColor: p.accent,
            iconBg: p.accentSoft,
          ),
        if (onMoveUp != null)
          FinRoutePickerOption<String>(
            value: 'up',
            label: isTelugu ? 'పైకి జరపండి' : 'Move up',
            icon: LucideIcons.arrowUp,
            iconColor: p.ink,
            iconBg: p.surfaceSubtle,
          ),
        if (onMoveDown != null)
          FinRoutePickerOption<String>(
            value: 'down',
            label: isTelugu ? 'కిందకు జరపండి' : 'Move down',
            icon: LucideIcons.arrowDown,
            iconColor: p.ink,
            iconBg: p.surfaceSubtle,
          ),
        if (onDelete != null)
          FinRoutePickerOption<String>(
            value: 'delete',
            label: isTelugu ? 'గ్రామం తొలగించండి' : 'Delete village',
            icon: LucideIcons.trash2,
            isDestructive: true,
          ),
      ],
    );
    switch (action) {
      case 'rename':
        onRename?.call();
      case 'up':
        onMoveUp?.call();
      case 'down':
        onMoveDown?.call();
      case 'delete':
        onDelete?.call();
    }
  }
}

class _BorrowerDirectoryRow extends StatelessWidget {
  const _BorrowerDirectoryRow({
    required this.customer,
    required this.openWeeks,
    required this.reorderMode,
    required this.orderInVillage,
    required this.isRollTop,
    required this.showTopPerforation,
    required this.prevRowIsHeader,
    required this.prevRowPaidOff,
    required this.isLastInGroup,
    required this.onTap,
    required this.onEdit,
    required this.onRenew,
    required this.onMoveUp,
    required this.onMoveDown,
    this.onLongPress,
    this.onCall,
    this.onWhatsApp,
  });

  final LedgerCustomer customer;
  final List<LedgerWeek> openWeeks;
  final bool reorderMode;
  final int orderInVillage;
  final bool isRollTop;
  final bool showTopPerforation;
  final bool prevRowIsHeader;
  final bool prevRowPaidOff;
  final bool isLastInGroup;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onEdit;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback onRenew;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final paid = LedgerCalculator.totalPaid(customer);
    final due = LedgerCalculator.balanceDue(customer);
    final isPaidOff = LedgerCalculator.statusOf(customer) == 'Paid Off';
    final progress = customer.disbursed > 0
        ? (paid / customer.disbursed).clamp(0.0, 1.0)
        : 0.0;
    final origCap = customer.originalAmount > 0
        ? customer.originalAmount
        : customer.disbursed;

    String? latestWeekLabel;
    double latestWeekAmt = 0;
    for (var i = openWeeks.length - 1; i >= 0; i--) {
      final a = customer.paymentForWeek(openWeeks[i].id);
      if (a > 0) {
        latestWeekLabel = openWeeks[i].label;
        latestWeekAmt = a;
        break;
      }
    }

    final displayName = customer.name.isNotEmpty ? customer.name : customer.id;
    final corner = p.isGlass ? 20.0 : 16.0;
    final topRadius = Radius.circular(corner);

    final baseRowSurface = p.isGlass ? p.glassSurface : p.surface;
    final paidRowSurface = p.isGlass
        ? Color.alphaBlend(
            p.paid.withValues(alpha: p.isDark ? 0.16 : 0.10),
            p.glassSurface,
          )
        : p.paidRowTint;
    final rowSurface = isPaidOff ? paidRowSurface : baseRowSurface;
    final borderColor = FinRouteReceiptColors.rollBorder(p);
    final insetRailColor = isPaidOff ? p.paid : Colors.transparent;

    final rowContent = Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            onLongPress: reorderMode ? null : onLongPress,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (reorderMode) ...[
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: onMoveUp,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              LucideIcons.chevronUp,
                              size: 18,
                              color: p.accent,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onMoveDown,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              LucideIcons.chevronDown,
                              size: 18,
                              color: p.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  ] else ...[
                    FinRouteAvatar(
                      name: displayName,
                      settled: isPaidOff,
                    ),
                    const SizedBox(width: 11),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: p.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              CurrencyFormatter.formatInr(due),
                              style: AppTypography.amount(
                                context,
                                fontSize: 15,
                                color: due > 0 ? p.ink : p.paid,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '#$orderInVillage',
                                      style: AppTypography.amount(
                                        context,
                                        fontSize: 10,
                                        color: p.slate,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    customer.id,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                      color: p.slate,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (customer.disbursedDate.isNotEmpty)
                                    Text(
                                      customer.disbursedDate,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 11.5,
                                        color: p.slateMuted,
                                      ),
                                    ),
                                  Text(
                                    '${context.isTelugu ? 'అసలు' : 'Cap'} ${CurrencyFormatter.formatInr(origCap)}',
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                      color: p.slate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              tone: isPaidOff
                                  ? LoanStatusTone.paidOff
                                  : LoanStatusTone.active,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: AnimatedProgressBar(
                                value: progress,
                                height: 4.5,
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.royalIndigo,
                                    AppColors.paidBright,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${CurrencyFormatter.formatInr(paid)} / ${CurrencyFormatter.formatInr(customer.disbursed)}',
                              style: AppTypography.amount(
                                context,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: p.slate,
                              ),
                            ),
                          ],
                        ),
                        if (onCall != null ||
                            onWhatsApp != null ||
                            latestWeekLabel != null ||
                            isPaidOff) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (latestWeekLabel != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.paidSoft,
                                    borderRadius: AppRadii.badge,
                                  ),
                                  child: Text(
                                    '$latestWeekLabel: ${CurrencyFormatter.formatInr(latestWeekAmt)}',
                                    style: AppTypography.amount(
                                      context,
                                      fontSize: 11,
                                      color: p.paidDark,
                                    ),
                                  ),
                                ),
                              if (isPaidOff) ...[
                                if (latestWeekLabel != null)
                                  const SizedBox(width: 6),
                                InkWell(
                                  onTap: onRenew,
                                  borderRadius: AppRadii.badge,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.waitingSoft,
                                      borderRadius: AppRadii.badge,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.refreshCw,
                                          size: 11.5,
                                          color: p.waitingDark,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          l10n.actionRenewLoan,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: p.waitingDark,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (onCall != null)
                                _CardIconAction(
                                  icon: LucideIcons.phone,
                                  color: p.accent,
                                  backgroundColor: p.accentSoft,
                                  onTap: onCall!,
                                  tooltip: l10n.actionCall,
                                ),
                              if (onWhatsApp != null) ...[
                                const SizedBox(width: 6),
                                _CardIconAction(
                                  icon: LucideIcons.messageCircle,
                                  color: p.paid,
                                  backgroundColor: p.paidSoft,
                                  onTap: onWhatsApp!,
                                  tooltip: l10n.actionWhatsApp,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (insetRailColor != Colors.transparent)
            Positioned(
              left: 3.5,
              top: 10,
              bottom: 10,
              width: 3,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: insetRailColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final endActions = <Widget>[
      if (onCall != null)
        SlidableAction(
          onPressed: (_) => onCall?.call(),
          backgroundColor: AppColors.royalIndigo,
          foregroundColor: Colors.white,
          icon: LucideIcons.phone,
          label: l10n.actionCall,
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
      if (onWhatsApp != null)
        SlidableAction(
          onPressed: (_) => onWhatsApp?.call(),
          backgroundColor: AppColors.paid,
          foregroundColor: Colors.white,
          icon: LucideIcons.messageCircle,
          label: 'WA',
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
    ];

    final slidableBody = reorderMode
        ? rowContent
        : Slidable(
            key: ValueKey<String>('slidable_dir_${customer.rowId}'),
            groupTag: 'directory_rows',
            startActionPane: ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.44,
              children: [
                SlidableAction(
                  onPressed: (_) => onEdit(),
                  backgroundColor: AppColors.royalIndigo,
                  foregroundColor: Colors.white,
                  icon: LucideIcons.pencil,
                  label: l10n.actionEdit,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                SlidableAction(
                  onPressed: (_) => onRenew(),
                  backgroundColor: AppColors.waiting,
                  foregroundColor: Colors.white,
                  icon: LucideIcons.refreshCw,
                  label: context.isTelugu ? 'పునరు.' : 'Renew',
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
              ],
            ),
            endActionPane: endActions.isNotEmpty
                ? ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: endActions.length == 2 ? 0.44 : 0.25,
                    children: endActions,
                  )
                : null,
            child: rowContent,
          );

    final prevPerfSurface = prevRowIsHeader
        ? FinRouteReceiptColors.headerSurface(p)
        : (prevRowPaidOff ? paidRowSurface : baseRowSurface);

    final rollBody = Container(
      decoration: BoxDecoration(
        color: rowSurface,
        borderRadius: isRollTop
            ? BorderRadius.vertical(top: topRadius)
            : BorderRadius.zero,
        border: Border(
          left: BorderSide(color: borderColor),
          right: BorderSide(color: borderColor),
          top: isRollTop ? BorderSide(color: borderColor) : BorderSide.none,
        ),
      ),
      child: isRollTop
          ? ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(corner - 1),
              ),
              child: slidableBody,
            )
          : ClipRect(child: slidableBody),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTopPerforation)
          FinRouteReceiptPerforation(
            topSurfaceColor: prevPerfSurface,
            bottomSurfaceColor: rowSurface,
          ),
        rollBody,
        if (isLastInGroup) ...[
          FinRouteReceiptSerratedEdge(surfaceColor: rowSurface),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _CardIconAction extends StatelessWidget {
  const _CardIconAction({
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.badge,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}

/// Complete 1:1 Web Full Table Matrix (`two_dimensional_scrollables`) featuring:
/// - Sticky row header + sticky Customer Name column with `(i)` quick sheet trigger
/// - All 14 web columns including inline Call/WhatsApp links & row Actions (`↑ ↓ Renew Delete`)
/// - Village divider rows with count, Rename, `+ Add`, `↑ ↓`, and Delete
/// - Totals footer row + 6 aligned Weekly Cash Settlement rows underneath!
class _FullMatrixGrid extends StatelessWidget {
  const _FullMatrixGrid({
    required this.customers,
    required this.weeks,
    required this.reconciliation,
    required this.hasClosedPeriods,
    required this.collapsedVillageRowIds,
    required this.onToggleVillageCollapse,
    required this.onTapCustomer,
    required this.onTapEditCustomer,
    required this.onTapRenewCustomer,
    required this.onTapDeleteCustomer,
    required this.onTapCall,
    required this.onTapWhatsApp,
    required this.onTapWeekCell,
    required this.onTapWeekOneDate,
    required this.onMoveRow,
    required this.onRenameVillage,
    required this.onAddCustomerInVillage,
    required this.onDeleteVillage,
    required this.onTapCashWeek,
  });

  final List<LedgerCustomer> customers;
  final List<LedgerWeek> weeks;
  final ReconciliationSummary reconciliation;
  final bool hasClosedPeriods;
  final Set<String> collapsedVillageRowIds;
  final ValueChanged<LedgerCustomer> onToggleVillageCollapse;
  final ValueChanged<LedgerCustomer> onTapCustomer;
  final ValueChanged<LedgerCustomer> onTapEditCustomer;
  final ValueChanged<LedgerCustomer> onTapRenewCustomer;
  final ValueChanged<LedgerCustomer> onTapDeleteCustomer;
  final ValueChanged<LedgerCustomer> onTapCall;
  final ValueChanged<LedgerCustomer> onTapWhatsApp;
  final void Function(LedgerCustomer, LedgerWeek, LedgerWeek?) onTapWeekCell;
  final VoidCallback onTapWeekOneDate;
  final void Function(String rowId, int delta, {bool isDivider}) onMoveRow;
  final ValueChanged<LedgerCustomer> onRenameVillage;
  final ValueChanged<LedgerCustomer> onAddCustomerInVillage;
  final ValueChanged<LedgerCustomer> onDeleteVillage;
  final ValueChanged<String> onTapCashWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    // Columns: Name (pinned), ID, Payable, Week 1..N, Paid, Due, Status, Mobile, Given Date, Original Capital, Actions
    const fixedAfterWeeks = 7;
    final colCount = 3 + weeks.length + fixedAfterWeeks;
    final showCashFooter = weeks.isNotEmpty;

    // Precompute serial numbers, village subtotals, and Totals across all filtered
    // rows first, then omit rows under collapsed village dividers.
    var sumPayable = 0.0;
    var sumPaid = 0.0;
    var sumDue = 0.0;
    var sumOriginal = 0.0;
    final sumByWeek = <String, double>{for (final w in weeks) w.id: 0};
    final rowSerial = <String, int>{};
    final villageCounts = <String, int>{};
    final villagePaid = <String, double>{};
    final villageDue = <String, double>{};
    final visibleRows = <LedgerCustomer>[];

    var serial = 0;
    String? activeDividerRowId;
    var isSectionCollapsed = false;
    for (final c in customers) {
      if (c.isVillageDivider) {
        activeDividerRowId = c.rowId;
        isSectionCollapsed = collapsedVillageRowIds.contains(c.rowId);
        villageCounts[c.rowId] = 0;
        villagePaid[c.rowId] = 0;
        villageDue[c.rowId] = 0;
        visibleRows.add(c);
        continue;
      }
      final custPaid = LedgerCalculator.totalPaid(c);
      final custDue = LedgerCalculator.balanceDue(c);
      serial++;
      rowSerial[c.rowId] = serial;
      if (activeDividerRowId != null) {
        villageCounts[activeDividerRowId] =
            (villageCounts[activeDividerRowId] ?? 0) + 1;
        villagePaid[activeDividerRowId] =
            (villagePaid[activeDividerRowId] ?? 0) + custPaid;
        villageDue[activeDividerRowId] =
            (villageDue[activeDividerRowId] ?? 0) + custDue;
      }
      sumPayable += c.disbursed;
      sumPaid += custPaid;
      sumDue += custDue;
      sumOriginal += c.originalAmount > 0 ? c.originalAmount : c.disbursed;
      for (final w in weeks) {
        sumByWeek[w.id] = (sumByWeek[w.id] ?? 0) + c.paymentForWeek(w.id);
      }
      if (!isSectionCollapsed) {
        visibleRows.add(c);
      }
    }

    // Header + visible customer/divider rows + TOTALS row + optional (Cash header + 6 cash rows)
    final totalsRowIndex = visibleRows.length + 1;
    final cashHeaderRowIndex = totalsRowIndex + 1;
    final rowCount = visibleRows.length + 2 + (showCashFooter ? 7 : 0);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final stickyNameWidth = screenWidth < 380 ? 142.0 : 164.0;

    final cashByWeek = <String, ComputedWeekCash>{
      for (final cw in reconciliation.computedWeeks) cw.weekId: cw,
    };

    final p = context.palette;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 92),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.card,
        border: Border.all(color: p.rule),
        boxShadow: p.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: TableView.builder(
        pinnedRowCount: 1,
        pinnedColumnCount: 1,
        columnCount: colCount,
        rowCount: rowCount,
        columnBuilder: (col) {
          final width = switch (col) {
            0 => stickyNameWidth, // # + Customer Name (sticky)
            1 => 86.0, // ID
            2 => 104.0, // Total Payable
            _ when col < 3 + weeks.length => 116.0, // Week column
            _ => switch (col - (3 + weeks.length)) {
              0 => 104.0, // Paid
              1 => 104.0, // Balance Due
              2 => 112.0, // Status (+ Renew)
              3 => 152.0, // Mobile (+ Call/WA)
              4 => 98.0, // Given Date
              5 => 122.0, // Original Capital
              _ => 136.0, // Actions (↑ ↓ Renew Delete)
            },
          };
          return TableSpan(extent: FixedTableSpanExtent(width));
        },
        rowBuilder: (row) {
          if (row == 0) {
            return const TableSpan(extent: FixedTableSpanExtent(54));
          }
          if (row == totalsRowIndex) {
            return const TableSpan(extent: FixedTableSpanExtent(46));
          }
          if (showCashFooter && row >= cashHeaderRowIndex) {
            return TableSpan(
              extent: FixedTableSpanExtent(
                row == cashHeaderRowIndex ? 38 : 42,
              ),
            );
          }
          final c = visibleRows[row - 1];
          return TableSpan(
            extent: FixedTableSpanExtent(c.isVillageDivider ? 40 : 48),
          );
        },
        cellBuilder: (context, vicinity) {
          final row = vicinity.row;
          final col = vicinity.column;

          // Royal Aurora Header Row
          if (row == 0) {
            if (col >= 3 && col < 3 + weeks.length) {
              final w = weeks[col - 3];
              final isWeek1 = col == 3 && !hasClosedPeriods;
              return TableViewCell(
                child: InkWell(
                  onTap: isWeek1 ? onTapWeekOneDate : null,
                  child: _gridCell(
                    context: context,
                    bg: AppColors.vaultDark,
                    darkHeader: true,
                    alignment: Alignment.centerRight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          w.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (w.date.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  w.date,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        fontSize: 10,
                                        color: isWeek1
                                            ? AppColors.vaultSky
                                            : AppColors.vaultMuted,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                isWeek1 ? LucideIcons.pencil : LucideIcons.lock,
                                size: 9.5,
                                color: isWeek1
                                    ? AppColors.vaultSky
                                    : AppColors.vaultMuted,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final label = switch (col) {
              0 => l10n.tableCustomerName,
              1 => l10n.tableCustomerId,
              2 => l10n.kpiTotalPayable,
              _ => switch (col - (3 + weeks.length)) {
                0 => l10n.tableTotalPaid,
                1 => l10n.tableRemainingDue,
                2 => isTelugu ? 'స్థితి' : 'Status',
                3 => l10n.tableMobileNumber,
                4 => l10n.tableGivenDate,
                5 => l10n.kpiOriginalCapital,
                _ => isTelugu ? 'చర్యలు' : 'Actions',
              },
            };
            return TableViewCell(
              child: _gridCell(
                context: context,
                bg: AppColors.vaultDark,
                darkHeader: true,
                isPinnedCol: col == 0,
                alignment: col <= 1 || col == colCount - 1
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }

          // Totals footer row
          if (row == totalsRowIndex) {
            final text = switch (col) {
              0 => '${l10n.tableTotals} ($serial)',
              1 => '—',
              2 => CurrencyFormatter.formatInr(sumPayable),
              _ when col < 3 + weeks.length => CurrencyFormatter.formatInr(
                sumByWeek[weeks[col - 3].id] ?? 0,
              ),
              _ => switch (col - (3 + weeks.length)) {
                0 => CurrencyFormatter.formatInr(sumPaid),
                1 => CurrencyFormatter.formatInr(sumDue),
                5 => CurrencyFormatter.formatInr(sumOriginal),
                _ => '—',
              },
            };
            return TableViewCell(
              child: _gridCell(
                context: context,
                bg: p.surfaceSubtle,
                isPinnedCol: col == 0,
                alignment: col == 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.amount(
                    context,
                    fontSize: 12.5,
                    color: col == 3 + weeks.length
                        ? p.paidDark
                        : (col == 3 + weeks.length + 1 ? p.dangerDark : p.ink),
                  ),
                ),
              ),
            );
          }

          // Weekly Cash Settlement footer rows aligned directly under Week 1..N!
          if (showCashFooter && row >= cashHeaderRowIndex) {
            final cashOffset = row - cashHeaderRowIndex;
            if (cashOffset == 0) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: p.accentSoft,
                  isPinnedCol: col == 0,
                  alignment: Alignment.centerLeft,
                  child: col == 0
                      ? Text(
                          l10n.cashTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: p.accent,
                                fontWeight: FontWeight.w700,
                              ),
                        )
                      : (col == 3 + weeks.length
                            ? Text(
                                isTelugu ? 'మొత్తం' : 'Summary',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: p.accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                              )
                            : const SizedBox.shrink()),
                ),
              );
            }

            final isNetRow = cashOffset == 6;
            final rowBg = isNetRow ? p.paidSoft : p.canvas;
            final label = switch (cashOffset) {
              1 => l10n.cashPreviousInHand,
              2 => '+ ${l10n.cashCollectionsReceived}',
              3 => '- ${l10n.cashExpenses}',
              4 => '- ${l10n.cashAmountGiven}',
              5 => '- ${l10n.cashSalaries}',
              _ => '= ${l10n.cashNetClosing}',
            };

            if (col == 0) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: rowBg,
                  isPinnedCol: true,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isNetRow ? p.paidDark : p.ink,
                      fontWeight: isNetRow ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              );
            }

            if (col >= 3 && col < 3 + weeks.length) {
              final w = weeks[col - 3];
              final cw = cashByWeek[w.id];
              final val = switch (cashOffset) {
                1 => cw?.prevCash ?? 0,
                2 => cw?.collections ?? 0,
                3 => cw?.expenses ?? 0,
                4 => cw?.amountGiven ?? 0,
                5 => cw?.salaries ?? 0,
                _ => cw?.netCash ?? 0,
              };
              return TableViewCell(
                child: InkWell(
                  onTap: () => onTapCashWeek(w.id),
                  child: _gridCell(
                    context: context,
                    bg: rowBg,
                    alignment: Alignment.centerRight,
                    child: Text(
                      CurrencyFormatter.formatInr(val),
                      style: AppTypography.amount(
                        context,
                        fontSize: 12,
                        fontWeight: isNetRow || cashOffset == 2
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: cashOffset == 2 || isNetRow ? p.paidDark : p.ink,
                      ),
                    ),
                  ),
                ),
              );
            }

            if (col == 3 + weeks.length) {
              final summaryVal = switch (cashOffset) {
                2 => CurrencyFormatter.formatInr(
                  reconciliation.grandTotalCollections,
                ),
                3 => CurrencyFormatter.formatInr(
                  reconciliation.grandTotalExpenses,
                ),
                4 => CurrencyFormatter.formatInr(
                  reconciliation.grandTotalGiven,
                ),
                5 => CurrencyFormatter.formatInr(
                  reconciliation.grandTotalSalaries,
                ),
                6 => CurrencyFormatter.formatInr(reconciliation.rollingCash),
                _ => '—',
              };
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: rowBg,
                  alignment: Alignment.centerRight,
                  child: Text(
                    summaryVal,
                    style: AppTypography.amount(
                      context,
                      fontSize: 12,
                      color: isNetRow || cashOffset == 2 ? p.paidDark : p.ink,
                    ),
                  ),
                ),
              );
            }

            return TableViewCell(
              child: _gridCell(
                context: context,
                bg: rowBg,
                alignment: Alignment.centerLeft,
                child: const SizedBox.shrink(),
              ),
            );
          }

          final custIdx = row - 1;
          final cust = visibleRows[custIdx];

          // Village divider row with collapse chevron, count, Rename, + Add, ↑ ↓, Delete
          if (cust.isVillageDivider) {
            final vName = cust.villageName.isNotEmpty
                ? cust.villageName
                : cust.name;
            final count = villageCounts[cust.rowId] ?? 0;
            final collapsed = collapsedVillageRowIds.contains(cust.rowId);

            if (col == 0) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: p.villageTint,
                  isPinnedCol: true,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => onToggleVillageCollapse(cust),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            collapsed
                                ? LucideIcons.chevronRight
                                : LucideIcons.chevronDown,
                            size: 14,
                            color: p.villageText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: InkWell(
                          onTap: () => onRenameVillage(cust),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$vName ($count)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: p.villageText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              Icon(
                                LucideIcons.pencil,
                                size: 11,
                                color: p.slate,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (col == 1) {
              return TableViewCell(
                child: InkWell(
                  onTap: () => onAddCustomerInVillage(cust),
                  child: _gridCell(
                    context: context,
                    bg: p.villageTint,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isTelugu ? '+ చేర్చు' : '+ Add',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: p.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }
            if (col == 3 + weeks.length) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: p.villageTint,
                  alignment: Alignment.centerRight,
                  child: Text(
                    CurrencyFormatter.formatInr(
                      villagePaid[cust.rowId] ?? 0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.amount(
                      context,
                      fontSize: 12,
                      color: p.paidDark,
                    ),
                  ),
                ),
              );
            }
            if (col == 3 + weeks.length + 1) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: p.villageTint,
                  alignment: Alignment.centerRight,
                  child: Text(
                    CurrencyFormatter.formatInr(
                      villageDue[cust.rowId] ?? 0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.amount(
                      context,
                      fontSize: 12,
                      color: p.dangerDark,
                    ),
                  ),
                ),
              );
            }
            if (col == colCount - 1) {
              return TableViewCell(
                child: _gridCell(
                  context: context,
                  bg: p.villageTint,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MatrixActionIcon(
                        icon: LucideIcons.arrowUp,
                        onTap: () => onMoveRow(cust.rowId, -1, isDivider: true),
                      ),
                      _MatrixActionIcon(
                        icon: LucideIcons.arrowDown,
                        onTap: () => onMoveRow(cust.rowId, 1, isDivider: true),
                      ),
                      _MatrixActionIcon(
                        icon: LucideIcons.trash2,
                        color: p.danger,
                        onTap: () => onDeleteVillage(cust),
                      ),
                    ],
                  ),
                ),
              );
            }
            return TableViewCell(
              child: _gridCell(
                context: context,
                bg: p.villageTint,
                alignment: Alignment.centerLeft,
                child: const SizedBox.shrink(),
              ),
            );
          }

          final zebra = row.isEven ? p.canvas : p.surface;

          // Sticky # + Name + (i) column
          if (col == 0) {
            final numLabel = rowSerial[cust.rowId] ?? row;
            return TableViewCell(
              child: InkWell(
                onTap: () => onTapCustomer(cust),
                child: _gridCell(
                  context: context,
                  bg: zebra,
                  isPinnedCol: true,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text(
                          '$numLabel',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: p.slateMuted,
                                fontSize: 10.5,
                              ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          cust.name.isNotEmpty ? cust.name : cust.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: p.ink,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        LucideIcons.info,
                        size: 12.5,
                        color: p.accent,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Weekly payment cells (tappable to edit with Last wk & Clear presets)
          if (col >= 3 && col < 3 + weeks.length) {
            final weekIdx = col - 3;
            final week = weeks[weekIdx];
            final prevWeek = weekIdx > 0 ? weeks[weekIdx - 1] : null;
            final paid = cust.paymentForWeek(week.id);
            final pastPaid = cust.pastCyclePayments[week.id] ?? 0;
            final showPast = paid <= 0 && pastPaid > 0;
            return TableViewCell(
              child: InkWell(
                onTap: () => onTapWeekCell(cust, week, prevWeek),
                child: _gridCell(
                  context: context,
                  bg: paid > 0
                      ? p.paidSoft
                      : (showPast ? p.surfaceSubtle : zebra),
                  alignment: Alignment.centerRight,
                  child: Text(
                    paid > 0
                        ? CurrencyFormatter.formatInr(paid)
                        : (showPast
                              ? CurrencyFormatter.formatInr(pastPaid)
                              : '—'),
                    style:
                        AppTypography.amount(
                          context,
                          fontSize: 12.5,
                          fontWeight: paid > 0
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: paid > 0 ? p.paidDark : p.slateMuted,
                        ).copyWith(
                          decoration: showPast
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                  ),
                ),
              ),
            );
          }

          // Fixed columns
          final paid = LedgerCalculator.totalPaid(cust);
          final due = LedgerCalculator.balanceDue(cust);
          final status = LedgerCalculator.statusOf(cust);
          final hasPhone = cust.phone.replaceAll(RegExp(r'\D'), '').length >= 7;

          if (col == 1) {
            return TableViewCell(
              child: InkWell(
                onTap: () => onTapEditCustomer(cust),
                child: _gridCell(
                  context: context,
                  bg: zebra,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    cust.id,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            );
          }
          if (col == 2) {
            return TableViewCell(
              child: InkWell(
                onTap: () => onTapEditCustomer(cust),
                child: _gridCell(
                  context: context,
                  bg: zebra,
                  alignment: Alignment.centerRight,
                  child: Text(
                    CurrencyFormatter.formatInr(cust.disbursed),
                    style: AppTypography.amount(context, fontSize: 12.5),
                  ),
                ),
              ),
            );
          }

          final tailIdx = col - (3 + weeks.length);
          return TableViewCell(
            child: switch (tailIdx) {
              0 => _gridCell(
                context: context,
                bg: p.paidSoft.withValues(alpha: p.isDark ? 0.65 : 0.45),
                alignment: Alignment.centerRight,
                child: Text(
                  CurrencyFormatter.formatInr(paid),
                  style: AppTypography.amount(
                    context,
                    fontSize: 12.5,
                    color: p.paidDark,
                  ),
                ),
              ),
              1 => _gridCell(
                context: context,
                bg: p.dangerSoft.withValues(alpha: p.isDark ? 0.65 : 0.45),
                alignment: Alignment.centerRight,
                child: Text(
                  CurrencyFormatter.formatInr(due),
                  style: AppTypography.amount(
                    context,
                    fontSize: 12.5,
                    color: due > 0 ? p.dangerDark : p.paidDark,
                  ),
                ),
              ),
              2 => _gridCell(
                context: context,
                bg: zebra,
                alignment: Alignment.center,
                child: InkWell(
                  onTap: status == 'Paid Off'
                      ? () => onTapRenewCustomer(cust)
                      : null,
                  child: StatusPill(
                    tone: status == 'Paid Off'
                        ? LoanStatusTone.paidOff
                        : LoanStatusTone.active,
                  ),
                ),
              ),
              3 => _gridCell(
                context: context,
                bg: zebra,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => onTapEditCustomer(cust),
                        child: Text(
                          cust.phone.isEmpty ? '—' : cust.phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    if (hasPhone) ...[
                      _MatrixActionIcon(
                        icon: LucideIcons.phone,
                        color: p.accent,
                        onTap: () => onTapCall(cust),
                      ),
                      _MatrixActionIcon(
                        icon: LucideIcons.messageCircle,
                        color: p.paid,
                        onTap: () => onTapWhatsApp(cust),
                      ),
                    ],
                  ],
                ),
              ),
              4 => InkWell(
                onTap: () => onTapEditCustomer(cust),
                child: _gridCell(
                  context: context,
                  bg: zebra,
                  alignment: Alignment.centerRight,
                  child: Text(
                    cust.disbursedDate.isEmpty ? '—' : cust.disbursedDate,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              5 => InkWell(
                onTap: () => onTapEditCustomer(cust),
                child: _gridCell(
                  context: context,
                  bg: zebra,
                  alignment: Alignment.centerRight,
                  child: Text(
                    CurrencyFormatter.formatInr(
                      cust.originalAmount > 0
                          ? cust.originalAmount
                          : cust.disbursed,
                    ),
                    style: AppTypography.amount(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: p.inkSecondary,
                    ),
                  ),
                ),
              ),
              _ => _gridCell(
                context: context,
                bg: zebra,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MatrixActionIcon(
                      icon: LucideIcons.arrowUp,
                      onTap: () => onMoveRow(cust.rowId, -1),
                    ),
                    _MatrixActionIcon(
                      icon: LucideIcons.arrowDown,
                      onTap: () => onMoveRow(cust.rowId, 1),
                    ),
                    _MatrixActionIcon(
                      icon: LucideIcons.refreshCw,
                      color: p.accent,
                      onTap: () => onTapRenewCustomer(cust),
                    ),
                    _MatrixActionIcon(
                      icon: LucideIcons.trash2,
                      color: p.danger,
                      onTap: () => onTapDeleteCustomer(cust),
                    ),
                  ],
                ),
              ),
            },
          );
        },
      ),
    );
  }

  Widget _gridCell({
    required BuildContext context,
    required Color bg,
    required Alignment alignment,
    required Widget child,
    bool isPinnedCol = false,
    bool darkHeader = false,
  }) {
    final p = context.palette;
    final rightColor = darkHeader
        ? AppColors.vaultBorder
        : (isPinnedCol ? p.ruleStrong : p.rule);
    final bottomColor = darkHeader ? AppColors.vaultBorder : p.rule;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: alignment,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: BorderSide(
            color: rightColor,
            width: isPinnedCol ? 1.5 : 1,
          ),
          bottom: BorderSide(color: bottomColor),
        ),
        boxShadow: isPinnedCol && !darkHeader
            ? const [
                BoxShadow(
                  color: Color(0x1417153B),
                  blurRadius: 6,
                  offset: Offset(2, 0),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class _MatrixActionIcon extends StatelessWidget {
  const _MatrixActionIcon({
    required this.icon,
    required this.onTap,
    this.color = AppColors.slate,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 12),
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
