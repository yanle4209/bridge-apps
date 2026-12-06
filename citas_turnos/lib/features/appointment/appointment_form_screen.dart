import 'package:material_ui/material_ui.dart';

import '../../core/notifications/appointment_reminder.dart';
import '../../core/storage/appointment_store.dart';
import '../../core/storage/client_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/appointment.dart';
import '../../models/client.dart';
import '../clients/clients_screen.dart';

/// Formulario para crear o editar una cita: cliente, servicio, precio,
/// fecha y hora, duración, estado y notas. Al guardar se programa el
/// recordatorio (notificación local gratis).
class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({
    super.key,
    required this.store,
    required this.clients,
    required this.pro,
    required this.config,
    required this.settings,
    this.appointment,
    required this.initialDay,
  });

  final AppointmentStore store;
  final ClientStore clients;
  final ProStore pro;
  final ConfigStore config;
  final SettingsStore settings;

  /// Cita a editar, o `null` para crear una nueva.
  final Appointment? appointment;

  /// Día sobre el que se creó la cita nueva (la agenda pide el día).
  final DateTime initialDay;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  late final TextEditingController _clientCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _serviceCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _notesCtrl;

  late DateTime _start;
  late int _duration;
  late Currency _currency;
  late AppointmentStatus _status;
  String _clientId = '';

  static const _durations = [15, 30, 45, 60, 90, 120];

  bool get _isEditing => widget.appointment != null;

  @override
  void initState() {
    super.initState();
    final appointment = widget.appointment;
    _clientCtrl = TextEditingController(text: appointment?.clientName ?? '');
    _phoneCtrl = TextEditingController(text: appointment?.clientPhone ?? '');
    _serviceCtrl = TextEditingController(text: appointment?.service ?? '');
    _priceCtrl = TextEditingController(
      text: appointment == null || appointment.price == 0
          ? ''
          : _priceText(appointment.price),
    );
    _notesCtrl = TextEditingController(text: appointment?.notes ?? '');
    _start = appointment?.start ?? _defaultStartForDay();
    _duration = appointment?.durationMinutes ?? 30;
    _currency = appointment?.currency ?? Currency.dop;
    _status = appointment?.status ?? AppointmentStatus.pending;
    _clientId = appointment?.clientId ?? '';
  }

  @override
  void dispose() {
    _clientCtrl.dispose();
    _phoneCtrl.dispose();
    _serviceCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  static String _priceText(double price) {
    final fixed = price.toStringAsFixed(2);
    return fixed.endsWith('.00') ? fixed.substring(0, fixed.length - 3) : fixed;
  }

  /// Hora por defecto de una cita nueva en el día elegido por la
  /// agenda: si es hoy, la hora actual redondeada al siguiente
  /// múltiplo de 30; si es otro día, media tarde.
  DateTime _defaultStartForDay() {
    final now = DateTime.now();
    final isToday =
        _initialDay.year == now.year &&
        _initialDay.month == now.month &&
        _initialDay.day == now.day;
    if (isToday) return defaultStart();
    return DateTime(
      _initialDay.year,
      _initialDay.month,
      _initialDay.day,
      15,
      0,
    );
  }

  DateTime get _initialDay => widget.initialDay;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  /// Abre el directorio de clientes y, si se elige uno, rellena los
  /// datos de la cita con su contacto y servicio habitual.
  Future<void> _pickClient() async {
    final client = await Navigator.of(context).push<Client>(
      MaterialPageRoute<Client>(
        builder: (_) => ClientsScreen(store: widget.clients, pickMode: true),
      ),
    );
    if (client == null || !mounted) return;
    setState(() {
      _clientCtrl.text = client.name;
      _phoneCtrl.text = client.phone;
      _clientId = client.id;
      if (client.defaultService.isNotEmpty) {
        _serviceCtrl.text = client.defaultService;
      }
      if (client.defaultPrice > 0) {
        _priceCtrl.text = _priceText(client.defaultPrice);
        _currency = client.currency;
      }
    });
    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.clientPicked)));
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    if (_clientCtrl.text.trim().isEmpty) {
      _showError(s.missingClient);
      return;
    }
    if (_serviceCtrl.text.trim().isEmpty) {
      _showError(s.missingService);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);

    final appointment =
        widget.appointment ??
        Appointment(start: _start, createdAt: DateTime.now());
    appointment.clientName = _clientCtrl.text.trim();
    appointment.clientPhone = _phoneCtrl.text.trim();
    appointment.service = _serviceCtrl.text.trim();
    appointment.price =
        double.tryParse(_priceCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    appointment.currency = _currency;
    appointment.notes = _notesCtrl.text.trim();
    appointment.status = _status;
    appointment.durationMinutes = _duration;
    appointment.clientId = _clientId;
    appointment.start = _start;

    // El directorio se alimenta solo: el cliente que se teclea aquí
    // queda guardado (o enlazado si ya existía), con el id en la cita
    // para poder rellenar la próxima en dos toques.
    _clientId = await widget.clients.linkAppointmentClient(
      appointment,
      clientId: _clientId,
    );
    appointment.clientId = _clientId;

    await widget.store.save(appointment);

    // Recordatorio: se programa si está activo; si no, se cancela el
    // que pudiera quedar de antes para no dejar avisos huérfanos.
    if (widget.config.reminderEnabled) {
      await AppointmentReminder.ensurePermission();
      await AppointmentReminder.schedule(
        appointment,
        minutes: widget.config.reminderMinutes,
        isEs: s.isEs,
        businessName: widget.config.businessName,
      );
    } else {
      await AppointmentReminder.cancel(appointment);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(s.appointmentSaved)));
  }

  Future<void> _delete() async {
    final s = AppStrings.of(context);
    final appointment = widget.appointment;
    if (appointment == null) return;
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
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(s.appointmentDeleted)));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _dateLabel(AppStrings s) {
    final months = s.isEs
        ? const [
            'ene',
            'feb',
            'mar',
            'abr',
            'may',
            'jun',
            'jul',
            'ago',
            'sep',
            'oct',
            'nov',
            'dic',
          ]
        : const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];
    // Se muestra sin año para ahorrar espacio: el formulario siempre
    // arranca en el día que marca la agenda.
    return '${_start.day} ${months[_start.month - 1]}';
  }

  String _timeLabel() {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(_start.hour)}:${two(_start.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? s.editAppointment : s.newAppointment),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: s.deleteAppointment,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Cliente: campo libre con atajo al directorio.
          TextField(
            controller: _clientCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: s.clientName,
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: IconButton(
                tooltip: s.pickClient,
                icon: const Icon(Icons.contacts_outlined),
                onPressed: _pickClient,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: s.phone,
              hintText: '809-555-0100',
              helperText: s.phoneHint,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _serviceCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: s.service,
              hintText: s.serviceHint,
              prefixIcon: const Icon(Icons.content_cut_outlined),
            ),
          ),
          const SizedBox(height: 16),
          // Precio y moneda en la misma fila.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: s.price,
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<Currency>(
                  initialValue: _currency,
                  decoration: InputDecoration(
                    labelText: s.currency,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                  items: [
                    for (final currency in Currency.values)
                      DropdownMenuItem(
                        value: currency,
                        child: Text('${currency.symbol} ${currency.code}'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _currency = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Fecha y hora: dos campos que abren sus selectores.
          Row(
            children: [
              Expanded(
                child: _SelectorField(
                  label: s.date,
                  value: _dateLabel(s),
                  icon: Icons.calendar_today_outlined,
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SelectorField(
                  label: s.startTime,
                  value: _timeLabel(),
                  icon: Icons.schedule,
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(s.duration, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in _durations)
                ChoiceChip(
                  label: Text(s.minutes(value)),
                  selected: _duration == value,
                  onSelected: (_) => setState(() => _duration = value),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(s.status, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in AppointmentStatus.values)
                ChoiceChip(
                  label: Text(status.label(s.isEs)),
                  selected: _status == status,
                  avatar: Icon(_statusIcon(status), size: 16),
                  onSelected: (_) => setState(() => _status = status),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: s.notes,
              hintText: s.notesHint,
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.notes_outlined),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(s.saveAppointment),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _statusIcon(AppointmentStatus status) => switch (status) {
    AppointmentStatus.pending => Icons.schedule,
    AppointmentStatus.done => Icons.check_circle_outline,
    AppointmentStatus.cancelled => Icons.cancel_outlined,
    AppointmentStatus.noShow => Icons.person_off_outlined,
  };
}

/// Campo de solo lectura que abre un selector al tocarlo (fecha y
/// hora): evita teclear y garantiza un formato válido.
class _SelectorField extends StatelessWidget {
  const _SelectorField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        child: Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}
