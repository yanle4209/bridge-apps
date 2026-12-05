import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/logo_store.dart';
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
  });

  final SettingsStore settings;
  final ProStore pro;
  final LogoStore logo;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _hasLogo = false;

  @override
  void initState() {
    super.initState();
    // El logo se consulta de forma asíncrona al abrir.
    widget.logo.exists().then((value) {
      if (mounted) setState(() => _hasLogo = value);
    });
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
          ],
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
