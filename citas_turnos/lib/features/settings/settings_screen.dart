import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/notifications/appointment_reminder.dart';
import '../../core/storage/appointment_store.dart';
import '../../core/storage/backup_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../pro/paywall_screen.dart';

/// Ajustes: preferencias, datos del negocio, recordatorio de citas
/// (gratis), funciones Pro (licencia y logo) y respaldo.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.pro,
    required this.logo,
    required this.backup,
    required this.config,
    required this.appointments,
  });

  final SettingsStore settings;
  final ProStore pro;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;
  final AppointmentStore appointments;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _reminderOptions = [5, 10, 15, 30, 60, 120];

  bool _hasLogo = false;
  late final TextEditingController _businessNameCtrl;
  late final TextEditingController _businessPhoneCtrl;

  @override
  void initState() {
    super.initState();
    _businessNameCtrl = TextEditingController(text: widget.config.businessName);
    _businessPhoneCtrl = TextEditingController(
      text: widget.config.businessPhone,
    );
    // El logo se consulta de forma asíncrona al abrir.
    widget.logo.exists().then((value) {
      if (mounted) setState(() => _hasLogo = value);
    });
  }

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _businessPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveBusiness() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await widget.config.setBusinessName(_businessNameCtrl.text);
    await widget.config.setBusinessPhone(_businessPhoneCtrl.text);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(s.saved)));
  }

  /// Activa o desactiva el aviso antes de cada cita, pidiendo el
  /// permiso de notificaciones en Android 13+ y reprogramando los
  /// avisos de las citas futuras.
  Future<void> _setReminder(bool value) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (value) {
      final granted = await AppointmentReminder.ensurePermission();
      if (!granted) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.reminderPermissionNeeded)),
        );
        return;
      }
    }
    await widget.config.setReminderEnabled(value);
    await _reschedule();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _setReminderMinutes(int minutes) async {
    await widget.config.setReminderMinutes(minutes);
    await _reschedule();
    if (mounted) setState(() {});
  }

  /// Reprograma los avisos con la configuración actual (o los quita
  /// si el aviso está desactivado).
  Future<void> _reschedule() async {
    final s = AppStrings.of(context);
    if (!widget.config.reminderEnabled) {
      await AppointmentReminder.cancelAll();
      return;
    }
    await AppointmentReminder.rescheduleAll(
      widget.appointments.load(),
      minutes: widget.config.reminderMinutes,
      isEs: s.isEs,
      businessName: widget.config.businessName,
    );
  }

  Future<void> _pickLogo() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 90,
      );
      if (picked == null) return;
      await widget.logo.save(await picked.readAsBytes());
      if (!mounted) return;
      setState(() => _hasLogo = true);
      messenger.showSnackBar(SnackBar(content: Text(s.logoSaved)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.logoPickFailed)));
    }
  }

  Future<void> _removeLogo() async {
    final s = AppStrings.of(context);
    await widget.logo.clear();
    if (!mounted) return;
    setState(() => _hasLogo = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.logoRemoved)));
  }

  Future<void> _openPaywall() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final activated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => PaywallScreen(pro: widget.pro)),
    );
    if (!mounted) return;
    setState(() {});
    if (activated == true || widget.pro.isPro) {
      messenger.showSnackBar(SnackBar(content: Text(s.proActivated)));
    }
  }

  /// Escribe el respaldo en un archivo temporal y lo abre en el
  /// selector de compartir del sistema.
  Future<void> _exportBackup() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await widget.backup.exportJson();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/citas_turnos-respaldo.json');
      await file.writeAsString(json, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: s.backup),
      );
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupExported)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupFailed)));
    }
  }

  /// Elige un archivo de respaldo y, tras confirmar, reemplaza todos
  /// los datos del dispositivo por los del archivo.
  Future<void> _importBackup() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return;
    final picked = files.single;
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.backupImport),
        content: Text(s.backupReplaceQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.backupImport),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final ok = await widget.backup.importJson(
        utf8.decode(await picked.readAsBytes()),
      );
      if (!mounted) return;
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(s.backupInvalid)));
        return;
      }
      // Con las citas restauradas hay que volver a programar sus
      // avisos; el resto del estado lo recarga el oyente.
      await AppointmentReminder.cancelAll();
      if (widget.config.reminderEnabled) {
        await AppointmentReminder.rescheduleAll(
          widget.appointments.load(),
          minutes: widget.config.reminderMinutes,
          isEs: s.isEs,
          businessName: widget.config.businessName,
        );
      }
      widget.settings.reload();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.showSnackBar(SnackBar(content: Text(s.backupImported)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isPro = widget.pro.isPro;

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottomInset),
        children: [
          _SectionHeader(title: s.theme),
          RadioGroup<ThemeMode>(
            groupValue: widget.settings.themeMode,
            onChanged: (mode) {
              if (mode != null) widget.settings.setThemeMode(mode);
            },
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text(s.themeSystem),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text(s.themeLight),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text(s.themeDark),
                ),
              ],
            ),
          ),
          const Divider(),
          _SectionHeader(title: s.language),
          RadioGroup<String>(
            groupValue: widget.settings.locale.languageCode,
            onChanged: (code) {
              if (code != null) widget.settings.setLocale(Locale(code));
            },
            child: Column(
              children: [
                RadioListTile<String>(value: 'es', title: Text(s.spanish)),
                RadioListTile<String>(value: 'en', title: Text(s.english)),
              ],
            ),
          ),
          const Divider(),
          // Datos del negocio: encabezan el PDF de confirmación y
          // firman el recordatorio por WhatsApp.
          _SectionHeader(title: s.business),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _businessNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: s.business,
                hintText: s.businessNameHint,
              ),
              onSubmitted: (_) => _saveBusiness(),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _businessPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: s.businessPhone,
                hintText: '809-555-0100',
              ),
              onSubmitted: (_) => _saveBusiness(),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
          // Aviso antes de cada cita: gratis, es la función principal.
          _SectionHeader(title: s.reminder),
          SwitchListTile(
            value: widget.config.reminderEnabled,
            title: Text(s.reminderEnable),
            subtitle: Text(
              widget.config.reminderEnabled ? s.reminderEnabled : s.reminderOff,
            ),
            onChanged: (value) => _setReminder(value),
          ),
          if (widget.config.reminderEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.reminderMinutes,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final minutes in _reminderOptions)
                        ChoiceChip(
                          label: Text(
                            minutes < 60
                                ? '$minutes min'
                                : '${minutes ~/ 60} h',
                          ),
                          selected: widget.config.reminderMinutes == minutes,
                          onSelected: (_) => _setReminderMinutes(minutes),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Divider(),
          // Licencia y funciones Pro: el estado se ve siempre; el logo
          // propio solo se configura con Pro activo.
          _SectionHeader(title: s.license),
          ListTile(
            leading: Icon(
              isPro ? Icons.verified_outlined : Icons.lock_outline,
              color: isPro ? scheme.primary : scheme.onSurfaceVariant,
            ),
            title: Text(isPro ? s.proActivatedBadge : s.upgradeToPro),
            subtitle: Text(isPro ? s.proFooter : s.proPrice),
            trailing: isPro ? null : const Icon(Icons.chevron_right),
            onTap: _openPaywall,
          ),
          if (isPro) ...[
            const Divider(),
            _SectionHeader(title: s.logo),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(_hasLogo ? s.logoRemove : s.logoPick),
              subtitle: Text(s.logoHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: _hasLogo ? _removeLogo : _pickLogo,
            ),
          ],
          const Divider(),
          // Respaldo: siempre disponible, es lo que evita perder datos.
          _SectionHeader(title: s.backup),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: Text(s.backupExport),
            subtitle: Text(s.backupHint),
            onTap: _exportBackup,
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(s.backupImport),
            onTap: _importBackup,
          ),
          const Divider(),
          _SectionHeader(title: s.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(s.appTitle),
            subtitle: Text(s.aboutHint),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
