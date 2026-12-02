import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/invoice.dart';

class InvoicePdf {
  static Future<pw.Document> build(Invoice invoice, {required String appTitle, required bool isEs}) async {
    final doc = pw.Document();
    final money = NumberFormat.currency(symbol: invoice.currency.symbol, decimalDigits: 2);
    final date = DateFormat.yMMMd(invoice.currency == Currency.usd ? 'en' : 'es').format(DateTime.now());

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(appTitle, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.Text(date, style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Text(invoice.clientName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (invoice.clientTaxId.isNotEmpty) pw.Text(invoice.clientTaxId, style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 12),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellAlignment: pw.Alignment.centerRight,
                headers: isEs
                    ? const ['Descripción', 'Cant.', 'P. Unit.', 'Total']
                    : const ['Description', 'Qty', 'Unit price', 'Total'],
                data: invoice.items.map((i) => [
                  i.description,
                  i.quantity.toStringAsFixed(2),
                  money.format(i.unitPrice),
                  money.format(i.total),
                ]).toList(),
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2),
                },
              ),
              pw.SizedBox(height: 12),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Subtotal: ${money.format(invoice.subtotal)}'),
                    pw.Text('${isEs ? "Impuesto" : "Tax"} (${invoice.taxRate.toStringAsFixed(2)}%): ${money.format(invoice.taxAmount)}'),
                    pw.SizedBox(height: 4),
                    pw.Text('${isEs ? "TOTAL" : "TOTAL"}: ${money.format(invoice.total)}',
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              if (invoice.notes.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text('Notas:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(invoice.notes),
              ],
            ],
          );
        },
      ),
    );
    return doc;
  }
}