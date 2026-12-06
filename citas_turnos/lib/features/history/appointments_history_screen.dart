import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/storage/appointment_store.dart';
import '../../core/storage/client_store.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/pro_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/appointment.dart';
import '../appointment/appointment_form_screen.dart';

/// Historial completo de citas con buscador y filtro por estado.
/// Tocar una cita la abre para editarla (gratis).
class AppointmentsHistoryScreen extends StatefulWidget {
  const AppointmentsHistoryScreen({
    super.key,
    required this.store,
    required this.clients,
    required this.pro,
    required this.config,
    required this.settings,
  });

  final AppointmentStore store;
  final ClientStore clients;
  final ProStore pro;
  final ConfigStore config;
  final SettingsStore settings;

  @override
  State<AppointmentsHistoryScreen> createState() =>
      _AppointmentsHistoryScreenState();
}

class _AppointmentsHistoryScreenState extends State<AppointmentsHistoryScreen> {
  final _queryCtrl = TextEditingController();
  String _query = '';
  AppointmentStatus? _filter;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  List<Appointment> get _results {
    var list = widget.store.search(_query);
    if (_filter != null) {
      list = list
          .where((appointment) => appointment.status == _filter)
          .toList();
    }
    // De la más próxima a la más lejana, con las pasadas al final:
    // lo que falta por atender se ve primero.
    final now = DateTime.now();
    list.sort((a, b) {
      final aFuture = !a.start.isBefore(now);
      final bFuture = !b.start.isBefore(now);
      if (aFuture != bFuture) return aFuture ? -1 : 1;
      return a.start.compareTo(b.start);
    });
    return list;
  }

  Future<void> _open(Appointment appointment) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppointmentFormScreen(
          store: widget.store,
          clients: widget.clients,
          pro: widget.pro,
          config: widget.config,
          settings: widget.settings,
          appointment: appointment,
          initialDay: appointment.start,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final results = _results;

    return Scaffold(
      appBar: AppBar(title: Text(s.history)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _queryCtrl,
              decoration: InputDecoration(
                labelText: s.searchAppointments,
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
          // Filtro rápido por estado.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: s.filterAll,
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                for (final status in AppointmentStatus.values) ...[
                  _FilterChip(
                    label: status.label(s.isEs),
                    selected: _filter == status,
                    onTap: () => setState(() => _filter = status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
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
                          Icon(Icons.history, size: 64, color: scheme.outline),
                          const SizedBox(height: 16),
                          Text(
                            _query.isEmpty && _filter == null
                                ? s.historyEmpty
                                : s.noSearchResults,
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge,
                          ),
                          if (_query.isEmpty && _filter == null) ...[
                            const SizedBox(height: 8),
                            Text(
                              s.historyEmptyHint,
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final appointment = results[index];
                      return _HistoryTile(
                        appointment: appointment,
                        onTap: () => _open(appointment),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.appointment, required this.onTap});

  final Appointment appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final money = Money(appointment.currency, isEs: s.isEs);
    final locale = s.isEs ? 'es_DO' : 'en_US';
    final day = DateFormat.yMMMd(locale).format(appointment.start);
    String two(int v) => v.toString().padLeft(2, '0');
    final time =
        '${two(appointment.start.hour)}:${two(appointment.start.minute)}';

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text(
            appointment.clientName.isEmpty
                ? '?'
                : appointment.clientName[0].toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        title: Text(
          appointment.clientName.isEmpty
              ? s.appointment
              : appointment.clientName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [
            '$day · $time',
            if (appointment.service.isNotEmpty) appointment.service,
          ].join('\n'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (appointment.price > 0)
              Text(
                money.format(appointment.price),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            Text(
              appointment.status.label(s.isEs),
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
