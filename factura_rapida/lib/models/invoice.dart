enum Currency { usd, dop }

enum TaxType { itbis, iva, salesTax, custom }

extension CurrencyX on Currency {
  String get code => this == Currency.usd ? 'USD' : 'DOP';
  String get symbol => this == Currency.usd ? '\$' : 'RD\$';
}

class InvoiceItem {
  InvoiceItem({this.description = '', this.quantity = 1, this.unitPrice = 0});

  String description;
  double quantity;
  double unitPrice;

  double get total => quantity * unitPrice;
}

class Invoice {
  Invoice({
    this.clientName = '',
    this.clientTaxId = '',
    this.items = const [],
    this.taxType = TaxType.itbis,
    this.taxRate = 18,
    this.currency = Currency.usd,
    this.notes = '',
  });

  String clientName;
  String clientTaxId;
  List<InvoiceItem> items;
  TaxType taxType;
  double taxRate;
  Currency currency;
  String notes;

  double get subtotal => items.fold(0, (s, i) => s + i.total);
  double get taxAmount => subtotal * (taxRate / 100);
  double get total => subtotal + taxAmount;
}