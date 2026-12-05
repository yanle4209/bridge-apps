import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';
import '../format/contact.dart';
import '../format/money.dart';

/// Ticket de 58 mm para impresora térmica de tienda o delivery.
///
/// La anchura es fija (58 mm de papel térmico estándar); la altura
/// crece con el contenido, así que sirve para una factura de una o de
/// veinte líneas.
class TicketPdf {
  TicketPdf._();

  /// Papel térmico de 58 mm.
  static final format = PdfPageFormat(
    58 * PdfPageFormat.mm,
    120 * PdfPageFormat.mm,
    marginAll: 4 * PdfPageFormat.mm,
  );

  static Future<pw.Document> build(
    Invoice invoice,
    AppStrings strings, {
    String? number,
  }) async {
    final doc = pw.Document();
    // Mismas fuentes embebidas que el PDF: sin ellas salen rotos los
    // acentos también en el ticket.
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final isEs = strings.isEs;
    final money = Money(invoice.currency, isEs: isEs);
    final date = DateFormat.yMMMd(
      isEs ? 'es' : 'en',
    ).add_Hm().format(invoice.createdAt);

    doc.addPage(
      pw.Page(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: pw.Text(
                invoice.issuerName.isNotEmpty
                    ? invoice.issuerName
                    : strings.appTitle,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            if (invoice.issuerTaxId.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  '${strings.taxId}: ${formatTaxId(invoice.issuerTaxId)}',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            if (invoice.issuerPhone.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  formatPhone(invoice.issuerPhone),
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(date, style: const pw.TextStyle(fontSize: 9)),
            ),
            if (number != null || invoice.ncf.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  [
                    if (number != null) '${strings.invoiceNumberLabel} $number',
                    if (invoice.ncf.isNotEmpty)
                      '${strings.ncfLabel}: ${invoice.ncf}',
                  ].join(' · '),
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            pw.SizedBox(height: 4),
            _rule(),
            pw.Text(
              '${strings.client}: ${invoice.clientName}',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            if (invoice.clientTaxId.isNotEmpty)
              pw.Text(
                '${strings.taxId}: ${formatTaxId(invoice.clientTaxId)}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            _rule(),
            for (final item in invoice.items)
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      item.description,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                  pw.SizedBox(width: 4),
                  pw.Text(
                    money.format(item.total),
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            _rule(),
            _line(
              strings.subtotal,
              money.format(invoice.subtotal),
              bold: false,
            ),
            if (invoice.taxType != TaxType.none)
              _line(
                '${invoice.taxType.label(isEs)} ${invoice.taxRate.toStringAsFixed(0)}%',
                money.format(invoice.taxAmount),
                bold: false,
              ),
            _line(strings.total, money.format(invoice.total), bold: true),
            if (invoice.notes.isNotEmpty) ...[
              pw.SizedBox(height: 4),
              pw.Text(invoice.notes, style: const pw.TextStyle(fontSize: 9)),
            ],
            pw.Spacer(),
            pw.Center(
              child: pw.Text(
                strings.appTitle,
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
          ],
        ),
      ),
    );
    return doc;
  }

  static pw.Widget _rule() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Divider(thickness: 0.5),
  );

  static pw.Widget _line(String label, String value, {required bool bold}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Expanded(
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: bold ? 12 : 10,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: bold ? 12 : 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
