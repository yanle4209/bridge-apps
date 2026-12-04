// Formato de contacto para el PDF: teléfono y RNC/cédula.
//
// El usuario pide ver el teléfono como `(xxx)xxx-xxxx` y el RNC como
// `xxx-xxxxxxxx` (3 primeros dígitos, guion y el resto), sin importar
// cómo se haya escrito en el formulario.

/// Teléfono en `(xxx)xxx-xxxx` si tiene exactamente 10 dígitos;
/// en cualquier otro caso se devuelve tal cual.
String formatPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 10) return raw;
  return '(${digits.substring(0, 3)})${digits.substring(3, 6)}-'
      '${digits.substring(6)}';
}

/// RNC/cédula en `xxx-xxxxxxxx`: primeros 3 dígitos, guion y el resto.
/// Vacíos o con 3 dígitos o menos se devuelven tal cual.
String formatTaxId(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return raw;
  return '${digits.substring(0, 3)}-${digits.substring(3)}';
}
