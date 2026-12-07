import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/storage/logo_store.dart';
import '../../core/storage/menu_store.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';
import '../../models/menu_item.dart';
import '../settings/settings_screen.dart';
import 'categories_screen.dart';
import 'item_edit_screen.dart';

/// La carta: vista del cliente con categorías, platos, precios y
/// búsqueda. Es el inicio de la app.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.settings,
    required this.menu,
    required this.logo,
  });

  final SettingsStore settings;
  final MenuStore menu;
  final LogoStore logo;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _searching = false;
  String _query = '';

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          menu: widget.menu,
          logo: widget.logo,
        ),
      ),
    );
  }

  Future<void> _openCategories() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoriesScreen(menu: widget.menu),
      ),
    );
  }

  Future<void> _openItem([MenuItem? item]) async {
    if (widget.menu.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).needCategoryFirst)),
      );
      await _openCategories();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemEditScreen(menu: widget.menu, item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final menu = widget.menu;
    final config = menu.config;

    return ListenableBuilder(
      listenable: menu,
      builder: (context, _) {
        final searching = _searching && _query.trim().isNotEmpty;
        final results = searching ? menu.search(_query) : const <MenuItem>[];

        return Scaffold(
          appBar: AppBar(
            title: Text(
              config.businessName.isEmpty ? s.appTitle : config.businessName,
            ),
            actions: [
              IconButton(
                onPressed: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) _query = '';
                }),
                tooltip: s.search,
                icon: Icon(_searching ? Icons.search_off : Icons.search),
              ),
              IconButton(
                onPressed: _openCategories,
                tooltip: s.categoriesTitle,
                icon: const Icon(Icons.category_outlined),
              ),
              IconButton(
                onPressed: _openSettings,
                tooltip: s.settings,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
            bottom: _searching
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(64),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: TextField(
                        autofocus: true,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: s.searchHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () => setState(() => _query = ''),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openItem,
            icon: const Icon(Icons.add),
            label: Text(s.addItem),
          ),
          body: _buildBody(s, menu, searching, results),
        );
      },
    );
  }

  Widget _buildBody(
    AppStrings s,
    MenuStore menu,
    bool searching,
    List<MenuItem> results,
  ) {
    // Sin categorías: estado vacío con la invitación a crear la primera.
    if (menu.categories.isEmpty) {
      return _EmptyState(
        icon: Icons.restaurant_menu,
        title: s.emptyTitle,
        body: s.emptyBody,
        actionLabel: s.addCategory,
        onAction: _openCategories,
      );
    }

    if (searching) {
      if (results.isEmpty) {
        return _EmptyState(
          icon: Icons.search_off,
          title: s.emptySearchTitle,
          body: s.emptySearchBody,
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _ItemCard(
          item: results[i],
          config: menu.config,
          onTap: () => _openItem(results[i]),
        ),
      );
    }

    final children = <Widget>[];
    for (final category in menu.categories) {
      final items = menu.itemsOf(category.id);
      if (items.isEmpty) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(category.name, style: _sectionStyle(context)),
              ),
              Text(
                '${items.length}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppPalette.inkMute),
              ),
            ],
          ),
        ),
      );
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (final item in items) ...[
                _ItemCard(
                  item: item,
                  config: menu.config,
                  onTap: () => _openItem(item),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      );
    }

    if (children.isEmpty) {
      return _EmptyState(
        icon: Icons.restaurant_menu,
        title: s.emptyTitle,
        body: s.emptyBody,
        actionLabel: s.addCategory,
        onAction: _openCategories,
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: children,
    );
  }

  TextStyle _sectionStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!
        .copyWith(color: AppPalette.brandGold);
  }
}

/// Tarjeta de plato: foto, nombre, precio, descripción, etiquetas,
/// alérgenos y estado de agotado.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.config,
    required this.onTap,
  });

  final MenuItem item;
  final MenuConfig config;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(item: item),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: textTheme.titleMedium?.copyWith(
                              color: item.available
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (!item.available)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              s.soldOut,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppPalette.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (config.showDescriptions &&
                        item.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppPalette.inkSecondary,
                        ),
                      ),
                    ],
                    if (item.note.isNotEmpty || item.allergens.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (item.note.isNotEmpty)
                            _Tag(label: item.note, tone: _TagTone.brand),
                          for (final id in item.allergens.take(3))
                            _Tag(
                              label: AllergenCatalog.label(id, isEs: s.isEs),
                              tone: _TagTone.neutral,
                            ),
                          if (item.allergens.length > 3)
                            _Tag(
                              label: '+${item.allergens.length - 3}',
                              tone: _TagTone.neutral,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                item.price > 0
                    ? Money.format(item.price, config.currency)
                    : s.noPrice,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: item.available ? AppPalette.ink : AppPalette.inkMute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _TagTone { brand, neutral }

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.tone});

  final String label;
  final _TagTone tone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final brand = tone == _TagTone.brand;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: brand ? AppPalette.primarySubdued : AppPalette.canvasSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: brand ? AppPalette.primary : AppPalette.hairlineStrong,
        ),
      ),
      child: Text(
        label,
        style: textTheme.labelMedium?.copyWith(
          color: brand ? AppPalette.primaryDeep : AppPalette.inkSecondary,
        ),
      ),
    );
  }
}

/// Miniatura del plato: foto o icono de marcador de posición.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final path = item.imagePath;
    if (path != null && path.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(path),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(scheme.primaryContainer),
        ),
      );
    }
    return _placeholder(scheme.primaryContainer);
  }

  Widget _placeholder(Color background) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.restaurant, color: AppPalette.brandGold),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppPalette.primarySubdued,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 44,
                color: AppPalette.brandGold,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppPalette.inkSecondary,
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
