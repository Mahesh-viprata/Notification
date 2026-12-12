import 'dart:ui';

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:flutter/material.dart';

/// Renders a vivid, luminous Apple iOS 26-inspired aurora wallpaper backdrop
/// behind the entire screen whenever Liquid Glass mode (`context.isGlassMode`)
/// is active, giving every translucent card, pill, sheet, and floating dock
/// authentic glass refraction and color depth at 60fps.
///
/// Always keeps a stable `Stack` slot structure so toggling `Normal <-> Glass`
/// never unmounts the child `Scaffold` or resets scroll/form state.
class FinRouteGlassBackdrop extends StatelessWidget {
  const FinRouteGlassBackdrop({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (p.isGlass)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _LiquidGlassBackdropPainter(isDark: p.isDark),
                ),
              ),
            ),
          )
        else
          const SizedBox.shrink(),
        child,
      ],
    );
  }
}

class _LiquidGlassBackdropPainter extends CustomPainter {
  const _LiquidGlassBackdropPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;

    // 1. Rich luminous iOS wallpaper base gradient
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.48, 1.0],
        colors: isDark
            ? const [
                Color(0xFF04091B),
                Color(0xFF0B193D),
                Color(0xFF050D24),
              ]
            : const [
                Color(0xFFBBD7FF),
                Color(0xFFE0EEFF),
                Color(0xFFC2ECEF),
              ],
      ).createShader(bounds);
    canvas.drawRect(bounds, basePaint);

    // 2. Flowing Apple-wallpaper aurora ribbons + chromatic depth blooms so
    //    real frosted glass panels refract vivid light and color underneath.
    if (isDark) {
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.88, -0.78),
        radius: 1.05,
        color: const Color(0xFF2563EB).withValues(alpha: 0.62),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.85, -0.32),
        radius: 0.96,
        color: const Color(0xFF06B6D4).withValues(alpha: 0.44),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.72, 0.14),
        radius: 0.95,
        color: const Color(0xFF7C3AED).withValues(alpha: 0.44),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.78, 0.54),
        radius: 0.90,
        color: const Color(0xFF10B981).withValues(alpha: 0.34),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.58, 0.88),
        radius: 0.96,
        color: const Color(0xFF3B82F6).withValues(alpha: 0.46),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.20, 0.05),
        radius: 0.65,
        color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
      );
    } else {
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.86, -0.80),
        radius: 1.05,
        color: const Color(0xFF3B82F6).withValues(alpha: 0.44),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.92, -0.34),
        radius: 0.95,
        color: const Color(0xFF06B6D4).withValues(alpha: 0.38),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.72, 0.16),
        radius: 0.92,
        color: const Color(0xFF8B5CF6).withValues(alpha: 0.34),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.82, 0.56),
        radius: 0.92,
        color: const Color(0xFF10B981).withValues(alpha: 0.30),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(-0.62, 0.90),
        radius: 0.92,
        color: const Color(0xFFF59E0B).withValues(alpha: 0.24),
      );
      _drawOrb(
        canvas,
        bounds,
        center: const Alignment(0.15, -0.05),
        radius: 0.68,
        color: Colors.white.withValues(alpha: 0.42),
      );
    }

    // 3. Soft sweeping silk-ribbon highlight curves (iOS wallpaper signature)
    final ribbonPath = Path()
      ..moveTo(-size.width * 0.15, size.height * 0.24)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.12,
        size.width * 0.68,
        size.height * 0.42,
        size.width * 1.15,
        size.height * 0.28,
      )
      ..lineTo(size.width * 1.15, size.height * 0.54)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.68,
        size.width * 0.25,
        size.height * 0.38,
        -size.width * 0.15,
        size.height * 0.52,
      )
      ..close();

    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                const Color(0xFF38BDF8).withValues(alpha: 0.18),
                const Color(0xFF818CF8).withValues(alpha: 0.16),
                const Color(0xFF34D399).withValues(alpha: 0.12),
              ]
            : [
                Colors.white.withValues(alpha: 0.34),
                const Color(0xFF93C5FD).withValues(alpha: 0.26),
                const Color(0xFFA7F3D0).withValues(alpha: 0.24),
              ],
      ).createShader(bounds);
    canvas.drawPath(ribbonPath, ribbonPaint);
  }

  void _drawOrb(
    Canvas canvas,
    Rect bounds, {
    required Alignment center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: center,
        radius: radius,
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(bounds);
    canvas.drawRect(bounds, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Paints Apple iOS 26's unmistakable curved Liquid Glass optics on any rounded
/// container:
/// 1. Subtle convex upper-dome lens sheen catching overhead ambient light.
/// 2. Crisp directional diagonal specular rim-light (bright white-crystal at
///    top-left & bottom-right corners, gentle translucent frost on the sides).
class LiquidGlassOpticalPainter extends CustomPainter {
  const LiquidGlassOpticalPainter({
    required this.borderRadius,
    required this.isDark,
    this.strokeWidth = 1.4,
    this.rimOpacity = 1.0,
    this.glossOpacity = 1.0,
    this.rimTint,
  });

  final BorderRadius borderRadius;
  final bool isDark;
  final double strokeWidth;
  final double rimOpacity;
  final double glossOpacity;
  final Color? rimTint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    // 1. Curved convex top lens gloss reflection
    if (glossOpacity > 0) {
      final glossRect = Rect.fromLTWH(
        -size.width * 0.12,
        -size.height * 0.45,
        size.width * 1.24,
        size.height * 0.90,
      );
      final topAlpha = (isDark ? 0.16 : 0.44) * glossOpacity;
      final glossPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: topAlpha),
            Colors.white.withValues(alpha: topAlpha * 0.22),
            Colors.transparent,
          ],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(glossRect);
      canvas
        ..save()
        ..clipRRect(rrect)
        ..drawOval(glossRect, glossPaint)
        ..restore();
    }

    // 2. Directional specular crystal rim-light (bright TL & BR corners)
    final inset = strokeWidth / 2;
    final rimRRect = borderRadius.toRRect(rect.deflate(inset));
    final baseRim = rimTint ?? Colors.white;
    final hiAlpha = (isDark ? 0.62 : 0.96) * rimOpacity;
    final midAlpha = (isDark ? 0.12 : 0.34) * rimOpacity;
    final brAlpha = (isDark ? 0.38 : 0.78) * rimOpacity;

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.28, 0.56, 0.80, 1.0],
        colors: [
          baseRim.withValues(alpha: hiAlpha),
          baseRim.withValues(alpha: midAlpha),
          baseRim.withValues(alpha: midAlpha * 0.55),
          baseRim.withValues(alpha: midAlpha),
          baseRim.withValues(alpha: brAlpha),
        ],
      ).createShader(rect);

    canvas.drawRRect(rimRRect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant LiquidGlassOpticalPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.rimOpacity != rimOpacity ||
      oldDelegate.glossOpacity != glossOpacity ||
      oldDelegate.rimTint != rimTint;
}

