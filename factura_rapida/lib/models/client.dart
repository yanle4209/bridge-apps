import 'dart:math';

import 'invoice.dart';

/// Identificador estable de cliente, igual que el de las facturas.
String newClientId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';

/// Cliente guardado en el directorio: con sus datos de contacto y los
/// productos que suele comprar, para emitirle una factura en dos toques.
class Client {
  Client({
    String? id,
    this.name = '',
    this.taxId = '',
    this.phone = '',
    List<InvoiceItem>? defaultItems,
    DateTime? createdAt,
  }) : id = id ?? newClientId(),
       defaultItems = defaultItems ?? [],
       createdAt = createdAt ?? DateTime.now();

  String id;
  String name;
  String taxId;
  String phone;

  /// Ítems que este cliente compra habitualmente: al facturarle se
  /// precargan en la factura.
  List<InvoiceItem> defaultItems;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'taxId': taxId,
    'phone': phone,
    'defaultItems': defaultItems.map((item) => item.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'] as String? ?? newClientId(),
    name: json['name'] as String? ?? '',
    taxId: json['taxId'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    defaultItems: (json['defaultItems'] as List<dynamic>? ?? const [])
        .map((item) => InvoiceItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
