import 'package:material_ui/material_ui.dart';

import '../../core/storage/client_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/client.dart';

/// Directorio de clientes guardados: buscar, crear, editar y eliminar.
///
/// En modo selector ([pickMode]) tocar un cliente lo devuelve a la
/// pantalla anterior para que el formulario de cita lo rellene.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key, required this.store, this.pickMode = false});

  final ClientStore store;
  final bool pickMode;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _queryCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  List<Client> get _results => widget.store.search(_query);

  Future<void> _edit({Client? client}) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController(text: client?.name ?? '');
    final phoneCtrl = TextEditingController(text: client?.phone ?? '');
    final serviceCtrl = TextEditingController(
      text: client?.defaultService ?? '',
    );
    final priceCtrl = TextEditingController(
      text: client == null || client.defaultPrice == 0
          ? ''
          : client.defaultPrice
                .toStringAsFixed(2)
                .replaceAll(RegExp(r'\.00$'), ''),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(client == null ? s.newClient : s.editClient),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: s.clientName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: s.phone,
                  hintText: '809-555-0100',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: serviceCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: s.defaultService),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: s.price),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.save),
          ),
        ],
      ),
    );

    if (saved == true) {
      if (controller.text.trim().isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(s.missingClientName)));
      } else {
        final entry =
            client ??
            Client(
              name: controller.text.trim(),
              phone: phoneCtrl.text.trim(),
              defaultService: serviceCtrl.text.trim(),
              defaultPrice:
                  double.tryParse(priceCtrl.text.trim().replaceAll(',', '.')) ??
                  0,
            );
        entry.name = controller.text.trim();
        entry.phone = phoneCtrl.text.trim();
        entry.defaultService = serviceCtrl.text.trim();
        entry.defaultPrice =
            double.tryParse(priceCtrl.text.trim().replaceAll(',', '.')) ?? 0;
        await widget.store.save(entry);
        if (mounted) setState(() {});
        messenger.showSnackBar(SnackBar(content: Text(s.clientSaved)));
      }
    }

    controller.dispose();
    phoneCtrl.dispose();
    serviceCtrl.dispose();
    priceCtrl.dispose();
  }

  Future<void> _delete(Client client) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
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
    setState(() {});
    messenger.showSnackBar(SnackBar(content: Text(s.deleteClient)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final results = _results;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pickMode ? s.pickClient : s.clients),
        actions: [
          if (results.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  s.clientCount(results.length),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.person_add_outlined),
        label: Text(s.newClient),
      ),
      body: Column(
        children: [
          if (results.isNotEmpty || _query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _queryCtrl,
                decoration: InputDecoration(
                  labelText: s.searchClients,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: s.clear,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _queryCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 64,
                            color: scheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _query.isEmpty ? s.clientsEmpty : s.noSearchResults,
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge,
                          ),
                          if (_query.isEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              s.clientsEmptyHint,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final client = results[index];
                      return Card(
                        child: ListTile(
                          // En modo selector, tocar devuelve el cliente.
                          onTap: widget.pickMode
                              ? () => Navigator.of(context).pop(client)
                              : () => _edit(client: client),
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            foregroundColor: scheme.onPrimaryContainer,
                            child: Text(
                              client.name.isEmpty
                                  ? '?'
                                  : client.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          title: Text(
                            client.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              if (client.phone.isNotEmpty) client.phone,
                              if (client.defaultService.isNotEmpty)
                                client.defaultService,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: widget.pickMode
                              ? Icon(Icons.chevron_right, color: scheme.outline)
                              : PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _edit(client: client);
                                    } else if (value == 'delete') {
                                      _delete(client);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: ListTile(
                                        leading: const Icon(
                                          Icons.edit_outlined,
                                        ),
                                        title: Text(s.editClient),
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.delete_outline,
                                          color: scheme.error,
                                        ),
                                        title: Text(s.delete),
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
