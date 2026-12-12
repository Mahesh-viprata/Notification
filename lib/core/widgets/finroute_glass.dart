import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:flutter/material.dart';

/// Builds Impeller-fast-path Liquid Glass optical blur (`TileMode.clamp`,
/// single-pass clipped-rect blur tuned for smooth 45–60 FPS on mobile GPUs).
ui.ImageFilter finRouteGlassFilter({double sigma = 6}) {
  return ui.ImageFilter.blur(
    sigmaX: sigma,
    sigmaY: sigma,
    tileMode: TileMode.clamp,
  );
}

/// Renders an architectural Apple iOS 26 sculpted monochrome titanium-ribbon
/// studio backdrop behind the screen whenever Liquid Glass mode is active.
///
/// Bakes the sculpted ribbons ONCE per theme into a GPU-resident `ui.Image`
/// (`toImageSync`) so Impeller draws ONE textured quad (`<0.2ms`) per frame
/// instead of re-executing 5 full-screen `MaskFilter.blur` passes every vsync.
///
/// Always keeps a stable `Stack` slot structure so toggling `Normal <-> Glass`
/// never unmounts the child `Scaffold` or resets scroll/form state.
class FinRouteGlassBackdrop extends StatelessWidget {
  const FinRouteGlassBackdrop({
    required this.child,
    super.key,
  });

  final Widget child;

  static final Map<bool, ui.Image> _bakedBackdrops = <bool, ui.Image>{};

  static ui.Image _backdropImageFor({required bool isDark}) {
    return _bakedBackdrops.putIfAbsent(isDark, () {
      const width = 420;
      const height = 920;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      _LiquidGlassBackdropPainter(isDark: isDark).paint(
        canvas,
        Size(width.toDouble(), height.toDouble()),
      );
      final picture = recorder.endRecording();
      final image = picture.toImageSync(width, height);
      picture.dispose();
      return image;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (p.isGlass)
          Positioned.fill(
            child: IgnorePointer(
              child: RawImage(
                image: _backdropImageFor(isDark: p.isDark),
                fit: BoxFit.cover,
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
    final w = size.width;
    final h = size.height;

    // 1. Studio Titanium Base Gradient (pure neutral architectural depth)
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.42, 0.78, 1.0],
        colors: isDark
            ? const [
                Color(0xFF0A0F1A),
                Color(0xFF04060B),
                Color(0xFF070C15),
                Color(0xFF030509),
              ]
            : const [
                Color(0xFFDCE5F2),
                Color(0xFFCFDCEE),
                Color(0xFFE3EBF6),
                Color(0xFFC4D3E8),
              ],
      ).createShader(bounds);
    canvas.drawRect(bounds, basePaint);

    // 2. Sculptural Overlapping Apple iPhone Pro Titanium / Mercury Ribbons
    //    Pre-softened edge transitions (raster-cached once by RepaintBoundary)
    //    so translucent glass panes visibly refract smooth metallic light waves
    //    without per-card BackdropFilter overhead.
    if (isDark) {
      _drawRadial(
        canvas,
        bounds,
        center: const Alignment(0.75, -0.78),
        radius: 0.95,
        colors: [
          const Color(0xFF3E5985).withValues(alpha: 0.46),
          const Color(0xFF1E2D47).withValues(alpha: 0.18),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      final ribbon1 = Path()
        ..moveTo(-w * 0.18, h * 0.08)
        ..cubicTo(
          w * 0.25,
          h * 0.01,
          w * 0.56,
          h * 0.28,
          w * 1.18,
          h * 0.14,
        )
        ..lineTo(w * 1.18, h * 0.36)
        ..cubicTo(
          w * 0.58,
          h * 0.50,
          w * 0.20,
          h * 0.24,
          -w * 0.18,
          h * 0.32,
        )
        ..close();
      canvas.drawPath(
        ribbon1,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.34, 0.65, 1.0],
            colors: [
              const Color(0xFF1A263C).withValues(alpha: 0.34),
              const Color(0xFF4F6F9E).withValues(alpha: 0.52),
              const Color(0xFF8AA8D4).withValues(alpha: 0.36),
              const Color(0xFF152033).withValues(alpha: 0.24),
            ],
          ).createShader(bounds),
      );
      final crest1 = Path()
        ..moveTo(-w * 0.18, h * 0.08)
        ..cubicTo(
          w * 0.25,
          h * 0.01,
          w * 0.56,
          h * 0.28,
          w * 1.18,
          h * 0.14,
        );
      canvas.drawPath(
        crest1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              const Color(0xFFBBD3F5).withValues(alpha: 0.44),
              const Color(0xFFE0ECFF).withValues(alpha: 0.32),
              Colors.transparent,
            ],
          ).createShader(bounds),
      );

      final ribbon2 = Path()
        ..moveTo(-w * 0.16, h * 0.56)
        ..cubicTo(
          w * 0.28,
          h * 0.38,
          w * 0.72,
          h * 0.62,
          w * 1.18,
          h * 0.44,
        )
        ..lineTo(w * 1.18, h * 0.67)
        ..cubicTo(
          w * 0.72,
          h * 0.85,
          w * 0.26,
          h * 0.61,
          -w * 0.16,
          h * 0.78,
        )
        ..close();
      canvas.drawPath(
        ribbon2,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            stops: const [0.0, 0.38, 0.72, 1.0],
            colors: [
              const Color(0xFF283A59).withValues(alpha: 0.30),
              const Color(0xFF5D7DAD).withValues(alpha: 0.46),
              const Color(0xFF33496D).withValues(alpha: 0.40),
              const Color(0xFF101827).withValues(alpha: 0.20),
            ],
          ).createShader(bounds),
      );
      final crest2 = Path()
        ..moveTo(-w * 0.16, h * 0.56)
        ..cubicTo(
          w * 0.28,
          h * 0.38,
          w * 0.72,
          h * 0.62,
          w * 1.18,
          h * 0.44,
        );
      canvas.drawPath(
        crest2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              const Color(0xFFAEC8EE).withValues(alpha: 0.38),
              const Color(0xFF7B9BC9).withValues(alpha: 0.26),
              Colors.transparent,
            ],
          ).createShader(bounds),
      );

