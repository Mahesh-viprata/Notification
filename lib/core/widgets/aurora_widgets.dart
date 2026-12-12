import 'dart:async';
import 'dart:math' as math;

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

String _formatCompactAxisInr(double value) {
  if (value <= 0) return '₹0';
  if (value >= 10000000) {
    final cr = value / 10000000;
    return '₹${cr >= 10 ? cr.toStringAsFixed(0) : cr.toStringAsFixed(1)}Cr';
  }
  if (value >= 100000) {
    final l = value / 100000;
    return '₹${l >= 10 ? l.toStringAsFixed(0) : l.toStringAsFixed(1)}L';
  }
  if (value >= 1000) {
    final k = value / 1000;
    return '₹${k >= 10 ? k.toStringAsFixed(0) : k.toStringAsFixed(1)}k';
  }
  return '₹${value.round()}';
}

/// Animated glowing radial progress ring for the Collect Command Vault.
class AuroraProgressRing extends StatelessWidget {
  const AuroraProgressRing({
    required this.progress,
    super.key,
    this.size = 56,
    this.strokeWidth = 5,
  });

  final double progress;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final pct = (value * 100).round();
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _AuroraRingPainter(
              progress: value,
              strokeWidth: strokeWidth,
            ),
            child: Center(
              child: Text(
                '$pct%',
                style: AppTypography.amount(
                  context,
                  fontSize: size * 0.24,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AuroraRingPainter extends CustomPainter {
  const _AuroraRingPainter({
    required this.progress,
    required this.strokeWidth,
  });

  final double progress;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final sweep = (progress <= 0 ? 0.03 : progress) * 2 * math.pi;
    final arcPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          AppColors.goldHighlight,
          AppColors.goldMid,
          AppColors.vaultEmerald,
          AppColors.goldHighlight,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _AuroraRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Sleek 32dp 1-tap animated Light / Obsidian Dark mode switcher button.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeCubit? cubit;
    try {
      cubit = context.watch<ThemeCubit>();
    } on Object {
      cubit = null;
    }
    if (cubit == null) return const SizedBox.shrink();

    final isDark = cubit.isDark;
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (p.isGlass) {
      return Tooltip(
        message: isDark ? 'Switch to light theme' : 'Switch to dark theme',
        child: FinRouteGlassPill(
          borderRadius: BorderRadius.circular(999),
          elevated: false,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                unawaited(HapticFeedback.selectionClick());
                unawaited(cubit!.toggle());
              },
              child: SizedBox(
                width: 32,
                height: 32,
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: Tween<double>(begin: 0.78, end: 1).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(
                    isDark ? LucideIcons.sun : LucideIcons.moon,
                    key: ValueKey<bool>(isDark),
                    size: 15.5,
                    color: isDark ? AppColors.champagneLight : p.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Tooltip(
      message: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      child: Material(
        color: p.surfaceSubtle,
        shape: CircleBorder(side: BorderSide(color: p.rule)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            unawaited(cubit!.toggle());
          },
          child: SizedBox(
            width: 32,
            height: 32,
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween<double>(begin: 0.78, end: 1).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isDark ? LucideIcons.sun : LucideIcons.moon,
                key: ValueKey<bool>(isDark),
                size: 15.5,
                color: isDark ? AppColors.champagneLight : p.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FloatingDockItem {
  const FloatingDockItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

/// Enterprise floating frosted-glass pill navigation dock with deep obsidian /
/// platinum blur, Enterprise Sapphire active capsule, and spring micro-bounce.
class FloatingGlassDock extends StatelessWidget {
  const FloatingGlassDock({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<FloatingDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dockRadius = BorderRadius.circular(p.isGlass ? 32 : 26);

    final row = Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: _GlassDockTab(
              item: items[i],
              selected: i == selectedIndex,
              reduceMotion: reduceMotion,
              onTap: () {
                if (i != selectedIndex) {
                  unawaited(HapticFeedback.selectionClick());
                }
                onSelected(i);
              },
            ),
          ),
      ],
    );

    final glassDockContent = DecoratedBox(
      decoration: BoxDecoration(
        color: p.dockBackground,
        borderRadius: dockRadius,
      ),
      child: CustomPaint(
        foregroundPainter: LiquidGlassOpticalPainter(
          borderRadius: dockRadius,
          isDark: p.isDark,
          strokeWidth: 1.6,
          rimOpacity: 1.2,
          glossOpacity: 1.25,
          causticOpacity: 1.15,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotWidth = items.isEmpty
                  ? 0.0
                  : constraints.maxWidth / items.length;
              final lensRadius = BorderRadius.circular(26);
              final clampedIndex = selectedIndex.clamp(
                0,
                math.max(0, items.length - 1),
              );
              return Stack(
                children: [
                  // Signature Apple iOS 26 sliding 3D convex Liquid Glass
                  // lens droplet gliding across tabs
                  if (slotWidth > 0)
                    AnimatedPositioned(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      left: clampedIndex * slotWidth + 1.5,
                      top: 0,
                      bottom: 0,
                      width: math.max(0, slotWidth - 3),
                      child: RepaintBoundary(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.48, 1.0],
                                colors: p.isDark
                                    ? [
                                        Colors.white.withValues(alpha: 0.30),
                                        Colors.white.withValues(alpha: 0.14),
                                        Colors.white.withValues(alpha: 0.20),
                                      ]
                                    : [
                                        Colors.white.withValues(alpha: 0.96),
                                        Colors.white.withValues(alpha: 0.66),
                                        Colors.white.withValues(alpha: 0.84),
                                      ],
                              ),
                              borderRadius: lensRadius,
                              border: Border.all(
                                color: Colors.white.withValues(
                                  alpha: p.isDark ? 0.44 : 0.98,
                                ),
                                width: 1.25,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: p.isDark
                                      ? const Color(0x38000000)
                                      : const Color(0x140F172A),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  row,
                ],
              );
            },
          ),
        ),
      ),
    );

    final innerDock = p.isGlass
        ? Stack(
            fit: StackFit.expand,
            children: [
              if (!reduceMotion)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: finRouteGlassFilter(),
                    child: const SizedBox.expand(),
                  ),
                ),
              glassDockContent,
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              color: p.dockBackground,
              borderRadius: dockRadius,
              border: Border.all(color: p.dockBorder),
            ),
            child: row,
          );

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Container(
            height: p.isGlass ? 64 : 62,
            decoration: BoxDecoration(
              borderRadius: dockRadius,
              boxShadow: [
                BoxShadow(
                  color: p.isDark
                      ? const Color(0x52000000)
                      : (p.isGlass
                            ? const Color(0x180F172A)
                            : const Color(0x1C0B1120)),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: dockRadius,
              child: innerDock,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassDockTab extends StatelessWidget {
  const _GlassDockTab({
    required this.item,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final FloatingDockItem item;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    // Apple iOS 26 Liquid Glass active tab = refractive frosted glass lens pill
    final Color activeFg;
    final Color inactiveFg;
    final BoxDecoration pillDecoration;

    if (p.isGlass) {
      // Active capsule is rendered by the sliding 3D Liquid Glass lens droplet
      // in FloatingGlassDock so icons glide cleanly inside the glass bubble.
      activeFg = p.isDark ? Colors.white : AppColors.royalIndigo;
      inactiveFg = p.isDark
          ? Colors.white.withValues(alpha: 0.66)
          : const Color(0xFF28354B);
      pillDecoration = const BoxDecoration();
    } else {
      activeFg = Colors.white;
      inactiveFg = p.slate;
      pillDecoration = BoxDecoration(
        gradient: selected ? AppColors.primaryActionGradient : null,
        borderRadius: BorderRadius.circular(20),
        border: selected
            ? Border.all(color: Colors.white.withValues(alpha: 0.16))
            : null,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.royalIndigo.withValues(alpha: 0.36),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      );
    }

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: pillDecoration,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.07 : 1.0,
                duration: duration,
                curve: Curves.easeOutBack,
                child: Icon(
                  item.icon,
                  size: 18.5,
                  color: selected ? activeFg : inactiveFg,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: selected ? activeFg : inactiveFg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bloomberg / Stripe-grade interactive curved spline trend chart for weekly
/// collections with Indian Y-axis scale ticks and tap-to-inspect tooltips.
class WeeklyCollectionTrendCard extends StatelessWidget {
  const WeeklyCollectionTrendCard({
    required this.weeks,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final List<ComputedWeekCash> weeks;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    if (weeks.length < 2) return const SizedBox.shrink();

    final p = context.palette;
    final visible = weeks.length > 8 ? weeks.sublist(weeks.length - 8) : weeks;
    final maxVal = visible.fold<double>(
      0,
      (prev, w) => math.max(prev, w.collections),
    );
    final topY = maxVal <= 0 ? 1000.0 : (maxVal * 1.18);
    final yStep = topY / 2;
    final spots = <FlSpot>[
      for (var i = 0; i < visible.length; i++)
        FlSpot(i.toDouble(), visible[i].collections),
    ];

    final latest = visible.last.collections;
    final previous = visible[visible.length - 2].collections;
    final delta = latest - previous;
    final deltaPositive = delta >= 0;

    return RepaintBoundary(
      child: FinRouteGlassSurface(
        shadows: p.cardShadow,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: p.accent.withValues(
                          alpha: p.isDark ? 0.25 : 0.16,
                        ),
                      ),
                    ),
                    child: Icon(
                      LucideIcons.chartSpline,
                      size: 15,
                      color: p.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: p.slateMuted,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: deltaPositive ? p.paidSoft : p.waitingSoft,
                      borderRadius: AppRadii.badge,
                      border: Border.all(
                        color: deltaPositive ? p.paidBorder : p.waitingBorder,
                      ),
                    ),
                    child: Text(
                      '${deltaPositive ? '+' : ''}${CurrencyFormatter.formatInr(delta)}',
                      style: AppTypography.amount(
                        context,
                        fontSize: 11,
                        color: deltaPositive ? p.paidDark : p.waitingDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: LineChart(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  LineChartData(
                    minY: 0,
                    maxY: topY,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: yStep,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: p.rule,
                        strokeWidth: 1,
                        dashArray: const [3, 4],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          interval: yStep,
                          getTitlesWidget: (val, meta) {
                            if (val > topY * 0.96 && val < topY) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                _formatCompactAxisInr(val),
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 9.5,
                                      color: p.slateMuted,
                                    ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (val, meta) {
                            final idx = val.round();
                            if (idx < 0 || idx >= visible.length) {
                              return const SizedBox.shrink();
                            }
                            final raw = visible[idx].label;
                            final short = raw.replaceFirst(
                              RegExp('^Week ', caseSensitive: false),
                              'W',
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                short,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: p.slateMuted,
                                    ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.vaultDark,
                        tooltipBorderRadius: BorderRadius.circular(10),
                        getTooltipItems: (touchedSpots) => touchedSpots.map((
                          s,
                        ) {
                          final w = visible[s.spotIndex];
                          return LineTooltipItem(
                            '${w.label}\n${CurrencyFormatter.formatInr(w.collections)}',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.32,
                        barWidth: 2.8,
                        isStrokeCapRound: true,
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.royalIndigo,
                            AppColors.auroraCyan,
                            AppColors.paidBright,
                          ],
                        ),
                        dotData: FlDotData(
                          getDotPainter: (spot, pct, bar, idx) =>
                              FlDotCirclePainter(
                                radius: idx == visible.length - 1 ? 4.5 : 3,
                                color: idx == visible.length - 1
                                    ? AppColors.paidBright
                                    : AppColors.auroraCyan,
                                strokeWidth: 2,
                                strokeColor: p.surface,
                              ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              p.accent.withValues(
                                alpha: p.isDark ? 0.26 : 0.16,
                              ),
                              p.paid.withValues(alpha: 0.01),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Enterprise weekly cash inflow vs outflow bar chart with compact Indian
/// Y-axis labels and tap tooltips.
class CashFlowOverviewChart extends StatelessWidget {
  const CashFlowOverviewChart({
    required this.weeks,
    required this.title,
    required this.inflowLabel,
    required this.outflowLabel,
    super.key,
  });

  final List<ComputedWeekCash> weeks;
  final String title;
  final String inflowLabel;
  final String outflowLabel;

  @override
  Widget build(BuildContext context) {
    if (weeks.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    final visible = weeks.length > 6 ? weeks.sublist(weeks.length - 6) : weeks;
    var maxVal = 0.0;
    for (final w in visible) {
      maxVal = math.max(maxVal, w.collections);
      maxVal = math.max(maxVal, w.expenses + w.amountGiven + w.salaries);
    }
    final topY = maxVal <= 0 ? 1000.0 : maxVal * 1.2;
    final yStep = topY / 2;

    return RepaintBoundary(
      child: FinRouteGlassSurface(
        shadows: p.cardShadow,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      LucideIcons.chartColumn,
                      size: 14,
                      color: p.accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _LegendDot(color: p.paid, label: inflowLabel),
                  const SizedBox(width: 10),
                  _LegendDot(color: p.waiting, label: outflowLabel),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 112,
                child: BarChart(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  BarChartData(
                    maxY: topY,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: yStep,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: p.rule,
                        strokeWidth: 1,
                        dashArray: const [3, 4],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          interval: yStep,
                          getTitlesWidget: (val, meta) {
                            if (val > topY * 0.96 && val < topY) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                _formatCompactAxisInr(val),
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 9.5,
                                      color: p.slateMuted,
                                    ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, meta) {
                            final idx = val.round();
                            if (idx < 0 || idx >= visible.length) {
                              return const SizedBox.shrink();
                            }
                            final short = visible[idx].label.replaceFirst(
                              RegExp('^Week ', caseSensitive: false),
                              'W',
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                short,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: p.slateMuted,
                                    ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => AppColors.vaultDark,
                        tooltipBorderRadius: BorderRadius.circular(10),
                        getTooltipItem: (group, groupIdx, rod, rodIdx) {
                          final w = visible[group.x];
                          final isIn = rodIdx == 0;
                          return BarTooltipItem(
                            '${w.label} (${isIn ? inflowLabel : outflowLabel})\n${CurrencyFormatter.formatInr(rod.toY)}',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < visible.length; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: visible[i].collections,
                              width: 12,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                              gradient: const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppColors.paid,
                                  AppColors.vaultEmerald,
                                ],
                              ),
                            ),
                            BarChartRodData(
                              toY:
                                  visible[i].expenses +
                                  visible[i].amountGiven +
                                  visible[i].salaries,
                              width: 12,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                              color: p.waiting,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}
