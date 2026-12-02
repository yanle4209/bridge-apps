import 'package:material_ui/material_ui.dart';

import 'core/storage/invoice_store.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/invoice/invoice_form_screen.dart';
import 'l10n/app_strings.dart';

class App extends StatefulWidget {
  const App({super.key, required this.settings, required this.invoiceStore});

  final SettingsStore settings;
  final InvoiceStore invoiceStore;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.settings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(widget.settings.seedColor),
      darkTheme: AppTheme.dark(widget.settings.seedColor),
      themeMode: widget.settings.themeMode,
      locale: widget.settings.locale,
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: InvoiceFormScreen(
        settings: widget.settings,
        store: widget.invoiceStore,
      ),
    );
  }
}
