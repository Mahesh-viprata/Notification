import 'dart:async';

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Signature Obsidian Black & Brushed Champagne Gold luxury card (Amex Black /
/// CRED aesthetic) with beveled gold metallic foil border, brushed satin sheen,
/// fine guilloché contour arcs, and top gold specular highlight.
class FinRouteVaultCard extends StatelessWidget {
  const FinRouteVaultCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.borderRadius,
    this.accentGlow,
    this.gradient,
    this.showMetallicRim = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Color? accentGlow;
  final Gradient? gradient;
  final bool showMetallicRim;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius =
        borderRadius ?? (p.isGlass ? BorderRadius.circular(26) : AppRadii.hero);
    final primaryGlow = accentGlow ?? AppColors.goldMid;

    // Apple iOS 26 Liquid Glass Hero Vault (translucent smoked crystal over
    // the cached sculpted titanium studio ribbons with 5-layer optical glass
    // meniscus, caustic bottom bounce, and GPU-cached guilloché mesh)
    if (p.isGlass && showMetallicRim) {
      final glassGradient =
          gradient ??
          (p.isDark
              ? AppColors.glassVaultGradient
              : AppColors.glassLightVaultGradient);

      final glassVault = DecoratedBox(
        decoration: BoxDecoration(
          gradient: glassGradient,
          borderRadius: radius,
        ),
        child: CustomPaint(
          foregroundPainter: LiquidGlassOpticalPainter(
            borderRadius: radius,
            isDark: true,
            strokeWidth: 1.65,
            rimOpacity: 1.22,
            glossOpacity: 1.42,
            causticOpacity: 1.25,
            rimTint: p.isDark ? AppColors.goldHighlight : Colors.white,
            outerEtch: false,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _VaultMeshPainter(accentGlow: primaryGlow),
                    ),
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: onTap == null
                    ? Padding(padding: padding, child: child)
                    : InkWell(
                        onTap: onTap,
                        borderRadius: radius,
                        splashColor: Colors.white.withValues(alpha: 0.14),
                        highlightColor: Colors.white.withValues(alpha: 0.06),
                        child: Padding(padding: padding, child: child),
                      ),
              ),
            ],
          ),
        ),
      );

      return RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: p.isDark
                    ? const Color(0x52000000)
                    : const Color(0x1F0F172A),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: glassVault,
          ),
        ),
      );
    }

    final innerRadius = showMetallicRim && radius != BorderRadius.zero
        ? BorderRadius.circular(
            (radius.topLeft.x - 1.25).clamp(0.0, 40.0),
          )
        : radius;
    final effectiveGradient =
        gradient ??
        (p.isGlass
            ? (p.isDark
                  ? AppColors.glassVaultGradient
                  : AppColors.glassLightVaultGradient)
            : AppColors.vaultGradient);

    final vaultContent = DecoratedBox(
      decoration: BoxDecoration(gradient: effectiveGradient),
      child: Stack(
        children: [
          // Brushed obsidian satin sheen + champagne-gold guilloché arcs
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _VaultMeshPainter(accentGlow: primaryGlow),
                ),
              ),
            ),
          ),
          // Crisp 1px top brushed-gold specular gleam
          Positioned(
            top: 0,
            left: 18,
            right: 18,
            child: IgnorePointer(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColors.vaultTopSheen,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: onTap == null
                ? Padding(padding: padding, child: child)
                : InkWell(
                    onTap: onTap,
                    splashColor: AppColors.goldHighlight.withValues(
                      alpha: 0.10,
                    ),
                    highlightColor: AppColors.goldHighlight.withValues(
                      alpha: 0.05,
                    ),
                    child: Padding(padding: padding, child: child),
                  ),
          ),
        ],
      ),
    );

    final innerCard = ClipRRect(
      borderRadius: innerRadius,
      child: vaultContent,
    );

    if (!showMetallicRim) {
      return innerCard;
    }

    return Container(
      padding: const EdgeInsets.all(1.25),
      decoration: BoxDecoration(
        gradient: AppColors.goldRimGradient,
        borderRadius: radius,
        boxShadow: [
          ...AppColors.heroShadow,
          BoxShadow(
            color: AppColors.goldMid.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: innerCard,
    );
  }
}

class _VaultMeshPainter extends CustomPainter {
  const _VaultMeshPainter({required this.accentGlow});

  final Color accentGlow;

  @override
  void paint(Canvas canvas, Size size) {
    // Diagonal brushed-titanium satin light reflection
    final satinPaint = Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-0.8, -1),
        end: const Alignment(0.9, 1),
        stops: const [0.0, 0.34, 0.50, 0.66, 1.0],
        colors: [
          Colors.transparent,
          Colors.transparent,
          AppColors.goldHighlight.withValues(alpha: 0.055),
          Colors.transparent,
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, satinPaint);

    // Subtle warm champagne-gold corner luminance
    final topRightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.86, -0.84),
        radius: 0.92,
        colors: [
          accentGlow.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, topRightPaint);

    // Subtle antique bronze ambient warmth bottom-left
    final bottomLeftPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.92, 0.96),
        radius: 0.80,
        colors: [
          AppColors.goldDeep.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bottomLeftPaint);

    // Fine banknote guilloché contour arcs in champagne gold
    final linePaint = Paint()
      ..color = AppColors.goldHighlight.withValues(alpha: 0.085)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    for (var i = 0; i < 4; i++) {
      final offset = i * 24.0;
      final path = Path()
        ..moveTo(size.width * 0.38 + offset, -14)
        ..quadraticBezierTo(
          size.width * 0.72 + offset * 0.5,
          size.height * 0.44,
          size.width + 18,
          size.height * 0.78 - offset * 0.38,
        );
      canvas.drawPath(path, linePaint);
    }

    // Subtle micro-etched gold dot grid in upper-right corner
    final dotPaint = Paint()
      ..color = AppColors.goldHighlight.withValues(alpha: 0.11);
    const step = 14.0;
    for (var x = size.width * 0.64; x < size.width - 10; x += step) {
      for (var y = 12.0; y < size.height * 0.44; y += step) {
        canvas.drawCircle(Offset(x, y), 0.85, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VaultMeshPainter oldDelegate) =>
      oldDelegate.accentGlow != accentGlow;
}

/// Adaptive elevated grouped banking sheet container separating rows with crisp
/// inset `1px` hairlines across Normal and iPhone Liquid Glass modes.
class FinRouteGroupedCard extends StatelessWidget {
  const FinRouteGroupedCard({
    required this.children,
    super.key,
    this.dividerIndent = 16,
    this.useGlassBlur = false,
  });

  final List<Widget> children;
  final double dividerIndent;
  final bool useGlassBlur;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final content = Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: dividerIndent),
            children[i],
          ],
        ],
      ),
    );

    if (p.isGlass) {
      return FinRouteGlassSurface(
        useBlur: useGlassBlur,
        shadows: p.cardShadow,
        child: content,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.card,
        border: Border.all(color: p.rule),
        boxShadow: p.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(color: p.surface, child: content),
    );
  }
}

