import 'package:flutter_test/flutter_test.dart';

import 'package:citas_turnos/core/report/report_csv.dart';
import 'package:citas_turnos/models/appointment.dart';

Appointment _appointment({
  String client = 'Ana Pérez',
  String phone = '',
  String service = 'Corte',
  DateTime? start,
  double price = 100,
  AppointmentStatus status = AppointmentStatus.done,
}) {
  return Appointment(
    clientName: client,
    clientPhone: phone,
    service: service,
    start: start ?? DateTime(2026, 12, 4, 10, 30),
    price: price,
    status: status,
  );
}

void main() {
  test('la cabecera coincide con las columnas', () {
    final header = ReportCsv.header(isEs: true);
    expect(header, hasLength(9));
    expect(header.first, 'Fecha');
    expect(
      header.length,
      ReportCsv.rows([_appointment()], isEs: true).first.length,
    );
  });

  test('empieza con BOM para que Excel lea los acentos', () {
    final csv = ReportCsv.build([_appointment()], isEs: true);
    expect(csv, startsWith('\uFEFF'));
    expect(csv, contains('Ana Pérez'));
    expect(csv, contains('2026-12-04'));
    expect(csv, contains('10:30'));
  });

  test('ordena las citas de la más reciente a la más antigua', () {
    final csv = ReportCsv.build([
      _appointment(client: 'Vieja', start: DateTime(2026, 1, 1)),
      _appointment(client: 'Nueva', start: DateTime(2026, 12, 1)),
    ], isEs: true);
    expect(csv.indexOf('Nueva'), lessThan(csv.indexOf('Vieja')));
  });

  test('escapa comas y comillas dentro de una celda', () {
    final csv = ReportCsv.build([
      _appointment(client: 'Pérez, "El Niño"'),
    ], isEs: true);
    expect(csv, contains('"Pérez, ""El Niño"""'));
  });

  test('el estado sale etiquetado en el idioma elegido', () {
    final csvEs = ReportCsv.build([_appointment()], isEs: true);
    final csvEn = ReportCsv.build([_appointment()], isEs: false);
    expect(csvEs, contains('Completada'));
    expect(csvEn, contains('Completed'));
  });

  test('una agenda vacía solo lleva la cabecera', () {
    final csv = ReportCsv.build([], isEs: true);
    final lines = csv.split('\n').where((line) => line.isNotEmpty).toList();
    // BOM + cabecera.
    expect(lines, hasLength(1));
  });
}
