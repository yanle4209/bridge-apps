import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/format/money.dart';
import '../../core/storage/menu_store.dart';
import '../../core/theme/app_palette.dart';
import '../../l10n/app_strings.dart';
import '../../models/menu_item.dart';

/// Alta y edición de un plato: datos, precio, disponibilidad, alérgenos
/// y foto. Cierra con [itemSaved] si todo salió bien.
class ItemEditScreen extends StatefulWidget {
  const ItemEditScreen({super.key, required this.menu, this.item});

  final MenuStore menu;
  final MenuItem? item;

  @override
  State<ItemEditScreen> createState() => _ItemEditScreenState();
}

class _ItemEditScreenState extends State<ItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _note;

  late String _categoryId;
  late bool _available;
  late final Set<String> _allergens;
  String? _imagePath;
  bool _saving = false;

  bool get _editing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _price = TextEditingController(
      text: item == null || item.price == 0
          ? ''
          : Money.format(item.price, '').trim(),
    );
    _description = TextEditingController(text: item?.description ?? '');
    _note = TextEditingController(text: item?.note ?? '');
    _categoryId = item?.categoryId ?? widget.menu.categories.first.id;
    _available = item?.available ?? true;
    _allergens = {...?item?.allergens};
    _imagePath = item?.imagePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final s = AppStrings.of(context);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${dir.path}/menu_images');
      await imagesDir.create(recursive: true);
      final ext = picked.path.contains('.png') ? 'png' : 'jpg';
      final target = File(
        '${imagesDir.path}/${widget.item?.id ?? newId()}.$ext',
      );
      await target.writeAsBytes(bytes, flush: true);
      // La foto anterior (si cambió) se descarta.
      final old = _imagePath;
      if (old != null && old != target.path) {
        final oldFile = File(old);
        if (await oldFile.exists()) await oldFile.delete();
      }
      setState(() => _imagePath = target.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.photoSection)));
    }
  }

  Future<void> _removeImage() async {
    final path = _imagePath;
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
    setState(() => _imagePath = null);
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = Money.parse(_price.text);
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.priceRequired)));
      return;
    }

    setState(() => _saving = true);
    final existing = widget.item;
    final item = MenuItem(
      id: existing?.id ?? newId(),
      categoryId: _categoryId,
      name: _name.text.trim(),
      price: price,
      description: _description.text.trim(),
      available: _available,
      allergens: _allergens.toList()..sort(),
      note: _note.text.trim(),
      imagePath: _imagePath,
    );
    await widget.menu.upsertItem(item);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.itemSaved)));
  }

  Future<void> _delete() async {
    final s = AppStrings.of(context);
    final existing = widget.item;
    if (existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteItemTitle),
        content: Text(s.deleteItemBody),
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
    if (existing.imagePath != null) {
      final file = File(existing.imagePath!);
      if (await file.exists()) await file.delete();
    }
    await widget.menu.deleteItem(existing.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.itemDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? s.editItemTitle : s.newItemTitle),
        actions: [
          TextButton(onPressed: _saving ? null : _save, child: Text(s.save)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Foto ────────────────────────────────────────────────
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 160,
                  height: 120,
                  child: _imagePath != null
                      ? Image.file(
                          File(_imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
                        )
                      : const _PhotoPlaceholder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(s.photoAdd),
                ),
                if (_imagePath != null) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _removeImage,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(s.photoRemove),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // ── Datos ───────────────────────────────────────────────
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.fieldName,
                hintText: s.fieldNameHint,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.nameRequired : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: InputDecoration(labelText: s.fieldCategory),
              items: [
                for (final c in widget.menu.categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
              validator: (v) => v == null ? s.categoryRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: s.fieldPrice,
                prefixText: '${widget.menu.config.currency} ',
              ),
              validator: (v) {
                final p = Money.parse(v ?? '');
                if (p == null || p < 0) return s.priceRequired;
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.fieldDescription,
                hintText: s.fieldDescriptionHint,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              decoration: InputDecoration(
                labelText: s.fieldNote,
                hintText: s.fieldNoteHint,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _available,
              onChanged: (v) => setState(() => _available = v),
              title: Text(s.availableLabel),
              subtitle: Text(s.soldOutHint),
            ),
            const SizedBox(height: 8),

            // ── Alérgenos ───────────────────────────────────────────
            Text(s.allergensSection, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in AllergenCatalog.ids)
                  FilterChip(
                    label: Text(AllergenCatalog.label(id, isEs: s.isEs)),
                    selected: _allergens.contains(id),
                    onSelected: (selected) => setState(() {
                      selected ? _allergens.add(id) : _allergens.remove(id);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            if (_editing)
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(s.delete),
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppPalette.primarySubdued,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_outlined,
        size: 44,
        color: AppPalette.brandGold,
      ),
    );
  }
}