/// Crisp section header resting cleanly above a grouped sheet or list.
class FinRouteSectionHeader extends StatelessWidget {
  const FinRouteSectionHeader({
    required this.title,
    super.key,
    this.count,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final int? count;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 2, 8),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: p.ink,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: AppRadii.badge,
                    ),
                    child: Text(
                      '$count',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: p.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: row,
    );
  }
}

/// Tactile press-scale wrapper (`0.972` spring micro-dip) honoring OS
/// reduced-motion accessibility preferences.
class FinRoutePressScale extends StatefulWidget {
  const FinRoutePressScale({
    required this.child,
    super.key,
    this.enabled = true,
    this.pressedScale = 0.972,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<FinRoutePressScale> createState() => _FinRoutePressScaleState();
}

class _FinRoutePressScaleState extends State<FinRoutePressScale> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || reduceMotion) return widget.child;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class FinRouteSegmentOption<T> {
  const FinRouteSegmentOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Adaptive sliding-pill segmented control with lifted thumb and compact `360dp`
/// auto-fit safety.
class FinRouteSegmentedControl<T> extends StatelessWidget {
  const FinRouteSegmentedControl({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    super.key,
    this.expand = false,
    this.height = 40,
  });

  final List<FinRouteSegmentOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 210);

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (final opt in options)
          expand
              ? Expanded(
                  child: _SegmentButton<T>(
                    option: opt,
                    selected: opt.value == selectedValue,
                    duration: duration,
                    constrained: true,
                    onTap: () {
                      if (opt.value != selectedValue) {
                        unawaited(HapticFeedback.selectionClick());
                        onChanged(opt.value);
                      }
                    },
                  ),
                )
              : _SegmentButton<T>(
                  option: opt,
                  selected: opt.value == selectedValue,
                  duration: duration,
                  constrained: false,
                  onTap: () {
                    if (opt.value != selectedValue) {
                      unawaited(HapticFeedback.selectionClick());
                      onChanged(opt.value);
                    }
                  },
                ),
      ],
    );

    if (p.isGlass) {
      return FinRouteGlassPill(
        borderRadius: AppRadii.button,
        tintColor: p.surfaceSubtle,
        elevated: false,
        child: Container(
          height: height,
          padding: const EdgeInsets.all(3),
          child: row,
        ),
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: AppRadii.button,
        border: Border.all(color: p.rule),
      ),
      child: row,
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.option,
    required this.selected,
    required this.duration,
    required this.constrained,
    required this.onTap,
  });

  final FinRouteSegmentOption<T> option;
  final bool selected;
  final Duration duration;
  final bool constrained;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final labelText = Text(
      option.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 12,
        color: selected ? p.accent : p.slate,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: constrained ? 6 : 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? (p.isGlass
                    ? (p.isDark
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.86))
                    : p.surface)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.sm - 3),
          border: selected && p.isGlass
              ? Border.all(
                  color: Colors.white.withValues(alpha: p.isDark ? 0.42 : 0.95),
                )
              : null,
          boxShadow: selected ? AppColors.pillShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (option.icon != null) ...[
              Icon(
                option.icon,
                size: 14.5,
                color: selected ? p.accent : p.slate,
              ),
              const SizedBox(width: 5),
            ],
            if (constrained)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: labelText,
                ),
              )
            else
              labelText,
          ],
        ),
      ),
    );
  }
}

