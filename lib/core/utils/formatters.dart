import 'package:intl/intl.dart';

/// Indian rupee currency formatters matching the FinRoute web app (`en-IN`).
abstract final class CurrencyFormatter {
  static final NumberFormat _wholeFormat = NumberFormat('#,##,##0', 'en_IN');
  static final NumberFormat _decimalFormat = NumberFormat(
    '#,##,##0.00',
    'en_IN',
  );

  /// Formats an amount rounded to whole rupees: `₹ 12,01,700` or `- ₹ 500`.
  static String formatInr(num amount) {
    final rounded = amount.isFinite ? amount.round() : 0;
    if (rounded < 0) {
      return '- ₹ ${_wholeFormat.format(rounded.abs())}';
    }
    return '₹ ${_wholeFormat.format(rounded)}';
  }

  /// Formats an amount with 2 decimal places: `₹ 12,600.00` or `- ₹ 500.50`.
  static String formatDecimalInr(num amount) {
    final safe = amount.isFinite ? amount.toDouble() : 0.0;
    if (safe < 0) {
      return '- ₹ ${_decimalFormat.format(safe.abs())}';
    }
    return '₹ ${_decimalFormat.format(safe)}';
  }

  /// Formats an integer paise value (1 rupee = 100 paise) as whole rupees.
  static String formatPaiseWhole(int paise) => formatInr(paise / 100.0);

  /// Formats an integer paise value with 2 decimal places.
  static String formatPaiseDecimal(int paise) =>
      formatDecimalInr(paise / 100.0);

  /// Converts a rupee number (from JSON/input) to integer paise safely.
  static int rupeesToPaise(num rupees) {
    if (!rupees.isFinite) return 0;
    return (rupees * 100).round();
  }

  /// Converts integer paise back to a rupee double for Supabase numeric writes.
  static double paiseToRupees(int paise) => paise / 100.0;

  /// Formats a numeric amount cleanly for editable text fields (`500`, `500.50`,
  /// or `''` when zero and [blankWhenZero] is true).
  static String formatEditable(num amount, {bool blankWhenZero = true}) {
    final safe = amount.isFinite ? amount.toDouble() : 0.0;
    if (safe == 0) return blankWhenZero ? '' : '0';
    return safe == safe.roundToDouble()
        ? safe.round().toString()
        : safe.toStringAsFixed(2);
  }
}

/// Dialer & WhatsApp phone number normalization utilities.
abstract final class PhoneFormatter {
  static final RegExp _nonDigits = RegExp(r'\D');

  static String digitsOnly(String phone) => phone.replaceAll(_nonDigits, '');

  static String indianTenDigits(String phone) {
    final digits = digitsOnly(phone);
    if (digits.length >= 10) return digits.substring(digits.length - 10);
    return digits;
  }

  static bool hasDialablePhone(String phone) => digitsOnly(phone).length >= 7;

  static bool hasWhatsAppPhone(String phone) =>
      indianTenDigits(phone).length >= 10;
}
