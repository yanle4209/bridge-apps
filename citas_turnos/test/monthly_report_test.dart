import 'package:flutter_test/flutter_test.dart';

import 'package:citas_turnos/core/report/monthly_report.dart';
import 'package:citas_turnos/models/appointment.dart';

Appointment _appointment({
  required String client,
  required double price,
  required AppointmentStatus status,
  required DateTime start,
  Currency currency = Currency.dop,
}) {
  return Appointment(
    clientName: client,
    price: price,
    status: status,
    start: start,
    currency: currency,
  );
}

void main() {
  test('un mes vacío sale marcado como tal', () {
    final report = MonthlyReport.from([], 2026, 12);
    expect(report.isEmpty, isTrue);
    expect(report.appointments, isEmpty);
  });

  test('solo las citas completadas suman ingresos', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Ana',
          price: 100,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 5),
        ),
        _appointment(
          client: 'Luis',
          price: 50,
          status: AppointmentStatus.pending,
          start: DateTime(2026, 12, 6),
        ),
        _appointment(
          client: 'Eva',
          price: 70,
          status: AppointmentStatus.cancelled,
          start: DateTime(2026, 12, 7),
        ),
      ],
      2026,
      12,
    );

    expect(report.completedCount, 1);
    expect(report.incomeByCurrency[Currency.dop], 100);
    expect(report.pendingByCurrency[Currency.dop], 50);
  });

  test('las citas de otros meses no entran', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Ana',
          price: 100,
          status: AppointmentStatus.done,
          start: DateTime(2026, 11, 30),
        ),
        _appointment(
          client: 'Ana',
          price: 200,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 1),
        ),
      ],
      2026,
      12,
    );

    expect(report.appointments, hasLength(1));
    expect(report.incomeByCurrency[Currency.dop], 200);
  });

  test('USD y DOP no se mezclan', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Ana',
          price: 100,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 5),
          currency: Currency.usd,
        ),
        _appointment(
          client: 'Luis',
          price: 200,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 6),
          currency: Currency.dop,
        ),
      ],
      2026,
      12,
    );

    expect(report.incomeByCurrency[Currency.usd], 100);
    expect(report.incomeByCurrency[Currency.dop], 200);
  });

  test('el desglose por cliente suma cantidad e ingresos', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Ana',
          price: 100,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 5),
        ),
        _appointment(
          client: 'Ana',
          price: 150,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 6),
        ),
        _appointment(
          client: 'Luis',
          price: 400,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 7),
        ),
        // Las pendientes no cuentan como ingreso del cliente.
        _appointment(
          client: 'Luis',
          price: 999,
          status: AppointmentStatus.pending,
          start: DateTime(2026, 12, 8),
        ),
      ],
      2026,
      12,
    );

    expect(report.byClient.map((c) => c.name), ['Luis', 'Ana']);
    expect(report.byClient.first.total, 400);
    expect(report.byClient.last.count, 2);
    expect(report.byClient.last.total, 250);
  });

  test('la moneda resumida es la que más ingresos concentró', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Ana',
          price: 100,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 5),
          currency: Currency.usd,
        ),
        _appointment(
          client: 'Luis',
          price: 5000,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 6),
          currency: Currency.dop,
        ),
      ],
      2026,
      12,
    );

    expect(report.summaryCurrency, Currency.dop);
  });

  test('las citas del mes salen ordenadas por fecha', () {
    final report = MonthlyReport.from(
      [
        _appointment(
          client: 'Tarde',
          price: 1,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 20),
        ),
        _appointment(
          client: 'Temprano',
          price: 1,
          status: AppointmentStatus.done,
          start: DateTime(2026, 12, 2),
        ),
      ],
      2026,
      12,
    );

    expect(report.appointments.map((a) => a.clientName), ['Temprano', 'Tarde']);
  });
}
