import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/appointment_reminder.dart';
import 'core/storage/appointment_store.dart';
import 'core/storage/backup_store.dart';
import 'core/storage/client_store.dart';
import 'core/storage/config_store.dart';
import 'core/storage/logo_store.dart';
import 'core/storage/pro_store.dart';
import 'core/storage/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Necesario para formatear fechas en español (y no solo en inglés).
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  // Notificaciones de las citas: se prepara al arrancar y se
  // reprograman los avisos de las citas futuras por si cambió algo
  // fuera de la app (otro dispositivo, restauración, etc.).
  await AppointmentReminder.init();
  final settings = SettingsStore(prefs);
  final appointments = AppointmentStore(prefs);
  final config = ConfigStore(prefs);
  if (config.reminderEnabled) {
    await AppointmentReminder.rescheduleAll(
      appointments.load(),
      minutes: config.reminderMinutes,
      isEs: settings.locale.languageCode == 'es',
      businessName: config.businessName,
    );
  }

  final logo = LogoStore('business_logo.png');
  runApp(
    App(
      settings: settings,
      appointments: appointments,
      clients: ClientStore(prefs),
      pro: ProStore(prefs),
      logo: logo,
      backup: BackupStore(prefs, logo: logo),
      config: config,
    ),
  );
}
