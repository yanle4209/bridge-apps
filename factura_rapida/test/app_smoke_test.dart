import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/app.dart';
import 'package:factura_rapida/core/storage/invoice_store.dart';
import 'package:factura_rapida/core/storage/settings_store.dart';
import 'package:factura_rapida/features/invoice/invoice_form_screen.dart';

Future<Widget> _buildApp() async {
  final prefs = await SharedPreferences.getInstance();
  return App(settings: SettingsStore(prefs), invoiceStore: InvoiceStore(prefs));
}

void main() {
  testWidgets('la app abre el formulario de factura', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceFormScreen), findsOneWidget);
    expect(find.text('Nueva factura'), findsWidgets);
  });

  testWidgets('recupera el borrador guardado', (tester) async {
    SharedPreferences.setMockInitialValues({
      'invoice_draft_v1':
          '{"clientName":"Cliente de prueba","items":[],'
          '"taxType":"iva","taxRate":16,"currency":"dop","notes":""}',
    });
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Cliente de prueba'), findsOneWidget);
  });
}
