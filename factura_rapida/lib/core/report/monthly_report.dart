import '../../models/invoice.dart';

/// Totales de un cliente dentro del reporte.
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

/// Resumen de facturas emitidas en un mes (función Pro).
///
/// Lógica pura sobre el historial: sin UI ni almacenamiento, para que
/// los tests la ejerciten directamente.
class MonthlyReport {
  const MonthlyReport({
    required this.invoices,
    required this.totalsByCurrency,
    required this.taxByCurrency,
    required this.byClient,
  });

  /// Facturas del mes, de la más reciente a la más antigua.
  final List<Invoice> invoices;

  /// Suma de totales por moneda (USD y DOP no se mezclan).
  final Map<Currency, double> totalsByCurrency;

  /// Impuesto cobrado por moneda (ITBIS u otro).
  final Map<Currency, double> taxByCurrency;

  /// Desglose por cliente: facturas emitidas y total facturado en la
  /// moneda dominante del mes (la de mayor suma).
  final List<ClientTotal> byClient;

  int get count => invoices.length;

  bool get isEmpty => invoices.isEmpty;

  /// Moneda en la que se resume el desglose por cliente.
  Currency get summaryCurrency {
    if (totalsByCurrency.isEmpty) return Currency.usd;
    return totalsByCurrency.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
  }

  /// Construye el resumen de [year]/[month] (1-12) a partir del
  /// historial completo.
  factory MonthlyReport.from(List<Invoice> all, int year, int month) {
    final invoices = all.where((invoice) {
      final date = invoice.createdAt;
      return date.year == year && date.month == month;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final totals = <Currency, double>{};
    final taxes = <Currency, double>{};
    final perClient = <String, _ClientAccumulator>{};

    for (final invoice in invoices) {
      totals[invoice.currency] =
          (totals[invoice.currency] ?? 0) + invoice.total;
      if (invoice.taxType != TaxType.none) {
        taxes[invoice.currency] =
            (taxes[invoice.currency] ?? 0) + invoice.taxAmount;
      }
      // Clientes sin nombre se agrupan bajo un rótulo genérico para
      // no perder facturas del resumen.
      final key = invoice.clientName.trim().isEmpty
          ? '—'
          : invoice.clientName.trim();
      final acc = perClient.putIfAbsent(key, _ClientAccumulator.new);
      acc.count += 1;
      acc.totalByCurrency[invoice.currency] =
          (acc.totalByCurrency[invoice.currency] ?? 0) + invoice.total;
    }

    // El desglose usa la moneda dominante del mes para poder ordenar
    // por importe sin mezclar USD con DOP.
    Currency dominant = Currency.usd;
    var best = -1.0;
    totals.forEach((currency, total) {
      if (total > best) {
        best = total;
        dominant = currency;
      }
    });

    final byClient =
        perClient.entries
            .map(
              (entry) => ClientTotal(
                name: entry.key,
                count: entry.value.count,
                total: entry.value.totalByCurrency[dominant] ?? 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));

    return MonthlyReport(
      invoices: invoices,
      totalsByCurrency: totals,
      taxByCurrency: taxes,
      byClient: byClient,
    );
  }
}

class _ClientAccumulator {
  int count = 0;
  final totalByCurrency = <Currency, double>{};
}
