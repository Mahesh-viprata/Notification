import 'dart:math' as math;

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Resolved architectural colors for FinRoute's Continuous Village Bill Receipt
/// Roll across Normal Light, Normal Dark, Liquid Glass Light, and Liquid Glass
/// Dark modes.
abstract final class FinRouteReceiptColors {
  static Color rollBorder(AppPalette p) {
    if (p.isGlass) return p.glassBorder;
    return p.isDark ? const Color(0xFF24324C) : const Color(0xFFD2DCEB);
  }

  static Color headerSurface(AppPalette p) {
    if (p.isGlass) {
      return Color.alphaBlend(
        p.accent.withValues(alpha: p.isDark ? 0.10 : 0.06),
        p.glassSurface,
      );
    }
    return p.isDark ? const Color(0xFF141C2E) : const Color(0xFFF6F9FE);
  }

  static Color dashColor(AppPalette p) {
    if (p.isGlass) {
      return p.isDark
          ? Colors.white.withValues(alpha: 0.30)
          : const Color(0xA6758EB2);
    }
    return p.isDark ? const Color(0xFF334566) : const Color(0xFFBAC8DC);
  }
}

/// 60fps Impeller-safe perforated tear-off receipt seam (`◐ - - - - - ◑`)
/// placed between borrower stubs inside a continuous village bill receipt roll.
///
/// Carves true transparent semicircular punch-out notches directly into the
/// painted paper paths (no `ClipPath`, no `BackdropFilter`, no opaque notch
/// patch) so both Normal solid canvases and Liquid Glass sculpted titanium
/// ribbons shine cleanly through the cutouts at locked 60fps.
class FinRouteReceiptPerforation extends StatelessWidget {
  const FinRouteReceiptPerforation({
    required this.topSurfaceColor,
    required this.bottomSurfaceColor,
    super.key,
    this.height = 16,
    this.notchRadius = 6.5,
  });

  final Color topSurfaceColor;
  final Color bottomSurfaceColor;
  final double height;
  final double notchRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ReceiptPerforationPainter(
          topSurface: topSurfaceColor,
          bottomSurface: bottomSurfaceColor,
          borderColor: FinRouteReceiptColors.rollBorder(p),
          dashColor: FinRouteReceiptColors.dashColor(p),
          notchRadius: notchRadius,
        ),
      ),
    );
  }
}

class _ReceiptPerforationPainter extends CustomPainter {
  const _ReceiptPerforationPainter({
    required this.topSurface,
    required this.bottomSurface,
    required this.borderColor,
    required this.dashColor,
    required this.notchRadius,
  });

  final Color topSurface;
  final Color bottomSurface;
  final Color borderColor;
  final Color dashColor;
  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h / 2;
    final r = math.min(notchRadius, midY - 0.5);
    final arcRadius = Radius.circular(r);

    // 1. True transparent-notch paper fills (zero opaque patch over Liquid Glass)
    if (topSurface == bottomSurface) {
      final unifiedPath = Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, midY - r)
        ..arcToPoint(
          Offset(w, midY + r),
          radius: arcRadius,
          clockwise: false,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..lineTo(0, midY + r)
        ..arcToPoint(
          Offset(0, midY - r),
          radius: arcRadius,
          clockwise: false,
        )
        ..close();
      canvas.drawPath(unifiedPath, Paint()..color = topSurface);
    } else {
      final topPath = Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, midY - r)
        ..arcToPoint(
          Offset(w - r, midY),
          radius: arcRadius,
          clockwise: false,
        )
        ..lineTo(r, midY)
        ..arcToPoint(
          Offset(0, midY - r),
          radius: arcRadius,
          clockwise: false,
        )
        ..close();

      final bottomPath = Path()
        ..moveTo(r, midY)
        ..lineTo(w - r, midY)
        ..arcToPoint(
          Offset(w, midY + r),
          radius: arcRadius,
          clockwise: false,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..lineTo(0, midY + r)
        ..arcToPoint(
          Offset(r, midY),
          radius: arcRadius,
          clockwise: false,
        )
        ..close();

      canvas
        ..drawPath(topPath, Paint()..color = topSurface)
        ..drawPath(bottomPath, Paint()..color = bottomSurface);
    }

    // 2. Continuous roll side walls curving cleanly around both notches
    final wallPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final leftBorderPath = Path()
      ..moveTo(0.5, 0)
      ..lineTo(0.5, midY - r)
      ..arcToPoint(
        Offset(0.5, midY + r),
        radius: arcRadius,
      )
      ..lineTo(0.5, h);

    final rightBorderPath = Path()
      ..moveTo(w - 0.5, 0)
      ..lineTo(w - 0.5, midY - r)
      ..arcToPoint(
        Offset(w - 0.5, midY + r),
        radius: arcRadius,
        clockwise: false,
      )
      ..lineTo(w - 0.5, h);

    canvas
      ..drawPath(leftBorderPath, wallPaint)
      ..drawPath(rightBorderPath, wallPaint);

    // 3. Horizontal dashed tear-off perforation line centered between notches
    final dashPaint = Paint()
      ..color = dashColor
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;

    const dashWidth = 5.0;
    const dashGap = 4.2;
    var x = r + 5.5;
    final endX = w - r - 5.5;
    while (x < endX) {
      final segEnd = math.min(x + dashWidth, endX);
      canvas.drawLine(Offset(x, midY), Offset(segEnd, midY), dashPaint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _ReceiptPerforationPainter oldDelegate) =>
      oldDelegate.topSurface != topSurface ||
      oldDelegate.bottomSurface != bottomSurface ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.dashColor != dashColor ||
      oldDelegate.notchRadius != notchRadius;
}

/// Refined 7.5px serrated paper-receipt bottom tear edge terminating the end
/// of a village bill receipt roll.
class FinRouteReceiptSerratedEdge extends StatelessWidget {
  const FinRouteReceiptSerratedEdge({
    required this.surfaceColor,
    super.key,
    this.height = 7.5,
  });

  final Color surfaceColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ReceiptSerratedEdgePainter(
          surfaceColor: surfaceColor,
          borderColor: FinRouteReceiptColors.rollBorder(p),
        ),
      ),
    );
  }
}

class _ReceiptSerratedEdgePainter extends CustomPainter {
  const _ReceiptSerratedEdgePainter({
    required this.surfaceColor,
    required this.borderColor,
  });

  final Color surfaceColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final toothCount = (w / 12.0).round().clamp(16, 54);
    final tw = w / toothCount;
    const baseY = 1.5;
    final tipY = h - 0.7;

    final fillPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, baseY);

    final strokePath = Path()
      ..moveTo(0.5, 0)
      ..lineTo(0.5, baseY);

    for (var i = 0; i < toothCount; i++) {
      final x0 = i * tw;
      final mid = x0 + tw / 2;
      final x1 = (i + 1) * tw;
      strokePath
        ..lineTo(mid, tipY)
        ..lineTo(x1.clamp(0.5, w - 0.5), baseY);
    }
    strokePath.lineTo(w - 0.5, 0);

    for (var i = toothCount - 1; i >= 0; i--) {
      final x0 = i * tw;
      final mid = x0 + tw / 2;
      fillPath
        ..lineTo(mid, tipY)
        ..lineTo(x0, baseY);
    }
    fillPath.close();

    canvas
      ..drawPath(fillPath, Paint()..color = surfaceColor)
      ..drawPath(
        strokePath,
        Paint()
          ..color = borderColor
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _ReceiptSerratedEdgePainter oldDelegate) =>
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.borderColor != borderColor;
}
