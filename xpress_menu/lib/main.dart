import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/logo_store.dart';
import 'core/storage/menu_store.dart';
import 'core/storage/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsStore(prefs);
  runApp(
    App(
      settings: settings,
      menu: MenuStore(prefs),
      logo: LogoStore('business_logo.png'),
    ),
  );
}
