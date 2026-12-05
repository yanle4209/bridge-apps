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
  String get saved => isEs ? 'Guardado' : 'Saved';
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

  // Clientes
  String get clients => isEs ? 'Clientes' : 'Clients';
  String get clientsEmpty =>
      isEs ? 'Aún no hay clientes guardados' : 'No saved clients yet';
  String get clientsEmptyHint => isEs
      ? 'Guarda a tus clientes para facturarles en dos toques.'
      : 'Save your clients to invoice them in two taps.';
  String get searchClients => isEs ? 'Buscar cliente' : 'Search client';
  String get newClient => isEs ? 'Nuevo cliente' : 'New client';
  String get editClient => isEs ? 'Editar cliente' : 'Edit client';
  String get clientDefaultItems =>
      isEs ? 'Productos habituales' : 'Usual products';
  String get clientDefaultItemsHint => isEs
      ? 'Se agregan solos al facturarle.'
      : 'Added automatically when invoicing them.';
  String get saveClient => isEs ? 'Guardar cliente' : 'Save client';
  String get deleteClient => isEs ? 'Eliminar cliente' : 'Delete client';
  String get deleteClientQuestion => isEs
      ? 'Este cliente se eliminará del directorio.'
      : 'This client will be removed from the directory.';
  String get invoiceThisClient => isEs ? 'Facturar' : 'Invoice';
  String get pickClient => isEs ? 'Elegir cliente' : 'Pick client';
  String get clientSaved => isEs ? 'Cliente guardado' : 'Client saved';
  String get clientPicked =>
      isEs ? 'Cliente aplicado a la factura' : 'Client applied to the invoice';
  String get missingClientName =>
      isEs ? 'Ingresa el nombre del cliente' : 'Enter client name';
  String clientCount(int count) => isEs
      ? (count == 1 ? '1 cliente' : '$count clientes')
      : (count == 1 ? '1 client' : '$count clients');

  // Reporte mensual
  String get report => isEs ? 'Reporte' : 'Report';
  String get reportMonthly => isEs ? 'Reporte mensual' : 'Monthly report';
  String get reportEmpty =>
      isEs ? 'Sin facturas este mes' : 'No invoices this month';
  String get reportEmptyHint => isEs
      ? 'Elige otro mes o emite tu primera factura.'
      : 'Pick another month or issue your first invoice.';
  String get reportInvoices => isEs ? 'Facturas' : 'Invoices';
  String get reportBilled => isEs ? 'Facturado' : 'Billed';
  String get reportTaxCollected => isEs ? 'Impuesto cobrado' : 'Tax collected';
  String get reportByClient => isEs ? 'Por cliente' : 'By client';
  String get reportNoTax =>
      isEs ? 'Sin impuestos este mes' : 'No tax this month';
  String get reportNoClients =>
      isEs ? 'Sin clientes este mes' : 'No clients this month';
  String reportMonth(int month, int year) {
    const names = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    const namesEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final label = isEs ? names[month - 1] : namesEn[month - 1];
    return isEs ? '$label de $year' : '$label $year';
  }

  // Logo
  String get logo => isEs ? 'Logo' : 'Logo';
  String get logoPick =>
      isEs ? 'Elegir logo de la galería' : 'Pick logo from gallery';
  String get logoRemove => isEs ? 'Quitar logo' : 'Remove logo';
  String get logoSaved => isEs ? 'Logo guardado' : 'Logo saved';
  String get logoRemoved => isEs ? 'Logo eliminado' : 'Logo removed';
  String get logoHint => isEs
      ? 'Tu marca encabeza el PDF de cada factura.'
      : 'Your brand heads the PDF of every invoice.';
  String get logoPickFailed =>
      isEs ? 'No se pudo abrir la galería' : 'Could not open the gallery';

  // Numeración
  String get numbering => isEs ? 'Numeración' : 'Numbering';
  String get numberingHint => isEs
      ? 'Folio correlativo automático en cada factura emitida.'
      : 'Automatic sequential number on every issued invoice.';
  String get invoiceNumberLabel => isEs ? 'Factura No.' : 'Invoice No.';
  String get resendInvoice => isEs ? 'Reenviar PDF' : 'Resend PDF';
  String get invoiceSent =>
      isEs ? 'PDF listo para compartir' : 'PDF ready to share';

  // Respaldo (gratis)
  String get backup => isEs ? 'Respaldo' : 'Backup';
  String get backupExport => isEs ? 'Exportar respaldo' : 'Export backup';
  String get backupImport => isEs ? 'Importar respaldo' : 'Import backup';
  String get backupHint => isEs
      ? 'Clientes, facturas, licencia y ajustes en un archivo.'
      : 'Clients, invoices, license and settings in one file.';
  String get backupExported =>
      isEs ? 'Respaldo listo para compartir' : 'Backup ready to share';
  String get backupImported => isEs ? 'Respaldo restaurado' : 'Backup restored';
  String get backupInvalid => isEs
      ? 'Ese archivo no es un respaldo de Factura Rápida.'
      : 'That file is not a Quick Invoice backup.';
  String get backupReplaceQuestion => isEs
      ? 'Se reemplazará todo lo guardado en este dispositivo por el '
            'contenido del respaldo. ¿Continuar?'
      : 'Everything stored on this device will be replaced by the '
            'backup contents. Continue?';
  String get backupFailed => isEs
      ? 'No se pudo completar la operación'
      : 'The operation could not be completed';

  // WhatsApp (gratis)
  String get sendWhatsApp => isEs ? 'Enviar por WhatsApp' : 'Send on WhatsApp';
  String get whatsappUnavailable =>
      isEs ? 'No se pudo abrir WhatsApp' : 'Could not open WhatsApp';
  String whatsappMessage({
    required String client,
    required String total,
    required String date,
  }) => isEs
      ? 'Hola $client, tu factura por $total del $date está lista. '
            '¡Gracias!'
      : 'Hi $client, your invoice for $total dated $date is ready. '
            'Thank you!';

  // QR de pago (Pro)
  String get paymentLinkLabel => isEs ? 'Enlace de pago' : 'Payment link';
  String get paymentLinkHint => isEs
      ? 'Stripe Payment Link o Mercado Pago: el cliente escanea el QR '
            'y paga.'
      : 'Stripe Payment Link or Mercado Pay: the client scans the QR '
            'and pays.';
  String get paymentLinkInvalid => isEs
      ? 'Pega un enlace que empiece por https://'
      : 'Paste a link that starts with https://';
  String get paymentQrCaption => isEs ? 'Escanea para pagar' : 'Scan to pay';
  String get paymentQrEmpty => isEs
      ? 'Configura el enlace de pago en Ajustes para ver el QR.'
      : 'Set the payment link in Settings to see the QR.';

  // NCF / comprobante fiscal (Pro)
  String get ncf => isEs ? 'Comprobante fiscal' : 'Tax receipt';
  String get ncfHint => isEs
      ? 'Asigna NCF de la DGII (B01/B02) sin huecos en la secuencia.'
      : 'Assigns DGII tax receipts (B01/B02) with no gaps in the sequence.';
  String get ncfLabel => isEs ? 'NCF' : 'NCF';
  String get ncfEnable => isEs
      ? 'Asignar NCF a cada factura'
      : 'Assign a tax receipt to each invoice';
  String get ncfDefaultLabel => isEs ? 'Tipo por defecto' : 'Default type';
  String get ncfSequence =>
      isEs ? 'Último NCF asignado' : 'Last assigned receipt';
  String get ncfNext => isEs ? 'Próximo NCF' : 'Next receipt';
  String get creditNote => isEs ? 'Nota de crédito' : 'Credit note';
  String get creditNoteHint => isEs
      ? 'Anula una factura con un NCF B04 correlativo.'
      : 'Cancels an invoice with a sequential B04 receipt.';
  String get creditNoteCreate =>
      isEs ? 'Emitir nota de crédito' : 'Issue credit note';
  String get creditNoteDone =>
      isEs ? 'Nota de crédito emitida' : 'Credit note issued';
  String get creditNoteConfirm => isEs
      ? 'Se emitirá una nota de crédito (B04) que reduce a cero la '
            'factura seleccionada. ¿Continuar?'
      : 'A credit note (B04) that zeroes out the selected invoice will '
            'be issued. Continue?';

  // Plantillas de PDF (Pro)
  String get pdfTemplate => isEs ? 'Plantilla del PDF' : 'PDF template';
  String get pdfTemplateHint => isEs
      ? 'Elige el diseño de cada factura.'
      : 'Choose the design for every invoice.';
  String get pdfTemplateApplied => isEs
      ? 'Plantilla aplicada a las próximas facturas'
      : 'Template applied to future invoices';

  // Recordatorio mensual (Pro)
  String get reminder => isEs ? 'Recordatorio' : 'Reminder';
  String get reminderHint => isEs
      ? 'Aviso mensual para que no se te pase facturar.'
      : 'Monthly nudge so you never miss invoicing.';
  String get reminderEnable =>
      isEs ? 'Recordarme facturar cada mes' : 'Remind me to invoice monthly';
  String get reminderDay => isEs ? 'Día del aviso' : 'Reminder day';
  String get reminderEnabled => isEs
      ? 'Aviso activo: te avisaremos el día elegido.'
      : 'Reminder on: we will notify you on the chosen day.';
  String get reminderPermissionNeeded => isEs
      ? 'Activa el permiso de notificaciones para recibir el aviso.'
      : 'Allow notifications to receive the reminder.';
  String reminderFired(int day) => isEs
      ? 'Es el día $day: ¿ya emitiste las facturas de este mes?'
      : 'It is day $day: have you issued this month’s invoices?';

  // Exportar a CSV (Pro)
  String get exportCsv => isEs ? 'Exportar a CSV' : 'Export to CSV';
  String get exportCsvHint => isEs
      ? 'Archivo para el contador (Excel o Google Sheets).'
      : 'File for your accountant (Excel or Google Sheets).';
  String get exportCsvDone =>
      isEs ? 'CSV listo para compartir' : 'CSV ready to share';
  String get exportCsvEmpty =>
      isEs ? 'Aún no hay facturas que exportar.' : 'No invoices to export yet.';

  // Ticket térmico 58 mm (Pro)
  String get ticket => isEs ? 'Ticket térmico' : 'Thermal ticket';
  String get ticketHint => isEs
      ? 'Formato de 58 mm para impresora térmica de tienda o delivery.'
      : '58 mm format for shop or delivery thermal printers.';
  String get ticketPrint => isEs ? 'Imprimir ticket' : 'Print ticket';
  String get ticketUnavailable => isEs
      ? 'No hay impresora térmica disponible'
      : 'No thermal printer available';

  String get pro => isEs ? 'Pro' : 'Pro';
  String get proTitle => isEs ? 'Xpress Invoice Pro' : 'Xpress Invoice Pro';
  String get proUnlockTitle => isEs ? 'Desbloquea Pro' : 'Unlock Pro';
  String get proPrice => isEs ? '2 USD · pago único' : 'USD 2 · one-time';
  String get proPriceHint => isEs
      ? 'Un solo pago. Sin suscripciones.'
      : 'One single payment. No subscriptions.';
  String get proFeatureClients => isEs
      ? 'Clientes guardados con sus productos habituales'
      : 'Saved clients with their usual products';
  String get proFeatureNumbering => isEs
      ? 'Numeración correlativa automática'
      : 'Automatic sequential numbering';
  String get proFeatureLogo =>
      isEs ? 'Tu logo en cada PDF' : 'Your logo on every PDF';
  String get proFeatureReport => isEs
      ? 'Reporte mensual de facturas e impuestos'
      : 'Monthly report of invoices and tax';
  String get proBuy => isEs ? 'Comprar por 2 USD' : 'Buy for USD 2';
  String get proBuying => isEs ? 'Abriendo el pago…' : 'Opening payment…';
  String get proOpenLinkFailed => isEs
      ? 'No se pudo abrir el enlace de pago'
      : 'Could not open the payment link';
  String get proHaveCode =>
      isEs ? '¿Ya pagaste? Ingresa tu código' : 'Already paid? Enter your code';
  String get proCodeLabel => isEs ? 'Código de licencia' : 'License code';
  String get proActivate => isEs ? 'Activar' : 'Activate';
  String get proActivated =>
      isEs ? '¡Pro activado! Disfruta todo.' : 'Pro enabled. Enjoy everything!';
  String get proInvalidCode => isEs
      ? 'Ese código no es válido. Revísalo e intenta de nuevo.'
      : 'That code is not valid. Check it and try again.';
  String get proActivatedBadge => isEs ? 'Pro activo' : 'Pro active';
  String get proFooter => isEs
      ? 'Funciones Pro activas en este dispositivo.'
      : 'Pro features active on this device.';
  String get back => isEs ? 'Volver' : 'Back';
  String get nextMonth => isEs ? 'Mes siguiente' : 'Next month';
  String get previousMonth => isEs ? 'Mes anterior' : 'Previous month';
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
