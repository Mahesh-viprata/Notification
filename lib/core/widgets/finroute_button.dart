import 'dart:async';

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum FinRouteButtonVariant { primary, secondary, danger, ghost }

/// Flagship FinRoute neo-bank button with Royal Indigo-to-Violet gradient on
/// primary CTAs, tactile press scale, haptic pulse, and Light/Dark adaptation.
class FinRouteButton extends StatefulWidget {
  const FinRouteButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = FinRouteButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FinRouteButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final bool compact;

  @override
  State<FinRouteButton> createState() => _FinRouteButtonState();
}

class _FinRouteButtonState extends State<FinRouteButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = !widget.isLoading && widget.onPressed != null;
    final minHeight = widget.compact ? 42.0 : 50.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final spinnerColor =
        widget.variant == FinRouteButtonVariant.primary ||
            widget.variant == FinRouteButtonVariant.danger
        ? Colors.white
        : p.accent;

    final child = AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      child: Row(
        key: ValueKey<bool>(widget.isLoading),
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.isLoading) ...[
            SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(spinnerColor),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ] else if (widget.icon != null) ...[
            Icon(widget.icon, size: 17),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    final shape = RoundedRectangleBorder(borderRadius: AppRadii.button);
    final padding = EdgeInsets.symmetric(
      horizontal: widget.compact ? AppSpacing.md : AppSpacing.lg,
      vertical: widget.compact ? 8 : 12,
    );

    void onTap() {
      unawaited(HapticFeedback.lightImpact());
      widget.onPressed?.call();
    }

    Widget button;
    switch (widget.variant) {
      case FinRouteButtonVariant.primary:
        final filled = FilledButton(
          onPressed: enabled ? onTap : null,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: p.accent.withValues(alpha: 0.35),
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
            minimumSize: Size(widget.expand ? double.infinity : 64, minHeight),
            padding: padding,
            shape: shape,
            elevation: 0,
          ),
          child: child,
        );
        final btnRadius = p.isGlass
            ? BorderRadius.circular(16)
            : AppRadii.button;
        button = DecoratedBox(
          decoration: BoxDecoration(
            gradient: enabled ? AppColors.primaryActionGradient : null,
            borderRadius: btnRadius,
            border: p.isGlass && enabled
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.36),
                    width: 1.1,
                  )
                : null,
            boxShadow: (enabled && !widget.compact)
                ? AppColors.primaryButtonShadow
                : null,
          ),
          child: filled,
        );
      case FinRouteButtonVariant.secondary:
        final secRadius = p.isGlass
            ? BorderRadius.circular(16)
            : AppRadii.button;
        button = OutlinedButton(
          onPressed: enabled ? onTap : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: p.ink,
            backgroundColor: p.isGlass ? p.glassSurface : p.surface,
            side: BorderSide(
              color: p.isGlass ? p.glassBorder : p.ruleStrong,
              width: p.isGlass ? 1.2 : 1.0,
            ),
            minimumSize: Size(widget.expand ? double.infinity : 64, minHeight),
            padding: padding,
            shape: RoundedRectangleBorder(borderRadius: secRadius),
          ),
          child: child,
        );
      case FinRouteButtonVariant.danger:
        button = FilledButton(
          onPressed: enabled ? onTap : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            minimumSize: Size(widget.expand ? double.infinity : 64, minHeight),
            padding: padding,
            shape: shape,
            elevation: 0,
          ),
          child: child,
        );
      case FinRouteButtonVariant.ghost:
        button = TextButton(
          onPressed: enabled ? onTap : null,
          style: TextButton.styleFrom(
            foregroundColor: p.accent,
            minimumSize: Size(widget.expand ? double.infinity : 48, minHeight),
            padding: padding,
            shape: shape,
          ),
          child: child,
        );
    }

    final wrapped = Listener(
      onPointerDown: enabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: (_pressed && enabled && !reduceMotion) ? 0.968 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: button,
      ),
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: wrapped)
        : wrapped;
  }
}
