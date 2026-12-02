import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/pdf/invoice_pdf.dart';
import '../../l10n/app_strings.dart';
import '../../models/invoice.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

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
  final _formKey = GlobalKey<FormState>();
  final _clientCtrl = TextEditingController();
  final _taxIdCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _taxRateCtrl = TextEditingController(text: '18');

  Currency _currency = Currency.usd;
  TaxType _taxType = TaxType.itbis;
  final List<_ItemControllers> _items = [_ItemControllers()];

  @override
  void dispose() {
    _clientCtrl.dispose();
    _taxIdCtrl.dispose();
    _notesCtrl.dispose();
    _taxRateCtrl.dispose();
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  double _parse(String v) => double.tryParse(v.replaceAll(',', '.')) ?? 0;

  Invoice _buildInvoice() {
    return Invoice(
      clientName: _clientCtrl.text.trim(),
      clientTaxId: _taxIdCtrl.text.trim(),
      currency: _currency,
      taxType: _taxType,
      taxRate: _parse(_taxRateCtrl.text),
      notes: _notesCtrl.text.trim(),
      items: _items
          .map((c) => InvoiceItem(
                description: c.desc.text.trim(),
                quantity: _parse(c.qty.text),
                unitPrice: _parse(c.price.text),
              ))
          .toList(),
    );
  }

  void _onTaxTypeChanged(TaxType? t) {
    if (t == null) return;
    setState(() {
      _taxType = t;
      switch (t) {
        case TaxType.itbis:
          _taxRateCtrl.text = '18';
          break;
        case TaxType.iva:
          _taxRateCtrl.text = '16';
          break;
        case TaxType.salesTax:
          _taxRateCtrl.text = '7';
          break;
        case TaxType.custom:
          break;
      }
    });
  }

  Future<void> _generate() async {
    final s = AppStrings.of(context);
    if (_clientCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.missingClient)));
      return;
    }
    if (_items.every((c) => c.desc.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.emptyItems)));
      return;
    }
    final invoice = _buildInvoice();
    final doc = await InvoicePdf.build(invoice, appTitle: s.appTitle, isEs: s.isEs);
    final bytes = await doc.save();
    final filename = 'factura_${invoice.clientName.replaceAll(' ', '_')}.pdf';
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final invoice = _buildInvoice();
    final money = NumberFormat.simpleCurrency(name: invoice.currency.code);

    return Scaffold(
      appBar: AppBar(title: Text(s.homeTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _clientCtrl,
              decoration: InputDecoration(labelText: s.clientName),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _taxIdCtrl,
              decoration: InputDecoration(labelText: s.clientTaxId),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Currency>(
                    initialValue: _currency,
                    decoration: InputDecoration(labelText: s.currency),
                    items: Currency.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.code)))
                        .toList(),
                    onChanged: (v) => setState(() => _currency = v ?? _currency),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<TaxType>(
                    initialValue: _taxType,
                    decoration: InputDecoration(labelText: s.taxType),
                    items: TaxType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(_taxLabel(s, t)),
                            ))
                        .toList(),
                    onChanged: _onTaxTypeChanged,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    controller: _taxRateCtrl,
                    decoration: InputDecoration(labelText: s.taxRate),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(s.items, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._items.asMap().entries.map((e) {
              final i = e.key;
              final c = e.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: c.desc,
                        decoration: InputDecoration(labelText: s.description),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: c.qty,
                              decoration: InputDecoration(labelText: s.quantity),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: c.price,
                              decoration: InputDecoration(labelText: s.unitPrice),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: _items.length > 1
                                ? () {
                                    setState(() {
                                      final removed = _items.removeAt(i);
                                      removed.dispose();
                                    });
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
              onPressed: () => setState(() => _items.add(_ItemControllers())),
              icon: const Icon(Icons.add),
              label: Text(s.addItem),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              decoration: InputDecoration(labelText: s.notes),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            _Totals(invoice: invoice, money: money, s: s),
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

  String _taxLabel(AppStrings s, TaxType t) {
    switch (t) {
      case TaxType.itbis:
        return s.itbis;
      case TaxType.iva:
        return s.iva;
      case TaxType.salesTax:
        return s.salesTax;
      case TaxType.custom:
        return s.custom;
    }
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.invoice, required this.money, required this.s});
  final Invoice invoice;
  final NumberFormat money;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _row(s.subtotal, money.format(invoice.subtotal)),
            _row(s.taxAmount, money.format(invoice.taxAmount)),
            const Divider(),
            _row(s.total, money.format(invoice.total), bold: true),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}