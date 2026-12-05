import 'package:material_ui/material_ui.dart';

import 'core/storage/backup_store.dart';
import 'core/storage/client_store.dart';
import 'core/storage/config_store.dart';
import 'core/storage/invoice_history_store.dart';
import 'core/storage/ncf_store.dart';
import 'core/storage/invoice_number_store.dart';
import 'core/storage/invoice_store.dart';
import 'core/storage/logo_store.dart';
import 'core/storage/pro_store.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'l10n/app_strings.dart';

class App extends StatefulWidget {
  const App({
    super.key,
    required this.settings,
    required this.invoiceStore,
    required this.historyStore,
    required this.pro,
    required this.clients,
    required this.numbers,
    required this.logo,
    required this.backup,
    required this.config,
    required this.ncf,
  });

  final SettingsStore settings;
  final InvoiceStore invoiceStore;
  final InvoiceHistoryStore historyStore;
  final ProStore pro;
  final ClientStore clients;
  final InvoiceNumberStore numbers;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;
  final NcfStore ncf;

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
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: widget.settings.themeMode,
      locale: widget.settings.locale,
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: SplashScreen(
        settings: widget.settings,
        invoiceStore: widget.invoiceStore,
        historyStore: widget.historyStore,
        pro: widget.pro,
        clients: widget.clients,
        numbers: widget.numbers,
        logo: widget.logo,
        backup: widget.backup,
        config: widget.config,
        ncf: widget.ncf,
      ),
    );
  }
}
