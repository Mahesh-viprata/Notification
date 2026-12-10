import 'package:finroute_collect/core/utils/password_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PasswordValidator', () {
    test('rejects invalid passwords matching web password.js rules', () {
      expect(PasswordValidator.validate(' short12345'), isNotNull);
      expect(PasswordValidator.validate('short'), isNotNull);
      expect(PasswordValidator.validate('a' * 73), isNotNull);
      expect(PasswordValidator.validate('aaaaaaaaaa'), isNotNull);
      expect(PasswordValidator.validate('finroute@123'), isNotNull);
      expect(
        PasswordValidator.validate(
          'MySaimaniPass99!',
          email: 'saimani@example.com',
        ),
        isNotNull,
      );
    });

    test('accepts strong passphrases and computes strength accurately', () {
      expect(
        PasswordValidator.validate(
          'SundayRoute#2026',
          email: 'operator@finroute.site',
        ),
        isNull,
      );
      expect(PasswordValidator.strength('short'), PasswordStrength.weak);
      expect(PasswordValidator.strength('abcdefghij'), PasswordStrength.ok);
      expect(
        PasswordValidator.strength('SundayRoute#2026'),
        PasswordStrength.strong,
      );
    });
  });
}
