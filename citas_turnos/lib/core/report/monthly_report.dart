import '../../models/appointment.dart';

/// Total de un cliente dentro del reporte.
class ClientTotal {
  const ClientTotal({
    required this.name,
    required this.count,
    required this.total,
  });

  final String name;
  final int count;
  final double total;
}

/// Resumen de citas de un mes (función Pro).
///
/// Lógica pura sobre la agenda: sin UI ni almacenamiento, para que los
/// tests la ejerciten directamente.
class MonthlyReport {
  const MonthlyReport({
    required this.appointments,
    required this.incomeByCurrency,
    required this.pendingByCurrency,
    required this.completedCount,
    required this.byClient,
  });

  /// Citas del mes, de la más próxima a la más lejana.
  final List<Appointment> appointments;

  /// Ingresos de citas completadas por moneda (USD y DOP no se mezclan).
  final Map<Currency, double> incomeByCurrency;

  /// Lo que valen las pendientes, por moneda (si se completan todas).
  final Map<Currency, double> pendingByCurrency;

  /// Cantidad de citas completadas en el mes.
  final int completedCount;

  /// Desglose por cliente (solo citas completadas): cantidad e ingresos,
  /// ordenado de mayor a menor ingreso.
  final List<ClientTotal> byClient;

  factory MonthlyReport.from(List<Appointment> all, int year, int month) {
    final appointments =
        all
            .where(
              (appointment) =>
                  appointment.start.year == year &&
                  appointment.start.month == month,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));

    final income = <Currency, double>{};
    final pending = <Currency, double>{};
    var completed = 0;
    final byClient = <String, ClientTotal>{};

    for (final appointment in appointments) {
      if (appointment.status == AppointmentStatus.done) {
        completed++;
        income[appointment.currency] =
            (income[appointment.currency] ?? 0) + appointment.price;
        final name = appointment.clientName.trim();
        if (name.isNotEmpty) {
          final current = byClient[name];
          byClient[name] = ClientTotal(
            name: name,
            count: (current?.count ?? 0) + 1,
            total: (current?.total ?? 0) + appointment.price,
          );
        }
      } else if (appointment.status == AppointmentStatus.pending) {
        pending[appointment.currency] =
            (pending[appointment.currency] ?? 0) + appointment.price;
      }
    }

    final clients = byClient.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return MonthlyReport(
      appointments: appointments,
      incomeByCurrency: income,
      pendingByCurrency: pending,
      completedCount: completed,
      byClient: clients,
    );
  }

  /// ¿El mes elegido tiene algo que mostrar?
  bool get isEmpty => appointments.isEmpty;

  /// Moneda con la que se muestran los totales por cliente: la que más
  /// ingresos concentró (DOP por defecto si no hay ingresos).
  Currency get summaryCurrency {
    var best = Currency.dop;
    var bestTotal = -1.0;
    for (final entry in incomeByCurrency.entries) {
      if (entry.value > bestTotal) {
        best = entry.key;
        bestTotal = entry.value;
      }
    }
    return best;
  }
}
