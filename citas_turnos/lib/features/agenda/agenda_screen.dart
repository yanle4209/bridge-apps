import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/notifications/appointment_reminder.dart';
import '../../core/pdf/confirmation_pdf.dart';
import '../../core/share/whatsapp.dart';
import '../../core/storage/appointment_store.dart';
import '../../core/storage/backup_store.dart';
import '../../core/storage/client_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';
import '../../models/appointment.dart';
import '../appointment/appointment_form_screen.dart';
import '../clients/clients_screen.dart';
import '../history/appointments_history_screen.dart';
import '../pro/paywall_screen.dart';
import '../report/monthly_report_screen.dart';
import '../settings/settings_screen.dart';

/// Agenda del día: navega entre días, lista las citas con su estado y
/// da acceso al resto de pantallas. Es la pantalla principal de la app.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({
    super.key,
    required this.settings,
    required this.store,
    required this.clients,
    required this.pro,
    required this.logo,
    required this.backup,
    required this.config,
  });

  final SettingsStore settings;
  final AppointmentStore store;
  final ClientStore clients;
  final ProStore pro;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _day = DateTime(now.year, now.month, now.day);
  }

  List<Appointment> get _appointments => widget.store.forDay(_day);

  void _goToDay(DateTime day) {
    setState(() => _day = day);
  }

  void _shiftDay(int days) {
    _goToDay(_day.add(Duration(days: days)));
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    _goToDay(DateTime(picked.year, picked.month, picked.day));
  }

  void _goToday() {
    final now = DateTime.now();
    _goToDay(DateTime(now.year, now.month, now.day));
  }

  bool get _isToday {
    final now = DateTime.now();
    return _day.year == now.year &&
        _day.month == now.month &&
        _day.day == now.day;
  }

  /// Abre el formulario para una cita nueva o existente y recarga la
  /// agenda al volver (la pantalla se encarga de guardar).
  Future<void> _openForm({Appointment? appointment}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppointmentFormScreen(
          store: widget.store,
          clients: widget.clients,
          pro: widget.pro,
          config: widget.config,
          settings: widget.settings,
          appointment: appointment,
          initialDay: _day,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppointmentsHistoryScreen(
          store: widget.store,
          clients: widget.clients,
          pro: widget.pro,
          config: widget.config,
          settings: widget.settings,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openClients() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ClientsScreen(store: widget.clients),
      ),
    );
    if (mounted) setState(() {});
  }

  /// Garantiza la licencia Pro antes de abrir una función reservada.
  /// Devuelve `true` si Pro está activo (o lo acaba de activar).
  Future<bool> _requirePro() async {
    if (widget.pro.isPro) return true;
    final activated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => PaywallScreen(pro: widget.pro)),
    );
    return activated == true && mounted;
  }

  Future<void> _openReport() async {
    if (!await _requirePro() || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MonthlyReportScreen(store: widget.store),
      ),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          pro: widget.pro,
          logo: widget.logo,
          backup: widget.backup,
          config: widget.config,
          appointments: widget.store,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _delete(Appointment appointment) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.deleteAppointment),
        content: Text(s.deleteAppointmentQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AppointmentReminder.cancel(appointment);
    await widget.store.remove(appointment.id);
    if (!mounted) return;
    setState(() {});
    messenger.showSnackBar(SnackBar(content: Text(s.appointmentDeleted)));
  }

  Future<void> _changeStatus(
    Appointment appointment,
    AppointmentStatus status,
  ) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    appointment.status = status;
    await widget.store.save(appointment);
    // Cancelar la cita deja sin efecto su aviso programado.
    if (status == AppointmentStatus.cancelled) {
      await AppointmentReminder.cancel(appointment);
    } else if (widget.config.reminderEnabled) {
      await AppointmentReminder.schedule(
        appointment,
        minutes: widget.config.reminderMinutes,
        isEs: s.isEs,
        businessName: widget.config.businessName,
      );
    }
    if (!mounted) return;
    setState(() {});
    messenger.showSnackBar(
      SnackBar(content: Text(s.statusChanged(status.label(s.isEs)))),
    );
  }

  /// Cuándo queda la cita, legible para un mensaje de WhatsApp.
  String _whenLabel(AppStrings s, Appointment appointment) {
    final locale = s.isEs ? 'es' : 'en';
    return DateFormat.MMMEd(locale).add_jm().format(appointment.start);
  }

  /// Abre WhatsApp con los datos de la cita ya escritos (gratis).
  Future<void> _shareWhatsApp(Appointment appointment) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sent = await openWhatsApp(
      phone: appointment.clientPhone,
      message: s.whatsappDetailsMessage(
        client: appointment.clientName,
        service: appointment.service,
        when: _whenLabel(s, appointment),
      ),
    );
    if (!mounted) return;
    if (!sent) {
      messenger.showSnackBar(SnackBar(content: Text(s.whatsappUnavailable)));
    }
  }

  /// Recordatorio por WhatsApp (Pro): el mismo mensaje pensado para
  /// avisar al cliente con antelación.
  Future<void> _sendReminderWhatsApp(Appointment appointment) async {
    if (!await _requirePro() || !mounted) return;
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!appointment.start.isAfter(DateTime.now())) {
      messenger.showSnackBar(SnackBar(content: Text(s.reminderNeedsFuture)));
      return;
    }
    final sent = await openWhatsApp(
      phone: appointment.clientPhone,
      message: s.whatsappReminderMessage(
        client: appointment.clientName,
        service: appointment.service,
        when: _whenLabel(s, appointment),
        business: widget.config.businessName,
      ),
    );
    if (!mounted) return;
    if (!sent) {
      messenger.showSnackBar(SnackBar(content: Text(s.whatsappUnavailable)));
    }
  }

  /// PDF de confirmación con la marca del negocio (Pro): se comparte
  /// por el canal que el usuario elija (WhatsApp, correo, guardar…).
  Future<void> _sharePdf(Appointment appointment) async {
    if (!await _requirePro() || !mounted) return;
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final logoBytes = await widget.logo.load();
      final doc = await ConfirmationPdf.build(
        appointment,
        s,
        logo: logoBytes,
        businessName: widget.config.businessName,
        businessPhone: widget.config.businessPhone,
      );
      final bytes = await doc.save();
      final safeName = appointment.clientName
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(' ', '_');
      final stamp =
          '${appointment.start.year}-'
          '${appointment.start.month.toString().padLeft(2, '0')}-'
          '${appointment.start.day.toString().padLeft(2, '0')}';
      await Printing.sharePdf(
        bytes: bytes,
        filename:
            'cita_${safeName.isEmpty ? 'confirmacion' : safeName}_$stamp.pdf',
      );
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.confirmationPdfReady)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupFailed)));
    }
  }

  /// Punto único de entrada del menú de cada cita.
  void _onMenuSelected(String action, Appointment appointment) {
    switch (action) {
      case 'status':
        _showStatusSheet(appointment);
      case 'whatsapp':
        _shareWhatsApp(appointment);
      case 'reminder':
        _sendReminderWhatsApp(appointment);
      case 'pdf':
        _sharePdf(appointment);
      case 'delete':
        _delete(appointment);
    }
  }

  void _showStatusSheet(Appointment appointment) {
    final s = AppStrings.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                s.changeStatus,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            for (final status in AppointmentStatus.values)
              ListTile(
                leading: Icon(_statusIcon(status)),
                title: Text(status.label(s.isEs)),
                trailing: appointment.status == status
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _changeStatus(appointment, status);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  static IconData _statusIcon(AppointmentStatus status) => switch (status) {
    AppointmentStatus.pending => Icons.schedule,
    AppointmentStatus.done => Icons.check_circle_outline,
    AppointmentStatus.cancelled => Icons.cancel_outlined,
    AppointmentStatus.noShow => Icons.person_off_outlined,
  };

  static Color _statusColor(AppointmentStatus status) => switch (status) {
    AppointmentStatus.pending => AppPalette.statusBySchedule,
    AppointmentStatus.done => AppPalette.statusOpen,
    AppointmentStatus.cancelled => AppPalette.error,
    AppointmentStatus.noShow => AppPalette.inkMute,
  };

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final appointments = _appointments;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.agenda),
        actions: [
          IconButton(
            tooltip: s.history,
            icon: const Icon(Icons.history),
            onPressed: _openHistory,
          ),
          IconButton(
            tooltip: s.clients,
            icon: const Icon(Icons.people_outline),
            onPressed: _openClients,
          ),
          IconButton(
            tooltip: s.reportMonthly,
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: _openReport,
          ),
          IconButton(
            tooltip: s.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(s.newAppointment),
      ),
      body: Column(
        children: [
          // Navegación de día: siempre visible, un toque por salto.
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: s.previousDay,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shiftDay(-1),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDay,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(
                            _dayLabel(s),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _dateLabel(s),
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.nextDay,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shiftDay(1),
                ),
              ],
            ),
          ),
          if (!_isToday)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: TextButton(onPressed: _goToday, child: Text(s.today)),
            ),
          // Resumen del día: cuántas citas y cuánto se lleva completado.
          if (appointments.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Text(
                    s.appointmentsCount(appointments.length),
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (_dayIncome(appointments) > 0)
                    Text(
                      '${s.dayIncome}: '
                      '${Money(appointments.first.currency, isEs: s.isEs).format(_dayIncome(appointments))}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: appointments.isEmpty
                ? _EmptyAgenda(s: s, onAdd: () => _openForm())
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: appointments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];
                      return _AppointmentCard(
                        appointment: appointment,
                        statusColor: _statusColor(appointment.status),
                        statusIcon: _statusIcon(appointment.status),
                        isPro: widget.pro.isPro,
                        onTap: () => _openForm(appointment: appointment),
                        onMenu: (action) =>
                            _onMenuSelected(action, appointment),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Ingresos del día: suma las citas completadas (las demás no cuentan
  /// hasta que se marcan como tales).
  double _dayIncome(List<Appointment> appointments) {
    var total = 0.0;
    for (final appointment in appointments) {
      if (appointment.status == AppointmentStatus.done) {
        total += appointment.price;
      }
    }
    return total;
  }

  String _dayLabel(AppStrings s) {
    if (_isToday) return s.today;
    final weekday = DateFormat.EEEE(s.isEs ? 'es' : 'en').format(_day);
    final cap = weekday[0].toUpperCase() + weekday.substring(1);
    return cap;
  }

  String _dateLabel(AppStrings s) {
    final locale = s.isEs ? 'es_DO' : 'en_US';
    return DateFormat.yMMMMEEEEd(locale).format(_day);
  }
}

class _EmptyAgenda extends StatelessWidget {
  const _EmptyAgenda({required this.s, required this.onAdd});

  final AppStrings s;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available, size: 64, color: scheme.outline),
            const SizedBox(height: 16),
            Text(
              s.appointmentsEmpty,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              s.appointmentsEmptyHint,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(s.newAppointment),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.statusColor,
    required this.statusIcon,
    required this.isPro,
    required this.onTap,
    required this.onMenu,
  });

  final Appointment appointment;
  final Color statusColor;
  final IconData statusIcon;
  final bool isPro;
  final VoidCallback onTap;

  /// Acción elegida en el menú: status / whatsapp / reminder / pdf /
  /// delete. La pantalla padre se encarga del Pro y del resto.
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final time = s.appointmentTime(appointment.start, appointment.end);
    final money = Money(appointment.currency, isEs: s.isEs);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hora de la cita: la columna que se escanea primero.
              SizedBox(
                width: 56,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      time.split('–').first,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      time.split('–').last,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.clientName.isEmpty
                          ? s.appointment
                          : appointment.clientName,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (appointment.service.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        appointment.service,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Estado con color: se distingue de un vistazo.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 13, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                appointment.status.label(s.isEs),
                                style: textTheme.labelSmall?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (appointment.price > 0)
                          Text(
                            money.format(appointment.price),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: s.changeStatus,
                onSelected: onMenu,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'status',
                    child: ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: Text(s.changeStatus),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'whatsapp',
                    child: ListTile(
                      leading: const Icon(Icons.chat_outlined),
                      title: Text(s.sendWhatsApp),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reminder',
                    child: ListTile(
                      leading: Icon(
                        isPro
                            ? Icons.notification_important_outlined
                            : Icons.workspace_premium_outlined,
                      ),
                      title: Text(s.whatsappReminder),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'pdf',
                    child: ListTile(
                      leading: Icon(
                        isPro
                            ? Icons.picture_as_pdf_outlined
                            : Icons.workspace_premium_outlined,
                      ),
                      title: Text(s.confirmationPdf),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline, color: scheme.error),
                      title: Text(s.delete),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
