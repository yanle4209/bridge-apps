// Formato de contacto para el PDF: teléfono.
//
// El usuario ve el teléfono como `(xxx)xxx-xxxx` sin importar cómo se
// haya escrito en el formulario.

/// Teléfono en `(xxx)xxx-xxxx` si tiene exactamente 10 dígitos;
/// en cualquier otro caso se devuelve tal cual.
String formatPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 10) return raw;
  return '(${digits.substring(0, 3)})${digits.substring(3, 6)}-'
      '${digits.substring(6)}';
}
