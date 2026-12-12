import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/core/widgets/finroute_picker.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared, localization-aware field operator actions for borrowers:
/// WhatsApp receipts & reminders, direct dialing, clipboard copy, and the
/// frosted long-press quick context menu.
abstract final class BorrowerActions {
  static Future<bool> launchDialer(String phone) async {
    if (!PhoneFormatter.hasDialablePhone(phone)) return false;
    return launchUrl(
      Uri(scheme: 'tel', path: PhoneFormatter.digitsOnly(phone)),
    );
  }

  static Future<bool> launchWhatsAppReminder(
    BuildContext context, {
    required LedgerCustomer customer,
    LedgerWeek? prevWeek,
  }) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return false;
    final due = LedgerCalculator.balanceDue(customer);
    final prevAmt = customer.paymentForWeek(prevWeek?.id);
    final name = customer.name.isNotEmpty ? customer.name : customer.id;
    final msg = context.l10n.whatsappPaymentReminder(
      name,
      CurrencyFormatter.formatInr(prevAmt > 0 ? prevAmt : due),
      CurrencyFormatter.formatInr(due),
    );
    return launchUrl(
      Uri.https('wa.me', '/91$ten', {'text': msg}),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<bool> launchWhatsAppReceipt(
    BuildContext context, {
    required LedgerCustomer customer,
    required double paidAmount,
    String? weekDate,
    double? balanceDueOverride,
  }) async {
    final ten = PhoneFormatter.indianTenDigits(customer.phone);
    if (ten.length < 10) return false;
    final name = customer.name.isNotEmpty ? customer.name : customer.id;
    final due = balanceDueOverride ?? LedgerCalculator.balanceDue(customer);
    final effectiveDate = (weekDate != null && weekDate.trim().isNotEmpty)
        ? weekDate.trim()
        : WeekDateUtils.formatDmy(DateTime.now());
    final msg = context.l10n.whatsappPaymentReceipt(
      name,
      CurrencyFormatter.formatInr(paidAmount),
      effectiveDate,
      CurrencyFormatter.formatInr(due < 0 ? 0 : due),
    );
    return launchUrl(
      Uri.https('wa.me', '/91$ten', {'text': msg}),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<void> copyPhone(
    BuildContext context, {
    required String phone,
  }) async {
    final digits = PhoneFormatter.digitsOnly(phone);
    if (digits.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: digits));
    if (!context.mounted) return;
    unawaited(HapticFeedback.lightImpact());
    final isTelugu = context.isTelugu;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            isTelugu
                ? 'ఫోన్ నంబర్ కాపీ అయింది: $digits'
                : 'Phone number copied: $digits',
          ),
        ),
      );
  }

  /// Displays a frosted iOS-style long-press quick menu for any borrower card.
  static Future<void> showLongPressMenu(
    BuildContext context, {
    required LedgerCustomer customer,
    required VoidCallback onOpenDetails,
    required VoidCallback onRenew,
    VoidCallback? onEdit,
    LedgerWeek? activeWeek,
    LedgerWeek? previousWeek,
  }) async {
    unawaited(HapticFeedback.mediumImpact());
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final displayName = customer.name.isNotEmpty ? customer.name : customer.id;
    final due = LedgerCalculator.balanceDue(customer);
    final totalPaid = LedgerCalculator.totalPaid(customer);
    final weekPaid = activeWeek != null
        ? customer.paymentForWeek(activeWeek.id)
        : 0.0;
    final receiptAmt = weekPaid > 0 ? weekPaid : totalPaid;
    final hasPhone = PhoneFormatter.hasDialablePhone(customer.phone);
    final hasWhatsApp = PhoneFormatter.hasWhatsAppPhone(customer.phone);

    final action = await showFinRouteActionSheet<String>(
      context: context,
      title: displayName,
      subtitle:
          '${customer.id}, ${isTelugu ? 'బాకీ' : 'Due'} ${CurrencyFormatter.formatInr(due)}',
      options: [
        if (hasWhatsApp && receiptAmt > 0)
          FinRoutePickerOption<String>(
            value: 'receipt',
            label: isTelugu ? 'WhatsApp రసీదు పంపండి' : 'Send WhatsApp receipt',
            subtitle:
                '${CurrencyFormatter.formatInr(receiptAmt)}  ${isTelugu ? 'చెల్లింపు ధృవీకరణ' : 'payment confirmation'}',
            icon: LucideIcons.receiptText,
            iconColor: p.paid,
            iconBg: p.paidSoft,
          ),
        if (hasWhatsApp && due > 0)
          FinRoutePickerOption<String>(
            value: 'reminder',
            label: isTelugu
                ? 'WhatsApp రిమైండర్ పంపండి'
                : 'Send WhatsApp reminder',
            subtitle: isTelugu
                ? 'బాకీ ${CurrencyFormatter.formatInr(due)} సందేశం'
                : 'Reminder for ${CurrencyFormatter.formatInr(due)} due',
            icon: LucideIcons.messageCircle,
            iconColor: p.paid,
            iconBg: p.paidSoft,
          ),
        if (hasPhone)
          FinRoutePickerOption<String>(
            value: 'call',
            label: l10n.actionCall,
            subtitle: PhoneFormatter.digitsOnly(customer.phone),
            icon: LucideIcons.phone,
            iconColor: p.accent,
            iconBg: p.accentSoft,
          ),
        if (hasPhone)
          FinRoutePickerOption<String>(
            value: 'copy_phone',
            label: isTelugu ? 'ఫోన్ నంబర్ కాపీ చేయండి' : 'Copy phone number',
            icon: LucideIcons.copy,
            iconColor: p.inkSecondary,
            iconBg: p.surfaceSubtle,
          ),
        FinRoutePickerOption<String>(
          value: 'details',
          label: isTelugu ? 'పూర్తి వివరాలు చూడండి' : 'Open full details',
          icon: LucideIcons.userRound,
          iconColor: p.accent,
          iconBg: p.accentSoft,
        ),
        if (onEdit != null)
          FinRoutePickerOption<String>(
            value: 'edit',
            label: l10n.actionEdit,
            icon: LucideIcons.pencil,
            iconColor: p.violet,
            iconBg: p.villageTint,
          ),
        FinRoutePickerOption<String>(
          value: 'renew',
          label: l10n.actionRenewLoan,
          icon: LucideIcons.refreshCw,
          iconColor: p.waitingDark,
          iconBg: p.waitingSoft,
        ),
      ],
    );

    if (!context.mounted || action == null) return;
    switch (action) {
      case 'receipt':
        await launchWhatsAppReceipt(
          context,
          customer: customer,
          paidAmount: receiptAmt,
          weekDate: activeWeek?.date,
        );
      case 'reminder':
        await launchWhatsAppReminder(
          context,
          customer: customer,
          prevWeek: previousWeek,
        );
      case 'call':
        await launchDialer(customer.phone);
      case 'copy_phone':
        await copyPhone(context, phone: customer.phone);
      case 'details':
        onOpenDetails();
      case 'edit':
        onEdit?.call();
      case 'renew':
        onRenew();
    }
  }
}