/// Smoothly animating Indian rupee numeral readout with tabular figures.
class AnimatedRupeeText extends StatelessWidget {
  const AnimatedRupeeText({
    required this.amount,
    super.key,
    this.decimal = false,
    this.maskable = true,
    this.fontSize = 26,
    this.fontWeight = FontWeight.w700,
    this.color,
    this.duration = const Duration(milliseconds: 300),
  });

  final num amount;
  final bool decimal;
  final bool maskable;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final target = amount.isFinite ? amount.toDouble() : 0.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final style = AppTypography.amount(
      context,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? context.palette.ink,
    );

    if (maskable && context.isPrivacyMode) {
      return Text('₹ ••,•••', style: style);
    }

    if (reduceMotion) {
      return Text(
        decimal
            ? CurrencyFormatter.formatDecimalInr(target)
            : CurrencyFormatter.formatInr(target),
        style: style,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final formatted = decimal
            ? CurrencyFormatter.formatDecimalInr(value)
            : CurrencyFormatter.formatInr(value);
        return Text(formatted, style: style);
      },
    );
  }
}

/// Smooth rounded pill progress track with animated fill (optional gradient).
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    required this.value,
    super.key,
    this.height = 5,
    this.fillColor,
    this.gradient,
    this.trackColor,
  });

  final double value;
  final double height;
  final Color? fillColor;
  final Gradient? gradient;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final clamped = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: AppRadii.badge,
      child: Container(
        height: height,
        width: double.infinity,
        color: trackColor ?? p.surfaceSubtle,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: animatedValue,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: gradient == null ? (fillColor ?? p.paid) : null,
                  gradient: gradient,
                  borderRadius: AppRadii.badge,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Enterprise squircle monogram avatar supporting English & Telugu initials
/// with subtle sapphire or settled-emerald gradient depth and optional paid check.
class FinRouteAvatar extends StatelessWidget {
  const FinRouteAvatar({
    required this.name,
    super.key,
    this.size = 38,
    this.settled = false,
    this.showPaidBadge = false,
  });

  final String name;
  final double size;
  final bool settled;
  final bool showPaidBadge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty
        ? trimmed.characters.first.toUpperCase()
        : '?';

    final gradient = settled
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.isDark
                ? const [Color(0xFF0E3A2F), Color(0xFF09251E)]
                : const [Color(0xFFD1FAE5), Color(0xFFECFDF5)],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.isDark
                ? const [Color(0xFF152749), Color(0xFF101D37)]
                : const [Color(0xFFE0ECFF), Color(0xFFF0F6FF)],
          );

    final squircle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: settled ? p.paidBorder : p.accentBorder,
        ),
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontSize: size * 0.40,
          color: settled ? p.paidDark : p.accentDark,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );

    if (!showPaidBadge) return squircle;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        squircle,
        Positioned(
          right: -3,
          bottom: -3,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: p.paid,
              shape: BoxShape.circle,
              border: Border.all(color: p.surface, width: 1.6),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 9,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

/// Crisp jewel-cut squircle icon container adapting across Light & Dark modes.
class FinRouteIconBadge extends StatelessWidget {
  const FinRouteIconBadge({
    required this.icon,
    super.key,
    this.color,
    this.backgroundColor,
    this.size = 38,
    this.iconSize = 18,
  });

  final IconData icon;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = color ?? p.accent;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? p.accentSoft,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: fg.withValues(alpha: p.isDark ? 0.22 : 0.14),
        ),
      ),
      child: Icon(icon, size: iconSize, color: fg),
    );
  }
}

