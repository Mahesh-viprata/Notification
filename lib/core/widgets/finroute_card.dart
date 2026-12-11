import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_surface_kit.dart';
import 'package:flutter/material.dart';

/// Adaptive elevated FinRoute surface card using crisp borders, indigo-tinted
/// elevation shadows, optional press dip, and optional left semantic stripe.
class FinRouteCard extends StatelessWidget {
  const FinRouteCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.borderRadius,
    this.elevated = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? accentColor;
  final BorderRadius? borderRadius;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = borderRadius ?? AppRadii.card;
    final bg = backgroundColor ?? p.surface;
    final border = borderColor ?? p.rule;

    final content = Material(
      type: MaterialType.transparency,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              borderRadius: radius,
              splashColor: p.accent.withValues(alpha: 0.08),
              highlightColor: p.accent.withValues(alpha: 0.04),
              child: Padding(padding: padding, child: child),
            ),
    );

    final inner = ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: accentColor == null
              ? null
              : Border(
                  left: BorderSide(color: accentColor!, width: 3.5),
                ),
        ),
        child: content,
      ),
    );

    final card = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border),
        boxShadow: elevated ? p.cardShadow : null,
      ),
      child: inner,
    );

    if (onTap == null) return card;
    return FinRoutePressScale(child: card);
  }
}
