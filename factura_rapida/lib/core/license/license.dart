import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Verificación de licencia "Xpress Invoice Pro" sin servidor.
///
/// Un código se compone de un payload aleatorio y un HMAC-SHA256
/// calculado con el secreto de la app; quien paga recibe un código
/// generado con la misma regla (ver `tool/gen_license.dart`) y la app
/// lo valida en el dispositivo, así que sigue funcionando sin conexión.
///
/// Límite honesto: el secreto viaja en el binario, así que alguien
/// con ingeniería inversa podría emitir códigos. Para una app de 2 USD
/// esto disuade el intercambio casual (un código copiado sigue sin
/// ser adivinable), que es el riesgo real.
const _secret = 'xpress-invoice-pro-2026-v1-5f3a9c7d21';

/// Alfabeto de 32 símbolos sin vocales ni `I`/`O`: 256 % 32 == 0, así
/// que mapear bytes con `% 32` no sesga la distribución, y los códigos
/// se leen sin confundir caracteres.
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

const _payloadLength = 8;
const _macLength = 10;

/// Cantidad de caracteres del código sin guiones.
int get _codeLength => _payloadLength + _macLength;

/// Resultado de validar un código de licencia.
enum LicenseStatus { valid, malformed, badMac }

extension LicenseStatusX on LicenseStatus {
  bool get isValid => this == LicenseStatus.valid;
}

String _encodeBytes(List<int> bytes, int length) {
  final buffer = StringBuffer();
  for (var i = 0; i < length; i++) {
    buffer.write(_alphabet[bytes[i] % _alphabet.length]);
  }
  return buffer.toString();
}

/// HMAC-SHA256 del payload, codificado con el alfabeto de la app.
String _macOf(String payload) {
  final digest = Hmac(
    sha256,
    utf8.encode(_secret),
  ).convert(utf8.encode(payload));
  return _encodeBytes(digest.bytes, _macLength);
}

/// Genera un código de licencia nuevo, formateado en tres bloques de
/// seis (`XXXXXX-XXXXXX-XXXXXX`). [random] es opcional para tests.
String generateLicense({Random? random}) {
  final rng = random ?? Random.secure();
  final payloadBytes = List<int>.generate(
    _payloadLength,
    (_) => rng.nextInt(256),
  );
  final payload = _encodeBytes(payloadBytes, _payloadLength);
  return _format('$payload${_macOf(payload)}');
}

/// Agrupa el código en bloques de seis para que sea fácil de teclear.
String _format(String raw) {
  final blocks = <String>[];
  for (var i = 0; i < raw.length; i += 6) {
    blocks.add(raw.substring(i, min(i + 6, raw.length)));
  }
  return blocks.join('-');
}

/// Valida un código escrito por el usuario; acepta con o sin guiones y
/// en cualquier combinación de mayúsculas.
LicenseStatus verifyLicense(String input) {
  final raw = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (raw.length != _codeLength) return LicenseStatus.malformed;

  final payload = raw.substring(0, _payloadLength);
  final mac = raw.substring(_payloadLength);
  // Comparación normal: el código no es secreto en el dispositivo, solo
  // debe resistir que lo inventen sin conocer el HMAC.
  return mac == _macOf(payload) ? LicenseStatus.valid : LicenseStatus.badMac;
}
