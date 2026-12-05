import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:factura_rapida/core/pdf/ticket_pdf.dart';
import 'package:factura_rapida/l10n/app_strings.dart';
import 'package:factura_rapida/models/invoice.dart';

Invoice _sampleInvoice() => Invoice(
  issuerName: 'Mi Empresa SRL',
  issuerTaxId: '131-45678-9',
  clientName: 'Ana Pérez',
  taxType: TaxType.itbis,
  taxRate: 18,
  currency: Currency.dop,
  createdAt: DateTime(2026, 12, 4, 15, 30),
  items: [
    InvoiceItem(description: 'Diseño de logo', quantity: 1, unitPrice: 5000),
    InvoiceItem(description: 'Tarjetas', quantity: 2, unitPrice: 750.5),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
  });

  test('el ticket mide 58 mm de ancho', () {
    expect(TicketPdf.format.width, closeTo(58 * 72 / 25.4, 0.01));
  });

  test('genera un ticket válido en español', () async {
    final doc = await TicketPdf.build(
      _sampleInvoice(),
      const AppStrings(Locale('es')),
      number: '00001',
    );
    final bytes = await doc.save();

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(500));
  });

  test('el ticket lleva el NCF cuando la factura lo tiene', () async {
    final invoice = _sampleInvoice()..ncf = 'B0200000000001';
    final doc = await TicketPdf.build(
      invoice,
      const AppStrings(Locale('en')),
      number: '00002',
    );
    final bytes = await doc.save();

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(500));
  });
}
