import 'package:material_ui/material_ui.dart';

import 'core/storage/logo_store.dart';
import 'core/storage/menu_store.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'l10n/app_strings.dart';

class App extends StatefulWidget {
  const App({
    super.key,
    required this.settings,
    required this.menu,
    required this.logo,
  });

  final SettingsStore settings;
  final MenuStore menu;
  final LogoStore logo;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onChanged);
    widget.menu.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onChanged);
    widget.menu.removeListener(_onChanged);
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
        menu: widget.menu,
        logo: widget.logo,
      ),
    );
  }
}
