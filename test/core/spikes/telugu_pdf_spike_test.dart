import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Phase 3 Spike: Verifies bundled Inter & NotoSansTelugu TTF assets load cleanly
/// into the `pdf` package and serialize an A4 Landscape PDF document.
///
/// NOTE: While `pdf` embeds NotoSansTelugu glyphs without crashing, pure Dart
/// `pdf` lacks full HarfBuzz complex-script shaping for Telugu conjuncts
/// (vattulu / gunintalu). For production permanent period PDFs (Phase 7),
/// `Printing.convertHtml` uses the OS WebView/PDF engine (Android Chromium /
/// iOS WebKit) for exact Telugu shaping parity with the web app, with `pdf`
/// retained as a headless/test fallback.
void main() {
  test(
    'Phase 3 spike: Inter & NotoSansTelugu embed cleanly in A4 landscape PDF',
    () async {
      final interBytes = File(
        'assets/fonts/Inter-Regular.ttf',
      ).readAsBytesSync();
      final teluguBytes = File(
        'assets/fonts/NotoSansTelugu-Regular.ttf',
      ).readAsBytesSync();

      final interFont = pw.Font.ttf(interBytes.buffer.asByteData());
      final teluguFont = pw.Font.ttf(teluguBytes.buffer.asByteData());

      final doc = pw.Document()
        ..addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4.landscape,
            theme: pw.ThemeData.withFont(
              base: interFont,
              fontFallback: [teluguFont],
            ),
            build: (_) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('FinRoute Collect — Period 1 Ledger'),
                pw.Text('దేవర సత్యవేణి · రాము 1 · ₹ 12,600.00'),
              ],
            ),
          ),
        );

      final bytes = await doc.save();
      expect(bytes.length, greaterThan(1000));
      // PDF header signature: %PDF-
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    },
  );
}
