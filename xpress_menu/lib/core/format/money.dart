import 'package:intl/intl.dart';

/// Formateo de precios de la carta: `RD$ 1,250.00`.
abstract final class Money {
  /// [symbol] es el símbolo elegido en ajustes (`RD$`, `$`, `€`…).
  static String format(double amount, String symbol) {
    final formatted = NumberFormat('#,##0.00', 'en_US').format(amount);
    return symbol.isEmpty ? formatted : '$symbol $formatted';
  }

  /// Parsea lo que el usuario escribe en el campo de precio.
  /// Entiende `1250`, `1250.50`, `1,250.00`, `1.250,00` y `12,50`.
  /// Devuelve `null` si no es un número válido.
  static double? parse(String raw) {
    var t = raw.replaceAll(RegExp(r'[^\d.,-]'), '');
    if (t.isEmpty) return null;

    final commas = ','.allMatches(t).length;
    final dots = '.'.allMatches(t).length;

    if (commas > 0 && dots > 0) {
      // Dos separadores: el último que aparece es el decimal.
      if (t.lastIndexOf(',') > t.lastIndexOf('.')) {
        t = t.replaceAll('.', '').replaceAll(',', '.');
      } else {
        t = t.replaceAll(',', '');
      }
    } else if (commas == 1) {
      // Un solo coma: `1,250` son miles, `12,50` es decimal.
      final after = t.split(',')[1];
      t = after.length == 3 ? t.replaceAll(',', '') : t.replaceAll(',', '.');
    } else if (commas > 1) {
      t = t.replaceAll(',', '');
    }
    return double.tryParse(t);
  }
}
