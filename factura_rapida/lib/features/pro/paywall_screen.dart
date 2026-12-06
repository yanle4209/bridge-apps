import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/license/license.dart';
import '../../core/storage/pro_store.dart';
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';

/// Pantalla de pago: presenta las funciones Pro, abre el enlace de
/// pago (Stripe/Mercado Pago) y activa la licencia con el código que
/// el usuario recibe al pagar.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, required this.pro});

  final ProStore pro;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  /// Enlace de pago único de 2 USD. Cuando el negocio configure su
  /// cuenta (Stripe Payment Link o Mercado Pago), se reemplaza aquí.
  static const _paymentLink = 'https://buy.stripe.com/xpress-invoice-pro';

  final _codeCtrl = TextEditingController();
  String? _error;
  bool _openingPayment = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _openPayment() async {
    setState(() {
      _openingPayment = true;
      _error = null;
    });
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.parse(_paymentLink);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) throw Exception('no opened');
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.proOpenLinkFailed)));
    } finally {
      if (mounted) setState(() => _openingPayment = false);
    }
  }

  Future<void> _activate() async {
    final s = AppStrings.of(context);
    final status = await widget.pro.activate(_codeCtrl.text);
    if (!mounted) return;
    if (!status.isValid) {
      setState(() => _error = s.proInvalidCode);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger.showSnackBar(SnackBar(content: Text(s.proActivated)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(s.proUnlockTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
        children: [
          // Sello de marca, el mismo que el splash: cuadrado amarillo
          // con el glifo XI en marrón.
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppPalette.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.all(20),
              child: Image.asset(
                'assets/brand_glyph.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              s.proTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(child: Text(s.proPrice, style: textTheme.titleMedium)),
          const SizedBox(height: 4),
          Center(
            child: Text(
              s.proPriceHint,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Lista de lo que desbloquea: los beneficios venden por sí
          // solos, con checks en el color del sistema.
          ...[
            s.proFeatureClients,
            s.proFeatureNumbering,
            s.proFeatureLogo,
            s.proFeatureReport,
          ].map(
            (benefit) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle, color: scheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(benefit, style: textTheme.bodyLarge)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _openingPayment ? null : _openPayment,
            icon: _openingPayment
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.lock_open),
            label: Text(_openingPayment ? s.proBuying : s.proBuy),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(s.proHaveCode, style: textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _codeCtrl,
            decoration: InputDecoration(
              labelText: s.proCodeLabel,
              hintText: 'XXXXXX-XXXXXX-XXXXXX',
              errorText: _error,
            ),
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            // Con la licencia ya activa no vuelve a pedir código.
            onPressed: widget.pro.isPro ? null : _activate,
            child: Text(s.proActivate),
          ),
          if (widget.pro.isPro) ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                s.proFooter,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
