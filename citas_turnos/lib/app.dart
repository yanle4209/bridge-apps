import 'package:material_ui/material_ui.dart';

import 'core/storage/appointment_store.dart';
import 'core/storage/backup_store.dart';
import 'core/storage/client_store.dart';
import 'core/storage/config_store.dart';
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
    required this.appointments,
    required this.clients,
    required this.pro,
    required this.logo,
    required this.backup,
    required this.config,
  });

  final SettingsStore settings;
  final AppointmentStore appointments;
  final ClientStore clients;
  final ProStore pro;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;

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
        appointments: widget.appointments,
        clients: widget.clients,
        pro: widget.pro,
        logo: widget.logo,
        backup: widget.backup,
        config: widget.config,
      ),
    );
  }
}
