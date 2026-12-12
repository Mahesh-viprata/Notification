import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/upi_qr_sheet.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Full borrower detail bottom sheet with financial summary, Call & WhatsApp
/// reminder links, week-by-week payment timeline, village transfer, and
/// Edit / Renew / Delete (Archive) actions.
class CustomerQuickSheet extends StatefulWidget {
  const CustomerQuickSheet({
    required this.customerRowId,
    required this.onEditCustomer,
    required this.onRenewCustomer,
    required this.onDeleteCustomer,
    super.key,
  });

  final String customerRowId;
  final ValueChanged<LedgerCustomer> onEditCustomer;
  final ValueChanged<LedgerCustomer> onRenewCustomer;
  final ValueChanged<LedgerCustomer> onDeleteCustomer;

  static Future<void> show(
    BuildContext context, {
    required LedgerCustomer customer,
    required ValueChanged<LedgerCustomer> onEditCustomer,
    required ValueChanged<LedgerCustomer> onRenewCustomer,
    required ValueChanged<LedgerCustomer> onDeleteCustomer,
  }) {
    final village = customer.villageName.isNotEmpty
        ? customer.villageName
        : context.l10n.quickCollectGeneral;
    return showAppBottomSheet<void>(
      context: context,
      title: customer.name.isNotEmpty ? customer.name : customer.id,
      subtitle: '${customer.id}   $village',
      builder: (_) => CustomerQuickSheet(
        customerRowId: customer.rowId,
        onEditCustomer: onEditCustomer,
        onRenewCustomer: onRenewCustomer,
        onDeleteCustomer: onDeleteCustomer,
      ),
    );
  }

  @override
  State<CustomerQuickSheet> createState() => _CustomerQuickSheetState();
}

class _CustomerQuickSheetState extends State<CustomerQuickSheet> {
  String? _selectedVillageRowId;
  bool _moving = false;

