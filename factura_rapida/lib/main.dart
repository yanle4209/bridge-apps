import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/client_store.dart';
import 'core/storage/invoice_history_store.dart';
import 'core/storage/invoice_number_store.dart';
import 'core/storage/invoice_store.dart';
import 'core/storage/logo_store.dart';
import 'core/storage/pro_store.dart';
import 'core/storage/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Necesario para formatear fechas en español (y no solo en inglés).
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    App(
      settings: SettingsStore(prefs),
      invoiceStore: InvoiceStore(prefs),
      historyStore: InvoiceHistoryStore(prefs),
      pro: ProStore(prefs),
      clients: ClientStore(prefs),
      numbers: InvoiceNumberStore(prefs),
      logo: LogoStore('business_logo.png'),
    ),
  );
}
