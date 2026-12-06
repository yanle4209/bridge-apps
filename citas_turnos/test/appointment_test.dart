import 'package:flutter_test/flutter_test.dart';

import 'package:citas_turnos/models/appointment.dart';

void main() {
  test('el id es único entre citas', () {
    final ids = {for (var i = 0; i < 50; i++) newAppointmentId()};
    expect(ids.length, 50);
  });

  test('la hora por defecto cae en múltiplo de 30 minutos', () {
    expect(defaultStart().minute % 30, 0);
  });

  test('la cita termina sumando su duración', () {
    final appointment = Appointment(
      start: DateTime(2026, 12, 5, 15, 0),
      durationMinutes: 45,
    );
    expect(appointment.end, DateTime(2026, 12, 5, 15, 45));
  });

  test('sobrevive el viaje de ida y vuelta por JSON', () {
    final appointment = Appointment(
      clientName: 'Ana Pérez',
      clientPhone: '809-555-0100',
      service: 'Corte',
      price: 350,
      currency: Currency.usd,
      notes: 'Llega 10 minutos antes',
      status: AppointmentStatus.done,
      durationMinutes: 45,
      clientId: 'client-1',
      start: DateTime(2026, 12, 5, 9, 30),
    );

    final back = Appointment.fromJson(appointment.toJson());
    expect(back.id, appointment.id);
    expect(back.clientName, 'Ana Pérez');
    expect(back.clientPhone, '809-555-0100');
    expect(back.service, 'Corte');
    expect(back.price, 350);
    expect(back.currency, Currency.usd);
    expect(back.notes, 'Llega 10 minutos antes');
    expect(back.status, AppointmentStatus.done);
    expect(back.durationMinutes, 45);
    expect(back.clientId, 'client-1');
    expect(back.start, appointment.start);
  });

  test('un JSON con campos desconocidos o ausentes no rompe', () {
    final appointment = Appointment.fromJson({'clientName': 'Solo nombre'});
    expect(appointment.clientName, 'Solo nombre');
    expect(appointment.status, AppointmentStatus.pending);
    expect(appointment.currency, Currency.dop);
    expect(appointment.durationMinutes, 30);
  });

  test('las etiquetas de estado cambian de idioma', () {
    expect(AppointmentStatus.pending.label(true), 'Pendiente');
    expect(AppointmentStatus.pending.label(false), 'Pending');
    expect(AppointmentStatus.noShow.label(true), 'No presentado');
    expect(AppointmentStatus.noShow.label(false), 'No-show');
  });
}
