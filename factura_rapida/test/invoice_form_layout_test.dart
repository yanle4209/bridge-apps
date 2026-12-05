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

void main() {
  testWidgets('la fila de moneda/impuesto/tasa no desborda a 411 dp', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    // Tamaño del emulador de pruebas: 1080x2400 físicos a density 420.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final prefs = await SharedPreferences.getInstance();
    final logo = LogoStore('business_logo.png');
    await tester.pumpWidget(
      App(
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
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nueva factura').last);
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceFormScreen), findsOneWidget);
    // Un RenderFlex overflowed reporta un FlutterError que hace fallar
    // el test; tomar la excepción y comprobar que es nula lo deja en
    // explícito.
    expect(tester.takeException(), isNull);
    // El valor del impuesto se ve completo (si el ancho asignado es
    // menor que el del texto, se estaría recortando).
    final shown = find.text('Sin impuestos');
    expect(shown, findsOneWidget);
    expect(
      tester.getSize(shown).width,
      greaterThanOrEqualTo(140.0),
      reason: 'el valor del impuesto no debe recortarse',
    );
  });
}
