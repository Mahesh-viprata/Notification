import 'package:flutter/material.dart';

/// Refined fintech color tokens for FinRoute Collect ("Sunday route book").
///
/// Restraint principle: neutral Ink (`#0F172A`) carries typography and most
/// financial figures; semantic colors (emerald/amber/red) signal state only,
/// never decoration.
abstract final class AppColors {
  // Neutrals
  static const Color ink = Color(0xFF0F172A); // slate-900
  static const Color inkSecondary = Color(0xFF334155); // slate-700
  static const Color slate = Color(0xFF64748B); // slate-500
  static const Color slateMuted = Color(0xFF94A3B8); // slate-400

  static const Color paper = Color(0xFFF6F8FB); // soft cool paper canvas
  static const Color surface = Color(0xFFFFFFFF); // crisp card surface
  static const Color surfaceSubtle = Color(0xFFF1F5F9); // slate-100
  static const Color rule = Color(0xFFE6ECF2); // refined 1px divider
  static const Color ruleStrong = Color(0xFFCBD5E1); // input borders

  // Brand (actions & focus)
  static const Color routeBlue = Color(0xFF2563EB); // blue-600
  static const Color routeBlueDark = Color(0xFF1D4ED8); // blue-700
  static const Color routeBlueSoft = Color(0xFFEFF6FF); // blue-50
  static const Color routeBlueBorder = Color(0xFFBFDBFE); // blue-200

  static const Color cycleIndigo = Color(0xFF4F46E5); // indigo-600
  static const Color cycleIndigoDark = Color(0xFF4338CA); // indigo-700
  static const Color cycleIndigoSoft = Color(0xFFEEF2FF); // indigo-50
  static const Color cycleIndigoBorder = Color(0xFFC7D2FE); // indigo-200

  // Semantic: Paid / Synced
  static const Color paid = Color(0xFF059669); // emerald-600
  static const Color paidDark = Color(0xFF065F46); // emerald-800
  static const Color paidSoft = Color(0xFFECFDF5); // emerald-50
  static const Color paidBorder = Color(0xFFA7F3D0); // emerald-200

  // Semantic: Waiting / Pending / Active
  static const Color waiting = Color(0xFFD97706); // amber-600
  static const Color waitingDark = Color(0xFF92400E); // amber-800
  static const Color waitingSoft = Color(0xFFFFFBEB); // amber-50
  static const Color waitingBorder = Color(0xFFFDE68A); // amber-200

  // Semantic: Balance due / Overdue / Error
  static const Color danger = Color(0xFFDC2626); // red-600
  static const Color dangerDark = Color(0xFF991B1B); // red-800
  static const Color dangerSoft = Color(0xFFFEF2F2); // red-50
  static const Color dangerBorder = Color(0xFFFECACA); // red-200

  // Subtle card elevation shadow
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
}