      final ribbon3 = Path()
        ..moveTo(-w * 0.12, h * 0.86)
        ..cubicTo(
          w * 0.34,
          h * 0.76,
          w * 0.68,
          h * 0.96,
          w * 1.14,
          h * 0.82,
        )
        ..lineTo(w * 1.14, h * 1.08)
        ..lineTo(-w * 0.12, h * 1.08)
        ..close();
      canvas.drawPath(
        ribbon3,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF476491).withValues(alpha: 0.42),
              const Color(0xFF182438).withValues(alpha: 0.26),
              Colors.transparent,
            ],
          ).createShader(bounds),
      );

      _drawRadial(
        canvas,
        bounds,
        center: const Alignment(-0.78, 0.22),
        radius: 0.64,
        colors: [
          const Color(0xFF6B8BB8).withValues(alpha: 0.34),
          const Color(0xFF283A57).withValues(alpha: 0.14),
          Colors.transparent,
        ],
        stops: const [0.0, 0.52, 1.0],
      );
    } else {
      // DAYLIGHT SILVER LIQUID TITANIUM — High-relief sculptural silver folds
      _drawRadial(
        canvas,
        bounds,
        center: const Alignment(-0.72, -0.82),
        radius: 1,
        colors: [
          Colors.white.withValues(alpha: 0.94),
          const Color(0xFFF1F5FC).withValues(alpha: 0.52),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      );

      final fold1 = Path()
        ..moveTo(-w * 0.18, h * 0.16)
        ..cubicTo(
          w * 0.24,
          h * 0.04,
          w * 0.62,
          h * 0.28,
          w * 1.18,
          h * 0.11,
        )
        ..lineTo(w * 1.18, h * 0.35)
        ..cubicTo(
          w * 0.60,
          h * 0.49,
          w * 0.22,
          h * 0.26,
          -w * 0.18,
          h * 0.37,
        )
        ..close();
      canvas.drawPath(
        fold1,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.35, 0.68, 1.0],
            colors: [
              const Color(0xFFAABBD4).withValues(alpha: 0.54),
              const Color(0xFF8FA5C6).withValues(alpha: 0.64),
              const Color(0xFFB5C5DC).withValues(alpha: 0.50),
              const Color(0xFFDFE7F4).withValues(alpha: 0.36),
            ],
          ).createShader(bounds),
      );
      final ridge1 = Path()
        ..moveTo(-w * 0.18, h * 0.16)
        ..cubicTo(
          w * 0.24,
          h * 0.04,
          w * 0.62,
          h * 0.28,
          w * 1.18,
          h * 0.11,
        );
      canvas.drawPath(
        ridge1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
          ..color = Colors.white.withValues(alpha: 0.88),
      );

      final fold2 = Path()
        ..moveTo(-w * 0.15, h * 0.50)
        ..cubicTo(
          w * 0.30,
          h * 0.36,
          w * 0.68,
          h * 0.60,
          w * 1.18,
          h * 0.44,
        )
        ..lineTo(w * 1.18, h * 0.69)
        ..cubicTo(
          w * 0.66,
          h * 0.84,
          w * 0.28,
          h * 0.60,
          -w * 0.15,
          h * 0.72,
        )
        ..close();
      canvas.drawPath(
        fold2,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            stops: const [0.0, 0.42, 0.76, 1.0],
            colors: [
              const Color(0xFF9EB3D1).withValues(alpha: 0.58),
              const Color(0xFF879EC0).withValues(alpha: 0.60),
              const Color(0xFFBBC9DF).withValues(alpha: 0.50),
              Colors.white.withValues(alpha: 0.32),
            ],
          ).createShader(bounds),
      );
      final ridge2 = Path()
        ..moveTo(-w * 0.15, h * 0.50)
        ..cubicTo(
          w * 0.30,
          h * 0.36,
          w * 0.68,
          h * 0.60,
          w * 1.18,
          h * 0.44,
        );
      canvas.drawPath(
        ridge2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
          ..color = Colors.white.withValues(alpha: 0.90),
      );

      final fold3 = Path()
        ..moveTo(-w * 0.12, h * 0.85)
        ..cubicTo(
          w * 0.34,
          h * 0.75,
          w * 0.68,
          h * 0.95,
          w * 1.14,
          h * 0.80,
        )
        ..lineTo(w * 1.14, h * 1.08)
        ..lineTo(-w * 0.12, h * 1.08)
        ..close();
      canvas.drawPath(
        fold3,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF91A7C8).withValues(alpha: 0.54),
              const Color(0xFFB5C5DC).withValues(alpha: 0.42),
              const Color(0xFFE3EAF5).withValues(alpha: 0.25),
            ],
          ).createShader(bounds),
      );

      _drawRadial(
        canvas,
        bounds,
        center: const Alignment(-0.82, 0.34),
        radius: 0.66,
        colors: [
          Colors.white.withValues(alpha: 0.78),
          const Color(0xFFEBF0F9).withValues(alpha: 0.30),
          Colors.transparent,
        ],
        stops: const [0.0, 0.52, 1.0],
      );
    }
  }

  void _drawRadial(
    Canvas canvas,
    Rect bounds, {
    required Alignment center,
    required double radius,
    required List<Color> colors,
    required List<double> stops,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: center,
        radius: radius,
        colors: colors,
        stops: stops,
      ).createShader(bounds);
    canvas.drawRect(bounds, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Paints authentic 5-layer Apple iOS 26 curved Liquid Glass optics on any
/// rounded card, pill, orb, sheet, or dock using 100% shader-native GPU draws
/// (zero per-frame `MaskFilter.blur` overhead):
/// 1. Inner curved-glass refraction bevel stroke (conveys physical thickness).
/// 2. Convex upper-dome liquid meniscus specular reflection + top glint.
/// 3. Bottom internal caustic bounce light via radial optical gradient.
/// 4. Razor-crisp directional specular rim with micro-prismatic crystal
///    dispersion (ice-cyan -> pure specular white -> pearl-indigo glint).
/// 5. Crisp hairline outer depth etch in Daylight mode so pure white crystal
///    rims pop dramatically off silver titanium surfaces.
class LiquidGlassOpticalPainter extends CustomPainter {
  const LiquidGlassOpticalPainter({
    required this.borderRadius,
    required this.isDark,
    this.strokeWidth = 1.55,
    this.rimOpacity = 1.0,
    this.glossOpacity = 1.0,
    this.causticOpacity = 1.0,
    this.rimTint,
    this.outerEtch = true,
  });

  final BorderRadius borderRadius;
  final bool isDark;
  final double strokeWidth;
  final double rimOpacity;
  final double glossOpacity;
  final double causticOpacity;
  final Color? rimTint;
  final bool outerEtch;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    // Note: every caller clips via an enclosing ClipRRect(borderRadius), so
    // skipping a redundant inner canvas.clipRRect avoids doubling Impeller
    // stencil buffer passes per card/pill/orb.

    // 1. Shader-native inner curved-edge glass bevel depth
    if (rimOpacity > 0) {
      final innerHaloRRect = borderRadius.toRRect(rect.deflate(2.4));
      final haloPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.30, 0.70, 1.0],
          colors: [
            Colors.white.withValues(
              alpha: ((isDark ? 0.16 : 0.48) * rimOpacity).clamp(0.0, 0.8),
            ),
            Colors.white.withValues(
              alpha: ((isDark ? 0.03 : 0.10) * rimOpacity).clamp(0.0, 0.4),
            ),
            Colors.white.withValues(
              alpha: ((isDark ? 0.02 : 0.08) * rimOpacity).clamp(0.0, 0.4),
            ),
            Colors.white.withValues(
              alpha: ((isDark ? 0.12 : 0.38) * rimOpacity).clamp(0.0, 0.7),
            ),
          ],
        ).createShader(rect);
      canvas.drawRRect(innerHaloRRect, haloPaint);
    }

    // 2. Convex upper liquid meniscus gloss reflection
    if (glossOpacity > 0) {
      final domeHeight = math.min<double>(size.height * 0.54, 72);
      final glossRect = Rect.fromLTWH(
        -size.width * 0.10,
        -domeHeight * 0.42,
        size.width * 1.20,
        domeHeight * 1.42,
      );
      final topAlpha = (isDark ? 0.20 : 0.58) * glossOpacity;
      final glossPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.44, 1.0],
          colors: [
            Colors.white.withValues(alpha: topAlpha.clamp(0.0, 0.92)),
            Colors.white.withValues(alpha: (topAlpha * 0.24).clamp(0.0, 0.45)),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(glossRect);
      canvas.drawOval(glossRect, glossPaint);

      // Razor-thin liquid top meniscus glint right under the top bevel
      final topGlintInset = math.min<double>(size.width * 0.14, 24);
      final glintPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..shader =
            LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(
                  alpha: ((isDark ? 0.52 : 0.95) * glossOpacity).clamp(
                    0.0,
                    1.0,
                  ),
                ),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromLTWH(
                topGlintInset,
                1.5,
                size.width - topGlintInset * 2,
                2,
              ),
            );
      canvas.drawLine(
        Offset(topGlintInset, 1.6),
        Offset(size.width - topGlintInset, 1.6),
        glintPaint,
      );
    }

    // 3. Internal bottom caustic bounce light (smooth wide bottom-up bounce,
    //    pure white/ice-blue alpha fade — zero circular or grey fringe)
    if (causticOpacity > 0) {
      final causticH = math.min<double>(size.height * 0.24, 22);
      final causticRect = Rect.fromLTWH(
        0,
        size.height - causticH,
        size.width,
        causticH,
      );
      final cAlpha = (isDark ? 0.14 : 0.40) * causticOpacity;
      final causticColor = isDark ? const Color(0xFFBBD6FF) : Colors.white;
      final causticPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            causticColor.withValues(alpha: cAlpha.clamp(0.0, 0.58)),
            causticColor.withValues(alpha: 0),
          ],
        ).createShader(causticRect);
      canvas.drawRect(causticRect, causticPaint);
    }

    // 4. Outer subtle depth etch in Light mode (makes bright white rim razor sharp)
    if (outerEtch && !isDark && rimOpacity > 0) {
      final etchPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = const Color(
          0xFF0F172A,
        ).withValues(alpha: (0.13 * rimOpacity).clamp(0.0, 0.24));
      canvas.drawRRect(rrect, etchPaint);
    }

    // 5. Directional double-bevel specular crystal rim with micro prismatic
    //    optical dispersion (ice-cyan -> pure white -> pearl-indigo on edges)
    if (rimOpacity > 0) {
      final inset = strokeWidth / 2 + (!isDark && outerEtch ? 0.45 : 0.0);
      final rimRRect = borderRadius.toRRect(rect.deflate(inset));
      final primary = rimTint ?? Colors.white;
      final prismCool =
          rimTint ??
          (isDark ? const Color(0xFFB3DAFF) : const Color(0xFFCFF2FF));
      final prismWarm =
          rimTint ??
          (isDark ? const Color(0xFFD8D6FF) : const Color(0xFFE6E9FF));

      final hiAlpha = (isDark ? 0.74 : 1.0) * rimOpacity;
      final prismAlpha = (isDark ? 0.38 : 0.78) * rimOpacity;
      final midAlpha = (isDark ? 0.12 : 0.38) * rimOpacity;
      final brAlpha = (isDark ? 0.50 : 0.94) * rimOpacity;

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.18, 0.46, 0.78, 1.0],
          colors: [
            primary.withValues(alpha: hiAlpha.clamp(0.0, 1.0)),
            prismCool.withValues(alpha: prismAlpha.clamp(0.0, 1.0)),
            primary.withValues(alpha: midAlpha.clamp(0.0, 1.0)),
            prismWarm.withValues(alpha: (prismAlpha * 0.85).clamp(0.0, 1.0)),
            primary.withValues(alpha: brAlpha.clamp(0.0, 1.0)),
          ],
        ).createShader(rect);

      canvas.drawRRect(rimRRect, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant LiquidGlassOpticalPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.rimOpacity != rimOpacity ||
      oldDelegate.glossOpacity != glossOpacity ||
      oldDelegate.causticOpacity != causticOpacity ||
      oldDelegate.rimTint != rimTint ||
      oldDelegate.outerEtch != outerEtch;
}

