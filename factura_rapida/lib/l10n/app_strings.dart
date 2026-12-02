import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isEs => locale.languageCode == 'es';

  // Generic
  String get appTitle => isEs ? 'Factura Rápida' : 'Quick Invoice';
  String get homeTitle => isEs ? 'Nueva factura' : 'New invoice';
  String get settings => isEs ? 'Ajustes' : 'Settings';
  String get language => isEs ? 'Idioma' : 'Language';
  String get theme => isEs ? 'Tema' : 'Theme';
  String get spanish => 'Español';
  String get english => 'English';

  // Invoice
  String get client => isEs ? 'Cliente' : 'Client';
  String get clientName => isEs ? 'Nombre del cliente' : 'Client name';
  String get clientTaxId => isEs ? 'RNC / Tax ID (opcional)' : 'Tax ID (optional)';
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
  String get generatePdf => isEs ? 'Generar PDF y compartir' : 'Generate PDF & share';
  String get emptyItems => isEs ? 'Agrega al menos un ítem' : 'Add at least one item';
  String get missingClient => isEs ? 'Ingresa el nombre del cliente' : 'Enter client name';
  String get itbis => 'ITBIS (RD)';
  String get iva => 'IVA';
  String get salesTax => isEs ? 'Sales Tax (USA)' : 'Sales Tax (USA)';
  String get custom => isEs ? 'Personalizado' : 'Custom';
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