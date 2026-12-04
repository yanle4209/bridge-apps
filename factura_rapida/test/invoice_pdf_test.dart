import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:factura_rapida/core/pdf/invoice_pdf.dart';
import 'package:factura_rapida/l10n/app_strings.dart';
import 'package:factura_rapida/models/invoice.dart';

Invoice _sampleInvoice() => Invoice(
  issuerName: 'Mi Empresa SRL',
  issuerTaxId: '131-45678-9',
  issuerPhone: '809-555-0100',
  clientName: 'Ana Pérez',
  clientTaxId: '001-1234567-8',
  taxType: TaxType.itbis,
  taxRate: 18,
  currency: Currency.dop,
  notes: 'Pago a 30 días',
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

  test('genera un PDF válido en español', () async {
    final doc = await InvoicePdf.build(
      _sampleInvoice(),
      const AppStrings(Locale('es')),
    );
    final bytes = await doc.save();

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('genera un PDF válido en inglés', () async {
    final doc = await InvoicePdf.build(
      _sampleInvoice(),
      const AppStrings(Locale('en')),
    );
    final bytes = await doc.save();

    expect(bytes.length, greaterThan(1000));
  });

  test('funciona con una factura vacía', () async {
    final doc = await InvoicePdf.build(
      Invoice(),
      const AppStrings(Locale('es')),
    );
    final bytes = await doc.save();

    expect(bytes.length, greaterThan(1000));
  });
}
