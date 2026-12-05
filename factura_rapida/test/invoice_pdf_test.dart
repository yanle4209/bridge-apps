import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:factura_rapida/core/pdf/invoice_pdf.dart';
import 'package:factura_rapida/core/storage/config_store.dart';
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

  test('genera un PDF válido con QR de pago', () async {
    final doc = await InvoicePdf.build(
      _sampleInvoice(),
      const AppStrings(Locale('es')),
      paymentLink: 'https://buy.stripe.com/test123',
    );
    final bytes = await doc.save();

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    // El QR añade dibujo: el archivo crece frente al mismo PDF sin él.
    final plain = await (await InvoicePdf.build(
      _sampleInvoice(),
      const AppStrings(Locale('es')),
    )).save();
    expect(bytes.length, greaterThan(plain.length));
  });

  test('las tres plantillas generan un PDF válido', () async {
    for (final template in PdfTemplate.values) {
      final doc = await InvoicePdf.build(
        _sampleInvoice(),
        const AppStrings(Locale('es')),
        template: template,
        number: '00007',
      );
      final bytes = await doc.save();
      expect(String.fromCharCodes(bytes.take(4)), '%PDF', reason: template.id);
    }
  });

  test('la nota de crédito se genera con su rótulo', () async {
    final note = _sampleInvoice()
      ..isCreditNote = true
      ..ncf = 'B040000000009';
    final doc = await InvoicePdf.build(
      note,
      const AppStrings(Locale('es')),
      number: '00008',
      documentType: const AppStrings(Locale('es')).creditNote,
    );
    final bytes = await doc.save();

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });
}
