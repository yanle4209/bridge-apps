import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/report/report_csv.dart';
import 'package:factura_rapida/models/invoice.dart';

Invoice _invoice({
  String number = '',
  String ncf = '',
  String client = 'Ana Pérez',
  String taxId = '',
  DateTime? date,
  double total = 100,
}) {
  final invoice = Invoice(
    id: 'id-$number-$ncf-$client',
    clientName: client,
    clientTaxId: taxId,
    currency: Currency.usd,
    taxType: TaxType.none,
    createdAt: date ?? DateTime(2026, 12, 4),
    items: [
      InvoiceItem(description: 'Producto', quantity: 1, unitPrice: total),
    ],
  );
  invoice.number = number;
  invoice.ncf = ncf;
  return invoice;
}

void main() {
  test('la cabecera coincide con las columnas', () {
    final header = ReportCsv.header(isEs: true);
    expect(header, hasLength(9));
    expect(header.first, 'Folio');
    expect(
      ReportCsv.header(isEs: true).length,
      ReportCsv.rows([_invoice()], isEs: true).first.length,
    );
  });

  test('empieza con BOM para que Excel lea los acentos', () {
    final csv = ReportCsv.build([_invoice()], isEs: true);
    expect(csv, startsWith('\uFEFF'));
    expect(csv, contains('Ana Pérez'));
    expect(csv, contains('2026-12-04'));
  });

  test('ordena las facturas de la más reciente a la más antigua', () {
    final csv = ReportCsv.build([
      _invoice(client: 'Vieja', date: DateTime(2026, 1, 1)),
      _invoice(client: 'Nueva', date: DateTime(2026, 12, 1)),
    ], isEs: true);
    expect(csv.indexOf('Nueva'), lessThan(csv.indexOf('Vieja')));
  });

  test('escapa comas y comillas dentro de una celda', () {
    final csv = ReportCsv.build([
      _invoice(client: 'Pérez, "El Niño"'),
    ], isEs: true);
    expect(csv, contains('"Pérez, ""El Niño"""'));
  });

  test('las fechas salen en formato ISO para el contador', () {
    final csv = ReportCsv.build([
      _invoice(date: DateTime(2026, 3, 5)),
    ], isEs: true);
    expect(csv, contains('2026-03-05'));
  });

  test('un historial vacío solo lleva la cabecera', () {
    final csv = ReportCsv.build([], isEs: true);
    expect(csv.trim().split('\n'), hasLength(1));
  });
}
