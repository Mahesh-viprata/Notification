import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_button.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

/// Actionable empty state adapting cleanly across Light & Dark themes.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.hero,
                  border: Border.all(color: p.accentBorder),
                  boxShadow: p.cardShadow,
                ),
                child: Icon(icon, size: 26, color: p.accent),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                FinRouteButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  compact: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Clear, direct error state explaining what happened and how to retry.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    required this.message,
    super.key,
    this.title,
    this.onRetry,
  });

  final String? title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: p.dangerSoft,
                  borderRadius: AppRadii.hero,
                  border: Border.all(color: p.dangerBorder),
                ),
                child: Icon(
                  LucideIcons.circleAlert,
                  size: 26,
                  color: p.danger,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title ?? l10n.errorGeneric,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.lg),
                FinRouteButton(
                  label: l10n.actionRetry,
                  icon: LucideIcons.refreshCw,
                  onPressed: onRetry,
                  compact: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Silky adaptive Light/Dark shimmer placeholder honoring OS reduced-motion.
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    required this.height,
    super.key,
    this.width = double.infinity,
    this.borderRadius,
  });

  final double height;
  final double width;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final radius = borderRadius ?? BorderRadius.circular(12);

    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: p.shimmerBase,
        borderRadius: radius,
      ),
    );

    if (reduceMotion) return box;

    return Shimmer.fromColors(
      baseColor: p.shimmerBase,
      highlightColor: p.shimmerHighlight,
      period: const Duration(milliseconds: 1300),
      child: box,
    );
  }
}

/// Shimmer loading placeholder shaped like the Royal Aurora Hero + Grouped
/// Ledger sheet.
class LedgerSkeletonView extends StatelessWidget {
  const LedgerSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        AppSkeletonBox(height: 158, borderRadius: AppRadii.hero),
        const SizedBox(height: AppSpacing.lg),
        AppSkeletonBox(height: 44, borderRadius: AppRadii.input),
        const SizedBox(height: AppSpacing.md),
        AppSkeletonBox(height: 20, width: 120, borderRadius: AppRadii.badge),
        const SizedBox(height: AppSpacing.sm),
        AppSkeletonBox(height: 290, borderRadius: AppRadii.card),
      ],
    );
  }
}
