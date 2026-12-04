import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:factura_rapida/core/storage/invoice_history_store.dart';
import 'package:factura_rapida/features/history/invoice_history_screen.dart';
import 'package:factura_rapida/l10n/app_strings.dart';
import 'package:factura_rapida/models/invoice.dart';

Widget _wrap(Widget home) {
  return MaterialApp(
    locale: const Locale('es'),
    supportedLocales: const [Locale('es'), Locale('en')],
    localizationsDelegates: const [
      AppStrings.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sin facturas muestra el estado vacío', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrap(InvoiceHistoryScreen(store: InvoiceHistoryStore(prefs))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aún no hay facturas emitidas'), findsOneWidget);
    expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
  });

  testWidgets('al tocar una factura se devuelve para editarla', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceHistoryStore(prefs);
    await store.save(
      Invoice(
        clientName: 'Ana Pérez',
        items: [
          InvoiceItem(description: 'Diseño', quantity: 1, unitPrice: 500),
        ],
      ),
    );

    Invoice? selected;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              selected = await Navigator.of(context).push<Invoice>(
                MaterialPageRoute(
                  builder: (_) => InvoiceHistoryScreen(store: store),
                ),
              );
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    // Cliente, fecha y total a la vista (sin impuestos por defecto:
    // el total es "500,00 $").
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.textContaining('ítem'), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);

    await tester.tap(find.text('Ana Pérez'));
    await tester.pumpAndSettle();

    expect(selected, isNotNull);
    expect(selected!.clientName, 'Ana Pérez');
    expect(selected!.items.single.description, 'Diseño');
  });

  testWidgets('una factura se puede eliminar del historial', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final store = InvoiceHistoryStore(prefs);
    await store.save(Invoice(clientName: 'Ana Pérez'));

    await tester.pumpWidget(_wrap(InvoiceHistoryScreen(store: store)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(
      find.text('Esta factura se eliminará del historial.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Ana Pérez'), findsNothing);
    expect(store.load(), isEmpty);
    expect(find.text('Aún no hay facturas emitidas'), findsOneWidget);
  });
}
