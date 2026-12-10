import 'package:finroute_collect/core/utils/csv_escaper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CsvEscaper', () {
    test('neutralizes spreadsheet formula prefixes', () {
      expect(CsvEscaper.escapeCell('=SUM(A1:A2)'), '"\'=SUM(A1:A2)"');
      expect(CsvEscaper.escapeCell('+919876543210'), '"\'+919876543210"');
      expect(CsvEscaper.escapeCell('-100'), '"\'-100"');
      expect(CsvEscaper.escapeCell('@cmd'), '"\'@cmd"');
    });

    test('encodes UTF-8 BOM, CRLF, quoted commas, and Telugu text intact', () {
      final csv = CsvEscaper.encodeDocument([
        ['Name', 'Amount'],
        ['దేవర సత్యవేణి, "Garu"', 1000],
      ]);
      expect(csv.startsWith(CsvEscaper.utf8Bom), isTrue);
      expect(
        csv,
        '\uFEFF"Name","Amount"\r\n"దేవర సత్యవేణి, ""Garu""","1000"',
      );
    });
  });
}
