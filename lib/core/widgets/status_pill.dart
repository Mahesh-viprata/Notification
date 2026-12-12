import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:flutter/material.dart';

enum LoanStatusTone { active, paidOff, archived, deleted }

/// Crisp adaptive status badge with glowing semantic dot across Light & Dark.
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
    final p = context.palette;
    final (String label, Color fg, Color bg, Color dotColor) = switch (tone) {
      LoanStatusTone.active => (
        customLabel ?? l10n.statusActive,
        p.waitingDark,
        p.waitingSoft,
        p.waiting,
      ),
      LoanStatusTone.paidOff => (
        customLabel ?? l10n.statusPaidOff,
        p.paidDark,
        p.paidSoft,
        p.paid,
      ),
      LoanStatusTone.archived => (
        customLabel ?? l10n.statusArchived,
        p.slate,
        p.surfaceSubtle,
        p.slateMuted,
      ),
      LoanStatusTone.deleted => (
        customLabel ?? l10n.statusDeleted,
        p.dangerDark,
        p.dangerSoft,
        p.danger,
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
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum SyncVisualState { saved, syncing, waiting, attention }

/// Luminous header pill communicating live cloud & outbox sync confidence.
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
    final p = context.palette;
    final (Color fg, Color bg, Color dotColor) = switch (state) {
      SyncVisualState.saved => (p.paidDark, p.paidSoft, p.paid),
      SyncVisualState.syncing => (p.waitingDark, p.waitingSoft, p.waiting),
      SyncVisualState.waiting => (p.waitingDark, p.waitingSoft, p.waiting),
      SyncVisualState.attention => (p.dangerDark, p.dangerSoft, p.danger),
    };

    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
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
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    final pill = p.isGlass
        ? FinRouteGlassPill(
            borderRadius: AppRadii.badge,
            tintColor: bg,
            rimTint: dotColor.withValues(alpha: p.isDark ? 0.55 : 0.72),
            elevated: false,
            child: SizedBox(
              height: 32,
              child: Center(widthFactor: 1, child: rowContent),
            ),
          )
        : AnimatedContainer(
            height: 32,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadii.badge,
              border: Border.all(
                color: dotColor.withValues(alpha: p.isDark ? 0.35 : 0.24),
              ),
            ),
            child: rowContent,
          );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.badge,
      child: pill,
    );
  }
}
