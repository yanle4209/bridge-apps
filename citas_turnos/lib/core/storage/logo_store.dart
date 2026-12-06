import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Logo propio del negocio para encabezar el PDF (función Pro).
///
/// Los bytes se guardan como archivo en el directorio de documentos de
/// la app (no en preferencias: el logo pesa decenas de KB y ahí no
/// debería estar).
class LogoStore {
  LogoStore(this._fileName);

  /// Nombre fijo del archivo; una sola marca por app.
  final String _fileName;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// Logo guardado, o `null` si el negocio aún no eligió uno.
  Future<Uint8List?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  Future<bool> exists() async => (await _file()).exists();

  Future<void> save(Uint8List bytes) async {
    final file = await _file();
    await file.writeAsBytes(bytes, flush: true);
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}
