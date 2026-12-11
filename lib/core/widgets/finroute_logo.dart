import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Displays the bundled FinRoute brand mark cleanly without aspect distortion,
/// automatically framing it in a tight stadium platinum pill on Dark Mode so it
/// aligns cleanly with the 32dp AppBar controls.
class FinRouteLogo extends StatelessWidget {
  const FinRouteLogo({
    super.key,
    this.height = 32,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final logo = Image.asset(
      'assets/finroute_logo.png',
      height: isDark ? (height - 8).clamp(16.0, 44.0) : height,
      fit: BoxFit.contain,
      semanticLabel: 'FinRoute logo',
    );

    if (!isDark) return logo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: (height + 4).clamp(28.0, 52.0),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FA)],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: logo,
        ),
      ],
    );
  }
}
