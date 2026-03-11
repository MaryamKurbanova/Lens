import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfBundleGenerator {
  static Future<Uint8List> generate({
    required List<ArchiveLog> logs,
    required String exportedFor,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('Lens Evidence Bundle')),
          pw.Text('Exported for: $exportedFor'),
          pw.SizedBox(height: 12),
          ...logs.map(
            (log) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(log.timestamp.toIso8601String()),
                  pw.SizedBox(height: 4),
                  pw.Text(log.message),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return doc.save();
  }
}

class ArchiveLog {
  ArchiveLog({required this.timestamp, required this.message});

  final DateTime timestamp;
  final String message;
}
