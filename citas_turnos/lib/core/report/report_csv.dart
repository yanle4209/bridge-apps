import 'package:intl/intl.dart';

import '../../models/appointment.dart';

/// Exporta citas a CSV para el contador o para tu propio registro
/// (Excel / Google Sheets).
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
          'Fecha',
          'Hora',
          'Cliente',
          'Teléfono',
          'Servicio',
          'Duración (min)',
          'Estado',
          'Moneda',
          'Precio',
        ]
      : const [
          'Date',
          'Time',
          'Client',
          'Phone',
          'Service',
          'Duration (min)',
          'Status',
          'Currency',
          'Price',
        ];

  /// Filas de [appointments], de la más reciente a la más antigua.
  static List<List<String>> rows(
    List<Appointment> appointments, {
    required bool isEs,
  }) {
    final sorted = [...appointments]
      ..sort((a, b) => b.start.compareTo(a.start));
    final dateFormat = DateFormat('yyyy-MM-dd');
    final timeFormat = DateFormat('HH:mm');
    return [
      for (final appointment in sorted)
        [
          dateFormat.format(appointment.start),
          timeFormat.format(appointment.start),
          appointment.clientName,
          appointment.clientPhone,
          appointment.service,
          appointment.durationMinutes.toString(),
          appointment.status.label(isEs),
          appointment.currency.code,
          appointment.price.toStringAsFixed(2),
        ],
    ];
  }

  /// Archivo CSV completo con BOM UTF-8: sin el BOM, Excel en Windows
  /// interpreta mal los acentos.
  static String build(List<Appointment> appointments, {required bool isEs}) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(_join(header(isEs: isEs)));
    for (final row in rows(appointments, isEs: isEs)) {
      buffer.writeln(_join(row));
    }
    return buffer.toString();
  }

  static String _join(List<String> fields) =>
      fields.map(_escape).join(separator);

  static String _escape(String field) {
    final needsQuotes =
        field.contains(separator) ||
        field.contains('"') ||
        field.contains('\n') ||
        field.contains('\r');
    if (!needsQuotes) return field;
    return '"${field.replaceAll('"', '""')}"';
  }
}
