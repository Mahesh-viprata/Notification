import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorReporter', () {
    test('scrubs secrets, unrelated emails, phones, and Telugu names', () {
      const raw =
          'Bearer abc.def.ghi sb_publishable_secretKey123 '
          'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig '
          'operator@finroute.site other@gmail.com 9876543210 దేవర సత్యవేణి';

      final sanitized = ErrorReporter.sanitize(
        raw,
        operatorEmail: 'operator@finroute.site',
      );

      expect(sanitized, contains('Bearer [secret]'));
      expect(sanitized, isNot(contains('sb_publishable_secretKey123')));
      expect(sanitized, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(sanitized, contains('operator@finroute.site'));
      expect(sanitized, isNot(contains('other@gmail.com')));
      expect(sanitized, contains('[email]'));
      expect(sanitized, isNot(contains('9876543210')));
      expect(sanitized, contains('[number]'));
      expect(sanitized, isNot(contains('దేవర')));
      expect(sanitized, contains('[text]'));
    });

    test('enforces 10-minute message dedupe and 5-per-minute rate limit', () {
      var now = DateTime(2026, 12, 8, 10);
      final reporter = ErrorReporter(clock: () => now);

      expect(reporter.allowReport('err-1'), isTrue);
      expect(reporter.allowReport('err-1'), isFalse); // deduped within 10m

      expect(reporter.allowReport('err-2'), isTrue);
      expect(reporter.allowReport('err-3'), isTrue);
      expect(reporter.allowReport('err-4'), isTrue);
      expect(reporter.allowReport('err-5'), isTrue);
      expect(reporter.allowReport('err-6'), isFalse); // 6th within 1m blocked

      now = now.add(const Duration(minutes: 2));
      expect(reporter.allowReport('err-6'), isTrue); // 1m window cleared
      expect(reporter.allowReport('err-1'), isFalse); // still in 10m dedupe

      now = now.add(const Duration(minutes: 9));
      expect(reporter.allowReport('err-1'), isTrue); // >10m cleared
    });
  });
}
