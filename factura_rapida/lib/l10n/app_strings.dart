import 'package:material_ui/material_ui.dart';

import '../models/invoice.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isEs => locale.languageCode == 'es';

  // Generales
  String get appTitle => isEs ? 'Factura Rápida' : 'Quick Invoice';
  String get welcome => isEs ? 'Bienvenido' : 'Welcome';
  String get homeTitle => isEs ? 'Nueva factura' : 'New invoice';
  String get settings => isEs ? 'Ajustes' : 'Settings';
  String get language => isEs ? 'Idioma' : 'Language';
  String get theme => isEs ? 'Tema' : 'Theme';
  String get themeSystem => isEs ? 'Sistema' : 'System';
  String get themeLight => isEs ? 'Claro' : 'Light';
  String get themeDark => isEs ? 'Oscuro' : 'Dark';
  String get spanish => 'Español';
  String get english => 'English';

  // Factura
  String get issuer => isEs ? 'Emisor' : 'Issuer';
  String get issuerName => isEs ? 'Nombre del emisor' : 'Issuer name';
  String get taxId => isEs ? 'RNC' : 'Tax ID';
  String get phone => isEs ? 'Teléfono' : 'Phone';
  String get client => isEs ? 'Cliente' : 'Client';
  String get clientName => isEs ? 'Nombre del cliente' : 'Client name';
  String get clientTaxId =>
      isEs ? 'RNC / Tax ID (opcional)' : 'Tax ID (optional)';
  String get currency => isEs ? 'Moneda' : 'Currency';
  String get taxType => isEs ? 'Impuesto' : 'Tax';
  String get taxRate => isEs ? 'Tasa %' : 'Rate %';
  String get items => isEs ? 'Ítems' : 'Items';
  String get addItem => isEs ? 'Agregar ítem' : 'Add item';
  String get description => isEs ? 'Descripción' : 'Description';
  String get quantity => isEs ? 'Cantidad' : 'Qty';
  String get unitPrice => isEs ? 'Precio unit.' : 'Unit price';
  String get subtotal => isEs ? 'Subtotal' : 'Subtotal';
  String get taxAmount => isEs ? 'Impuesto' : 'Tax';
  String get total => isEs ? 'Total' : 'Total';
  String get notes => isEs ? 'Notas' : 'Notes';
  String get generatePdf =>
      isEs ? 'Generar PDF y compartir' : 'Generate PDF & share';
  String get emptyItems =>
      isEs ? 'Agrega al menos un ítem' : 'Add at least one item';
  String get missingClient =>
      isEs ? 'Ingresa el nombre del cliente' : 'Enter client name';
  String get invalidNumber =>
      isEs ? 'Cantidad o precio inválido' : 'Invalid quantity or price';
  String get draftRestored => isEs ? 'Borrador recuperado' : 'Draft restored';
  String get clearDraft => isEs ? 'Nueva factura' : 'New invoice';
  String get discardQuestion => isEs
      ? 'Se borrarán los datos de la factura actual.'
      : 'The current invoice data will be cleared.';
  String get discard => isEs ? 'Descartar' : 'Discard';
  String get cancel => isEs ? 'Cancelar' : 'Cancel';
  String get removeItem => isEs ? 'Eliminar ítem' : 'Remove item';

  // Historial
  String get history => isEs ? 'Historial' : 'History';
  String get historyEmpty =>
      isEs ? 'Aún no hay facturas emitidas' : 'No issued invoices yet';
  String get historyEmptyHint => isEs
      ? 'Las facturas que generes aparecerán aquí.'
      : 'Invoices you generate will appear here.';
  String get invoiceSaved =>
      isEs ? 'Factura guardada en el historial' : 'Invoice saved to history';
  String get editInvoice => isEs ? 'Editar factura' : 'Edit invoice';
  String get deleteInvoice => isEs ? 'Eliminar factura' : 'Delete invoice';
  String get deleteInvoiceQuestion => isEs
      ? 'Esta factura se eliminará del historial.'
      : 'This invoice will be removed from the history.';
  String get delete => isEs ? 'Eliminar' : 'Delete';
  String itemsCount(int count) => isEs
      ? (count == 1 ? '1 ítem' : '$count ítems')
      : (count == 1 ? '1 item' : '$count items');
  String get noTax => TaxType.none.label(isEs);
  String get itbis => TaxType.itbis.label(isEs);
  String get iva => TaxType.iva.label(isEs);
  String get salesTax => TaxType.salesTax.label(isEs);
  String get custom => TaxType.custom.label(isEs);
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => ['es', 'en'].contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
