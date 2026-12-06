import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/appointment.dart';
import '../format/contact.dart';
import '../format/money.dart';
import '../theme/app_palette.dart';

/// PDF de confirmación de cita (función Pro): la comparte el negocio
/// con el cliente para que quede por escrito día, hora, servicio y
/// precio, con la marca del negocio arriba.
class ConfirmationPdf {
  ConfirmationPdf._();

  /// Construye el PDF de [appointment].
  ///
  /// [logo] son los bytes del logo propio del negocio; cuando existe
  /// encabeza el documento. [businessName] y [businessPhone] son los
  /// datos del negocio de Ajustes.
  static Future<pw.Document> build(
    Appointment appointment,
    AppStrings strings, {
    Uint8List? logo,
    String businessName = '',
    String businessPhone = '',
  }) async {
    final doc = pw.Document();
    // Las fuentes por defecto del paquete pdf no soportan Unicode: sin
    // embeber una TTF los acentos salen corruptos en el PDF.
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    // Glifo de marca (XB): encabeza la confirmación cuando el negocio
    // no ha subido su propio logo.
    final brand = (await rootBundle.load('assets/brand_glyph.png')).buffer
        .asUint8List();
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    final isEs = strings.isEs;
    final money = Money(appointment.currency, isEs: isEs);
    final locale = isEs ? 'es' : 'en';
    final dayFull = DateFormat.yMMMMEEEEd(locale).format(appointment.start);
    String two(int v) => v.toString().padLeft(2, '0');
    final time =
        '${two(appointment.start.hour)}:${two(appointment.start.minute)}–'
        '${two(appointment.end.hour)}:${two(appointment.end.minute)}';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(48),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabecera: logo o nombre del negocio, y la fecha de
              // emisión del documento a la derecha.
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: logo != null
                        ? pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Image(
                                pw.MemoryImage(logo),
                                height: 44,
                                fit: pw.BoxFit.contain,
                                alignment: pw.Alignment.centerLeft,
                              ),
                              if (businessName.isNotEmpty)
                                pw.Padding(
                                  padding: const pw.EdgeInsets.only(top: 6),
                                  child: pw.Text(
                                    businessName,
                                    style: pw.TextStyle(
                                      fontSize: 14,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              // Sin logo propio, el glifo de marca (XB)
                              // encabeza el documento.
                              pw.Image(
                                pw.MemoryImage(brand),
                                height: 44,
                                fit: pw.BoxFit.contain,
                                alignment: pw.Alignment.centerLeft,
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.only(top: 6),
                                child: pw.Text(
                                  businessName.isEmpty
                                      ? strings.appTitle
                                      : businessName,
                                  style: pw.TextStyle(
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  pw.Text(
                    DateFormat.yMMMd(locale).format(DateTime.now()),
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              // Título del documento en el dorado de marca (4,9:1).
              pw.Text(
                strings.confirmationPdfTitle,
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(AppPalette.goldInk.toARGB32()),
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                appointment.clientName,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (appointment.clientPhone.isNotEmpty)
                pw.Text(
                  '${strings.phone}: ${formatPhone(appointment.clientPhone)}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              pw.SizedBox(height: 16),
              // Datos de la cita en pares etiqueta/valor.
              _labeled(strings.date, dayFull),
              _labeled(strings.startTime, time),
              _labeled(strings.service, appointment.service),
              _labeled(
                strings.duration,
                strings.minutes(appointment.durationMinutes),
              ),
              _labeled(strings.status, appointment.status.label(isEs)),
              if (appointment.price > 0)
                _labeled(strings.price, money.format(appointment.price)),
              if (businessPhone.isNotEmpty)
                _labeled(strings.businessPhone, formatPhone(businessPhone)),
              if (appointment.notes.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text(
                  '${strings.notes}:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(appointment.notes),
              ],
              pw.Spacer(),
              pw.Divider(),
              pw.SizedBox(height: 4),
              pw.Text(
                isEs
                    ? 'Confirmación generada con XpressBook'
                    : 'Confirmation generated with XpressBook',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromInt(AppPalette.inkMute.toARGB32()),
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc;
  }

  /// Línea "etiqueta: valor" con la etiqueta en negrita.
  static pw.Widget _labeled(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$label: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
            ),
            pw.TextSpan(text: value, style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
