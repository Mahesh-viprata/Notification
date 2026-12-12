import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:finroute_collect/core/widgets/finroute_surface_kit.dart';
import 'package:flutter/material.dart';

/// Flagship Enterprise Obsidian Metallic KPI summary panel fused above an
/// adaptive 2×2 ruled financial matrix with integrated loan status badges.
class RuledSummaryPanel extends StatelessWidget {
  const RuledSummaryPanel({
    required this.originalCapital,
    required this.totalPayable,
    required this.totalCollections,
    required this.balanceDue,
    required this.netCashInHand,
    this.activeCount,
    this.paidOffCount,
    super.key,
  });

  final num originalCapital;
  final num totalPayable;
  final num totalCollections;
  final num balanceDue;
  final num netCashInHand;
  final int? activeCount;
  final int? paidOffCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final hideAmounts = context.isPrivacyMode;
    final textTheme = Theme.of(context).textTheme;
    final negativeCash = netCashInHand < 0;
    final progress = totalPayable > 0
        ? (totalCollections / totalPayable).clamp(0.0, 1.0)
        : 0.0;
    final pct = (progress * 100).round();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brushed Obsidian Black & Champagne Gold Metallic Vault top
        FinRouteVaultCard(
          borderRadius: BorderRadius.zero,
          showMetallicRim: false,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.kpiBalanceDue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.vaultMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const VaultPrivacyToggleButton(size: 28),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.goldMid.withValues(alpha: 0.16),
                      borderRadius: AppRadii.badge,
                      border: Border.all(
                        color: AppColors.goldHighlight.withValues(
                          alpha: 0.44,
                        ),
                      ),
                    ),
                    child: Text(
                      '$pct%',
                      style: AppTypography.amount(
                        context,
                        fontSize: 11,
                        color: AppColors.goldHighlight,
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
                  amount: balanceDue,
                  fontSize: 28,
                  color: balanceDue > 0 ? Colors.white : AppColors.vaultEmerald,
                ),
              ),
              const SizedBox(height: 10),
              AnimatedProgressBar(
                value: progress,
                height: 5.5,
                gradient: AppColors.goldBarGradient,
                trackColor: Colors.white.withValues(alpha: 0.12),
              ),
              if (activeCount != null && paidOffCount != null) ...[
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _VaultCountChip(
                      dotColor: AppColors.goldHighlight,
                      label: '$activeCount ${l10n.statusActive}',
                    ),
                    _VaultCountChip(
                      dotColor: AppColors.vaultEmerald,
                      label: '$paidOffCount ${l10n.statusPaidOff}',
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Precision 2x2 financial ledger matrix
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MetricCell(
                  label: l10n.kpiOriginalCapital,
                  value: hideAmounts
                      ? '₹ ••,•••'
                      : CurrencyFormatter.formatInr(originalCapital),
                  valueColor: p.ink,
                  dotColor: p.accent,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _MetricCell(
                  label: l10n.kpiTotalPayable,
                  value: hideAmounts
                      ? '₹ ••,•••'
                      : CurrencyFormatter.formatInr(totalPayable),
                  valueColor: p.ink,
                  dotColor: p.violet,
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
                  value: hideAmounts
                      ? '₹ ••,•••'
                      : CurrencyFormatter.formatInr(totalCollections),
                  valueColor: p.paid,
                  dotColor: p.paid,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _MetricCell(
                  label: l10n.kpiNetCash,
                  value: hideAmounts
                      ? '₹ ••,•••'
                      : CurrencyFormatter.formatInr(netCashInHand),
                  valueColor: negativeCash ? p.danger : p.ink,
                  dotColor: negativeCash ? p.danger : p.waiting,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (p.isGlass) {
      return FinRouteGlassSurface(
        borderRadius: AppRadii.hero,
        borderColor: p.isDark
            ? AppColors.goldMid.withValues(alpha: 0.55)
            : p.glassBorder,
        shadows: p.cardShadow,
        child: content,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.hero,
        border: Border.all(
          color: p.isDark ? AppColors.goldMid.withValues(alpha: 0.42) : p.rule,
        ),
        boxShadow: AppColors.heroShadow,
      ),
      child: ClipRRect(
        borderRadius: AppRadii.hero,
        child: content,
      ),
    );
  }
}

class _VaultCountChip extends StatelessWidget {
  const _VaultCountChip({
    required this.dotColor,
    required this.label,
  });

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.vaultSurface,
        borderRadius: AppRadii.badge,
        border: Border.all(color: AppColors.vaultBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              color: Colors.white.withValues(alpha: 0.88),
              fontWeight: FontWeight.w600,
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
    required this.dotColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: 11,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: p.slate,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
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
