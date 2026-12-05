import 'dart:math';

enum Currency { usd, dop }

/// Identificador único de factura: se conserva al editar desde el
/// historial para reemplazar la entrada en lugar de duplicarla.
String newInvoiceId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';

enum TaxType { none, itbis, iva, salesTax, custom }

extension CurrencyX on Currency {
  String get code => this == Currency.usd ? 'USD' : 'DOP';
  String get symbol => this == Currency.usd ? '\$' : 'RD\$';
}

extension TaxTypeX on TaxType {
  String label(bool isEs) {
    switch (this) {
      case TaxType.none:
        return isEs ? 'Sin impuestos' : 'No tax';
      case TaxType.itbis:
        return 'ITBIS (RD)';
      case TaxType.iva:
        return 'IVA';
      case TaxType.salesTax:
        return 'Sales Tax (USA)';
      case TaxType.custom:
        return isEs ? 'Personalizado' : 'Custom';
    }
  }

  double get defaultRate {
    switch (this) {
      case TaxType.none:
        return 0;
      case TaxType.itbis:
        return 18;
      case TaxType.iva:
        return 16;
      case TaxType.salesTax:
        return 7;
      case TaxType.custom:
        return 0;
    }
  }
}

double roundMoney(double value) => (value * 100).roundToDouble() / 100;

class InvoiceItem {
  InvoiceItem({this.description = '', this.quantity = 1, this.unitPrice = 0});

  String description;
  double quantity;
  double unitPrice;

  double get total => roundMoney(quantity * unitPrice);

  Map<String, dynamic> toJson() => {
    'description': description,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
    description: json['description'] as String? ?? '',
    quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
    unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
  );
}

class Invoice {
  Invoice({
    String? id,
    this.issuerName = '',
    this.issuerTaxId = '',
    this.issuerPhone = '',
    this.clientName = '',
    this.clientTaxId = '',
    this.clientPhone = '',
    this.ncf = '',
    this.isCreditNote = false,
    List<InvoiceItem>? items,
    this.taxType = TaxType.none,
    this.taxRate = 0,
    this.currency = Currency.usd,
    this.notes = '',
    this.number = '',
    DateTime? createdAt,
  }) : id = id ?? newInvoiceId(),
       items = items ?? [],
       createdAt = createdAt ?? DateTime.now();

  /// Id estable de la factura (ver [newInvoiceId]).
  final String id;

  String issuerName;
  String issuerTaxId;
  String issuerPhone;
  String clientName;
  String clientTaxId;

  /// Teléfono del cliente, para poder enviarle la factura por
  /// WhatsApp desde el historial.
  String clientPhone;

  /// NCF asignado (comprobante fiscal DGII), vacío si no está
  /// activado. Se reserva al emitir y nunca se reutiliza.
  String ncf;

  /// `true` si el documento es una nota de crédito (B04) que anula
  /// otra factura: así no se le puede emitir una nota encima.
  bool isCreditNote;
  List<InvoiceItem> items;
  TaxType taxType;
  double taxRate;
  Currency currency;
  String notes;

  /// Folio correlativo asignado al emitir (función Pro); vacío en la
  /// versión gratis o en facturas antiguas.
  String number;
  DateTime createdAt;

  double get subtotal =>
      roundMoney(items.fold<double>(0, (sum, item) => sum + item.total));
  double get taxAmount => roundMoney(subtotal * (taxRate / 100));
  double get total => roundMoney(subtotal + taxAmount);

  Map<String, dynamic> toJson() => {
    'id': id,
    'issuerName': issuerName,
    'issuerTaxId': issuerTaxId,
    'issuerPhone': issuerPhone,
    'clientName': clientName,
    'clientTaxId': clientTaxId,
    'clientPhone': clientPhone,
    'ncf': ncf,
    'isCreditNote': isCreditNote,
    'items': items.map((item) => item.toJson()).toList(),
    'taxType': taxType.name,
    'taxRate': taxRate,
    'currency': currency.name,
    'notes': notes,
    'number': number,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Invoice.fromJson(Map<String, dynamic> json) {
    // Sin tipo declarado se asume "sin impuestos"; la tasa ausente toma
    // la por defecto del tipo leído (0 para none, 18 para ITBIS...).
    final taxType = TaxType.values.firstWhere(
      (type) => type.name == json['taxType'],
      orElse: () => TaxType.none,
    );
    return Invoice(
      id: json['id'] as String? ?? newInvoiceId(),
      issuerName: json['issuerName'] as String? ?? '',
      issuerTaxId: json['issuerTaxId'] as String? ?? '',
      issuerPhone: json['issuerPhone'] as String? ?? '',
      clientName: json['clientName'] as String? ?? '',
      clientTaxId: json['clientTaxId'] as String? ?? '',
      clientPhone: json['clientPhone'] as String? ?? '',
      ncf: json['ncf'] as String? ?? '',
      isCreditNote: json['isCreditNote'] as bool? ?? false,
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => InvoiceItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      taxType: taxType,
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? taxType.defaultRate,
      currency: Currency.values.firstWhere(
        (c) => c.name == json['currency'],
        orElse: () => Currency.usd,
      ),
      notes: json['notes'] as String? ?? '',
      number: json['number'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}
