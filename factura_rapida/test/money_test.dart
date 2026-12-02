import 'package:flutter_test/flutter_test.dart';

import 'package:factura_rapida/core/format/money.dart';
import 'package:factura_rapida/models/invoice.dart';

void main() {
  test('USD en inglés usa separadores anglosajones', () {
    final money = Money(Currency.usd, isEs: false);
    expect(money.format(1234.5), r'$1,234.50');
  });

  test('DOP en español usa el símbolo RD\$', () {
    final money = Money(Currency.dop, isEs: true);
    final formatted = money.format(1234.5);
    expect(formatted, contains('RD\$'));
    expect(formatted, contains('1.234,50'));
  });

  test('siempre muestra dos decimales', () {
    final money = Money(Currency.usd, isEs: false);
    expect(money.format(0), r'$0.00');
    expect(money.format(10), r'$10.00');
  });
}
