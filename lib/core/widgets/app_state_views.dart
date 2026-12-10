import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_button.dart';
import 'package:flutter/material.dart';

/// Actionable empty state inviting the operator to take the next step.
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
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: AppColors.rule),
                ),
                child: Icon(icon, size: 26, color: AppColors.slate),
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
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.dangerSoft,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: AppColors.dangerBorder),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 26,
                  color: AppColors.danger,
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
                  icon: Icons.refresh_rounded,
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

/// Lightweight animated skeleton placeholder respecting OS reduce-motion.
class AppSkeletonBox extends StatefulWidget {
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
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    unawaited(_controller.repeat(reverse: true));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final radius = widget.borderRadius ?? BorderRadius.circular(AppRadii.sm);

    if (reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle,
          borderRadius: radius,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          AppColors.surfaceSubtle,
          AppColors.rule,
          _controller.value,
        );
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: radius,
          ),
        );
      },
    );
  }
}

/// Skeleton loading placeholder shaped like the ruled KPI panel + route cards.
class LedgerSkeletonView extends StatelessWidget {
  const LedgerSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        AppSkeletonBox(height: 144, borderRadius: AppRadii.card),
        const SizedBox(height: AppSpacing.lg),
        AppSkeletonBox(height: 44, borderRadius: AppRadii.input),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < 4; i++) ...[
          AppSkeletonBox(height: 96, borderRadius: AppRadii.card),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
