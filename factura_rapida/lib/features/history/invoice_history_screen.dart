import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/pdf/invoice_pdf.dart';
import '../../core/storage/invoice_history_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/pro_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';

/// Historial de facturas emitidas: toca una para volver a abrirla en el
/// formulario y editarla.
class InvoiceHistoryScreen extends StatefulWidget {
  const InvoiceHistoryScreen({
    super.key,
    required this.store,
    this.pro,
    this.logo,
  });

  final InvoiceHistoryStore store;

  /// Con licencia y logo disponibles, cada tarjeta ofrece reenviar el
  /// PDF al instante (función Pro).
  final ProStore? pro;
  final LogoStore? logo;

  @override
  State<InvoiceHistoryScreen> createState() => _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends State<InvoiceHistoryScreen> {
  late List<Invoice> _invoices;

  @override
  void initState() {
    super.initState();
    _invoices = widget.store.load();
  }

  /// Regenera el PDF de una factura ya emitida y lo comparte: sin
  /// volver a llenar el formulario.
  Future<void> _resend(Invoice invoice) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Uint8List? logo;
    if (widget.logo != null) logo = await widget.logo!.load();
    final doc = await InvoicePdf.build(
      invoice,
      s,
      logo: logo,
      number: invoice.number.isEmpty ? null : invoice.number,
    );
    final bytes = await doc.save();
    final safeName = invoice.clientName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    await Printing.sharePdf(bytes: bytes, filename: 'factura_$safeName.pdf');
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(s.invoiceSent)));
  }

  Future<void> _delete(Invoice invoice) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.deleteInvoice),
        content: Text(s.deleteInvoiceQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.store.remove(invoice.id);
    if (!mounted) return;
    setState(() => _invoices = widget.store.load());
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // Hueco para que el último contenido no quede bajo la barra del teléfono.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(s.history)),
      body: _invoices.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 56,
                      color: scheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.historyEmpty,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.historyEmptyHint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              itemCount: _invoices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final invoice = _invoices[index];
                final money = Money(invoice.currency, isEs: s.isEs);
                final date = DateFormat.yMMMd(
                  s.isEs ? 'es' : 'en',
                ).format(invoice.createdAt);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    // Mismo radio que la tarjeta (radio 12 del sistema).
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.of(context).pop(invoice),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  invoice.clientName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    // Folio correlativo (Pro) primero.
                                    if (invoice.number.isNotEmpty)
                                      '${s.invoiceNumberLabel} ${invoice.number}',
                                    date,
                                    s.itemsCount(invoice.items.length),
                                  ].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            money.format(invoice.total),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (widget.pro?.isPro == true)
                            IconButton(
                              icon: const Icon(Icons.share_outlined),
                              tooltip: s.resendInvoice,
                              onPressed: () => _resend(invoice),
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: s.deleteInvoice,
                            onPressed: () => _delete(invoice),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
