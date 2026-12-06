import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format/money.dart';
import '../../core/report/monthly_report.dart';
import '../../core/report/report_csv.dart';
import '../../core/storage/appointment_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/appointment.dart';

/// Reporte mensual de ingresos (Pro): citas completadas, total por
/// moneda, pendientes y desglose por cliente, con navegación de mes y
/// exportación a CSV.
class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key, required this.store});

  final AppointmentStore store;

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  late DateTime _month;
  late List<Appointment> _all;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _all = widget.store.load();
  }

  void _shift(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  /// Escribe las citas del mes en un CSV y lo abre en el selector de
  /// compartir: el contador lo importa directo en Excel.
  Future<void> _exportCsv(List<Appointment> appointments) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final csv = ReportCsv.build(appointments, isEs: s.isEs);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/citas_'
        '${_month.year}-${_month.month.toString().padLeft(2, '0')}.csv',
      );
      await file.writeAsString(csv, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: s.exportCsv,
          fileNameOverrides: [file.path.split('/').last],
        ),
      );
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.exportCsvDone)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(s.backupFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final report = MonthlyReport.from(_all, _month.year, _month.month);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.reportMonthly),
        actions: [
          // Exportar a CSV (Pro): el reporte es función Pro.
          if (!report.isEmpty)
            IconButton(
              icon: const Icon(Icons.table_view_outlined),
              tooltip: s.exportCsv,
              onPressed: () => _exportCsv(report.appointments),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        children: [
          // Selector de mes: flechas a los lados del nombre.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left),
                tooltip: s.previousMonth,
              ),
              Text(
                s.reportMonth(_month.month, _month.year),
                style: textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right),
                tooltip: s.nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (report.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 48),
                child: Column(
                  children: [
                    Icon(
                      Icons.bar_chart_outlined,
                      size: 56,
                      color: scheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(s.reportEmpty, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      s.reportEmptyHint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            _StatRow(
              label: s.reportAppointments,
              values: [report.appointments.length.toString()],
              bold: true,
            ),
            _StatRow(
              label: s.reportCompleted,
              values: [report.completedCount.toString()],
            ),
            _StatRow(
              label: s.reportIncome,
              values: report.incomeByCurrency.isEmpty
                  ? [s.reportNoIncome]
                  : report.incomeByCurrency.entries
                        .map((e) => Money(e.key, isEs: s.isEs).format(e.value))
                        .toList(),
            ),
            if (report.pendingByCurrency.isNotEmpty)
              _StatRow(
                label: s.reportPendingIncome,
                values: report.pendingByCurrency.entries
                    .map((e) => Money(e.key, isEs: s.isEs).format(e.value))
                    .toList(),
              ),
            const SizedBox(height: 16),
            Text(s.reportByClient, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            if (report.byClient.isEmpty)
              Text(
                s.reportNoClients,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...report.byClient.map(
                (client) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: Text(
                        client.name.isEmpty
                            ? '?'
                            : client.name[0].toUpperCase(),
                      ),
                    ),
                    title: Text(client.name),
                    subtitle: Text(s.appointmentsCount(client.count)),
                    trailing: Text(
                      Money(
                        report.summaryCurrency,
                        isEs: s.isEs,
                      ).format(client.total),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              '${report.appointments.length} · '
              '${s.reportMonth(_month.month, _month.year)}',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fila de estadística: etiqueta a la izquierda, valores (uno por
/// moneda) a la derecha.
class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.values,
    this.bold = false,
  });

  final String label;
  final List<String> values;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w300,
      fontSize: bold ? 24 : 16,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: textTheme.titleMedium)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: values.map((value) => Text(value, style: style)).toList(),
          ),
        ],
      ),
    );
  }
}
