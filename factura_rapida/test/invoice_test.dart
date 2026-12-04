import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/models/invoice.dart';

void main() {
  group('Invoice', () {
    test('calcula subtotal, impuesto y total', () {
      final invoice = Invoice(
        taxType: TaxType.itbis,
        taxRate: 18,
        items: [
          InvoiceItem(description: 'Servicio', quantity: 2, unitPrice: 100),
          InvoiceItem(description: 'Extra', quantity: 1, unitPrice: 50.25),
        ],
      );

      expect(invoice.subtotal, 250.25);
      expect(invoice.taxAmount, 45.05); // 250.25 * 0.18 = 45.045 -> 45.05
      expect(invoice.total, 295.30);
    });

    test('redondea cada línea a 2 decimales', () {
      final invoice = Invoice(
        taxRate: 0,
        items: [InvoiceItem(quantity: 3, unitPrice: 0.1)],
      );

      expect(invoice.items.first.total, 0.3);
      expect(invoice.total, 0.3);
    });

    test('una factura vacía suma cero', () {
      final invoice = Invoice();
      expect(invoice.items, isEmpty);
      expect(invoice.taxType, TaxType.none);
      expect(invoice.subtotal, 0);
      expect(invoice.taxAmount, 0);
      expect(invoice.total, 0);
    });

    test('sobrevive el viaje a JSON', () {
      final original = Invoice(
        issuerName: 'Mi Empresa SRL',
        issuerTaxId: '131-45678-9',
        issuerPhone: '809-555-0100',
        clientName: 'Ana Pérez',
        clientTaxId: '001-1234567-8',
        taxType: TaxType.salesTax,
        taxRate: 7,
        currency: Currency.dop,
        notes: 'Pago a 30 días',
        items: [
          InvoiceItem(description: 'Diseño', quantity: 1.5, unitPrice: 1200),
        ],
      );

      final copy = Invoice.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.issuerName, original.issuerName);
      expect(copy.issuerTaxId, original.issuerTaxId);
      expect(copy.issuerPhone, original.issuerPhone);
      expect(copy.clientName, original.clientName);
      expect(copy.clientTaxId, original.clientTaxId);
      expect(copy.taxType, original.taxType);
      expect(copy.taxRate, original.taxRate);
      expect(copy.currency, original.currency);
      expect(copy.notes, original.notes);
      expect(copy.items.single.description, 'Diseño');
      expect(copy.items.single.quantity, 1.5);
      expect(copy.items.single.unitPrice, 1200);
      expect(copy.total, original.total);
    });

    test('JSON incompleto no rompe', () {
      final invoice = Invoice.fromJson(const {});
      expect(invoice.issuerName, isEmpty);
      expect(invoice.clientName, isEmpty);
      expect(invoice.items, isEmpty);
      expect(invoice.taxType, TaxType.none);
      expect(invoice.currency, Currency.usd);
    });

    test('cada factura nueva tiene un id único', () {
      expect(Invoice().id, isNotEmpty);
      expect(Invoice().id, isNot(Invoice().id));
    });
  });

  group('etiquetas e importes', () {
    test('las etiquetas de impuesto cambian de idioma', () {
      expect(TaxType.none.label(true), 'Sin impuestos');
      expect(TaxType.none.label(false), 'No tax');
      expect(TaxType.iva.label(true), 'IVA');
      expect(TaxType.salesTax.label(false), 'Sales Tax (USA)');
      expect(TaxType.custom.label(true), 'Personalizado');
      expect(TaxType.custom.label(false), 'Custom');
    });

    test('las tasas por defecto son las esperadas', () {
      expect(TaxType.none.defaultRate, 0);
      expect(TaxType.itbis.defaultRate, 18);
      expect(TaxType.iva.defaultRate, 16);
      expect(TaxType.salesTax.defaultRate, 7);
      expect(TaxType.custom.defaultRate, 0);
    });

    test('los símbolos de moneda son correctos', () {
      expect(Currency.usd.symbol, r'$');
      expect(Currency.dop.symbol, r'RD$');
      expect(Currency.usd.code, 'USD');
      expect(Currency.dop.code, 'DOP');
    });
  });
}
