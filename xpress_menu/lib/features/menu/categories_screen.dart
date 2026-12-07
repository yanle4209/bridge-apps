import 'package:material_ui/material_ui.dart';

import '../../core/storage/menu_store.dart';
import '../../l10n/app_strings.dart';
import '../../models/menu_item.dart';

/// Gestión de categorías: alta, renombrado, reorden (mantén presionado)
/// y borrado con sus platos.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.menu});

  final MenuStore menu;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  Future<void> _promptName({MenuCategory? category}) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController(text: category?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category == null ? s.addCategory : s.renameCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.categoryNameHint),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (name == null) return;
    if (name.trim().isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(s.categoryNameRequired)));
      return;
    }
    if (category == null) {
      await widget.menu.addCategory(name);
    } else {
      await widget.menu.renameCategory(category.id, name);
    }
    messenger.showSnackBar(SnackBar(content: Text(s.categorySaved)));
  }

  Future<void> _delete(MenuCategory category) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final count = widget.menu.itemsOf(category.id).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteCategory),
        content: Text(s.deleteCategoryBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.menu.deleteCategory(category.id);
    messenger.showSnackBar(SnackBar(content: Text(s.categoryDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.menu,
      builder: (context, _) {
        final categories = widget.menu.categories;

        return Scaffold(
          appBar: AppBar(
            title: Text(s.categoriesTitle),
            actions: [
              IconButton(
                onPressed: _promptName,
                tooltip: s.addCategory,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: categories.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.categoriesEmpty,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _promptName,
                          icon: const Icon(Icons.add),
                          label: Text(s.addCategory),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.drag_indicator,
                            size: 16,
                            color: textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.reorderHint,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: categories.length,
                        onReorderItem: (fromIndex, toIndex) {
                          widget.menu.reorderCategories(fromIndex, toIndex);
                        },
                        itemBuilder: (context, i) {
                          final category = categories[i];
                          final count = widget.menu.itemsOf(category.id).length;
                          return Card(
                            key: ValueKey(category.id),
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.drag_handle),
                              title: Text(category.name),
                              subtitle: Text('$count'),
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'rename') {
                                    _promptName(category: category);
                                  } else {
                                    _delete(category);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: Text(s.renameCategory),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(s.deleteCategory),
                                  ),
                                ],
                              ),
                              onTap: () => _promptName(category: category),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _promptName,
            icon: const Icon(Icons.add),
            label: Text(s.addCategory),
          ),
        );
      },
    );
  }
}
