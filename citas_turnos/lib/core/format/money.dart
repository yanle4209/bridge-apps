import 'package:intl/intl.dart';

import '../../models/appointment.dart';

/// Formato de moneda compartido entre la UI y el PDF, para que un importe
/// nunca se muestre distinto según dónde aparezca.
class Money {
  Money(this.currency, {required this.isEs});

  final Currency currency;
  final bool isEs;

  NumberFormat get _format => NumberFormat.currency(
    locale: isEs ? 'es_DO' : 'en_US',
    symbol: currency.symbol,
    decimalDigits: 2,
  );

  String format(double value) => _format.format(value);
}
