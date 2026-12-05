import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/format/money.dart';
import '../../core/pdf/invoice_pdf.dart';
import '../../core/storage/backup_store.dart';
import '../../core/storage/client_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/invoice_history_store.dart';
import '../../core/storage/ncf_store.dart';
import '../../core/storage/invoice_number_store.dart';
import '../../core/storage/invoice_store.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/client.dart';
import '../../models/invoice.dart';
import '../clients/clients_screen.dart';
import '../history/invoice_history_screen.dart';
import '../pro/paywall_screen.dart';
import '../report/monthly_report_screen.dart';
import '../settings/settings_screen.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({
    super.key,
    required this.settings,
    required this.store,
    required this.historyStore,
    required this.pro,
    required this.clients,
    required this.numbers,
    required this.logo,
    required this.backup,
    required this.config,
    required this.ncf,
  });

  final SettingsStore settings;
  final InvoiceStore store;
  final InvoiceHistoryStore historyStore;
  final ProStore pro;
  final ClientStore clients;
  final InvoiceNumberStore numbers;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;
  final NcfStore ncf;

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _ItemControllers {
  _ItemControllers({String desc = '', String qty = '1', String price = ''})
    : desc = TextEditingController(text: desc),
      qty = TextEditingController(text: qty),
      price = TextEditingController(text: price);

  final TextEditingController desc;
  final TextEditingController qty;
  final TextEditingController price;

  void dispose() {
    desc.dispose();
    qty.dispose();
    price.dispose();
  }
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  /// Estilo de celdas numéricas: `tnum` (cifras tabulares), la señal de
  /// dinero del sistema de diseño Stripe.
  static final TextStyle _numStyle = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  final _issuerNameCtrl = TextEditingController();
  final _issuerTaxIdCtrl = TextEditingController();
  final _issuerPhoneCtrl = TextEditingController();
  final _clientCtrl = TextEditingController();
  final _taxIdCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _taxRateCtrl = TextEditingController(text: '0');

  final List<_ItemControllers> _items = [];
  final _scrollCtrl = ScrollController();

  Currency _currency = Currency.usd;
  TaxType _taxType = TaxType.none;
  late DateTime _createdAt;

  /// Id de la factura en curso: si se edita una del historial se conserva
  /// para reemplazarla al volver a emitir en vez de duplicarla.
  late String _invoiceId;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _createdAt = DateTime.now();
    _invoiceId = newInvoiceId();

    final draft = widget.store.load();
    if (draft != null) {
      _applyInvoice(draft);
    }
    if (_items.isEmpty) _items.add(_ItemControllers());
  }

  /// Carga una factura en todos los campos del formulario.
  void _applyInvoice(Invoice invoice) {
    _invoiceId = invoice.id;
    _createdAt = invoice.createdAt;
    _issuerNameCtrl.text = invoice.issuerName;
    _issuerTaxIdCtrl.text = invoice.issuerTaxId;
    _issuerPhoneCtrl.text = invoice.issuerPhone;
    _clientCtrl.text = invoice.clientName;
    _taxIdCtrl.text = invoice.clientTaxId;
    _clientPhoneCtrl.text = invoice.clientPhone;
    _notesCtrl.text = invoice.notes;
    _taxRateCtrl.text = _formatNumber(invoice.taxRate);
    _currency = invoice.currency;
    _taxType = invoice.taxType;
    for (final item in _items) {
      item.dispose();
    }
    _items
      ..clear()
      ..addAll(
        invoice.items.map(
          (item) => _ItemControllers(
            desc: item.description,
            qty: _formatNumber(item.quantity),
            price: _formatNumber(item.unitPrice),
          ),
        ),
      );
    if (_items.isEmpty) _items.add(_ItemControllers());
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _scrollCtrl.dispose();
    _issuerNameCtrl.dispose();
    _issuerTaxIdCtrl.dispose();
    _issuerPhoneCtrl.dispose();
    _clientCtrl.dispose();
    _taxIdCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _notesCtrl.dispose();
    _taxRateCtrl.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }

  double _parse(String value) =>
      double.tryParse(value.replaceAll(',', '.')) ?? 0;

  Invoice _buildInvoice() {
    return Invoice(
      id: _invoiceId,
      issuerName: _issuerNameCtrl.text.trim(),
      issuerTaxId: _issuerTaxIdCtrl.text.trim(),
      issuerPhone: _issuerPhoneCtrl.text.trim(),
      clientName: _clientCtrl.text.trim(),
      clientTaxId: _taxIdCtrl.text.trim(),
      clientPhone: _clientPhoneCtrl.text.trim(),
      currency: _currency,
      taxType: _taxType,
      taxRate: _parse(_taxRateCtrl.text),
      notes: _notesCtrl.text.trim(),
      createdAt: _createdAt,
      items: _items
          .map(
            (item) => InvoiceItem(
              description: item.desc.text.trim(),
              quantity: _parse(item.qty.text),
              unitPrice: _parse(item.price.text),
            ),
          )
          .toList(),
    );
  }

  void _onChanged() {
    setState(() {});
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      widget.store.save(_buildInvoice());
    });
  }

  void _onTaxTypeChanged(TaxType? type) {
    if (type == null) return;
    setState(() {
      _taxType = type;
      if (type != TaxType.custom) {
        _taxRateCtrl.text = _formatNumber(type.defaultRate);
      }
    });
    _scheduleSave();
  }

  Future<void> _clearDraft() async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.clearDraft),
        content: Text(s.discardQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.discard),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    _resetForm();
  }

  /// Vuelve el formulario a cero para la siguiente factura: se limpia todo
  /// lo que escribe el usuario (emisor, cliente, notas e ítems) y se
  /// conservan solo los valores por defecto (moneda, tipo de impuesto,
  /// tasa y cantidad de la primera línea). Deja un borrador vacío.
  void _resetForm() {
    _saveTimer?.cancel();
    setState(() {
      _invoiceId = newInvoiceId();
      _issuerNameCtrl.clear();
      _issuerTaxIdCtrl.clear();
      _issuerPhoneCtrl.clear();
      _clientCtrl.clear();
      _taxIdCtrl.clear();
      _clientPhoneCtrl.clear();
      _notesCtrl.clear();
      _taxRateCtrl.text = '0';
      _currency = Currency.usd;
      _taxType = TaxType.none;
      _createdAt = DateTime.now();
      for (final item in _items) {
        item.dispose();
      }
      _items
        ..clear()
        ..add(_ItemControllers());
    });
    widget.store.save(_buildInvoice());
  }

  /// Abre el historial y, si se elige una factura, la carga para editarla.
  Future<void> _openHistory() async {
    final selected = await Navigator.of(context).push<Invoice>(
      MaterialPageRoute<Invoice>(
        builder: (_) => InvoiceHistoryScreen(
          store: widget.historyStore,
          pro: widget.pro,
          logo: widget.logo,
          numbers: widget.numbers,
          ncf: widget.ncf,
          config: widget.config,
        ),
      ),
    );
    if (selected == null || !mounted) return;
    _saveTimer?.cancel();
    setState(() => _applyInvoice(selected));
    _scheduleSave();
  }

  /// Garantiza la licencia Pro antes de abrir una función reservada.
  /// Devuelve `true` si Pro está activo (o lo acaba de activar).
  Future<bool> _requirePro() async {
    if (widget.pro.isPro) return true;
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final activated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => PaywallScreen(pro: widget.pro)),
    );
    if (!mounted) return false;
    setState(() {});
    final isPro = activated == true || widget.pro.isPro;
    if (isPro) messenger.showSnackBar(SnackBar(content: Text(s.proActivated)));
    return isPro;
  }

  /// Directorio de clientes (Pro): al elegir uno se precargan sus datos
  /// y sus productos habituales en la factura.
  Future<void> _pickClient() async {
    if (!await _requirePro()) return;
    if (!mounted) return;
    final s = AppStrings.of(context);
    final client = await Navigator.of(context).push<Client>(
      MaterialPageRoute<Client>(
        builder: (_) => ClientsScreen(store: widget.clients),
      ),
    );
    if (client == null || !mounted) return;
    _saveTimer?.cancel();
    setState(() {
      _clientCtrl.text = client.name;
      _taxIdCtrl.text = client.taxId;
      _clientPhoneCtrl.text = client.phone;
      if (client.defaultItems.isNotEmpty) {
        for (final item in _items) {
          item.dispose();
        }
        _items
          ..clear()
          ..addAll(
            client.defaultItems.map(
              (item) => _ItemControllers(
                desc: item.description,
                qty: _formatNumber(item.quantity),
                price: _formatNumber(item.unitPrice),
              ),
            ),
          );
      }
    });
    _scheduleSave();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.clientPicked)));
  }

  /// El directorio desde el icono de la appbar también sirve para
  /// elegir: al tocar "Facturar" vuelve con el cliente aplicado.
  Future<void> _openClients() => _pickClient();

  Future<void> _openReport() async {
    if (!await _requirePro()) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MonthlyReportScreen(store: widget.historyStore),
      ),
    );
  }

  Future<void> _generate() async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_clientCtrl.text.trim().isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(s.missingClient)));
      return;
    }
    if (_items.every((item) => item.desc.text.trim().isEmpty)) {
      messenger.showSnackBar(SnackBar(content: Text(s.emptyItems)));
      return;
    }
    for (final item in _items) {
      if (_parse(item.qty.text) <= 0 || _parse(item.price.text) < 0) {
        messenger.showSnackBar(SnackBar(content: Text(s.invalidNumber)));
        return;
      }
    }
    final rate = _parse(_taxRateCtrl.text);
    if (rate < 0 || rate > 100) {
      messenger.showSnackBar(SnackBar(content: Text(s.invalidNumber)));
      return;
    }

    final invoice = _buildInvoice();
    _saveTimer?.cancel();

    // Función Pro: reserva el folio correlativo al emitir. Solo se
    // asigna número cuando la licencia está activa, y el contador ya
    // avanzó aunque luego se cancele el compartir.
    Uint8List? logoBytes;
    if (widget.pro.isPro) {
      invoice.number = await widget.numbers.reserve();
      logoBytes = await widget.logo.load();
      // NCF (Pro): solo si está activado en Ajustes; la secuencia
      // avanza aunque luego se cancele el compartir.
      if (widget.config.ncfEnabled) {
        invoice.ncf = await widget.ncf.reserve(
          NcfTypeX.parse(widget.config.ncfDefault),
        );
      }
    }

    await widget.store.save(invoice);

    final doc = await InvoicePdf.build(
      invoice,
      s,
      logo: logoBytes,
      number: invoice.number.isEmpty ? null : invoice.number,
      paymentLink: widget.pro.isPro ? widget.config.paymentLink : '',
      template: widget.config.template,
    );
    final bytes = await doc.save();
    // La factura ya está emitida: queda en el historial aunque luego se
    // cancele el compartir.
    await widget.historyStore.save(invoice);

    final safeName = invoice.clientName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    await Printing.sharePdf(bytes: bytes, filename: 'factura_$safeName.pdf');

    // Al emitir: formulario en cero para la siguiente factura.
    if (!mounted) return;
    _resetForm();
    messenger.showSnackBar(SnackBar(content: Text(s.invoiceSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final invoice = _buildInvoice();
    final money = Money(invoice.currency, isEs: s.isEs);
    // Hueco para que el último contenido no quede bajo la barra del teléfono.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            tooltip: s.clearDraft,
            onPressed: _clearDraft,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: s.history,
            onPressed: _openHistory,
          ),
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: s.clients,
            onPressed: _openClients,
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: s.reportMonthly,
            onPressed: _openReport,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: s.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(
                  settings: widget.settings,
                  pro: widget.pro,
                  logo: widget.logo,
                  backup: widget.backup,
                  config: widget.config,
                  ncf: widget.ncf,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Scrollbar(
        controller: _scrollCtrl,
        thumbVisibility: true,
        interactive: true,
        child: ListView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          children: [
            Text(s.issuer, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _issuerNameCtrl,
              decoration: InputDecoration(labelText: s.issuerName),
              onChanged: (_) => _onChanged(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _issuerTaxIdCtrl,
              decoration: InputDecoration(labelText: s.taxId),
              onChanged: (_) => _onChanged(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _issuerPhoneCtrl,
              decoration: InputDecoration(labelText: s.phone),
              keyboardType: TextInputType.phone,
              onChanged: (_) => _onChanged(),
            ),
            const SizedBox(height: 16),
            Text(s.client, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            // Pro: elegir del directorio precarga datos y productos.
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: _pickClient,
                icon: const Icon(Icons.person_search_outlined),
                label: Text(s.pickClient),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _clientCtrl,
              decoration: InputDecoration(labelText: s.clientName),
              onChanged: (_) => _onChanged(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _taxIdCtrl,
              decoration: InputDecoration(labelText: s.clientTaxId),
              onChanged: (_) => _scheduleSave(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _clientPhoneCtrl,
              decoration: InputDecoration(labelText: s.phone),
              keyboardType: TextInputType.phone,
              onChanged: (_) => _scheduleSave(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Currency>(
                    initialValue: _currency,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: s.currency),
                    items: Currency.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.code,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _currency = value);
                      _scheduleSave();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<TaxType>(
                    initialValue: _taxType,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: s.taxType),
                    items: TaxType.values
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(
                              type.label(s.isEs),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _onTaxTypeChanged,
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 74,
                  child: TextField(
                    controller: _taxRateCtrl,
                    decoration: InputDecoration(labelText: s.taxRate),
                    // Sin impuestos no admite tasa: el campo queda en 0.
                    enabled: _taxType != TaxType.none,
                    style: _numStyle,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => _onChanged(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(s.items, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      TextField(
                        controller: item.desc,
                        decoration: InputDecoration(labelText: s.description),
                        onChanged: (_) => _onChanged(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: item.qty,
                              decoration: InputDecoration(
                                labelText: s.quantity,
                              ),
                              style: _numStyle,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) => _onChanged(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: item.price,
                              decoration: InputDecoration(
                                labelText: s.unitPrice,
                              ),
                              style: _numStyle,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) => _onChanged(),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: s.removeItem,
                            onPressed: _items.length > 1
                                ? () {
                                    setState(() {
                                      final removed = _items.removeAt(index);
                                      removed.dispose();
                                    });
                                    _scheduleSave();
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            TextButton.icon(
              onPressed: () {
                setState(() => _items.add(_ItemControllers()));
                _scheduleSave();
              },
              icon: const Icon(Icons.add),
              label: Text(s.addItem),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              decoration: InputDecoration(labelText: s.notes),
              maxLines: 2,
              onChanged: (_) => _scheduleSave(),
            ),
            const SizedBox(height: 16),
            _Totals(invoice: invoice, money: money, strings: s),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(s.generatePdf),
            ),
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({
    required this.invoice,
    required this.money,
    required this.strings,
  });

  final Invoice invoice;
  final Money money;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _row(strings.subtotal, money.format(invoice.subtotal)),
            // "Sin impuestos" no muestra fila de impuesto.
            if (invoice.taxType != TaxType.none)
              _row(
                '${invoice.taxType.label(strings.isEs)} (${_rate(invoice.taxRate)}%)',
                money.format(invoice.taxAmount),
              ),
            const Divider(),
            _row(strings.total, money.format(invoice.total), bold: true),
          ],
        ),
      ),
    );
  }

  static String _rate(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  /// Fila de importe: cuerpo en 300 (o 700 en el total) con `tnum`, la
  /// señal tabular de dinero del sistema de diseño Stripe.
  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w300,
      fontSize: bold ? 16 : null,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
