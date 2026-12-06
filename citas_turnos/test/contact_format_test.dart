import 'package:flutter_test/flutter_test.dart';

import 'package:citas_turnos/core/format/contact.dart';

void main() {
  test('un teléfono dominicano de 10 dígitos se formatea', () {
    expect(formatPhone('8095550100'), '(809)555-0100');
    expect(formatPhone('809-555-0100'), '(809)555-0100');
    expect(formatPhone('(809) 555-0100'), '(809)555-0100');
  });

  test('cualquier otra cantidad de dígitos se devuelve tal cual', () {
    expect(formatPhone('809-555-01'), '809-555-01');
    expect(formatPhone('+1 809 555 0100'), '+1 809 555 0100');
    expect(formatPhone(''), '');
    expect(formatPhone('sin teléfono'), 'sin teléfono');
  });
}
