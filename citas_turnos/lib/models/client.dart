import 'dart:math';

import 'appointment.dart';

/// Identificador estable de cliente, igual que el de las citas.
String newClientId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';

/// Cliente guardado en el directorio (gratis): con su contacto y
/// el servicio que suele pedir, para agendarlo en dos toques. El
/// directorio se alimenta solo desde el formulario de citas.
class Client {
  Client({
    String? id,
    this.name = '',
    this.phone = '',
    this.defaultService = '',
    this.defaultPrice = 0,
    this.currency = Currency.dop,
    DateTime? createdAt,
  }) : id = id ?? newClientId(),
       createdAt = createdAt ?? DateTime.now();

  String id;
  String name;
  String phone;

  /// Servicio habitual: al elegirlo se precarga en la cita.
  String defaultService;
  double defaultPrice;
  Currency currency;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'defaultService': defaultService,
    'defaultPrice': defaultPrice,
    'currency': currency.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'] as String? ?? newClientId(),
    name: json['name'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    defaultService: json['defaultService'] as String? ?? '',
    defaultPrice: (json['defaultPrice'] as num?)?.toDouble() ?? 0,
    currency: Currency.values.firstWhere(
      (c) => c.name == json['currency'],
      orElse: () => Currency.dop,
    ),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
