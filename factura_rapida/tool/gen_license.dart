// Genera códigos de licencia para la app, con la misma regla con la
// que la app los valida. Uso:
//
//   /home/yanlerod/flutter/bin/dart run tool/gen_license.dart
//
// El flujo: el negocio cobra 2 USD por link de pago y devuelve uno de
// estos códigos al comprador, que lo pega en la app para activar Pro.
import 'dart:io';

import 'package:factura_rapida/core/license/license.dart';

void main(List<String> args) {
  final count = args.isEmpty ? 1 : (int.tryParse(args.first) ?? 1);
  for (var i = 0; i < count; i++) {
    stdout.writeln(generateLicense());
  }
}
