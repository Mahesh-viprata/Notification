import 'package:flutter/material.dart';

/// Refined corner radius tokens across FinRoute Collect.
abstract final class AppRadii {
  static const double xs = 6;
  static const double sm = 10; // buttons & inputs
  static const double md = 14; // cards & panels
  static const double lg = 18; // dialogs
  static const double sheet = 22; // modal bottom sheets
  static const double pill = 999;

  static final BorderRadius button = BorderRadius.circular(sm);
  static final BorderRadius input = BorderRadius.circular(sm);
  static final BorderRadius card = BorderRadius.circular(md);
  static final BorderRadius dialog = BorderRadius.circular(lg);
  static const BorderRadius bottomSheet = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static final BorderRadius badge = BorderRadius.circular(pill);
}
