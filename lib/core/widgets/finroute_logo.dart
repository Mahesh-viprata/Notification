import 'package:flutter/material.dart';

/// Displays the bundled FinRoute brand mark cleanly without aspect distortion.
class FinRouteLogo extends StatelessWidget {
  const FinRouteLogo({
    super.key,
    this.height = 32,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/finroute_logo.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'FinRoute logo',
    );
  }
}