/// Adaptive Apple iOS 26 Liquid Glass card / panel surface.
///
/// - When `context.isGlassMode` is `false`, renders a standard crisp elevated
///   surface with zero blur overhead.
/// - When `context.isGlassMode` is `true`, renders genuine translucent frosted
///   glass with real Gaussian blur (`sigma: 24`), curved top convex glass gloss,
///   and directional specular crystal rim-lighting.
class FinRouteGlassSurface extends StatelessWidget {
  const FinRouteGlassSurface({
    required this.child,
    super.key,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.shadows,
    this.useBlur = true,
    this.blurSigma = 24,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final bool useBlur;
  final double blurSigma;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final normalRadius = borderRadius ?? AppRadii.card;

    if (!p.isGlass) {
      return Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? p.surface,
          borderRadius: normalRadius,
          border: Border.all(color: borderColor ?? p.rule),
          boxShadow: shadows,
        ),
        clipBehavior: clipBehavior,
        child: child,
      );
    }

    // Generous Apple iOS 26 continuous glass curvature when default card radius
    final glassRadius = borderRadius == null || borderRadius == AppRadii.card
        ? BorderRadius.circular(22)
        : borderRadius!;
    final effectiveBg = backgroundColor ?? p.glassSurface;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget glassBody = DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: glassRadius,
      ),
      child: CustomPaint(
        foregroundPainter: LiquidGlassOpticalPainter(
          borderRadius: glassRadius,
          isDark: p.isDark,
          rimTint: borderColor,
        ),
        child: child,
      ),
    );

    if (useBlur && !reduceMotion) {
      glassBody = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: glassBody,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: glassRadius,
        boxShadow: shadows ?? p.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: glassRadius,
        clipBehavior: clipBehavior,
        child: glassBody,
      ),
    );
  }
}

/// Frosted iOS 26 Liquid Glass AppBar flexibleSpace overlay.
class FinRouteGlassAppBarBackground extends StatelessWidget {
  const FinRouteGlassAppBarBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!p.isGlass) return const SizedBox.shrink();

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final surface = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: p.isDark
              ? [
                  const Color(0x700B162F),
                  const Color(0x45091228),
                ]
              : [
                  const Color(0x7AFFFFFF),
                  const Color(0x4DFFFFFF),
                ],
        ),
        border: Border(
          bottom: BorderSide(
            color: p.isDark
                ? Colors.white.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
    );

    if (reduceMotion) return surface;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: surface,
      ),
    );
  }
}