/// Group-aware Liquid Glass painter for virtualized `SliverList` borrower rows
/// (Collect & Ledger) using 100% shader-native GPU draws (zero `MaskFilter`).
class LiquidGlassGroupRowPainter extends CustomPainter {
  const LiquidGlassGroupRowPainter({
    required this.isFirst,
    required this.isLast,
    required this.cornerRadius,
    required this.isDark,
  });

  final bool isFirst;
  final bool isLast;
  final double cornerRadius;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final radius = BorderRadius.only(
      topLeft: isFirst ? Radius.circular(cornerRadius) : Radius.zero,
      topRight: isFirst ? Radius.circular(cornerRadius) : Radius.zero,
      bottomLeft: isLast ? Radius.circular(cornerRadius) : Radius.zero,
      bottomRight: isLast ? Radius.circular(cornerRadius) : Radius.zero,
    );
    final rrect = radius.toRRect(rect);

    // Enclosing ClipRRect already clips to rrect; avoid redundant stencil pass.
    if (isFirst) {
      final glossRect = Rect.fromLTWH(
        -size.width * 0.08,
        -28,
        size.width * 1.16,
        74,
      );
      canvas
        ..drawOval(
          glossRect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: isDark ? 0.16 : 0.54),
                Colors.white.withValues(alpha: isDark ? 0.03 : 0.14),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(glossRect),
        )
        ..drawLine(
          Offset(cornerRadius, 1.4),
          Offset(size.width - cornerRadius, 1.4),
          Paint()
            ..strokeWidth = 1.3
            ..shader = LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: isDark ? 0.56 : 0.96),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromLTWH(0, 0, size.width, 3)),
        );
    }

    if (isLast) {
      final causticRect = Rect.fromLTWH(0, size.height - 22, size.width, 22);
      final cColor = isDark ? const Color(0xFFBBD6FF) : Colors.white;
      canvas.drawRect(
        causticRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              cColor.withValues(alpha: isDark ? 0.14 : 0.40),
              cColor.withValues(alpha: 0),
            ],
          ).createShader(causticRect),
      );
    }

    // Specular side/top/bottom bevel edges
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: isDark ? 0.55 : 0.96),
          (isDark ? const Color(0xFFAED5FF) : const Color(0xFFD6F3FF))
              .withValues(alpha: isDark ? 0.24 : 0.72),
          Colors.white.withValues(alpha: isDark ? 0.36 : 0.88),
        ],
      ).createShader(rect);

    if (isFirst && isLast) {
      if (!isDark) {
        canvas.drawRRect(
          rrect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7
            ..color = const Color(0x210F172A),
        );
      }
      canvas.drawRRect(radius.toRRect(rect.deflate(0.9)), edgePaint);
      return;
    }

    // Build open perimeter path so there is zero horizontal stroke between rows
    final path = Path();
    const inset = 0.9;
    const l = inset;
    final r = size.width - inset;
    const t = inset;
    final b = size.height - inset;
    final cr = math.max<double>(0, cornerRadius - inset);

    if (isFirst) {
      path
        ..moveTo(l, size.height)
        ..lineTo(l, t + cr)
        ..arcToPoint(Offset(l + cr, t), radius: Radius.circular(cr))
        ..lineTo(r - cr, t)
        ..arcToPoint(Offset(r, t + cr), radius: Radius.circular(cr))
        ..lineTo(r, size.height);
    } else if (isLast) {
      path
        ..moveTo(l, 0)
        ..lineTo(l, b - cr)
        ..arcToPoint(
          Offset(l + cr, b),
          radius: Radius.circular(cr),
          clockwise: false,
        )
        ..lineTo(r - cr, b)
        ..arcToPoint(
          Offset(r, b - cr),
          radius: Radius.circular(cr),
          clockwise: false,
        )
        ..lineTo(r, 0);
    } else {
      path
        ..moveTo(l, 0)
        ..lineTo(l, size.height)
        ..moveTo(r, 0)
        ..lineTo(r, size.height);
    }

    if (!isDark) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = const Color(0x180F172A),
      );
    }
    canvas.drawPath(path, edgePaint);
  }

  @override
  bool shouldRepaint(covariant LiquidGlassGroupRowPainter oldDelegate) =>
      oldDelegate.isFirst != isFirst ||
      oldDelegate.isLast != isLast ||
      oldDelegate.cornerRadius != cornerRadius ||
      oldDelegate.isDark != isDark;
}

