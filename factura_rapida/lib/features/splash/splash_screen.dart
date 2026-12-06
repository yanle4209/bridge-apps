import 'package:material_ui/material_ui.dart';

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
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';
import '../invoice/invoice_form_screen.dart';

/// Pantalla de bienvenida que se muestra en cada arranque.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.settings,
    required this.invoiceStore,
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
  final InvoiceStore invoiceStore;
  final InvoiceHistoryStore historyStore;
  final ProStore pro;
  final ClientStore clients;
  final InvoiceNumberStore numbers;
  final LogoStore logo;
  final BackupStore backup;
  final ConfigStore config;
  final NcfStore ncf;

  void _openInvoice(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InvoiceFormScreen(
          settings: settings,
          store: invoiceStore,
          historyStore: historyStore,
          pro: pro,
          clients: clients,
          numbers: numbers,
          logo: logo,
          backup: backup,
          config: config,
          ncf: ncf,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Banda "gradient mesh" sobre el tercio superior: la firma
          // visual del DESIGN.md de Stripe con las paradas de la paleta
          // BuscandoAndo.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.sizeOf(context).height * 0.42,
            child: const _GradientMesh(),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sello de marca: glifo XI en marrón sobre el
                    // cuadrado amarillo (la firma de la paleta).
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: AppPalette.primary,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: AppPalette.shadowLevel2,
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Image.asset(
                        'assets/brand_glyph.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      s.welcome,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium,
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
        ],
      ),
    );
  }
}

/// Banda de gradiente mesh: lavado horizontal crema → amarillo suave →
/// amarillo → dorado con manchas difusas superpuestas (paradas de la
/// paleta BuscandoAndo), desvaneciéndose hacia la superficie del tema
/// activo.
class _GradientMesh extends StatelessWidget {
  const _GradientMesh();

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppPalette.canvasCream,
            AppPalette.primarySubdued,
            AppPalette.primary,
            AppPalette.brandGold,
          ],
          stops: const [0.0, 0.42, 0.7, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Manchas orgánicas que rompen el gradiente lineal.
          _blob(AppPalette.canvasCream, size: 260, top: -70, left: -60),
          _blob(
            AppPalette.primaryPress,
            size: 220,
            top: 40,
            left: -40,
            opacity: 0.3,
          ),
          _blob(
            AppPalette.primarySubdued,
            size: 300,
            top: -50,
            left: 140,
            opacity: 0.6,
          ),
          _blob(
            AppPalette.primaryDeep,
            size: 200,
            top: 30,
            right: 40,
            opacity: 0.5,
          ),
          _blob(
            AppPalette.primary,
            size: 260,
            top: 60,
            right: -70,
            opacity: 0.55,
          ),
          _blob(
            AppPalette.brandGold,
            size: 220,
            top: -60,
            right: -30,
            opacity: 0.5,
          ),
          // Desvanecido hacia la superficie del tema (blanco/negro).
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.35, 1],
                colors: [Colors.transparent, surface],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(
    Color color, {
    required double size,
    required double top,
    double left = 0,
    double right = 0,
    double opacity = 0.8,
  }) {
    return Positioned(
      top: top,
      left: left == 0 ? null : left,
      right: right == 0 ? null : right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
