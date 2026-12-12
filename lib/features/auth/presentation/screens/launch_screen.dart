import 'dart:async';
import 'dart:math' as math;

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/widgets/finroute_logo.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Classic private-banking Obsidian Midnight & Brushed 18K Champagne Gold
/// launch splash screen.
///
/// Designed for pixel-continuous handoff from the matching `#0B0E14` Android
/// native splash medallion (`@drawable/splash_icon`) into a single calm,
/// horological reveal before dissolving cleanly into the active route.
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({
    this.duration = const Duration(milliseconds: 1400),
    this.onRevealCompleted,
    super.key,
  });

  /// Total duration of the finite orchestrated entrance animation.
  final Duration duration;

  /// Optional callback invoked once the entrance sequence completes.
  final VoidCallback? onRevealCompleted;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen>
    with SingleTickerProviderStateMixin {
  static const Color _obsidianDeep = Color(0xFF0B0E14);
  static const Color _obsidianSpotlight = Color(0xFF161C29);
  static const Color _champagneHighlight = Color(0xFFF6E2B3);
  static const Color _champagneGold = Color(0xFFDFBA72);
  static const Color _champagneAntique = Color(0xFFA77E36);
  static const Color _ivoryTitle = Color(0xFFF7F8FA);
  static const Color _platinumMist = Color(0xFFA4AFC3);
  static const Color _mutedSlate = Color(0xFF6F7B91);

  late final AnimationController _controller;
  late final Animation<double> _medallionScale;
  late final Animation<double> _medallionOpacity;
  late final Animation<double> _sheenProgress;
  late final Animation<double> _textOpacity;
  late final Animation<double> _textSlide;
  late final Animation<double> _ruleExpand;
  late final Animation<double> _filamentProgress;

  bool _started = false;
  bool _notifiedComplete = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _medallionScale = Tween<double>(begin: 0.90, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _medallionOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.30, curve: Curves.easeOut),
      ),
    );
    _sheenProgress = Tween<double>(begin: -1.2, end: 1.4).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.78, curve: Curves.easeInOutCubic),
      ),
    );
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.56, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<double>(begin: 10, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.58, curve: Curves.easeOutCubic),
      ),
    );
    _ruleExpand = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.64, curve: Curves.easeOutCubic),
      ),
    );
    _filamentProgress = Tween<double>(begin: 0.06, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.96, curve: Curves.easeInOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_notifiedComplete) {
        _notifiedComplete = true;
        widget.onRevealCompleted?.call();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1.0;
      if (!_notifiedComplete) {
        _notifiedComplete = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onRevealCompleted?.call();
        });
      }
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: _obsidianDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _obsidianDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Architectural Obsidian spotlight + delicate guilloché compass rings
            const RepaintBoundary(
              child: CustomPaint(
                painter: _ObsidianGuillochePainter(
                  centerGlow: _obsidianSpotlight,
                  edgeColor: _obsidianDeep,
                  goldRing: _champagneGold,
                ),
              ),
            ),
            SafeArea(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Column(
                    children: [
                      const Spacer(flex: 5),

                      // Signature Pearl Enamel & Brushed 18K Champagne Gold Crest
                      Opacity(
                        opacity: _medallionOpacity.value,
                        child: Transform.scale(
                          scale: _medallionScale.value,
                          child: _GoldCrestMedallion(
                            sheenPosition: _sheenProgress.value,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Unified Ivory Brand Title + Gold Hairline + Quiet Subtitle
                      Opacity(
                        opacity: _textOpacity.value,
                        child: Transform.translate(
                          offset: Offset(0, _textSlide.value),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.appTitle,
                                  textAlign: TextAlign.center,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontSize: isTelugu ? 23 : 26,
                                    fontWeight: FontWeight.w700,
                                    color: _ivoryTitle,
                                    letterSpacing: isTelugu ? 0.0 : -0.45,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 44 * _ruleExpand.value,
                                  height: 1.4,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0x00DFBA72),
                                        _champagneHighlight,
                                        _champagneGold,
                                        Color(0x00DFBA72),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  isTelugu
                                      ? 'వారపు వసూలు లెడ్జర్'
                                      : 'Weekly collection ledger',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 13.5,
                                    color: _platinumMist,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: isTelugu ? 0.0 : 0.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const Spacer(flex: 6),

                      // Brushed Gold Hairline Progress Filament + Grounded Provenance
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 0, 32, 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: SizedBox(
                                width: 136,
                                height: 2.2,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const ColoredBox(color: Color(0xFF1B2231)),
                                    FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: _filamentProgress.value
                                          .clamp(0.0, 1.0),
                                      child: const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              _champagneAntique,
                                              _champagneGold,
                                              _champagneHighlight,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.shieldCheck,
                                  size: 13,
                                  color: _champagneGold.withValues(alpha: 0.78),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isTelugu
                                      ? 'సురక్షిత రూట్ ఖాతా'
                                      : 'Private route ledger',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11.5,
                                    color: _mutedSlate,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: isTelugu ? 0.0 : 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered Pearl-Enamel FinRoute emblem encased in concentric Brushed 18K
/// Champagne Gold bezel rings with a single diagonal metallic sheen sweep.
class _GoldCrestMedallion extends StatelessWidget {
  const _GoldCrestMedallion({required this.sheenPosition});

  final double sheenPosition;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 152,
      height: 152,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft warm champagne ambient halo (pure radial gradient, 0 GPU blur cost)
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x28DFBA72),
                    Color(0x0CDFBA72),
                    Color(0x000B0E14),
                  ],
                  stops: [0.32, 0.68, 1.0],
                ),
              ),
            ),
          ),

          // Engraved outer hairline gold orbit ring
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldMid.withValues(alpha: 0.45),
              ),
            ),
          ),

          // Brushed 18K Champagne Gold metallic bezel + Pearl Enamel disc
          Container(
            width: 110,
            height: 110,
            padding: const EdgeInsets.all(2.8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.36, 0.72, 1.0],
                colors: [
                  AppColors.goldHighlight,
                  AppColors.goldMid,
                  AppColors.goldDeep,
                  Color(0xFFE7C780),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FA)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(19),
                    child: Image.asset(
                      'assets/finroute_emblem.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const FinRouteLogo(height: 24),
                    ),
                  ),
                  // Single horological champagne specular sweep across the enamel face
                  if (sheenPosition > -1.15 && sheenPosition < 1.35)
                    IgnorePointer(
                      child: Transform.translate(
                        offset: Offset(sheenPosition * 116, 0),
                        child: Transform.rotate(
                          angle: -0.45,
                          child: Container(
                            width: 34,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0x00FFF8E7),
                                  Color(0x58FFF4D6),
                                  Color(0x00FFF8E7),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zero-blur architectural Obsidian spotlight and fine watchmaker guilloché
/// concentric hairlines centered around the hero medallion.
class _ObsidianGuillochePainter extends CustomPainter {
  const _ObsidianGuillochePainter({
    required this.centerGlow,
    required this.edgeColor,
    required this.goldRing,
  });

  final Color centerGlow;
  final Color edgeColor;
  final Color goldRing;

  @override
  void paint(Canvas canvas, Size size) {
    // Align dead-center with the hero medallion (Spacer flex 5 vs 6 + bottom bar).
    final center = Offset(size.width * 0.5, size.height * 0.385);
    final maxRadius = math.max(size.width, size.height) * 0.78;

    // 1. Subtle radial obsidian velvet depth
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          0,
          ((center.dy / size.height) * 2) - 1,
        ),
        radius: 0.92,
        colors: [
          centerGlow,
          edgeColor,
          const Color(0xFF06080D),
        ],
        stops: const [0.0, 0.56, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // 2. Three delicate concentric champagne-gold watchmaker orbits
    final radii = <double>[
      size.width * 0.245,
      size.width * 0.42,
      size.width * 0.64,
    ];
    final alphas = <double>[0.095, 0.055, 0.032];

    for (var i = 0; i < radii.length; i++) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = goldRing.withValues(alpha: alphas[i]);
      canvas.drawCircle(center, radii[i], ringPaint);
    }

    // 3. Four subtle cardinal brass micro-ticks on the innermost orbit
    final tickRadius = radii[0];
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = goldRing.withValues(alpha: 0.24);
    const tickHalf = 4.0;
    for (var i = 0; i < 4; i++) {
      final angle = i * (math.pi / 2);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final p1 = Offset(
        center.dx + (tickRadius - tickHalf) * cosA,
        center.dy + (tickRadius - tickHalf) * sinA,
      );
      final p2 = Offset(
        center.dx + (tickRadius + tickHalf) * cosA,
        center.dy + (tickRadius + tickHalf) * sinA,
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // 4. Subtle top edge champagne hairline vignette
    final rimPaint = Paint()
      ..shader =
          RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [
              goldRing.withValues(alpha: 0.06),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.5, 0),
              radius: maxRadius,
            ),
          );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.32),
      rimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ObsidianGuillochePainter oldDelegate) =>
      centerGlow != oldDelegate.centerGlow ||
      edgeColor != oldDelegate.edgeColor ||
      goldRing != oldDelegate.goldRing;
}

/// Cold-start overlay that keeps the classic [LaunchScreen] visible until both
/// its finite orchestrated reveal AND initial session restoration complete,
/// then cross-dissolves smoothly into the underlying app and unmounts cleanly.
class FinRouteSplashOverlay extends StatefulWidget {
  const FinRouteSplashOverlay({
    required this.child,
    this.enabled = true,
    this.revealDuration = const Duration(milliseconds: 1400),
    this.dissolveDuration = const Duration(milliseconds: 320),
    super.key,
  });

  final Widget child;
  final bool enabled;
  final Duration revealDuration;
  final Duration dissolveDuration;

  @override
  State<FinRouteSplashOverlay> createState() => _FinRouteSplashOverlayState();
}

class _FinRouteSplashOverlayState extends State<FinRouteSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dissolveController;
  bool _revealDone = false;
  bool _dissolving = false;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _dismissed = !widget.enabled;
    _dissolveController =
        AnimationController(
          vsync: this,
          duration: widget.dissolveDuration,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _dismissed = true);
          }
        });
  }

  @override
  void dispose() {
    _dissolveController.dispose();
    super.dispose();
  }

  void _maybeStartDissolve(AuthStatus authStatus) {
    if (_dismissed || _dissolving) return;
    if (!_revealDone || authStatus == AuthStatus.unknown) return;
    _dissolving = true;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _dismissed = true);
      });
    } else {
      unawaited(_dissolveController.forward());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return widget.child;

    final authStatus = context.select<AuthBloc, AuthStatus>(
      (bloc) => bloc.state.status,
    );
    _maybeStartDissolve(authStatus);

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _dissolveController,
            builder: (context, child) {
              final t = Curves.easeOutCubic.transform(
                _dissolveController.value,
              );
              final opacity = (1.0 - t).clamp(0.0, 1.0);
              return IgnorePointer(
                ignoring: _dissolving,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: 1.0 + (0.03 * t),
                    child: child,
                  ),
                ),
              );
            },
            child: LaunchScreen(
              duration: widget.revealDuration,
              onRevealCompleted: () {
                if (!mounted) return;
                _revealDone = true;
                _maybeStartDissolve(context.read<AuthBloc>().state.status);
              },
            ),
          ),
        ),
      ],
    );
  }
}
