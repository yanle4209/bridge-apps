# factura_rapida

Factura Rápida — crea facturas y compártelas en PDF sin conexión, en Android.

## Funcionalidad

- Cliente, RNC/Tax ID opcional, notas.
- Moneda USD (US$) o DOP (RD$).
- Impuesto sin impuestos por defecto; también ITBIS 18 %, IVA 16 %, Sales Tax 7 % o tasa personalizada.
- Ítems con cantidad y precio; subtotal, impuesto y total redondeados a 2 decimales.
- PDF A4 en el idioma de la app, compartido con la hoja del sistema (`printing`).
- Borrador autoguardado: al reabrir la app se recupera la factura en curso.
- Ajustes de tema (sistema/claro/oscuro) e idioma (español/inglés), persistentes.

## Desarrollo

```sh
/home/yanlerod/flutter/bin/flutter pub get
/home/yanlerod/flutter/bin/flutter analyze
/home/yanlerod/flutter/bin/flutter test
/home/yanlerod/flutter/bin/flutter run
```

## Estructura

- `lib/models/invoice.dart` — modelo, impuestos, redondeo y serialización JSON.
- `lib/core/format/money.dart` — formato de moneda compartido por UI y PDF.
- `lib/core/format/contact.dart` — formato de teléfono `(xxx)xxx-xxxx` y RNC `xxx-xxxxxxxx` del PDF.
- `lib/core/pdf/invoice_pdf.dart` — composición del PDF.
- `lib/core/storage/` — ajustes y borrador con `shared_preferences`.
- `lib/features/invoice/` — formulario de factura.
- `lib/l10n/app_strings.dart` — textos es/en y etiquetas de impuestos.
