import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_strings.dart';
import '../../models/menu_item.dart';
import '../format/money.dart';
import '../storage/logo_store.dart';
import '../theme/app_palette.dart';

/// Carta en PDF: cabecera con logo propio (o el glifo de marca),
/// categorías con platos, precios, alérgenos y pie configurado.
abstract final class MenuPdf {
  static Future<Uint8List> build(
    MenuData data,
    LogoStore logo, {
    required AppStrings strings,
  }) async {
    final doc = pw.Document();

    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final brandBytes = await rootBundle.load('assets/brand_glyph.png');
    Uint8List? logoBytes;
    try {
      // En tests no hay plugin de path_provider: se queda sin logo.
      logoBytes = await logo.load();
    } catch (_) {
      logoBytes = null;
    }

    final config = data.config;
    final title = config.businessName.isEmpty
        ? strings.appTitle
        : config.businessName;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _header(
            title: title,
            subtitle: strings.pdfMenuTitle,
            logoBytes: logoBytes,
            brandBytes: brandBytes.buffer.asUint8List(
              brandBytes.offsetInBytes,
              brandBytes.lengthInBytes,
            ),
            font: regular,
            bold: bold,
          ),
          pw.SizedBox(height: 20),
          for (final category in data.categories) ...[
            if (data.items.any((i) => i.categoryId == category.id)) ...[
              _categoryHeading(category.name, bold: bold, font: regular),
              pw.SizedBox(height: 8),
              for (final item in itemsOf(data, category.id)) ...[
                _itemRow(
                  item: item,
                  config: config,
                  strings: strings,
                  font: regular,
                  bold: bold,
                ),
                pw.SizedBox(height: 8),
              ],
              pw.SizedBox(height: 10),
            ],
          ],
          if (config.footer.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(AppPalette.primarySubdued.toARGB32()),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                config.footer,
                style: pw.TextStyle(font: regular, fontSize: 10),
                textAlign: pw.TextAlign.center,
              ),
            ),
          ],
          pw.SizedBox(height: 24),
          pw.Center(
            child: pw.Text(
              'XpressMenu',
              style: pw.TextStyle(
                font: bold,
                fontSize: 9,
                color: PdfColor.fromInt(AppPalette.inkMute.toARGB32()),
              ),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static List<MenuItem> itemsOf(MenuData data, String categoryId) => [
    for (final i in data.items)
      if (i.categoryId == categoryId) i,
  ];

  static pw.Widget _header({
    required String title,
    required String subtitle,
    required Uint8List? logoBytes,
    required Uint8List brandBytes,
    required pw.Font font,
    required pw.Font bold,
  }) {
    final ink = PdfColor.fromInt(AppPalette.ink.toARGB32());
    final gold = PdfColor.fromInt(AppPalette.brandGold.toARGB32());

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(
          width: 56,
          height: 56,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(AppPalette.primary.toARGB32()),
            borderRadius: pw.BorderRadius.circular(14),
          ),
          child: pw.Image(
            logoBytes != null
                ? pw.MemoryImage(logoBytes)
                : pw.MemoryImage(brandBytes),
            fit: pw.BoxFit.contain,
          ),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(font: bold, fontSize: 22, color: ink),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                subtitle.toUpperCase(),
                style: pw.TextStyle(
                  font: font,
                  fontSize: 10,
                  letterSpacing: 2,
                  color: gold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _categoryHeading(
    String name, {
    required pw.Font bold,
    required pw.Font font,
  }) {
    final deep = PdfColor.fromInt(AppPalette.primaryDeep.toARGB32());
    final canvas = PdfColor.fromInt(AppPalette.canvas.toARGB32());

    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        color: deep,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Text(
        name,
        style: pw.TextStyle(font: bold, fontSize: 13, color: canvas),
      ),
    );
  }

  static pw.Widget _itemRow({
    required MenuItem item,
    required MenuConfig config,
    required AppStrings strings,
    required pw.Font font,
    required pw.Font bold,
  }) {
    final ink = PdfColor.fromInt(AppPalette.ink.toARGB32());
    final mute = PdfColor.fromInt(AppPalette.inkMute.toARGB32());
    final deep = PdfColor.fromInt(AppPalette.primaryDeep.toARGB32());

    final allergenLabels = [
      for (final id in item.allergens)
        AllergenCatalog.label(id, isEs: strings.isEs),
    ];

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      item.name,
                      style: pw.TextStyle(font: bold, fontSize: 12, color: ink),
                    ),
                  ),
                  if (item.note.isNotEmpty) ...[
                    pw.SizedBox(width: 6),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromInt(
                          AppPalette.primarySubdued.toARGB32(),
                        ),
                        borderRadius: pw.BorderRadius.circular(999),
                      ),
                      child: pw.Text(
                        item.note,
                        style: pw.TextStyle(
                          font: bold,
                          fontSize: 8,
                          color: deep,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (item.description.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text(
                  item.description,
                  style: pw.TextStyle(font: font, fontSize: 9.5, color: mute),
                ),
              ],
              if (allergenLabels.isNotEmpty) ...[
                pw.SizedBox(height: 3),
                pw.Text(
                  '${strings.allergensSection}: ${allergenLabels.join(' · ')}',
                  style: pw.TextStyle(font: font, fontSize: 8.5, color: mute),
                ),
              ],
              if (!item.available)
                pw.Text(
                  strings.soldOut,
                  style: pw.TextStyle(
                    font: bold,
                    fontSize: 8.5,
                    color: PdfColor.fromInt(AppPalette.error.toARGB32()),
                  ),
                ),
            ],
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          Money.format(item.price, config.currency),
          style: pw.TextStyle(font: bold, fontSize: 12, color: ink),
        ),
      ],
    );
  }
}
