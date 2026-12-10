import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats positive amounts with Indian numbering system', () {
      expect(CurrencyFormatter.formatInr(0), '₹ 0');
      expect(CurrencyFormatter.formatInr(500), '₹ 500');
      expect(CurrencyFormatter.formatInr(12600), '₹ 12,600');
      expect(CurrencyFormatter.formatInr(123456), '₹ 1,23,456');
      expect(CurrencyFormatter.formatInr(1529600), '₹ 15,29,600');
    });

    test('formats negative amounts with leading minus sign', () {
      expect(CurrencyFormatter.formatInr(-500), '- ₹ 500');
      expect(CurrencyFormatter.formatInr(-123456), '- ₹ 1,23,456');
    });

    test('formats decimal amounts with two fraction digits', () {
      expect(CurrencyFormatter.formatDecimalInr(12600), '₹ 12,600.00');
      expect(CurrencyFormatter.formatDecimalInr(407600.5), '₹ 4,07,600.50');
      expect(CurrencyFormatter.formatDecimalInr(-99.9), '- ₹ 99.90');
    });

    test('converts rupees and integer paise without drift', () {
      expect(CurrencyFormatter.rupeesToPaise(12600.50), 1260050);
      expect(CurrencyFormatter.paiseToRupees(1260050), 12600.5);
      expect(CurrencyFormatter.formatPaiseWhole(112200000), '₹ 11,22,000');
      expect(CurrencyFormatter.formatPaiseDecimal(1260050), '₹ 12,600.50');
    });

    test('formats editable numeric field values consistently', () {
      expect(CurrencyFormatter.formatEditable(0), '');
      expect(CurrencyFormatter.formatEditable(0, blankWhenZero: false), '0');
      expect(CurrencyFormatter.formatEditable(500.0), '500');
      expect(CurrencyFormatter.formatEditable(500.5), '500.50');
      expect(CurrencyFormatter.formatEditable(-250), '-250');
      expect(CurrencyFormatter.formatEditable(double.nan), '');
    });
  });

  group('PhoneFormatter', () {
    test(
      'normalizes digits, Indian 10-digit suffix, and availability checks',
      () {
        expect(PhoneFormatter.digitsOnly('+91 98765-43210'), '919876543210');
        expect(PhoneFormatter.indianTenDigits('+91 98765-43210'), '9876543210');
        expect(PhoneFormatter.hasDialablePhone('1234567'), isTrue);
        expect(PhoneFormatter.hasDialablePhone('12345'), isFalse);
        expect(PhoneFormatter.hasWhatsAppPhone('+91 98765 43210'), isTrue);
        expect(PhoneFormatter.hasWhatsAppPhone('1234567'), isFalse);
      },
    );
  });
}
