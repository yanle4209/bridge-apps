import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/format/contact.dart';

void main() {
  group('formatPhone', () {
    test('formatea 10 dígitos como (xxx)xxx-xxxx', () {
      expect(formatPhone('8095550100'), '(809)555-0100');
      expect(formatPhone('809-555-0100'), '(809)555-0100');
      expect(formatPhone('(809) 555 0100'), '(809)555-0100');
    });

    test('valores distintos de 10 dígitos se quedan igual', () {
      expect(formatPhone(''), '');
      expect(formatPhone('809-555'), '809-555');
      expect(formatPhone('18095550100'), '18095550100');
    });
  });

  group('formatTaxId', () {
    test('formatea como xxx-xxxxxxxx', () {
      expect(formatTaxId('13145678901'), '131-45678901');
      expect(formatTaxId('131-45678901'), '131-45678901');
      expect(formatTaxId('001 12345678'), '001-12345678');
    });

    test('vacíos o muy cortos se quedan igual', () {
      expect(formatTaxId(''), '');
      expect(formatTaxId('123'), '123');
    });
  });
}