/// Adaptive Apple iOS 26 Liquid Glass card / panel surface.
///
/// Defaults `useBlur: false` because cards rest directly over the pre-softened
/// cached `FinRouteGlassBackdrop` studio ribbons, keeping scrolling at locked
/// 60fps while rendering full 5-layer curved Liquid Glass crystal optics.
class FinRouteGlassSurface extends StatelessWidget {
  const FinRouteGlassSurface({
    required this.child,
    super.key,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.shadows,
    this.useBlur = false,
    this.blurSigma = 18,
    this.clipBehavior = Clip.antiAlias,
    this.glossOpacity = 1.0,
    this.causticOpacity = 1.0,
    this.rimOpacity = 1.0,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final bool useBlur;
  final double blurSigma;
  final Clip clipBehavior;
  final double glossOpacity;
  final double causticOpacity;
  final double rimOpacity;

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

    final glassRadius = borderRadius == null || borderRadius == AppRadii.card
        ? BorderRadius.circular(24)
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
          glossOpacity: glossOpacity,
          causticOpacity: causticOpacity,
          rimOpacity: rimOpacity,
        ),
        child: child,
      ),
    );

    if (useBlur && !reduceMotion) {
      glassBody = BackdropFilter(
        filter: finRouteGlassFilter(sigma: blurSigma),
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

/// Compact 3D Apple iOS 26 Liquid Glass Pill / Capsule / Orb wrapper used for
/// floating AppBar controls, Search inputs, dropdown triggers, filter chips,
/// and Control Center-style circular quick actions.
class FinRouteGlassPill extends StatelessWidget {
  const FinRouteGlassPill({
    required this.child,
    super.key,
    this.borderRadius,
    this.tintColor,
    this.rimTint,
    this.useBlur = false,
    this.blurSigma = 16,
    this.elevated = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final Color? tintColor;
  final Color? rimTint;
  final bool useBlur;
  final double blurSigma;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = borderRadius ?? AppRadii.badge;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget body = DecoratedBox(
      decoration: BoxDecoration(
        color: tintColor ?? p.glassSurface,
        borderRadius: radius,
      ),
      child: CustomPaint(
        foregroundPainter: LiquidGlassOpticalPainter(
          borderRadius: radius,
          isDark: p.isDark,
          strokeWidth: 1.35,
          rimOpacity: 1.05,
          glossOpacity: 1.15,
          causticOpacity: 0.9,
          rimTint: rimTint,
        ),
        child: child,
      ),
    );

    if (useBlur && !reduceMotion) {
      body = BackdropFilter(
        filter: finRouteGlassFilter(sigma: blurSigma),
        child: body,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: p.isDark
                      ? const Color(0x33000000)
                      : const Color(0x0E0F172A),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: body,
      ),
    );
  }
}

/// Silky frosted translucent iOS 26 Liquid Glass AppBar backdrop with curved
/// top sheen and specular crystal bottom edge.
///
/// Uses a zero-subpass frosted translucent gradient so the live GPU
/// `BackdropFilter` budget is dedicated strictly to the Floating Liquid Glass
/// Dock (keeping scrolling & tab switches near 50–60 FPS on mid-range GPUs).
class FinRouteGlassAppBarBackground extends StatelessWidget {
  const FinRouteGlassAppBarBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!p.isGlass) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.72, 1.0],
            colors: p.isDark
                ? [
                    const Color(0x80070B14),
                    const Color(0x5C0B1221),
                    const Color(0x47131E33),
                  ]
                : [
                    const Color(0x78FFFFFF),
                    const Color(0x52FFFFFF),
                    const Color(0x3DFFFFFF),
                  ],
          ),
          border: Border(
            bottom: BorderSide(
              color: p.isDark
                  ? Colors.white.withValues(alpha: 0.24)
                  : Colors.white.withValues(alpha: 0.94),
            ),
          ),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 0.6,
            color: p.isDark ? const Color(0x2893C5FD) : const Color(0x160F172A),
          ),
        ),
      ),
    );
  }
}
