import 'package:flutter/material.dart';

/// Harmonized corner radius hierarchy for FinRoute Collect's Heritage
/// Private Ledger visual system.
abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 18;
  static const double heroRadius = 22;
  static const double lg = 22;
  static const double sheet = 28;
  static const double full = 999;

  static final BorderRadius input = BorderRadius.circular(sm);
  static final BorderRadius button = BorderRadius.circular(sm);
  static final BorderRadius card = BorderRadius.circular(md);
  static final BorderRadius hero = BorderRadius.circular(heroRadius);
  static final BorderRadius dialog = BorderRadius.circular(lg);
  static final BorderRadius badge = BorderRadius.circular(full);
  static const BorderRadius bottomSheet = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}
