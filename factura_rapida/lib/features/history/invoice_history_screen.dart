import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/pdf/invoice_pdf.dart';
import '../../core/pdf/ticket_pdf.dart';
import '../../core/share/whatsapp.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/invoice_history_store.dart';
import '../../core/storage/invoice_number_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/ncf_store.dart';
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
    this.numbers,
    this.ncf,
    this.config,
  });

  final InvoiceHistoryStore store;

  /// Con licencia y logo disponibles, cada tarjeta ofrece reenviar el
  /// PDF al instante (función Pro).
  final ProStore? pro;
  final LogoStore? logo;

  /// Para emitir ticket térmico y nota de crédito (Pro).
  final InvoiceNumberStore? numbers;
  final NcfStore? ncf;
  final ConfigStore? config;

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
      // El reenvío conserva QR, plantilla y rótulo del original.
      paymentLink: widget.config?.paymentLink ?? '',
      template: widget.config?.template ?? PdfTemplate.classic,
      documentType: invoice.isCreditNote ? s.creditNote : null,
    );
    final bytes = await doc.save();
    final safeName = invoice.clientName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    await Printing.sharePdf(bytes: bytes, filename: 'factura_$safeName.pdf');
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(s.invoiceSent)));
  }

  /// Abre WhatsApp con el resumen de la factura ya escrito para el
  /// teléfono del cliente. Gratis en todos los planes: es la vía
  /// habitual de entrega en el comercio dominicano.
  Future<void> _sendWhatsApp(Invoice invoice) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final money = Money(invoice.currency, isEs: s.isEs);
    final date = DateFormat.yMMMd(
      s.isEs ? 'es' : 'en',
    ).format(invoice.createdAt);
    final sent = await openWhatsApp(
      phone: invoice.clientPhone,
      message: s.whatsappMessage(
        client: invoice.clientName,
        total: money.format(invoice.total),
        date: date,
      ),
    );
    if (!mounted) return;
    if (!sent) {
      messenger.showSnackBar(SnackBar(content: Text(s.whatsappUnavailable)));
    }
  }

  /// Ticket térmico de 58 mm para impresora de tienda o delivery:
  /// se envía al servicio de impresión del sistema, donde aparecen
  /// las impresoras Bluetooth configuradas.
  Future<void> _printTicket(Invoice invoice) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final doc = await TicketPdf.build(
        invoice,
        s,
        number: invoice.number.isEmpty ? null : invoice.number,
      );
      await Printing.layoutPdf(
        onLayout: (_) => doc.save(),
        name: 'ticket_${invoice.number.isEmpty ? invoice.id : invoice.number}',
        format: TicketPdf.format,
      );
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.ticketPrint)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.ticketUnavailable)));
    }
  }

  /// Emite una nota de crédito (B04) que anula la factura: mismo
  /// cliente e importes, en negativo, con folio y NCF propios. La
  /// secuencia avanza y la original no se borra.
  Future<void> _creditNote(Invoice invoice) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final numbers = widget.numbers;
    final ncf = widget.ncf;
    if (numbers == null || ncf == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.creditNote),
        content: Text(s.creditNoteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.creditNoteCreate),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final note = Invoice(
        id: newInvoiceId(),
        issuerName: invoice.issuerName,
        issuerTaxId: invoice.issuerTaxId,
        issuerPhone: invoice.issuerPhone,
        clientName: invoice.clientName,
        clientTaxId: invoice.clientTaxId,
        clientPhone: invoice.clientPhone,
        currency: invoice.currency,
        taxType: invoice.taxType,
        taxRate: invoice.taxRate,
        notes: invoice.notes,
        createdAt: DateTime.now(),
        isCreditNote: true,
        // Los mismos renglones, en negativo: es lo que se acredita.
        items: invoice.items
            .map(
              (item) => InvoiceItem(
                description: item.description,
                quantity: -item.quantity,
                unitPrice: item.unitPrice,
              ),
            )
            .toList(),
      );
      note.number = await numbers.reserve();
      note.ncf = await ncf.reserve(NcfType.b04);

      final doc = await InvoicePdf.build(
        note,
        s,
        logo: await widget.logo?.load(),
        number: note.number,
        documentType: s.creditNote,
      );
      final bytes = await doc.save();
      await widget.store.save(note);
      if (!mounted) return;
      setState(() => _invoices = widget.store.load());
      await Printing.sharePdf(bytes: bytes, filename: 'nota_credito.pdf');
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.creditNoteDone)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupFailed)));
    }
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
                          // Ticket de 58 mm (Pro).
                          if (widget.pro?.isPro == true)
                            IconButton(
                              icon: const Icon(Icons.receipt_outlined),
                              tooltip: s.ticket,
                              onPressed: () => _printTicket(invoice),
                            ),
                          // Nota de crédito (Pro): solo tiene sentido
                          // si la factura no es ya una nota.
                          if (widget.pro?.isPro == true &&
                              widget.ncf != null &&
                              !invoice.isCreditNote)
                            IconButton(
                              icon: const Icon(
                                Icons.playlist_add_check_outlined,
                              ),
                              tooltip: s.creditNote,
                              onPressed: () => _creditNote(invoice),
                            ),
                          // Solo tiene sentido si la factura trae teléfono.
                          if (invoice.clientPhone.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.chat_outlined),
                              tooltip: s.sendWhatsApp,
                              onPressed: () => _sendWhatsApp(invoice),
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
