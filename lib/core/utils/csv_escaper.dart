/// CSV escaping with spreadsheet formula-injection protection and UTF-8 BOM.
abstract final class CsvEscaper {
  /// UTF-8 Byte Order Mark so Microsoft Excel renders Telugu text cleanly.
  static const String utf8Bom = '\uFEFF';

  static final RegExp _formulaLead = RegExp(r'^[=+\-@\t\r]');

  /// Escapes a single CSV field, neutralizing leading formula characters.
  static String escapeCell(Object? value) {
    if (value == null) return '""';
    var text = value.toString();
    if (_formulaLead.hasMatch(text)) {
      text = "'$text";
    }
    final escaped = text.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Joins rows with CRLF and prefixes UTF-8 BOM.
  static String encodeDocument(List<List<Object?>> rows) {
    final buffer = StringBuffer(utf8Bom);
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      for (var j = 0; j < row.length; j++) {
        if (j > 0) buffer.write(',');
        buffer.write(escapeCell(row[j]));
      }
      if (i < rows.length - 1) {
        buffer.write('\r\n');
      }
    }
    return buffer.toString();
  }
}
