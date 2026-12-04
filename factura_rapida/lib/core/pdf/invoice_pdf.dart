import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';
import '../format/money.dart';

class InvoicePdf {
  static Future<pw.Document> build(Invoice invoice, AppStrings strings) async {
    final doc = pw.Document();
    // Las fuentes por defecto del paquete pdf no soportan Unicode: sin embeber
    // una TTF los acentos (á, é, í, ó, ñ) salen corruptos en el PDF.
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final isEs = strings.isEs;
    final money = Money(invoice.currency, isEs: isEs);
    final date = DateFormat.yMMMd(isEs ? 'es' : 'en').format(invoice.createdAt);
    final taxLabel = invoice.taxType.label(isEs);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    strings.appTitle,
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(date, style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Text(
                '${strings.client}: ${invoice.clientName}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (invoice.clientTaxId.isNotEmpty)
                pw.Text(
                  invoice.clientTaxId,
                  style: const pw.TextStyle(fontSize: 10),
                ),
              pw.SizedBox(height: 12),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0D253D'),
                ),
                headerDecoration: pw.BoxDecoration(
                  // Hairline del sistema de diseño (DESIGN.md).
                  color: PdfColor.fromHex('#E3E8EE'),
                ),
                cellAlignment: pw.Alignment.centerRight,
                cellAlignments: {0: pw.Alignment.centerLeft},
                headers: isEs
                    ? const ['Descripción', 'Cant.', 'P. Unit.', 'Total']
                    : const ['Description', 'Qty', 'Unit price', 'Total'],
                data: invoice.items
                    .map(
                      (item) => [
                        item.description,
                        item.quantity.toStringAsFixed(2),
                        money.format(item.unitPrice),
                        money.format(item.total),
                      ],
                    )
                    .toList(),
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
                    pw.Text(
                      '${strings.subtotal}: ${money.format(invoice.subtotal)}',
                    ),
                    pw.Text(
                      '$taxLabel (${invoice.taxRate.toStringAsFixed(2)}%): '
                      '${money.format(invoice.taxAmount)}',
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${strings.total}: ${money.format(invoice.total)}',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (invoice.notes.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text(
                  '${strings.notes}:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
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
