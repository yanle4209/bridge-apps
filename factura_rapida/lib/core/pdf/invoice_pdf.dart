import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';
import '../format/contact.dart';
import '../format/money.dart';
import '../storage/config_store.dart';
import '../theme/app_palette.dart';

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
  /// emitir, o `null` en la versión gratis. [paymentLink] (Pro) es el
  /// enlace de cobro que se muestra como QR al pie. [template] elige
  /// el diseño: clásica, moderna o compacta. [documentType] añade un
  /// rótulo en negrita (p. ej. "Nota de crédito") bajo la cabecera.
  static Future<pw.Document> build(
    Invoice invoice,
    AppStrings strings, {
    Uint8List? logo,
    String? number,
    String paymentLink = '',
    PdfTemplate template = PdfTemplate.classic,
    String? documentType,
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
    // Glifo de marca (XI): encabeza el documento cuando el negocio
    // no ha subido su propio logo.
    final brand = (await rootBundle.load(
      'assets/brand_glyph.png',
    )).buffer.asUint8List();
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final isEs = strings.isEs;
    final money = Money(invoice.currency, isEs: isEs);
    final date = DateFormat.yMMMd(isEs ? 'es' : 'en').format(invoice.createdAt);
    final taxLabel = invoice.taxType.label(isEs);
    final link = paymentLink.trim();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: switch (template) {
          // La compacta aprovecha el papel: márgenes estrechos.
          PdfTemplate.minimal => const pw.EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 28,
          ),
          _ => const pw.EdgeInsets.all(48),
        },
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // La moderna abre con una banda de color con el total.
              if (template == PdfTemplate.modern) ...[
                _modernHeader(
                  invoice,
                  strings,
                  money,
                  number,
                  date,
                  logo,
                  brand,
                ),
                pw.SizedBox(height: 16),
              ] else ...[
                _classicHeader(invoice, strings, logo, number, date, brand),
                pw.SizedBox(height: 8),
                pw.Divider(),
                pw.SizedBox(height: 8),
              ],
              pw.Text(
                '${strings.client}: ${invoice.clientName}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              // Nota de crédito: rótulo visible para que nadie la
              // confunda con la factura original.
              if (documentType != null)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Text(
                    documentType,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(AppPalette.error.toARGB32()),
                    ),
                  ),
                ),
              if (invoice.clientTaxId.isNotEmpty)
                _labeled(strings.taxId, formatTaxId(invoice.clientTaxId)),
              // NCF (DGII): se imprime junto al cliente, como exige
              // el comprobante fiscal.
              if (invoice.ncf.isNotEmpty)
                _labeled(strings.ncfLabel, invoice.ncf),
              pw.SizedBox(height: 12),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(AppPalette.ink.toARGB32()),
                ),
                headerDecoration: pw.BoxDecoration(
                  // Filete cálido de la paleta BuscandoAndo.
                  color: PdfColor.fromInt(AppPalette.hairline.toARGB32()),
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
                    if (template == PdfTemplate.modern)
                      // Destacado en banda amarilla: el total es lo que se
                      // lee (tinta oscura sobre el amarillo de marca).
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        color: PdfColor.fromInt(AppPalette.primary.toARGB32()),
                        child: pw.Text(
                          '${strings.total}: ${money.format(invoice.total)}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColor.fromInt(AppPalette.ink.toARGB32()),
                          ),
                        ),
                      )
                    else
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
              // QR de pago (Pro): el cliente escanea y paga.
              if (link.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                _paymentQr(link, strings),
              ],
              // Pie de página: folio y NCF en la compacta van aquí.
              if (template == PdfTemplate.minimal &&
                  (number != null || invoice.ncf.isNotEmpty)) ...[
                pw.SizedBox(height: 12),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    if (number != null)
                      pw.Text(
                        '${strings.invoiceNumberLabel} $number',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      )
                    else
                      pw.SizedBox(),
                    if (invoice.ncf.isNotEmpty)
                      pw.Text(
                        '${strings.ncfLabel}: ${invoice.ncf}',
                        style: const pw.TextStyle(fontSize: 10),
                      )
                    else
                      pw.SizedBox(),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
    return doc;
  }

  /// Cabecera de las plantillas clásica y compacta: emisor a la
  /// izquierda, folio y fecha a la derecha (la actual).
  static pw.Widget _classicHeader(
    Invoice invoice,
    AppStrings strings,
    Uint8List? logo,
    String? number,
    String date,
    Uint8List brand,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Sin logo propio, el glifo de marca (XI) encabeza el
              // documento.
              if (logo == null)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Image(
                    pw.MemoryImage(brand),
                    height: 40,
                    fit: pw.BoxFit.contain,
                    alignment: pw.Alignment.centerLeft,
                  ),
                ),
              if (logo != null)
                // El logo propio encabeza el documento; debajo
                // siguen los datos del emisor de siempre.
                pw.Column(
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
                      _labeled(strings.taxId, formatTaxId(invoice.issuerTaxId)),
                    if (invoice.issuerPhone.isNotEmpty)
                      _labeled(strings.phone, formatPhone(invoice.issuerPhone)),
                  ],
                )
              else if (_hasIssuer(invoice))
                pw.Column(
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
                      _labeled(strings.taxId, formatTaxId(invoice.issuerTaxId)),
                    if (invoice.issuerPhone.isNotEmpty)
                      _labeled(strings.phone, formatPhone(invoice.issuerPhone)),
                  ],
                )
              else
                pw.Text(
                  strings.appTitle,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
            ],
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
    );
  }

  /// Cabecera de la plantilla moderna: banda oscura con el nombre del
  /// negocio y, a la derecha, el total destacado.
  static pw.Widget _modernHeader(
    Invoice invoice,
    AppStrings strings,
    Money money,
    String? number,
    String date,
    Uint8List? logo,
    Uint8List brand,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      // Banda de pie en marrón de marca con texto blanco (10,3:1).
      color: PdfColor.fromInt(AppPalette.primaryDeep.toARGB32()),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Image(
                      pw.MemoryImage(logo),
                      height: 32,
                      fit: pw.BoxFit.contain,
                      alignment: pw.Alignment.centerLeft,
                    ),
                  )
                else
                  // Sin logo propio: el glifo XI sobre un sello amarillo,
                  // visible sobre la banda marrón.
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Container(
                      color: PdfColor.fromInt(AppPalette.primary.toARGB32()),
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: pw.Image(
                        pw.MemoryImage(brand),
                        height: 22,
                        fit: pw.BoxFit.contain,
                      ),
                    ),
                  ),
                pw.Text(
                  invoice.issuerName.isNotEmpty
                      ? invoice.issuerName
                      : strings.appTitle,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                if (invoice.issuerTaxId.isNotEmpty)
                  pw.Text(
                    '${strings.taxId}: ${formatTaxId(invoice.issuerTaxId)}',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.white,
                    ),
                  ),
                if (invoice.issuerPhone.isNotEmpty)
                  pw.Text(
                    '${strings.phone}: ${formatPhone(invoice.issuerPhone)}',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.white,
                    ),
                  ),
              ],
            ),
          ),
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
                      color: PdfColors.white,
                    ),
                  ),
                ),
              pw.Text(
                date,
                style: const pw.TextStyle(fontSize: 11, color: PdfColors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// QR del enlace de cobro con su pie de texto.
  static pw.Widget _paymentQr(String link, AppStrings strings) {
    return pw.Row(
      children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: link,
          width: 72,
          height: 72,
          drawText: false,
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                strings.paymentQrCaption,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(link, style: const pw.TextStyle(fontSize: 9)),
            ],
          ),
        ),
      ],
    );
  }
}
