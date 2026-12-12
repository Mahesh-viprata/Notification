import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/borrower_actions.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Guided step-by-step frosted bottom sheet for rapid Sunday-evening WhatsApp
/// follow-ups across unpaid borrowers who have a WhatsApp-reachable phone.
class UnpaidReminderQueueSheet extends StatefulWidget {
  const UnpaidReminderQueueSheet({
    required this.unpaidCustomers,
    required this.activeWeek,
    required this.previousWeek,
    super.key,
  });

  final List<LedgerCustomer> unpaidCustomers;
  final LedgerWeek activeWeek;
  final LedgerWeek? previousWeek;

  static Future<void> show(
    BuildContext context, {
    required List<LedgerCustomer> unpaidCustomers,
    required LedgerWeek activeWeek,
    required LedgerWeek? previousWeek,
  }) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'బాకీ రిమైండర్ క్యూ' : 'Unpaid reminder queue',
      subtitle: isTelugu
          ? '${activeWeek.label} — WhatsApp లో ఒక్కొక్కరికి త్వరగా పంపండి'
          : '${activeWeek.label} — Step through unpaid borrowers on WhatsApp',
      builder: (_) => UnpaidReminderQueueSheet(
        unpaidCustomers: unpaidCustomers,
        activeWeek: activeWeek,
        previousWeek: previousWeek,
      ),
    );
  }

  @override
  State<UnpaidReminderQueueSheet> createState() =>
      _UnpaidReminderQueueSheetState();
}

class _UnpaidReminderQueueSheetState extends State<UnpaidReminderQueueSheet> {
  int _index = 0;
  int _sentCount = 0;

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final p = context.palette;
    final total = widget.unpaidCustomers.length;

    if (total == 0 || _index >= total) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteGlassSurface(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  FinRouteIconBadge(
                    icon: LucideIcons.circleCheck,
                    color: p.paid,
                    backgroundColor: p.paidSoft,
                    size: 48,
                    iconSize: 22,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isTelugu ? 'అన్ని రిమైండర్లు పూర్తయ్యాయి' : 'All caught up',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isTelugu
                        ? '$_sentCount WhatsApp రిమైండర్లు తెరవబడ్డాయి.'
                        : 'Opened $_sentCount WhatsApp reminder(s) in this session.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.slate,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FinRouteButton(
            label: context.l10n.actionClose,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }

    final cust = widget.unpaidCustomers[_index];
    final name = cust.name.isNotEmpty ? cust.name : cust.id;
    final due = LedgerCalculator.balanceDue(cust);
    final prevPaid = cust.paymentForWeek(widget.previousWeek?.id);
    final progress = (_index + 1) / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              isTelugu
                  ? '${_index + 1} / $total మిగిలినవారు'
                  : '${_index + 1} of $total unpaid',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: p.inkSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (_sentCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.paidSoft,
                  borderRadius: AppRadii.badge,
                  border: Border.all(color: p.paidBorder),
                ),
                child: Text(
                  isTelugu ? '$_sentCount పంపారు' : '$_sentCount sent',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: p.paidDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedProgressBar(
          value: progress,
          gradient: const LinearGradient(
            colors: [AppColors.royalIndigo, AppColors.paidBright],
          ),
        ),
        const SizedBox(height: 14),
        FinRouteGlassSurface(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FinRouteAvatar(name: name, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: p.ink,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${cust.id}, ${PhoneFormatter.digitsOnly(cust.phone)}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: p.slate),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          unawaited(BorrowerActions.launchDialer(cust.phone)),
                      icon: Icon(LucideIcons.phone, size: 17, color: p.accent),
                      style: IconButton.styleFrom(
                        backgroundColor: p.accentSoft,
                      ),
                      tooltip: context.l10n.actionCall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTelugu ? 'మిగిలిన బాకీ' : 'Balance due',
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(color: p.slate),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyFormatter.formatInr(due),
                            style: AppTypography.amount(
                              context,
                              fontSize: 18,
                              color: p.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (prevPaid > 0)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              isTelugu ? 'గత వారం' : 'Last week',
                              style: Theme.of(
                                context,
                              ).textTheme.labelSmall?.copyWith(color: p.slate),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatInr(prevPaid),
                              style: AppTypography.amount(
                                context,
                                color: p.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FinRouteButton(
                label: isTelugu ? 'దాటవేయి' : 'Skip',
                variant: FinRouteButtonVariant.secondary,
                onPressed: () {
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _index++);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FinRouteButton(
                label: isTelugu ? 'WhatsApp & తదుపరి' : 'WhatsApp & next',
                icon: LucideIcons.messageCircle,
                onPressed: () {
                  unawaited(HapticFeedback.lightImpact());
                  unawaited(
                    BorrowerActions.launchWhatsAppReminder(
                      context,
                      customer: cust,
                      prevWeek: widget.previousWeek,
                    ),
                  );
                  setState(() {
                    _sentCount++;
                    _index++;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
