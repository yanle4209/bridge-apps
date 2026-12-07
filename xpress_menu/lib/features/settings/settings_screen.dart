import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/pdf/menu_pdf.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/menu_store.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';
import '../menu/categories_screen.dart';

/// Ajustes de la carta: datos del negocio, presentación, logo, exporta
/// en PDF, idioma y tema.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.menu,
    required this.logo,
  });

  final SettingsStore settings;
  final MenuStore menu;
  final LogoStore logo;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _logoExists = false;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    widget.logo.exists().then((v) {
      if (mounted) setState(() => _logoExists = v);
    });
  }

  Future<void> _editBusinessName() async {
    final s = AppStrings.of(context);
    final controller = TextEditingController(
      text: widget.menu.config.businessName,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.businessName),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.businessNameHint),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (value == null) return;
    await widget.menu.setConfig(
      widget.menu.config.copyWith(businessName: value.trim()),
    );
  }

  Future<void> _editFooter() async {
    final s = AppStrings.of(context);
    final controller = TextEditingController(text: widget.menu.config.footer);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.footerField),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(hintText: s.footerHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (value == null) return;
    await widget.menu.setConfig(
      widget.menu.config.copyWith(footer: value.trim()),
    );
  }

  Future<void> _pickLogo() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (picked == null) return;
      await widget.logo.save(await picked.readAsBytes());
      if (mounted) setState(() => _logoExists = true);
    } catch (_) {
      // Sin galería disponible: se queda sin logo.
    }
  }

  Future<void> _removeLogo() async {
    await widget.logo.clear();
    if (mounted) setState(() => _logoExists = false);
  }

  Future<void> _exportPdf() async {
    final s = AppStrings.of(context);
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final bytes = await MenuPdf.build(
        widget.menu.data,
        widget.logo,
        strings: s,
      );
      await Printing.sharePdf(bytes: bytes, filename: 'carta.pdf');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.pdfExported)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.pdfShareFailed)));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final settings = widget.settings;
    final menu = widget.menu;
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([settings, menu]),
      builder: (context, _) {
        final config = menu.config;

        return Scaffold(
          appBar: AppBar(title: Text(s.settings)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Carta ─────────────────────────────────────────────
              _SectionTitle(s.businessName),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: Text(s.businessName),
                      subtitle: Text(
                        config.businessName.isEmpty
                            ? s.businessNameHint
                            : config.businessName,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _editBusinessName,
                    ),
                    const Divider(height: 1),
                    // Inset: sin esto el campo va a sangre y su borde
                    // dibuja una segunda línea encima de la de la Card.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: DropdownButtonFormField<String>(
                        initialValue: config.currency,
                        decoration: InputDecoration(
                          labelText: s.currency,
                          prefixIcon: const Icon(Icons.attach_money),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'RD\$', child: Text('RD\$')),
                          DropdownMenuItem(value: '\$', child: Text('\$')),
                          DropdownMenuItem(value: '€', child: Text('€')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          menu.setConfig(config.copyWith(currency: v));
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: config.showDescriptions,
                      onChanged: (v) =>
                          menu.setConfig(config.copyWith(showDescriptions: v)),
                      title: Text(s.showDescriptions),
                      subtitle: Text(s.showDescriptionsHint),
                    ),
                    ListTile(
                      leading: const Icon(Icons.notes),
                      title: Text(s.footerField),
                      subtitle: Text(
                        config.footer.isEmpty ? s.footerHint : config.footer,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _editFooter,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Logo ──────────────────────────────────────────────
              _SectionTitle(s.logoSection),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: AppPalette.primarySubdued,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _logoExists
                            ? FutureBuilder(
                                future: widget.logo.load(),
                                builder: (context, snapshot) {
                                  final bytes = snapshot.data;
                                  if (bytes == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Image.memory(bytes, fit: BoxFit.cover);
                                },
                              )
                            : const Icon(
                                Icons.storefront_outlined,
                                size: 40,
                                color: AppPalette.brandGold,
                              ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: _pickLogo,
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: Text(s.logoAdd),
                          ),
                          if (_logoExists) ...[
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: _removeLogo,
                              icon: const Icon(Icons.delete_outline),
                              label: Text(s.logoRemove),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Categorías y PDF ──────────────────────────────────
              _SectionTitle(s.categoriesSection),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: Text(s.categoriesTitle),
                      subtitle: Text('${menu.categories.length}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CategoriesScreen(menu: menu),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _exporting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined),
                      title: Text(s.exportPdf),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _exporting ? null : _exportPdf,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Apariencia ────────────────────────────────────────
              _SectionTitle(s.theme),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(s.themeSystem),
                            icon: const Icon(Icons.brightness_auto),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(s.themeLight),
                            icon: const Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(s.themeDark),
                            icon: const Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (v) =>
                            settings.setThemeMode(v.first),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(s.language),
                      subtitle: Text(
                        settings.locale.languageCode == 'es'
                            ? s.spanish
                            : s.english,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final next = settings.locale.languageCode == 'es'
                            ? const Locale('en')
                            : const Locale('es');
                        settings.setLocale(next);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Acerca de ─────────────────────────────────────────
              _SectionTitle(s.about),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppPalette.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Image.asset('assets/brand_glyph.png'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.appTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s.aboutBody,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${s.versionLabel} 1.0.0',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: AppPalette.brandGold),
      ),
    );
  }
}
