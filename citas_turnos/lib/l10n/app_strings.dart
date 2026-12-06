import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isEs => locale.languageCode == 'es';

  // Generales
  String get appTitle => isEs ? 'Citas y turnos' : 'Appointments';
  String get welcome => isEs ? 'Bienvenido' : 'Welcome';
  String get homeTitle => isEs ? 'Ver agenda' : 'Open calendar';
  String get settings => isEs ? 'Ajustes' : 'Settings';
  String get language => isEs ? 'Idioma' : 'Language';
  String get theme => isEs ? 'Tema' : 'Theme';
  String get themeSystem => isEs ? 'Sistema' : 'System';
  String get themeLight => isEs ? 'Claro' : 'Light';
  String get themeDark => isEs ? 'Oscuro' : 'Dark';
  String get spanish => 'Español';
  String get english => 'English';
  String get cancel => isEs ? 'Cancelar' : 'Cancel';
  String get delete => isEs ? 'Eliminar' : 'Delete';
  String get save => isEs ? 'Guardar' : 'Save';
  String get saved => isEs ? 'Guardado' : 'Saved';
  String get back => isEs ? 'Volver' : 'Back';
  String get nextMonth => isEs ? 'Mes siguiente' : 'Next month';
  String get previousMonth => isEs ? 'Mes anterior' : 'Previous month';
  String get nextDay => isEs ? 'Día siguiente' : 'Next day';
  String get previousDay => isEs ? 'Día anterior' : 'Previous day';
  String get today => isEs ? 'Hoy' : 'Today';
  String get search => isEs ? 'Buscar' : 'Search';
  String get clear => isEs ? 'Limpiar' : 'Clear';

  // Agenda
  String get agenda => isEs ? 'Agenda' : 'Calendar';
  String get newAppointment => isEs ? 'Nueva cita' : 'New appointment';
  String get editAppointment => isEs ? 'Editar cita' : 'Edit appointment';
  String get appointmentsEmpty =>
      isEs ? 'Sin citas este día' : 'No appointments this day';
  String get appointmentsEmptyHint => isEs
      ? 'Toca + para agendar tu primera cita de este día.'
      : 'Tap + to schedule your first appointment of the day.';
  String get noAppointmentsYet =>
      isEs ? 'Aún no hay citas en la agenda' : 'No appointments yet';
  String get noAppointmentsYetHint => isEs
      ? 'Crea una cita y te avisaremos antes de que empiece.'
      : 'Create an appointment and we will remind you before it starts.';
  String appointmentsCount(int count) => isEs
      ? (count == 1 ? '1 cita' : '$count citas')
      : (count == 1 ? '1 appointment' : '$count appointments');
  String get dayIncome => isEs ? 'Del día' : 'Day total';

  // Cita
  String get appointment => isEs ? 'Cita' : 'Appointment';
  String get client => isEs ? 'Cliente' : 'Client';
  String get clientName => isEs ? 'Nombre del cliente' : 'Client name';
  String get phone => isEs ? 'Teléfono' : 'Phone';
  String get phoneHint =>
      isEs ? 'Para el recordatorio por WhatsApp' : 'For the WhatsApp reminder';
  String get service => isEs ? 'Servicio' : 'Service';
  String get serviceHint =>
      isEs ? 'Corte, color, sesión…' : 'Cut, color, session…';
  String get price => isEs ? 'Precio' : 'Price';
  String get currency => isEs ? 'Moneda' : 'Currency';
  String get duration => isEs ? 'Duración' : 'Duration';
  String get date => isEs ? 'Fecha' : 'Date';
  String get startTime => isEs ? 'Hora' : 'Time';
  String get notes => isEs ? 'Notas' : 'Notes';
  String get notesHint =>
      isEs ? 'Detalles, preferencias, indicaciones…' : 'Details, preferences…';
  String get status => isEs ? 'Estado' : 'Status';
  String minutes(int count) => isEs
      ? (count == 1 ? '1 minuto' : '$count minutos')
      : (count == 1 ? '1 minute' : '$count minutes');
  String get saveAppointment => isEs ? 'Guardar cita' : 'Save appointment';
  String get deleteAppointment => isEs ? 'Eliminar cita' : 'Delete appointment';
  String get deleteAppointmentQuestion => isEs
      ? 'Esta cita se eliminará de la agenda.'
      : 'This appointment will be removed from the calendar.';
  String get appointmentSaved => isEs ? 'Cita guardada' : 'Appointment saved';
  String get appointmentDeleted =>
      isEs ? 'Cita eliminada' : 'Appointment deleted';
  String get missingClient =>
      isEs ? 'Ingresa el nombre del cliente' : 'Enter the client name';
  String get missingService =>
      isEs ? 'Ingresa el servicio' : 'Enter the service';
  String get pickClient => isEs ? 'Elegir cliente' : 'Pick client';
  String get clientPicked =>
      isEs ? 'Cliente aplicado a la cita' : 'Client applied to the appointment';
  String get changeStatus => isEs ? 'Cambiar estado' : 'Change status';
  String statusChanged(String status) =>
      isEs ? 'Estado: $status' : 'Status: $status';
  String appointmentTime(DateTime start, DateTime end) {
    String two(int v) => v.toString().padLeft(2, '0');
    final range =
        '${two(start.hour)}:${two(start.minute)}–'
        '${two(end.hour)}:${two(end.minute)}';
    return range;
  }

  // Estados de la cita (etiquetas del modelo)
  String get statusPending => AppointmentStatus.pending.label(isEs);
  String get statusDone => AppointmentStatus.done.label(isEs);
  String get statusCancelled => AppointmentStatus.cancelled.label(isEs);
  String get statusNoShow => AppointmentStatus.noShow.label(isEs);

  // Historial
  String get history => isEs ? 'Historial' : 'History';
  String get historyEmpty =>
      isEs ? 'Aún no hay citas guardadas' : 'No saved appointments yet';
  String get historyEmptyHint => isEs
      ? 'Las citas que agendes aparecerán aquí.'
      : 'The appointments you schedule will appear here.';
  String get searchAppointments =>
      isEs ? 'Buscar por cliente o servicio' : 'Search by client or service';
  String get filterAll => isEs ? 'Todas' : 'All';
  String get noSearchResults => isEs ? 'Sin resultados' : 'No results';

  // Clientes
  String get clients => isEs ? 'Clientes' : 'Clients';
  String get clientsEmpty =>
      isEs ? 'Aún no hay clientes guardados' : 'No saved clients yet';
  String get clientsEmptyHint => isEs
      ? 'Guarda a tus clientes para agendarlos en dos toques.'
      : 'Save your clients to schedule them in two taps.';
  String get searchClients => isEs ? 'Buscar cliente' : 'Search client';
  String get newClient => isEs ? 'Nuevo cliente' : 'New client';
  String get editClient => isEs ? 'Editar cliente' : 'Edit client';
  String get saveClient => isEs ? 'Guardar cliente' : 'Save client';
  String get deleteClient => isEs ? 'Eliminar cliente' : 'Delete client';
  String get deleteClientQuestion => isEs
      ? 'Este cliente se eliminará del directorio.'
      : 'This client will be removed from the directory.';
  String get scheduleThisClient => isEs ? 'Agendar' : 'Schedule';
  String get clientSaved => isEs ? 'Cliente guardado' : 'Client saved';
  String get missingClientName =>
      isEs ? 'Ingresa el nombre del cliente' : 'Enter the client name';
  String get defaultService => isEs ? 'Servicio habitual' : 'Usual service';
  String clientCount(int count) => isEs
      ? (count == 1 ? '1 cliente' : '$count clientes')
      : (count == 1 ? '1 client' : '$count clients');

  // Reporte mensual (Pro)
  String get report => isEs ? 'Reporte' : 'Report';
  String get reportMonthly => isEs ? 'Reporte mensual' : 'Monthly report';
  String get reportEmpty =>
      isEs ? 'Sin citas este mes' : 'No appointments this month';
  String get reportEmptyHint => isEs
      ? 'Elige otro mes o agenda tu primera cita.'
      : 'Pick another month or schedule your first appointment.';
  String get reportAppointments => isEs ? 'Citas' : 'Appointments';
  String get reportCompleted => isEs ? 'Completadas' : 'Completed';
  String get reportIncome => isEs ? 'Ingresos' : 'Income';
  String get reportPendingIncome => isEs ? 'Por confirmar' : 'To be confirmed';
  String get reportByClient => isEs ? 'Por cliente' : 'By client';
  // Sección "Por cliente": solo cuenta citas completadas, así que el
  // vacío habla de ingresos, no de clientes (que sí pueden haber).
  String get reportNoClients => isEs
      ? 'Sin ingresos por cliente este mes'
      : 'No income by client this month';
  String get reportNoIncome =>
      isEs ? 'Sin ingresos completados' : 'No completed income';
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

  // Logo (Pro)
  String get logo => isEs ? 'Logo' : 'Logo';
  String get logoPick =>
      isEs ? 'Elegir logo de la galería' : 'Pick logo from gallery';
  String get logoRemove => isEs ? 'Quitar logo' : 'Remove logo';
  String get logoSaved => isEs ? 'Logo guardado' : 'Logo saved';
  String get logoRemoved => isEs ? 'Logo eliminado' : 'Logo removed';
  String get logoHint => isEs
      ? 'Tu marca encabeza el PDF de confirmación.'
      : 'Your brand heads the confirmation PDF.';
  String get logoPickFailed =>
      isEs ? 'No se pudo abrir la galería' : 'Could not open the gallery';

  // Respaldo (gratis)
  String get backup => isEs ? 'Respaldo' : 'Backup';
  String get backupExport => isEs ? 'Exportar respaldo' : 'Export backup';
  String get backupImport => isEs ? 'Importar respaldo' : 'Import backup';
  String get backupHint => isEs
      ? 'Agenda, clientes, licencia y ajustes en un archivo.'
      : 'Calendar, clients, license and settings in one file.';
  String get backupExported =>
      isEs ? 'Respaldo listo para compartir' : 'Backup ready to share';
  String get backupImported => isEs ? 'Respaldo restaurado' : 'Backup restored';
  String get backupInvalid => isEs
      ? 'Ese archivo no es un respaldo de Citas y turnos.'
      : 'That file is not an Appointments backup.';
  String get backupReplaceQuestion => isEs
      ? 'Se reemplazará todo lo guardado en este dispositivo por el '
            'contenido del respaldo. ¿Continuar?'
      : 'Everything stored on this device will be replaced by the '
            'backup contents. Continue?';
  String get backupFailed =>
      isEs ? 'No se pudo completar la operación' : 'The operation failed';

  // WhatsApp — detalles (gratis)
  String get sendWhatsApp => isEs ? 'Enviar por WhatsApp' : 'Send on WhatsApp';
  String get whatsappUnavailable =>
      isEs ? 'No se pudo abrir WhatsApp' : 'Could not open WhatsApp';
  String whatsappDetailsMessage({
    required String client,
    required String service,
    required String when,
  }) => isEs
      ? 'Hola $client, te confirmamos tu cita: $service el $when. '
            '¡Nos vemos!'
      : 'Hi $client, this confirms your appointment: $service on '
            '$when. See you soon!';

  // Recordatorio por WhatsApp (Pro)
  String get whatsappReminder =>
      isEs ? 'Recordatorio por WhatsApp' : 'WhatsApp reminder';
  String get whatsappReminderHint => isEs
      ? 'Envía al cliente el aviso de su próxima cita.'
      : 'Send the client a heads-up about their upcoming appointment.';
  String whatsappReminderMessage({
    required String client,
    required String service,
    required String when,
    required String business,
  }) => isEs
      ? 'Hola $client, te recordamos tu cita'
            '${business.isEmpty ? '' : ' en $business'}: $service el $when. '
            '¿Te confirmas?'
      : 'Hi $client, this is a reminder of your appointment'
            '${business.isEmpty ? '' : ' at $business'}: $service on $when. '
            'Can you confirm?';
  String get reminderNeedsFuture => isEs
      ? 'Solo se envía recordatorios de citas futuras.'
      : 'Reminders can only be sent for future appointments.';

  // Recordatorio por notificación (gratis)
  String get reminder => isEs ? 'Recordatorio' : 'Reminder';
  String get reminderHint => isEs
      ? 'Aviso en el teléfono antes de cada cita.'
      : 'Phone alert before every appointment.';
  String get reminderEnable =>
      isEs ? 'Avisarme antes de cada cita' : 'Alert me before each appointment';
  // Los chips mezclan minutos y horas (5 min … 2 h), por eso el
  // rótulo no habla solo de minutos.
  String get reminderMinutes =>
      isEs ? 'Antelación del aviso' : 'Remind me before';
  String get reminderEnabled => isEs
      ? 'Aviso activo: te avisaremos antes de cada cita.'
      : 'Reminder on: we will alert you before every appointment.';
  String get reminderOff => isEs ? 'Avisos desactivados.' : 'Alerts are off.';
  String get reminderPermissionNeeded => isEs
      ? 'Activa el permiso de notificaciones para recibir los avisos.'
      : 'Allow notifications to receive the alerts.';
  String reminderScheduled(int minutes) => isEs
      ? 'Aviso programado: $minutes minutos antes'
      : 'Reminder scheduled: $minutes minutes before';

  // PDF de confirmación (Pro)
  String get confirmationPdf =>
      isEs ? 'PDF de confirmación' : 'Confirmation PDF';
  String get confirmationPdfHint => isEs
      ? 'Comparte la cita con tu marca y tus datos.'
      : 'Share the appointment with your brand and details.';
  String get confirmationPdfReady =>
      isEs ? 'PDF listo para compartir' : 'PDF ready to share';
  String get confirmationPdfTitle =>
      isEs ? 'Confirmación de cita' : 'Appointment confirmation';
  String get pdfPrint => isEs ? 'Imprimir' : 'Print';
  String get business => isEs ? 'Negocio' : 'Business';
  String get businessNameHint => isEs
      ? 'Tu nombre o el del salón (aparece en el PDF)'
      : 'Your name or the salon’s (appears on the PDF)';
  String get businessPhone => isEs ? 'Teléfono del negocio' : 'Business phone';

  // Exportar a CSV (Pro)
  String get exportCsv => isEs ? 'Exportar a CSV' : 'Export to CSV';
  String get exportCsvHint => isEs
      ? 'Archivo para el contador (Excel o Google Sheets).'
      : 'File for your accountant (Excel or Google Sheets).';
  String get exportCsvDone =>
      isEs ? 'CSV listo para compartir' : 'CSV ready to share';
  String get exportCsvEmpty => isEs
      ? 'Aún no hay citas que exportar.'
      : 'No appointments to export yet.';

  // Pro
  String get pro => isEs ? 'Pro' : 'Pro';
  String get proTitle => isEs ? 'Citas y turnos Pro' : 'Appointments Pro';
  String get proUnlockTitle => isEs ? 'Desbloquea Pro' : 'Unlock Pro';
  String get proPrice => isEs ? '2 USD · pago único' : 'USD 2 · one-time';
  String get proPriceHint => isEs
      ? 'Un solo pago. Sin suscripciones.'
      : 'One single payment. No subscriptions.';
  String get proFeatureWhatsApp => isEs
      ? 'Recordatorios por WhatsApp a tus clientes'
      : 'WhatsApp reminders to your clients';
  String get proFeaturePdf => isEs
      ? 'PDF de confirmación con tu logo'
      : 'Confirmation PDF with your logo';
  String get proFeatureReport => isEs
      ? 'Reporte mensual de ingresos con CSV'
      : 'Monthly income report with CSV';
  String get proFeatureLogo =>
      isEs ? 'Tu logo en cada PDF' : 'Your logo on every PDF';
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
  String get license => isEs ? 'Licencia' : 'License';
  String get licenseActive => isEs ? 'Licencia activa' : 'Active license';
  String get licenseFree => isEs ? 'Versión gratis' : 'Free version';
  String get upgradeToPro => isEs ? 'Mejorar a Pro' : 'Upgrade to Pro';
  String get about => isEs ? 'Acerca de' : 'About';
  String get aboutHint => isEs
      ? 'Tus citas y clientes viven solo en este dispositivo. Haz un '
            'respaldo para no perderlos.'
      : 'Your appointments and clients live only on this device. Make '
            'a backup so you never lose them.';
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
