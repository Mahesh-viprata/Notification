import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _ArchiveStatusFilter { all, paidOff, renewed, deleted }

/// Mobile-native Loan Archive screen listing completed, renewed, and deleted
/// loans with search, status filters, expandable weekly payment snapshots,
/// Restore, and Permanent Delete actions.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _expandedPayments = {};
  _ArchiveStatusFilter _filter = _ArchiveStatusFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, ArchivedLoan loan) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.isTelugu
          ? 'ఆర్కైవ్ రికార్డ్ తొలగించు'
          : 'Delete archive record',
      message: context.isTelugu
          ? '"${loan.name}" యొక్క ఆర్కైవ్ రికార్డును శాశ్వతంగా తొలగించాలా? దీన్ని తిరిగి పొందలేరు.'
          : 'Permanently delete the archive record for "${loan.name}"? This cannot be undone.',
      confirmLabel: context.l10n.actionDelete,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<LedgerCubit>().deleteArchivedLoan(loan);
    }
  }

  List<ArchivedLoan> _applyFilters(List<ArchivedLoan> source) {
    final q = _query.trim().toLowerCase();
    return source
        .where((loan) {
          final stLower = loan.status.toLowerCase();
          final reasonLower = loan.reason.toLowerCase();
          switch (_filter) {
            case _ArchiveStatusFilter.all:
              break;
            case _ArchiveStatusFilter.paidOff:
              if (stLower == 'deleted' || reasonLower.contains('renew')) {
                return false;
              }
            case _ArchiveStatusFilter.renewed:
              if (!stLower.contains('renew') &&
                  !reasonLower.contains('renew')) {
                return false;
              }
            case _ArchiveStatusFilter.deleted:
              if (stLower != 'deleted') return false;
          }

          if (q.isEmpty) return true;
          return loan.name.toLowerCase().contains(q) ||
              loan.originalId.toLowerCase().contains(q) ||
              loan.villageName.toLowerCase().contains(q) ||
              loan.phone.toLowerCase().contains(q) ||
              loan.reason.toLowerCase().contains(q);
        })
        .toList(growable: false);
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
          title: Text(l10n.navArchive),
          flexibleSpace: p.isGlass
              ? const FinRouteGlassAppBarBackground()
              : null,
        ),
        body: BlocBuilder<LedgerCubit, LedgerState>(
          builder: (context, state) {
            final allItems = state.snapshot.archive;
            final items = _applyFilters(allItems);
            final weekLabels = {
              for (final w in state.snapshot.weeks)
                w.id: w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label,
            };

            if (allItems.isEmpty) {
              return RefreshIndicator(
                color: context.palette.accent,
                onRefresh: () => context.read<LedgerCubit>().refreshFromCloud(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    AppEmptyState(
                      icon: LucideIcons.archive,
                      title: l10n.archiveEmptyTitle,
                      description: l10n.archiveEmptyDesc,
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 44,
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          style: Theme.of(context).textTheme.bodyMedium,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: context.palette.surface,
                            hintText: l10n.archiveSearchPlaceholder,
                            prefixIcon: Icon(
                              LucideIcons.search,
                              size: 17,
                              color: context.palette.slate,
                            ),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: Icon(
                                      LucideIcons.x,
                                      size: 16,
                                      color: context.palette.slate,
                                    ),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppRadii.input,
                              borderSide: BorderSide(
                                color: context.palette.rule,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _ArchiveFilterChip(
                              label:
                                  '${l10n.archiveFilterAll} (${allItems.length})',
                              selected: _filter == _ArchiveStatusFilter.all,
                              onTap: () => setState(
                                () => _filter = _ArchiveStatusFilter.all,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _ArchiveFilterChip(
                              label: l10n.statusPaidOff,
                              selected: _filter == _ArchiveStatusFilter.paidOff,
                              onTap: () => setState(
                                () => _filter = _ArchiveStatusFilter.paidOff,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _ArchiveFilterChip(
                              label: l10n.archiveFilterRenewed,
                              selected: _filter == _ArchiveStatusFilter.renewed,
                              onTap: () => setState(
                                () => _filter = _ArchiveStatusFilter.renewed,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _ArchiveFilterChip(
                              label: l10n.statusDeleted,
                              selected: _filter == _ArchiveStatusFilter.deleted,
                              onTap: () => setState(
                                () => _filter = _ArchiveStatusFilter.deleted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.heritageEmerald,
                    onRefresh: () =>
                        context.read<LedgerCubit>().refreshFromCloud(),
                    child: items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 60),
                              AppEmptyState(
                                icon: LucideIcons.search,
                                title: l10n.tableNoCustomersFound,
                                description: isTelugu
                                    ? 'వేరే పేరు లేదా స్థితి ఫిల్టర్ ప్రయత్నించండి.'
                                    : 'Try clearing your search or choosing another status filter.',
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final loan = items[idx];
                              final isRenewed =
                                  loan.status.toLowerCase().contains('renew') ||
                                  loan.reason.toLowerCase().contains('renew');
                              final (
                                LoanStatusTone tone,
                                String? customLabel,
                              ) = switch (loan.status) {
                                'Deleted' => (LoanStatusTone.deleted, null),
                                'Active' => (LoanStatusTone.active, null),
                                'Loan Renewed' => (
                                  LoanStatusTone.archived,
                                  l10n.archiveFilterRenewed,
                                ),
                                _ when isRenewed => (
                                  LoanStatusTone.archived,
                                  l10n.archiveFilterRenewed,
                                ),
                                _ => (LoanStatusTone.paidOff, null),
                              };
                              final paymentsList = loan.payments.entries
                                  .where((e) => e.value > 0)
                                  .toList(growable: false);
                              final expanded = _expandedPayments.contains(
                                loan.id,
                              );

                              return FinRouteCard(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        FinRouteAvatar(
                                          name: loan.name,
                                          settled:
                                              tone == LoanStatusTone.paidOff,
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                loan.name,
                                                style:
                                                    Theme.of(
                                                          context,
                                                        ).textTheme.titleMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                              ),
                                              const SizedBox(height: 4),
                                              Wrap(
                                                spacing: 10,
                                                runSpacing: 4,
                                                children: [
                                                  Text(
                                                    loan.originalId,
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.bodySmall,
                                                  ),
                                                  if (loan
                                                      .villageName
                                                      .isNotEmpty)
                                                    Text(
                                                      loan.villageName,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: AppColors
                                                                .cycleIndigoDark,
                                                          ),
                                                    ),
                                                  if (loan
                                                      .dateArchived
                                                      .isNotEmpty)
                                                    Text(
                                                      loan.dateArchived,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: AppColors
                                                                .slateMuted,
                                                          ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        StatusPill(
                                          tone: tone,
                                          customLabel: customLabel,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        if (loan.originalAmount > 0)
                                          Expanded(
                                            child: _ArchiveMetric(
                                              label: l10n.kpiOriginalCapital,
                                              value:
                                                  CurrencyFormatter.formatInr(
                                                    loan.originalAmount,
                                                  ),
                                            ),
                                          ),
                                        Expanded(
                                          child: _ArchiveMetric(
                                            label: l10n.archivePayable,
                                            value: CurrencyFormatter.formatInr(
                                              loan.disbursed,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: _ArchiveMetric(
                                            label: l10n.archiveTotalRepaid,
                                            value: CurrencyFormatter.formatInr(
                                              loan.totalRepaid,
                                            ),
                                            color: p.paidDark,
                                          ),
                                        ),
                                        Expanded(
                                          child: _ArchiveMetric(
                                            label: l10n.archiveFinalBalance,
                                            value: CurrencyFormatter.formatInr(
                                              loan.finalBalance,
                                            ),
                                            color: loan.finalBalance > 0
                                                ? p.dangerDark
                                                : p.paidDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (loan.reason.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        loan.reason,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: p.inkSecondary,
                                            ),
                                      ),
                                    ],
                                    if (paymentsList.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            if (expanded) {
                                              _expandedPayments.remove(loan.id);
                                            } else {
                                              _expandedPayments.add(loan.id);
                                            }
                                          });
                                        },
                                        borderRadius: AppRadii.input,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                expanded
                                                    ? LucideIcons.chevronUp
                                                    : LucideIcons.chevronDown,
                                                size: 15,
                                                color: p.accent,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${l10n.archivePaymentsSnapshot} (${paymentsList.length})',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .heritageEmerald,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (expanded) ...[
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            for (final entry in paymentsList)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.paidSoft,
                                                  borderRadius: AppRadii.badge,
                                                ),
                                                child: Text(
                                                  '${weekLabels[entry.key] ?? entry.key}: ${CurrencyFormatter.formatInr(entry.value)}',
                                                  style: AppTypography.amount(
                                                    context,
                                                    fontSize: 11,
                                                    color: AppColors.paidDark,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: FinRouteButton(
                                            label: l10n.actionRestore,
                                            variant:
                                                FinRouteButtonVariant.secondary,
                                            icon: LucideIcons.archiveRestore,
                                            compact: true,
                                            onPressed: () => unawaited(
                                              context
                                                  .read<LedgerCubit>()
                                                  .restoreArchivedLoan(loan),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        FinRouteButton(
                                          label: l10n.actionDelete,
                                          variant: FinRouteButtonVariant.danger,
                                          compact: true,
                                          onPressed: () => unawaited(
                                            _confirmDelete(context, loan),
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ArchiveFilterChip extends StatelessWidget {
  const _ArchiveFilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryActionGradient : null,
          color: selected
              ? null
              : (context.palette.isGlass
                    ? context.palette.glassSurface
                    : context.palette.surface),
          borderRadius: AppRadii.badge,
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (context.palette.isGlass
                      ? context.palette.glassBorder
                      : context.palette.rule),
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

class _ArchiveMetric extends StatelessWidget {
  const _ArchiveMetric({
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
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.amount(
              context,
              fontSize: 13.5,
              color: color ?? context.palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}
