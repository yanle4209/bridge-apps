import 'package:intl/intl.dart';

import '../../models/invoice.dart';

/// Exporta facturas a CSV para el contador (Excel / Google Sheets).
///
/// Lógica pura: separa coma, comillas dobles escapadas y salto de
/// línea entre comillas, que es lo que exige RFC 4180 para que el
/// archivo abra bien en cualquier hoja de cálculo.
class ReportCsv {
  ReportCsv._();

  static const separator = ',';

  /// Cabecera fija del archivo.
  static List<String> header({required bool isEs}) => isEs
      ? const [
          'Folio',
          'NCF',
          'Fecha',
          'Cliente',
          'RNC/Cédula',
          'Moneda',
          'Subtotal',
          'Impuesto',
          'Total',
        ]
      : const [
          'Number',
          'Receipt',
          'Date',
          'Client',
          'Tax ID',
          'Currency',
          'Subtotal',
          'Tax',
          'Total',
        ];

  /// Filas de [invoices], de la más reciente a la más antigua.
  static List<List<String>> rows(List<Invoice> invoices, {required bool isEs}) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    final sorted = invoices.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted
        .map(
          (invoice) => [
            invoice.number,
            invoice.ncf,
            dateFmt.format(invoice.createdAt),
            invoice.clientName,
            invoice.clientTaxId,
            invoice.currency.code,
            invoice.subtotal.toStringAsFixed(2),
            invoice.taxAmount.toStringAsFixed(2),
            invoice.total.toStringAsFixed(2),
          ],
        )
        .toList();
  }

  /// CSV completo listo para escribir en un archivo. El BOM inicial
  /// hace que Excel reconozca acentos sin configuración.
  static String build(List<Invoice> invoices, {required bool isEs}) {
    final buffer = StringBuffer()..write('\uFEFF');
    buffer.writeln(header(isEs: isEs).map(_cell).join(separator));
    for (final row in rows(invoices, isEs: isEs)) {
      buffer.writeln(row.map(_cell).join(separator));
    }
    return buffer.toString();
  }

  /// Una celda: entre comillas si contiene separador, comillas o salto.
  static String _cell(String value) {
    final needsQuotes =
        value.contains(separator) ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
