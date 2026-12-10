/// Strength level returned by [PasswordValidator.strength].
enum PasswordStrength { weak, ok, strong }

/// Password rules matching the FinRoute web app (`password.js`) 1:1.
abstract final class PasswordValidator {
  static const Set<String> _commonPasswords = {
    'password',
    'password1',
    'password12',
    'password123',
    'password1234',
    '1234567890',
    '12345678910',
    '0123456789',
    '9876543210',
    '1111111111',
    'qwertyuiop',
    'qwerty12345',
    'iloveyou12',
    'admin12345',
    'welcome123',
    'finroute123',
    'finroute@123',
    'abcdefghij',
    'abcd123456',
    'india12345',
  };

  /// Returns null if [password] satisfies all rules, otherwise a plain error
  /// message describing the violation.
  static String? validate(
    String password, {
    String email = '',
    bool isTelugu = false,
  }) {
    if (password.trim() != password) {
      return isTelugu
          ? 'పాస్‌వర్డ్ ముందు లేదా చివర ఖాళీలు ఉండకూడదు.'
          : 'Password must not start or end with a space.';
    }
    if (password.length < 10) {
      return isTelugu
          ? 'కనీసం 10 అక్షరాలు ఉండాలి.'
          : 'Use at least 10 characters.';
    }
    if (password.length > 72) {
      return isTelugu
          ? 'గరిష్టంగా 72 అక్షరాలు మాత్రమే ఉండాలి.'
          : 'Use at most 72 characters.';
    }
    if (RegExp(r'^(.)\1+$').hasMatch(password)) {
      return isTelugu
          ? 'ఒకే అక్షరాన్ని పదేపదే వాడకండి.'
          : 'Do not repeat one character.';
    }
    if (_commonPasswords.contains(password.toLowerCase())) {
      return isTelugu
          ? 'ఈ పాస్‌వర్డ్ చాలా సులభంగా ఉంది. దయచేసి వేరేది ఎంచుకోండి.'
          : 'That password is too common. Choose something less guessable.';
    }
    final emailPrefix = email.split('@').first.toLowerCase();
    if (emailPrefix.length >= 4 &&
        password.toLowerCase().contains(emailPrefix)) {
      return isTelugu
          ? 'పాస్‌వర్డ్‌లో మీ ఇమెయిల్ పేరును చేర్చకండి.'
          : 'Do not include your email name in the password.';
    }
    return null;
  }

  /// Evaluates password strength for the UI strength meter.
  static PasswordStrength strength(String password) {
    if (password.length < 10) return PasswordStrength.weak;
    var classes = 0;
    if (RegExp('[a-z]').hasMatch(password)) classes++;
    if (RegExp('[A-Z]').hasMatch(password)) classes++;
    if (RegExp(r'\d').hasMatch(password)) classes++;
    if (RegExp('[^A-Za-z0-9]').hasMatch(password)) classes++;
    if (password.length >= 14 || classes >= 3) {
      return PasswordStrength.strong;
    }
    return PasswordStrength.ok;
  }
}
