import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/report/monthly_report.dart';
import 'package:factura_rapida/models/invoice.dart';

Invoice _invoice({
  required String client,
  required Currency currency,
  required double price,
  required DateTime date,
  TaxType taxType = TaxType.none,
  double taxRate = 0,
}) => Invoice(
  clientName: client,
  currency: currency,
  taxType: taxType,
  taxRate: taxRate,
  createdAt: date,
  items: [InvoiceItem(description: 'Servicio', quantity: 1, unitPrice: price)],
);

void main() {
  final june = DateTime(2026, 6, 10);
  final july = DateTime(2026, 7, 2);

  test('solo incluye facturas del mes elegido', () {
    final all = [
      _invoice(client: 'Ana', currency: Currency.usd, price: 100, date: june),
      _invoice(client: 'Luis', currency: Currency.usd, price: 50, date: july),
      _invoice(client: 'Ana', currency: Currency.usd, price: 25, date: june),
    ];
    final report = MonthlyReport.from(all, 2026, 6);

    expect(report.count, 2);
    expect(report.totalsByCurrency[Currency.usd], 125);
  });

  test('no mezcla USD con DOP en los totales', () {
    final all = [
      _invoice(client: 'Ana', currency: Currency.usd, price: 100, date: june),
      _invoice(client: 'Ana', currency: Currency.dop, price: 5000, date: june),
    ];
    final report = MonthlyReport.from(all, 2026, 6);

    expect(report.totalsByCurrency[Currency.usd], 100);
    expect(report.totalsByCurrency[Currency.dop], 5000);
    // La moneda dominante del mes es la de mayor suma.
    expect(report.summaryCurrency, Currency.dop);
  });

  test('suma el impuesto cobrado y lo omite en facturas sin impuestos', () {
    final all = [
      _invoice(
        client: 'Ana',
        currency: Currency.usd,
        price: 100,
        date: june,
        taxType: TaxType.itbis,
        taxRate: 18,
      ),
      _invoice(client: 'Luis', currency: Currency.usd, price: 40, date: june),
    ];
    final report = MonthlyReport.from(all, 2026, 6);

    expect(report.taxByCurrency[Currency.usd], 18);
  });

  test('agrupa por cliente y ordena de mayor a menor', () {
    final all = [
      _invoice(client: 'Ana', currency: Currency.usd, price: 100, date: june),
      _invoice(client: 'Ana', currency: Currency.usd, price: 50, date: june),
      _invoice(client: 'Luis', currency: Currency.usd, price: 300, date: june),
      _invoice(client: 'Ana', currency: Currency.usd, price: 20, date: june),
    ];
    final report = MonthlyReport.from(all, 2026, 6);

    expect(report.byClient.map((c) => c.name), ['Luis', 'Ana']);
    expect(report.byClient.first.total, 300);
    expect(report.byClient.last.count, 3);
  });

  test('una factura sin cliente queda agrupada sin perderse', () {
    final all = [
      _invoice(client: '', currency: Currency.usd, price: 10, date: june),
    ];
    final report = MonthlyReport.from(all, 2026, 6);

    expect(report.byClient.single.count, 1);
  });

  test('el mes sin facturas sale vacío', () {
    final report = MonthlyReport.from([], 2026, 8);
    expect(report.isEmpty, isTrue);
    expect(report.byClient, isEmpty);
  });
}
