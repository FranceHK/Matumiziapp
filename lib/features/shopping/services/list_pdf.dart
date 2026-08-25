import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/shopping_list.dart';

/// Generates a PDF of the shopping list ("Orodha Yangu") or, when
/// [asReceipt] is true, a receipt ("Risiti") variant.
///
/// Pure Dart via the `pdf` package so it works on every platform; the caller
/// decides how to hand the bytes to the user (print / share / save).
Future<Uint8List> buildListPdf({
  required List<ShoppingCategory> categories,
  required double budget,
  required bool asReceipt,
}) async {
  final doc = pw.Document();
  final now = DateTime.now();
  final used = categories.fold<double>(0, (sum, c) => sum + c.totalPrice);
  final remaining = (budget - used).clamp(0.0, double.infinity);

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (pw.Context context) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              asReceipt ? 'RISITI YA MANUNUZI' : 'ORODHA YA MANUNUZI',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              '${now.day.toString().padLeft(2, '0')}/'
              '${now.month.toString().padLeft(2, '0')}/${now.year}',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Orodha Yangu · Matumizi Leo',
          style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(color: PdfColors.green800, thickness: 1.5),
        pw.SizedBox(height: 8),
        for (final category in categories.where((c) => c.items.isNotEmpty)) ...[
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 10, bottom: 4),
            padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: pw.BoxDecoration(
              color: PdfColors.green50,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  category.name,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                pw.Text(
                  'TSh ${_format(category.totalPrice)}',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          for (final item in category.items)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                vertical: 3,
                horizontal: 8,
              ),
              child: pw.Row(
                children: [
                  pw.Text(
                    item.checked ? '[x] ' : '[ ] ',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      item.name,
                      style: pw.TextStyle(fontSize: 11),
                    ),
                  ),
                  pw.Text(
                    'x${item.quantity}',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                  pw.SizedBox(width: 8),
                  pw.SizedBox(
                    width: 70,
                    child: pw.Text(
                      'TSh ${_format(item.price)}',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ),
                  pw.SizedBox(
                    width: 80,
                    child: pw.Text(
                      'TSh ${_format(item.total)}',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        pw.SizedBox(height: 16),
        pw.Divider(thickness: 0.5),
        pw.SizedBox(height: 8),
        _summaryRow('Bajeti', 'TSh ${_format(budget)}', bold: true),
        _summaryRow('Imetumika', 'TSh ${_format(used)}'),
        _summaryRow('Imesalia', 'TSh ${_format(remaining)}'),
        pw.SizedBox(height: 24),
        pw.Center(
          child: pw.Text(
            'Asante kwa ununuzi wako!',
            style: pw.TextStyle(fontSize: 11, color: PdfColors.green700),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'Imetengenezwa na Matumizi Leo',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _summaryRow(String label, String value, {bool bold = false}) =>
    pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );

/// Thousands-grouped integer formatting, e.g. 54000 -> "54,000".
String _format(double value) {
  final n = value.round().toString();
  return n.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
}
