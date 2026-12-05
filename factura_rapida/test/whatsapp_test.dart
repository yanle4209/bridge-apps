import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/share/whatsapp.dart';

void main() {
  test('un teléfono dominicano local recibe el código de país', () {
    expect(waPhone('809-555-0100'), '18095550100');
    expect(waPhone('(829) 555-0100'), '18295550100');
    expect(waPhone('8495550100'), '18495550100');
  });

  test('un número con código de país no se toca', () {
    expect(waPhone('+1 809 555 0100'), '18095550100');
    expect(waPhone('18095550100'), '18095550100');
  });

  test('un teléfono vacío o sin dígitos no produce número', () {
    expect(waPhone(''), '');
    expect(waPhone('sin teléfono'), '');
  });
}
