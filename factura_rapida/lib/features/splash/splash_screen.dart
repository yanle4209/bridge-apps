import 'package:material_ui/material_ui.dart';

import '../../core/storage/invoice_store.dart';
import '../../core/storage/settings_store.dart';
import '../../l10n/app_strings.dart';
import '../invoice/invoice_form_screen.dart';

/// Pantalla de bienvenida que se muestra en cada arranque.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.settings,
    required this.invoiceStore,
  });

  final SettingsStore settings;
  final InvoiceStore invoiceStore;

  void _openInvoice(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            InvoiceFormScreen(settings: settings, store: invoiceStore),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 128,
                  height: 128,
                  filterQuality: FilterQuality.medium,
                ),
                const SizedBox(height: 24),
                Text(
                  s.welcome,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.appTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openInvoice(context),
                    icon: const Icon(Icons.receipt_long),
                    label: Text(s.homeTitle),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
