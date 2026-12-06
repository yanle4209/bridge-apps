import 'package:url_launcher/url_launcher.dart';

/// Normaliza un teléfono para `wa.me`: solo dígitos y con código de país.
///
/// Acepta el formato local dominicano (`809-555-0100`) y el
/// estadounidense (`8095550100`); ambos quedan en +1.
String waPhone(String phone) {
  var digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 10) digits = '1$digits';
  return digits;
}

/// Abre WhatsApp con [message] ya escrito para el número [phone].
/// Devuelve `false` si no hay número o no se pudo abrir la app.
Future<bool> openWhatsApp({
  required String phone,
  required String message,
}) async {
  final digits = waPhone(phone);
  if (digits.isEmpty) return false;
  final uri = Uri.parse(
    'https://wa.me/$digits?text=${Uri.encodeComponent(message)}',
  );
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
