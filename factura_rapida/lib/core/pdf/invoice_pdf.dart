import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';
import '../format/contact.dart';
import '../format/money.dart';

class InvoicePdf {
  /// La factura trae datos de emisor si alguno de los tres campos tiene
  /// valor; en ese caso encabeza el documento en lugar del título de la app.
  static bool _hasIssuer(Invoice invoice) =>
      invoice.issuerName.isNotEmpty ||
      invoice.issuerTaxId.isNotEmpty ||
      invoice.issuerPhone.isNotEmpty;

  /// Línea "etiqueta: valor" con la etiqueta en negrita — RNC y teléfono
  /// se listan siempre con su etiqueta visible.
  static pw.Widget _labeled(String label, String value) {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
          ),
          pw.TextSpan(text: value, style: const pw.TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  /// Construye el PDF de [invoice].
  ///
  /// [logo] son los bytes del logo propio del negocio (función Pro);
  /// cuando existe encabeza el documento en lugar del nombre del
  /// emisor en texto. [number] es el folio correlativo reservado al
  /// emitir, o `null` en la versión gratis.
  static Future<pw.Document> build(
    Invoice invoice,
    AppStrings strings, {
    Uint8List? logo,
    String? number,
  }) async {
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
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: logo != null
                        // El logo propio encabeza el documento; debajo
                        // siguen los datos del emisor de siempre.
                        ? pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Image(
                                pw.MemoryImage(logo),
                                height: 40,
                                fit: pw.BoxFit.contain,
                                alignment: pw.Alignment.centerLeft,
                              ),
                              if (invoice.issuerName.isNotEmpty)
                                pw.Padding(
                                  padding: const pw.EdgeInsets.only(top: 6),
                                  child: pw.Text(
                                    invoice.issuerName,
                                    style: pw.TextStyle(
                                      fontSize: 14,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                              if (invoice.issuerTaxId.isNotEmpty)
                                _labeled(
                                  strings.taxId,
                                  formatTaxId(invoice.issuerTaxId),
                                ),
                              if (invoice.issuerPhone.isNotEmpty)
                                _labeled(
                                  strings.phone,
                                  formatPhone(invoice.issuerPhone),
                                ),
                            ],
                          )
                        : _hasIssuer(invoice)
                        ? pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              if (invoice.issuerName.isNotEmpty)
                                pw.Text(
                                  invoice.issuerName,
                                  style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              if (invoice.issuerTaxId.isNotEmpty)
                                _labeled(
                                  strings.taxId,
                                  formatTaxId(invoice.issuerTaxId),
                                ),
                              if (invoice.issuerPhone.isNotEmpty)
                                _labeled(
                                  strings.phone,
                                  formatPhone(invoice.issuerPhone),
                                ),
                            ],
                          )
                        : pw.Text(
                            strings.appTitle,
                            style: pw.TextStyle(
                              fontSize: 22,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                  ),
                  // Folio correlativo (Pro) sobre la fecha.
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      if (number != null)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 4),
                          child: pw.Text(
                            '${strings.invoiceNumberLabel} $number',
                            style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      pw.Text(date, style: const pw.TextStyle(fontSize: 11)),
                    ],
                  ),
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
                _labeled(strings.taxId, formatTaxId(invoice.clientTaxId)),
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
                    // "Sin impuestos" no muestra fila de impuesto.
                    if (invoice.taxType != TaxType.none)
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
