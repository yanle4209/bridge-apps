import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/license/license.dart';

void main() {
  test('un código generado se valida', () {
    final code = generateLicense();
    expect(verifyLicense(code), LicenseStatus.valid);
  });

  test('acepta el código sin guiones y en minúsculas', () {
    final code = generateLicense();
    expect(
      verifyLicense(code.replaceAll('-', '').toLowerCase()),
      LicenseStatus.valid,
    );
  });

  test('rechaza un código con un carácter cambiado', () {
    final code = generateLicense();
    final raw = code.replaceAll('-', '');
    final flipped = raw[0] == 'A' ? 'B' : 'A';
    final tampered = '$flipped${raw.substring(1)}';
    expect(verifyLicense(_format(tampered)), LicenseStatus.badMac);
  });

  test('rechaza longitudes incorrectas', () {
    expect(verifyLicense('ABC'), LicenseStatus.malformed);
    expect(verifyLicense(''), LicenseStatus.malformed);
    expect(verifyLicense('AAAAAA-AAAAAA-AAAAAA-AAAA'), LicenseStatus.malformed);
  });

  test('los códigos son distintos entre sí', () {
    final codes = {for (var i = 0; i < 50; i++) generateLicense()};
    expect(codes.length, 50);
  });
}

String _format(String raw) {
  final blocks = <String>[];
  for (var i = 0; i < raw.length; i += 6) {
    blocks.add(raw.substring(i, i + 6));
  }
  return blocks.join('-');
}