  Future<void> _callCustomer(BuildContext context, String phone) async {
    final digits = PhoneFormatter.digitsOnly(phone);
    if (digits.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: digits);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'డయలర్ తెరవడం సాధ్యం కాలేదు.'
                : 'Could not open phone dialer.',
          ),
        ),
      );
    }
  }

  Future<void> _sendWhatsAppReminder(
    BuildContext context,
    LedgerCustomer customer,
    List<LedgerWeek> openWeeks,
  ) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return;

    double suggestedInstallment = 0;
    for (var i = openWeeks.length - 1; i >= 0; i--) {
      final paid = customer.paymentForWeek(openWeeks[i].id);
      if (paid > 0) {
        suggestedInstallment = paid;
        break;
      }
    }
    final balance = LedgerCalculator.balanceDue(customer);
    final installmentLabel = suggestedInstallment > 0
        ? CurrencyFormatter.formatInr(suggestedInstallment)
        : CurrencyFormatter.formatInr(balance);
    final message = context.l10n.whatsappPaymentReminder(
      customer.name.isNotEmpty ? customer.name : customer.id,
      installmentLabel,
      CurrencyFormatter.formatInr(balance),
    );

    final uri = Uri.https('wa.me', '/91$ten', {'text': message});
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'WhatsApp తెరవడం సాధ్యం కాలేదు.'
                : 'Could not open WhatsApp.',
          ),
        ),
      );
    }
  }

  Future<void> _sendWhatsAppReceipt(
    BuildContext context,
    LedgerCustomer customer,
    List<LedgerWeek> openWeeks,
    double totalPaid,
  ) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return;

    var receiptAmount = totalPaid;
    var receiptDate = '';
    for (var i = openWeeks.length - 1; i >= 0; i--) {
      final paid = customer.paymentForWeek(openWeeks[i].id);
      if (paid > 0) {
        receiptAmount = paid;
        receiptDate = openWeeks[i].date;
        break;
      }
    }
    final effectiveDate = receiptDate.isNotEmpty
        ? receiptDate
        : (openWeeks.isNotEmpty ? openWeeks.last.date : 'today');
    final balance = LedgerCalculator.balanceDue(customer);
    final message = context.l10n.whatsappPaymentReceipt(
      customer.name.isNotEmpty ? customer.name : customer.id,
      CurrencyFormatter.formatInr(receiptAmount),
      effectiveDate,
      CurrencyFormatter.formatInr(balance),
    );

    final uri = Uri.https('wa.me', '/91$ten', {'text': message});
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'WhatsApp తెరవడం సాధ్యం కాలేదు.'
                : 'Could not open WhatsApp.',
          ),
        ),
      );
    }
  }

  void _editWeekPayment(
    BuildContext context,
    LedgerCustomer customer,
    LedgerWeek week,
  ) {
    final current = customer.paymentForWeek(week.id);
    final ctrl = TextEditingController(
      text: CurrencyFormatter.formatEditable(current),
    );
    unawaited(
      showAppBottomSheet<void>(
        context: context,
        title: week.label,
        subtitle: week.date.isNotEmpty ? week.date : customer.name,
        builder: (sheetCtx) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinRouteAmountField(
                label: context.isTelugu
                    ? 'చెల్లింపు మొత్తం (₹)'
                    : 'Payment amount (₹)',
                controller: ctrl,
                highlightedPaid: current > 0,
                onSubmitted: (val) {
                  final amt = double.tryParse(val.trim()) ?? 0;
                  unawaited(
                    context.read<LedgerCubit>().updatePayment(
                      customerRowId: customer.rowId,
                      weekId: week.id,
                      amount: amt < 0 ? 0 : amt,
                    ),
                  );
                  Navigator.of(sheetCtx).pop();
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              FinRouteButton(
                label: context.l10n.actionSave,
                expand: true,
                onPressed: () {
                  final amt = double.tryParse(ctrl.text.trim()) ?? 0;
                  unawaited(
                    context.read<LedgerCubit>().updatePayment(
                      customerRowId: customer.rowId,
                      weekId: week.id,
                      amount: amt < 0 ? 0 : amt,
                    ),
                  );
                  Navigator.of(sheetCtx).pop();
                },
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
        final customer = state.snapshot.customers
            .cast<LedgerCustomer?>()
            .firstWhere(
              (c) => c?.rowId == widget.customerRowId,
              orElse: () => null,
            );
        if (customer == null) {
          return AppEmptyState(
            icon: LucideIcons.circleAlert,
            title: isTelugu ? 'కస్టమర్ కనబడలేదు' : 'Customer no longer active',
            description: isTelugu
                ? 'ఈ రికార్డ్ తొలగించబడింది లేదా ఆర్కైవ్ చేయబడింది.'
                : 'This record was archived or removed from the active route.',
          );
        }

        final paid = LedgerCalculator.totalPaid(customer);
        final due = LedgerCalculator.balanceDue(customer);
        final status = LedgerCalculator.statusOf(customer);
        final tone = switch (status) {
          'Paid Off' => LoanStatusTone.paidOff,
          'Archived' => LoanStatusTone.archived,
          _ => LoanStatusTone.active,
        };
        final openWeeks = state.openWeeks;
        final villages = state.villages;
        final hasPhone = PhoneFormatter.hasDialablePhone(customer.phone);

        final currentVillageOption = villages.cast<VillageOption?>().firstWhere(
          (v) =>
              v != null &&
              ((customer.villageId != null && v.id == customer.villageId) ||
                  (customer.villageName.isNotEmpty &&
                      v.name.toLowerCase() ==
                          customer.villageName.toLowerCase())),
          orElse: () => null,
        );
        final dropdownValue =
            _selectedVillageRowId ?? currentVillageOption?.rowId ?? '__top__';

        final progress = customer.disbursed > 0
            ? (paid / customer.disbursed).clamp(0.0, 1.0)
            : 1.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Metadata strip: Status + Given Date + Phone
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(tone: tone),
                if (customer.disbursedDate.isNotEmpty)
                  _MetaChip(
                    icon: LucideIcons.calendar,
                    label: '${l10n.tableGivenDate}: ${customer.disbursedDate}',
                  ),
                if (customer.phone.isNotEmpty)
                  _MetaChip(
                    icon: LucideIcons.phone,
                    label: customer.phone,
                  ),
                if (customer.renewedAtWeek != null &&
                    customer.renewedAtWeek!.isNotEmpty)
                  Builder(
                    builder: (context) {
                      final renewLabel = state.snapshot.weeks
                          .cast<LedgerWeek?>()
                          .firstWhere(
                            (w) => w?.id == customer.renewedAtWeek,
                            orElse: () => null,
                          )
                          ?.label;
                      return _MetaChip(
                        icon: LucideIcons.refreshCw,
                        label: isTelugu
                            ? 'పునరుద్ధరణ: ${renewLabel ?? customer.renewedAtWeek!}'
                            : 'Renewed: ${renewLabel ?? customer.renewedAtWeek!}',
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Fused Obsidian Metallic Repayment Vault + Adaptive Ruled 2x2 Breakdown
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
                  FinRouteVaultCard(
                    borderRadius: BorderRadius.zero,
                    showMetallicRim: false,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    accentGlow: progress >= 1
                        ? AppColors.vaultEmerald
                        : AppColors.goldMid,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isTelugu
                                  ? 'చెల్లింపు పురోగతి'
                                  : 'Repayment progress',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.vaultMuted),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.vaultSurface,
                                borderRadius: AppRadii.badge,
                                border: Border.all(
                                  color:
                                      (progress >= 1
                                              ? AppColors.vaultEmerald
                                              : AppColors.vaultSky)
                                          .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                '${(progress * 100).round()}%',
                                style: AppTypography.amount(
                                  context,
                                  fontSize: 11.5,
                                  color: progress >= 1
                                      ? AppColors.vaultEmerald
                                      : AppColors.vaultSky,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AnimatedProgressBar(
                          value: progress,
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.auroraCyan,
                              AppColors.vaultEmerald,
                            ],
                          ),
                          trackColor: AppColors.vaultSurface,
                        ),
                      ],
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _MetricCell(
                            label: l10n.kpiOriginalCapital,
                            value: CurrencyFormatter.formatInr(
                              customer.originalAmount > 0
                                  ? customer.originalAmount
                                  : customer.disbursed,
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: _MetricCell(
                            label: l10n.kpiTotalPayable,
                            value: CurrencyFormatter.formatInr(
                              customer.disbursed,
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
                          child: _MetricCell(
                            label: l10n.tableTotalPaid,
                            value: CurrencyFormatter.formatInr(paid),
                            valueColor: context.palette.paidDark,
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: _MetricCell(
                            label: l10n.tableRemainingDue,
                            value: CurrencyFormatter.formatInr(due),
                            valueColor: due > 0
                                ? context.palette.dangerDark
                                : context.palette.paidDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Call, WhatsApp, UPI QR & WhatsApp receipt actions
            const SizedBox(height: AppSpacing.md),
            if (hasPhone) ...[
              Row(
                children: [
                  Expanded(
                    child: FinRouteButton(
                      label: l10n.actionCall,
                      icon: LucideIcons.phone,
                      variant: FinRouteButtonVariant.secondary,
                      compact: true,
                      expand: true,
                      onPressed: () =>
                          unawaited(_callCustomer(context, customer.phone)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FinRouteButton(
                      label: l10n.actionWhatsApp,
                      icon: LucideIcons.messageCircle,
                      variant: FinRouteButtonVariant.secondary,
                      compact: true,
                      expand: true,
                      onPressed: () => unawaited(
                        _sendWhatsAppReminder(context, customer, openWeeks),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: FinRouteButton(
                    label: isTelugu ? 'UPI QR వసూలు' : 'Collect via UPI QR',
                    icon: LucideIcons.qrCode,
                    variant: FinRouteButtonVariant.secondary,
                    compact: true,
                    expand: true,
                    onPressed: () {
                      final activeWeek = state.activeCollectWeek;
                      final prevWeek = state.previousCollectWeek;
                      final prevAmt = customer.paymentForWeek(prevWeek?.id);
                      final suggestedAmt = prevAmt > 0 ? prevAmt : due;
                      var email = '';
                      try {
                        email =
                            context.read<AuthBloc>().state.session?.email ?? '';
                      } on Object {
                        email = '';
                      }
                      final biz = state.snapshot.lenderProfile.businessName
                          .trim();
                      unawaited(
                        UpiQrSheet.show(
                          context,
                          accountEmail: email,
                          businessName: biz.isNotEmpty
                              ? biz
                              : 'FinRoute Collect',
                          customer: customer,
                          initialAmount: suggestedAmt > 0 ? suggestedAmt : 0,
                          activeWeekLabel: activeWeek?.label,
                        ),
                      );
                    },
                  ),
                ),
                if (hasPhone && paid > 0) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: FinRouteButton(
                      label: l10n.actionSendReceipt,
                      icon: LucideIcons.receiptText,
                      variant: FinRouteButtonVariant.secondary,
                      compact: true,
                      expand: true,
                      onPressed: () => unawaited(
                        _sendWhatsAppReceipt(
                          context,
                          customer,
                          openWeeks,
                          paid,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // Week-by-week payment timeline (tappable to edit) + carried/adjustments
            if (openWeeks.isNotEmpty ||
                customer.carriedPaid != 0 ||
                customer.adjustmentPaid != 0) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isTelugu ? 'వారపు చెల్లింపుల చరిత్ర' : 'Weekly payments',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    isTelugu ? 'సవరించడానికి నొక్కండి' : 'Tap any week to edit',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (customer.carriedPaid != 0)
                    _BreakdownPill(
                      label: isTelugu ? 'గత కాలాల చెల్లింపు' : 'Prior cycles',
                      amount: customer.carriedPaid,
                    ),
                  for (final week in openWeeks)
                    _WeekPaymentChip(
                      week: week,
                      amount: customer.paymentForWeek(week.id),
                      pastAmount: customer.pastCyclePayments[week.id] ?? 0,
                      onTap: () => _editWeekPayment(context, customer, week),
                    ),
                  if (customer.adjustmentPaid != 0)
                    _BreakdownPill(
                      label: isTelugu ? 'సవరణలు' : 'Corrections',
                      amount: customer.adjustmentPaid,
                    ),
                ],
              ),
            ],

            // Move to village selector
            if (villages.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                isTelugu ? 'గ్రామానికి మార్చండి' : 'Move to village',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FinRoutePickerField<String>(
                      compact: true,
                      sheetTitle: isTelugu
                          ? 'గ్రామానికి మార్చండి'
                          : 'Move to village',
                      prefixIcon: LucideIcons.mapPin,
                      value: dropdownValue,
                      searchHint: isTelugu
                          ? 'గ్రామం వెతకండి...'
                          : 'Search village...',
                      options: [
                        FinRoutePickerOption<String>(
                          value: '__top__',
                          label: l10n.quickCollectGeneral,
                          icon: LucideIcons.layers,
                        ),
                        for (final v in villages)
                          FinRoutePickerOption<String>(
                            value: v.rowId,
                            label: v.name,
                            icon: LucideIcons.mapPin,
                          ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedVillageRowId = val),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FinRouteButton(
                    label: l10n.actionMove,
                    variant: FinRouteButtonVariant.secondary,
                    compact: true,
                    isLoading: _moving,
                    onPressed: () async {
                      setState(() => _moving = true);
                      await context.read<LedgerCubit>().moveCustomerToVillage(
                        customerRowId: customer.rowId,
                        targetVillageRowId: dropdownValue,
                      );
                      if (mounted) {
                        setState(() => _moving = false);
                      }
                    },
                  ),
                ],
              ),
            ],

            // Primary management actions
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: FinRouteButton(
                    label: l10n.actionEdit,
                    icon: LucideIcons.pencil,
                    variant: FinRouteButtonVariant.secondary,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onEditCustomer(customer);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FinRouteButton(
                    label: l10n.actionRenewLoan,
                    icon: LucideIcons.refreshCw,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onRenewCustomer(customer);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FinRouteButton(
              label: isTelugu
                  ? 'తొలగించి ఆర్కైవ్‌లో సేవ్ చేయండి'
                  : 'Delete & save to archive',
              icon: LucideIcons.trash2,
              variant: FinRouteButtonVariant.ghost,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                widget.onDeleteCustomer(customer);
              },
            ),
          ],
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: p.surfaceInput,
        borderRadius: AppRadii.badge,
        border: Border.all(color: p.rule),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: p.accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: p.inkSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: valueColor ?? context.palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekPaymentChip extends StatelessWidget {
  const _WeekPaymentChip({
    required this.week,
    required this.amount,
    required this.onTap,
    this.pastAmount = 0,
  });

  final LedgerWeek week;
  final double amount;
  final double pastAmount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isPaid = amount > 0;
    final showPast = !isPaid && pastAmount > 0;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.input,
      child: Container(
        constraints: const BoxConstraints(minWidth: 92),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isPaid
              ? p.paidSoft
              : (showPast ? p.surfaceSubtle : p.surfaceInput),
          borderRadius: AppRadii.input,
          border: Border.all(
            color: isPaid ? p.paidBorder : p.rule,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              week.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isPaid ? p.paidDark : p.slate,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (week.date.isNotEmpty)
              Text(
                week.date,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: p.slateMuted,
                ),
              ),
            const SizedBox(height: 3),
            Text(
              isPaid
                  ? CurrencyFormatter.formatInr(amount)
                  : (showPast ? CurrencyFormatter.formatInr(pastAmount) : '—'),
              style:
                  AppTypography.amount(
                    context,
                    fontSize: 13,
                    color: isPaid ? p.paidDark : p.slateMuted,
                  ).copyWith(
                    decoration: showPast
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownPill extends StatelessWidget {
  const _BreakdownPill({
    required this.label,
    required this.amount,
  });

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final positive = amount >= 0;
    return Container(
      constraints: const BoxConstraints(minWidth: 92),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: positive ? AppColors.routeBlueSoft : AppColors.dangerSoft,
        borderRadius: AppRadii.input,
        border: Border.all(
          color: positive ? AppColors.routeBlueBorder : AppColors.dangerBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: positive ? AppColors.routeBlueDark : AppColors.dangerDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${positive ? '+' : ''}${CurrencyFormatter.formatInr(amount)}',
            style: AppTypography.amount(
              context,
              fontSize: 13,
              color: positive ? AppColors.routeBlueDark : AppColors.dangerDark,
            ),
          ),
        ],
      ),
    );
  }
}