/// Floating Back-to-Top tactile orb that listens solely to [controller] so
/// scrolling long route lists never triggers parent rebuilds.
///
/// Appears smoothly once scrolled past [threshold], hides automatically while
/// the soft keyboard is open, and glides back to offset `0` on tap.
class FinRouteScrollToTopButton extends StatefulWidget {
  const FinRouteScrollToTopButton({
    required this.controller,
    required this.onTap,
    required this.tooltip,
    super.key,
    this.threshold = 260,
    this.enabled = true,
  });

  final ScrollController controller;
  final VoidCallback onTap;
  final String tooltip;
  final double threshold;
  final bool enabled;

  @override
  State<FinRouteScrollToTopButton> createState() =>
      _FinRouteScrollToTopButtonState();
}

class _FinRouteScrollToTopButtonState extends State<FinRouteScrollToTopButton> {
  bool _scrolledDown = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    _scrolledDown = _isPastThreshold(widget.controller);
  }

  @override
  void didUpdateWidget(covariant FinRouteScrollToTopButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
    _scrolledDown = _isPastThreshold(widget.controller);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  bool _isPastThreshold(ScrollController ctrl) {
    return ctrl.hasClients &&
        ctrl.positions.length == 1 &&
        ctrl.offset > widget.threshold;
  }

  void _onScroll() {
    if (!mounted) return;
    final next = _isPastThreshold(widget.controller);
    if (next != _scrolledDown) {
      setState(() => _scrolledDown = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final visible = widget.enabled && _scrolledDown && !keyboardOpen;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);

    final Widget orb;
    if (p.isGlass) {
      orb = FinRouteGlassPill(
        borderRadius: BorderRadius.circular(999),
        tintColor: p.isDark ? const Color(0xCC121A2C) : const Color(0xE8FFFFFF),
        rimTint: p.isDark ? AppColors.goldHighlight : Colors.white,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                LucideIcons.arrowUp,
                size: 19,
                color: p.isDark ? Colors.white : p.ink,
              ),
            ),
          ),
        ),
      );
    } else {
      final bg = p.isDark ? const Color(0xFF1A253D) : const Color(0xFF121724);
      final rim = p.isDark ? p.accentBorder : AppColors.vaultBorder;
      orb = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: p.isDark
                  ? const Color(0x66000000)
                  : const Color(0x360B1120),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: bg,
          shape: CircleBorder(side: BorderSide(color: rim, width: 1.15)),
          child: InkWell(
            onTap: widget.onTap,
            customBorder: const CircleBorder(),
            splashColor: AppColors.goldHighlight.withValues(alpha: 0.18),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                LucideIcons.arrowUp,
                size: 19,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    return IgnorePointer(
      ignoring: !visible,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: AnimatedOpacity(
          opacity: visible ? 1.0 : 0.0,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: visible ? 1.0 : 0.78,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: Tooltip(
              message: widget.tooltip,
              child: FinRoutePressScale(
                enabled: visible,
                child: orb,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
