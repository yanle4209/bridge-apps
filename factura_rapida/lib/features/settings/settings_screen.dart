import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/notifications/reminder.dart';
import '../../core/storage/backup_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/ncf_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../pro/paywall_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.pro,
    required this.logo,
    required this.backup,
    required this.config,
    required this.ncf,
  });

  final SettingsStore settings;
  final ProStore pro;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;
  final NcfStore ncf;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _hasLogo = false;
  late final TextEditingController _paymentLinkCtrl;

  @override
  void initState() {
    super.initState();
    _paymentLinkCtrl = TextEditingController(text: widget.config.paymentLink);
    // El logo se consulta de forma asíncrona al abrir.
    widget.logo.exists().then((value) {
      if (mounted) setState(() => _hasLogo = value);
    });
  }

  @override
  void dispose() {
    _paymentLinkCtrl.dispose();
    super.dispose();
  }

  /// Guarda el enlace de cobro: debe ser https:// para que el QR
  /// abra desde cualquier lector.
  Future<void> _savePaymentLink() async {
    final s = AppStrings.of(context);
    final value = _paymentLinkCtrl.text.trim();
    if (value.isNotEmpty && !value.startsWith('https://')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.paymentLinkInvalid)));
      return;
    }
    await widget.config.setPaymentLink(value);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.saved)));
  }

  /// Activa o desactiva el recordatorio mensual pidiendo el permiso
  /// de notificaciones en Android 13+.
  Future<void> _setReminder(bool value) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (value) {
      final granted = await Reminder.ensurePermission();
      if (!granted) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.reminderPermissionNeeded)),
        );
        return;
      }
    }
    await widget.config.setReminderEnabled(value);
    if (value) await Reminder.schedule(widget.config.reminderDay, s.isEs);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _pickReminderDay() async {
    final s = AppStrings.of(context);
    final day = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: [
          for (var d = 1; d <= 28; d++)
            ListTile(
              title: Text('$d'),
              selected: d == widget.config.reminderDay,
              onTap: () => Navigator.of(sheetContext).pop(d),
            ),
        ],
      ),
    );
    if (day == null) return;
    await widget.config.setReminderDay(day);
    if (widget.config.reminderEnabled) {
      await Reminder.schedule(day, s.isEs);
    }
    if (mounted) setState(() {});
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.logoRemoved)));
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
      final file = File('${dir.path}/factura_rapida-respaldo.json');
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
      // Los stores releen de preferencias; avisar y volver al inicio
      // recarga el borrador y el resto del estado en pantalla.
      widget.settings.reload();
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
          // Licencia y funciones Pro: el estado se ve siempre; el logo
          // propio solo se configura con Pro activo.
          _SectionHeader(title: s.pro),
          ListTile(
            leading: Icon(
              isPro ? Icons.verified_outlined : Icons.lock_outline,
              color: isPro ? scheme.primary : scheme.onSurfaceVariant,
            ),
            title: Text(isPro ? s.proActivatedBadge : s.proUnlockTitle),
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
              trailing: isPro ? const Icon(Icons.chevron_right) : null,
              onTap: isPro ? (_hasLogo ? _removeLogo : _pickLogo) : null,
            ),
            const Divider(),
            // QR de pago en el PDF.
            _SectionHeader(title: s.paymentLinkLabel),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _paymentLinkCtrl,
                decoration: InputDecoration(
                  labelText: s.paymentLinkLabel,
                  hintText: 'https://buy.stripe.com/…',
                  helperText: s.paymentLinkHint,
                ),
                keyboardType: TextInputType.url,
                onSubmitted: (_) => _savePaymentLink(),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            // Plantilla del PDF.
            _SectionHeader(title: s.pdfTemplate),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DropdownButtonFormField<PdfTemplate>(
                initialValue: widget.config.template,
                decoration: InputDecoration(labelText: s.pdfTemplate),
                items: PdfTemplate.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.label(s.isEs)),
                      ),
                    )
                    .toList(),
                onChanged: (value) async {
                  if (value == null) return;
                  final messenger = ScaffoldMessenger.of(context);
                  await widget.config.setTemplate(value);
                  if (!mounted) return;
                  setState(() {});
                  messenger.showSnackBar(
                    SnackBar(content: Text(s.pdfTemplateApplied)),
                  );
                },
              ),
            ),
            const Divider(),
            // Comprobante fiscal DGII.
            _SectionHeader(title: s.ncf),
            SwitchListTile(
              value: widget.config.ncfEnabled,
              title: Text(s.ncfEnable),
              subtitle: Text(s.ncfHint),
              onChanged: (value) async {
                await widget.config.setNcfEnabled(value);
                if (mounted) setState(() {});
              },
            ),
            if (widget.config.ncfEnabled) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<String>(
                  initialValue: widget.config.ncfDefault,
                  decoration: InputDecoration(labelText: s.ncfDefaultLabel),
                  items: [NcfType.b01, NcfType.b02]
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.code,
                          child: Text('${t.code} · ${t.label(s.isEs)}'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    await widget.config.setNcfDefault(value);
                    if (mounted) setState(() {});
                  },
                ),
              ),
              ListTile(
                dense: true,
                title: Text(
                  '${s.ncfNext}: '
                  '${NcfStore.format(NcfTypeX.parse(widget.config.ncfDefault), widget.ncf.next(NcfTypeX.parse(widget.config.ncfDefault)))}',
                ),
              ),
            ],
            const Divider(),
            // Recordatorio mensual.
            _SectionHeader(title: s.reminder),
            SwitchListTile(
              value: widget.config.reminderEnabled,
              title: Text(s.reminderEnable),
              subtitle: Text(s.reminderHint),
              onChanged: (value) => _setReminder(value),
            ),
            if (widget.config.reminderEnabled)
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(s.reminderDay),
                subtitle: Text('${widget.config.reminderDay}'),
                onTap: _pickReminderDay,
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
