import 'package:material_ui/material_ui.dart';

import '../../core/storage/client_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/client.dart';
import '../../models/invoice.dart';

/// Directorio de clientes: buscador, alta/edición y, desde cada
/// tarjeta, "Facturar" para abrir una factura con sus datos y sus
/// productos habituales ya cargados.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key, required this.store});

  final ClientStore store;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  late List<Client> _clients;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _clients = widget.store.load();
  }

  void _reload() => setState(() => _clients = widget.store.search(_query));

  List<Client> get _filtered => widget.store.search(_query);

  Future<void> _edit([Client? existing]) async {
    final s = AppStrings.of(context);
    final saved = await Navigator.of(context).push<Client>(
      MaterialPageRoute<Client>(
        builder: (_) => _ClientForm(store: widget.store, client: existing),
      ),
    );
    if (saved == null || !mounted) return;
    _reload();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.clientSaved)));
  }

  Future<void> _delete(Client client) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.deleteClient),
        content: Text(s.deleteClientQuestion),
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
    await widget.store.remove(client.id);
    if (!mounted) return;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final clients = _filtered;

    return Scaffold(
      appBar: AppBar(title: Text(s.clients)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.person_add_outlined),
        label: Text(s.newClient),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                labelText: s.searchClients,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: _clients.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 56,
                            color: scheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.clientsEmpty,
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.clientsEmptyHint,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : clients.isEmpty
                ? Center(
                    child: Text(
                      s.searchClients,
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 88 + bottomInset),
                    itemCount: clients.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final client = clients[index];
                      return _ClientCard(
                        client: client,
                        onInvoice: () => Navigator.of(context).pop(client),
                        onEdit: () => _edit(client),
                        onDelete: () => _delete(client),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ClientCard extends StatelessWidget {
  const _ClientCard({
    required this.client,
    required this.onInvoice,
    required this.onEdit,
    required this.onDelete,
  });

  final Client client;
  final VoidCallback onInvoice;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // Datos de contacto en una línea secundaria compacta.
    final contact = [
      if (client.taxId.isNotEmpty) client.taxId,
      if (client.phone.isNotEmpty) client.phone,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onInvoice,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                child: Text(
                  client.name.isEmpty ? '?' : client.name[0].toUpperCase(),
                  style: textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    if (contact.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (client.defaultItems.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        s.itemsCount(client.defaultItems.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // "Facturar" es la acción principal de la tarjeta.
              FilledButton.tonal(
                onPressed: onInvoice,
                child: Text(s.invoiceThisClient),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else {
                    onDelete();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(s.editClient)),
                  PopupMenuItem(value: 'delete', child: Text(s.deleteClient)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Alta y edición de un cliente, incluidos sus productos habituales.
class _ClientForm extends StatefulWidget {
  const _ClientForm({required this.store, this.client});

  final ClientStore store;
  final Client? client;

  @override
  State<_ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends State<_ClientForm> {
  late final Client _client;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _taxIdCtrl;
  late final TextEditingController _phoneCtrl;
  late List<_ItemControllers> _items;

  @override
  void initState() {
    super.initState();
    _client = widget.client ?? Client();
    _nameCtrl = TextEditingController(text: _client.name);
    _taxIdCtrl = TextEditingController(text: _client.taxId);
    _phoneCtrl = TextEditingController(text: _client.phone);
    _items = _client.defaultItems
        .map(
          (item) => _ItemControllers(
            desc: item.description,
            qty: _formatNumber(item.quantity),
            price: _formatNumber(item.unitPrice),
          ),
        )
        .toList();
    if (_items.isEmpty) _items.add(_ItemControllers());
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }

  double _parse(String value) =>
      double.tryParse(value.replaceAll(',', '.')) ?? 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taxIdCtrl.dispose();
    _phoneCtrl.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.missingClientName)));
      return;
    }
    final client = Client(
      id: _client.id,
      name: _nameCtrl.text.trim(),
      taxId: _taxIdCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      createdAt: _client.createdAt,
      defaultItems: _items
          .where((item) => item.desc.text.trim().isNotEmpty)
          .map(
            (item) => InvoiceItem(
              description: item.desc.text.trim(),
              quantity: _parse(item.qty.text),
              unitPrice: _parse(item.price.text),
            ),
          )
          .toList(),
    );
    await widget.store.save(client);
    if (!mounted) return;
    Navigator.of(context).pop(client);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client == null ? s.newClient : s.editClient),
        actions: [TextButton(onPressed: _save, child: Text(s.saveClient))],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(labelText: s.clientName),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _taxIdCtrl,
            decoration: InputDecoration(labelText: s.taxId),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneCtrl,
            decoration: InputDecoration(labelText: s.phone),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          Text(
            s.clientDefaultItems,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            s.clientDefaultItemsHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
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
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: item.qty,
                            decoration: InputDecoration(labelText: s.quantity),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: item.price,
                            decoration: InputDecoration(labelText: s.unitPrice),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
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
        ],
      ),
    );
  }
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
