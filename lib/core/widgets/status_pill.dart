import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:flutter/material.dart';

enum LoanStatusTone { active, paidOff, archived, deleted }

/// Clean borderless tinted badge for loan statuses.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.tone,
    super.key,
    this.customLabel,
  });

  final LoanStatusTone tone;
  final String? customLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String label, Color fg, Color bg, Color dotColor) = switch (tone) {
      LoanStatusTone.active => (
        customLabel ?? l10n.statusActive,
        AppColors.waitingDark,
        AppColors.waitingSoft,
        AppColors.waiting,
      ),
      LoanStatusTone.paidOff => (
        customLabel ?? l10n.statusPaidOff,
        AppColors.paidDark,
        AppColors.paidSoft,
        AppColors.paid,
      ),
      LoanStatusTone.archived => (
        customLabel ?? l10n.statusArchived,
        AppColors.inkSecondary,
        AppColors.surfaceSubtle,
        AppColors.slate,
      ),
      LoanStatusTone.deleted => (
        customLabel ?? l10n.statusDeleted,
        AppColors.dangerDark,
        AppColors.dangerSoft,
        AppColors.danger,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

enum SyncVisualState { saved, syncing, waiting, attention }

/// Calm, compact header pill communicating cloud & outbox sync confidence.
class SyncStatusPill extends StatelessWidget {
  const SyncStatusPill({
    required this.state,
    required this.label,
    super.key,
    this.onTap,
  });

  final SyncVisualState state;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, Color dotColor) = switch (state) {
      SyncVisualState.saved => (
        AppColors.paidDark,
        AppColors.paidSoft,
        AppColors.paid,
      ),
      SyncVisualState.syncing => (
        AppColors.waitingDark,
        AppColors.waitingSoft,
        AppColors.waiting,
      ),
      SyncVisualState.waiting => (
        AppColors.waitingDark,
        AppColors.waitingSoft,
        AppColors.waiting,
      ),
      SyncVisualState.attention => (
        AppColors.dangerDark,
        AppColors.dangerSoft,
        AppColors.danger,
      ),
    };

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: pill,
    );
  }
}
