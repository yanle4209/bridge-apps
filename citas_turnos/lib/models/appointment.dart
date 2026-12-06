import 'dart:math';

enum Currency { usd, dop }

extension CurrencyX on Currency {
  String get code => this == Currency.usd ? 'USD' : 'DOP';
  String get symbol => this == Currency.usd ? '\$' : 'RD\$';
}

/// Identificador único de cita: se conserva al editar para reemplazar
/// la entrada en lugar de duplicarla.
String newAppointmentId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';

/// Estado de una cita en la agenda.
enum AppointmentStatus {
  /// Reservada, aún no ocurrió.
  pending,

  /// El cliente asistió y el servicio se entregó.
  done,

  /// El cliente o el negocio cancelaron.
  cancelled,

  /// Reservada pero el cliente no llegó.
  noShow,
}

extension AppointmentStatusX on AppointmentStatus {
  String label(bool isEs) => switch (this) {
    AppointmentStatus.pending => isEs ? 'Pendiente' : 'Pending',
    AppointmentStatus.done => isEs ? 'Completada' : 'Completed',
    AppointmentStatus.cancelled => isEs ? 'Cancelada' : 'Cancelled',
    AppointmentStatus.noShow => isEs ? 'No presentado' : 'No-show',
  };
}

/// Hora por defecto de una cita nueva: la hora actual redondeada hacia
/// arriba al siguiente múltiplo de 30 minutos, para no teclear la hora.
DateTime defaultStart() {
  final now = DateTime.now();
  final minute = now.minute;
  final rounded = minute % 30 == 0 ? minute : minute + (30 - minute % 30);
  return DateTime(now.year, now.month, now.day, now.hour, rounded);
}

/// Cita de la agenda: cuándo ocurre, quién viene, qué servicio se
/// presta y cuánto cuesta. Todo vive en el dispositivo.
class Appointment {
  Appointment({
    String? id,
    this.clientName = '',
    this.clientPhone = '',
    this.service = '',
    this.price = 0,
    this.currency = Currency.dop,
    this.notes = '',
    this.status = AppointmentStatus.pending,
    this.durationMinutes = 30,
    this.clientId = '',
    DateTime? start,
    DateTime? createdAt,
  }) : id = id ?? newAppointmentId(),
       start = start ?? defaultStart(),
       createdAt = createdAt ?? DateTime.now();

  /// Id estable de la cita (ver [newAppointmentId]).
  final String id;

  String clientName;

  /// Teléfono del cliente, para el recordatorio por WhatsApp (Pro).
  String clientPhone;

  /// Servicio: corte, color, sesión de diseño...
  String service;
  double price;
  Currency currency;
  String notes;
  AppointmentStatus status;

  /// Duración en minutos, para mostrar el hueco que ocupa.
  int durationMinutes;

  /// Cliente guardado del directorio desde el que se creó (vacío si se
  /// escribió a mano); sirve para rellenar datos al elegirlo otra vez.
  String clientId;

  /// Inicio de la cita (fecha y hora).
  DateTime start;
  DateTime createdAt;

  DateTime get end => start.add(Duration(minutes: durationMinutes));

  Map<String, dynamic> toJson() => {
    'id': id,
    'clientName': clientName,
    'clientPhone': clientPhone,
    'service': service,
    'price': price,
    'currency': currency.name,
    'notes': notes,
    'status': status.name,
    'durationMinutes': durationMinutes,
    'clientId': clientId,
    'start': start.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'] as String? ?? newAppointmentId(),
    clientName: json['clientName'] as String? ?? '',
    clientPhone: json['clientPhone'] as String? ?? '',
    service: json['service'] as String? ?? '',
    price: (json['price'] as num?)?.toDouble() ?? 0,
    currency: Currency.values.firstWhere(
      (c) => c.name == json['currency'],
      orElse: () => Currency.dop,
    ),
    notes: json['notes'] as String? ?? '',
    status: AppointmentStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => AppointmentStatus.pending,
    ),
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
    clientId: json['clientId'] as String? ?? '',
    start: DateTime.tryParse(json['start'] as String? ?? ''),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
  );
}
