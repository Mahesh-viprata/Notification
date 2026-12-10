import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:flutter/material.dart';

/// Refined fintech KPI summary panel ("Sunday route book").
///
/// Uses disciplined typography and color restraint:
/// - Balance Due leads with collection recovery progress bar.
/// - Secondary figures stay in crisp Ink (`#0F172A`), with Emerald reserved
///   for Total Collections and Red only for negative cash.
/// - Telugu labels wrap cleanly without truncation.
class RuledSummaryPanel extends StatelessWidget {
  const RuledSummaryPanel({
    required this.originalCapital,
    required this.totalPayable,
    required this.totalCollections,
    required this.balanceDue,
    required this.netCashInHand,
    super.key,
  });

  final num originalCapital;
  final num totalPayable;
  final num totalCollections;
  final num balanceDue;
  final num netCashInHand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final negativeCash = netCashInHand < 0;
    final progress = totalPayable > 0
        ? (totalCollections / totalPayable).clamp(0.0, 1.0)
        : 0.0;
    final pct = (progress * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.rule),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md + 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.kpiBalanceDue,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.slate,
                        ),
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: AppTypography.amount(
                        context,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.paid,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatInr(balanceDue),
                    style: AppTypography.amount(
                      context,
                      fontSize: 26,
                      color: balanceDue > 0 ? AppColors.ink : AppColors.paid,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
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
          const Divider(height: 1),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricCell(
                    label: l10n.kpiOriginalCapital,
                    value: CurrencyFormatter.formatInr(originalCapital),
                    valueColor: AppColors.ink,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: _MetricCell(
                    label: l10n.kpiTotalPayable,
                    value: CurrencyFormatter.formatInr(totalPayable),
                    valueColor: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricCell(
                    label: l10n.kpiTotalCollections,
                    value: CurrencyFormatter.formatInr(totalCollections),
                    valueColor: AppColors.paid,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: _MetricCell(
                    label: l10n.kpiNetCash,
                    value: CurrencyFormatter.formatInr(netCashInHand),
                    valueColor: negativeCash ? AppColors.danger : AppColors.ink,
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

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 11.5,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.amount(
                context,
                fontSize: 15.5,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
