import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/app.dart';
import 'package:factura_rapida/core/storage/backup_store.dart';
import 'package:factura_rapida/core/storage/client_store.dart';
import 'package:factura_rapida/core/storage/config_store.dart';
import 'package:factura_rapida/core/storage/invoice_history_store.dart';
import 'package:factura_rapida/core/storage/invoice_number_store.dart';
import 'package:factura_rapida/core/storage/invoice_store.dart';
import 'package:factura_rapida/core/storage/logo_store.dart';
import 'package:factura_rapida/core/storage/ncf_store.dart';
import 'package:factura_rapida/core/storage/pro_store.dart';
import 'package:factura_rapida/core/storage/settings_store.dart';
import 'package:factura_rapida/features/invoice/invoice_form_screen.dart';
import 'package:factura_rapida/features/splash/splash_screen.dart';

Future<Widget> _buildApp() async {
  final prefs = await SharedPreferences.getInstance();
  final logo = LogoStore('business_logo.png');
  return App(
    settings: SettingsStore(prefs),
    invoiceStore: InvoiceStore(prefs),
    historyStore: InvoiceHistoryStore(prefs),
    pro: ProStore(prefs),
    clients: ClientStore(prefs),
    numbers: InvoiceNumberStore(prefs),
    logo: logo,
    backup: BackupStore(prefs, logo: logo),
    config: ConfigStore(prefs),
    ncf: NcfStore(prefs),
  );
}

/// Abre la app, espera el splash y entra al formulario.
Future<void> _openForm(WidgetTester tester) async {
  await tester.pumpWidget(await _buildApp());
  await tester.pumpAndSettle();

  expect(find.byType(SplashScreen), findsOneWidget);
  expect(find.text('Bienvenido'), findsOneWidget);

  await tester.tap(find.text('Nueva factura').last);
  await tester.pumpAndSettle();

  expect(find.byType(InvoiceFormScreen), findsOneWidget);
}

void main() {
  testWidgets('la app muestra la bienvenida y entra al formulario', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Bienvenido'), findsOneWidget);

    await tester.tap(find.text('Nueva factura').last);
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceFormScreen), findsOneWidget);
    expect(find.text('Nueva factura'), findsWidgets);
  });

  testWidgets('el splash vuelve a mostrarse en cada arranque', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _openForm(tester);

    // Volver a montar la app simula un arranque nuevo.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('recupera el borrador guardado', (tester) async {
    SharedPreferences.setMockInitialValues({
      'invoice_draft_v1':
          '{"clientName":"Cliente de prueba","items":[],'
          '"taxType":"iva","taxRate":16,"currency":"dop","notes":""}',
    });
    await _openForm(tester);

    expect(find.text('Cliente de prueba'), findsOneWidget);
  });
}
