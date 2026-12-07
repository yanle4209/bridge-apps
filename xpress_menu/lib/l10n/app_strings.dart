import 'package:material_ui/material_ui.dart';

/// Textos visibles de XpressMenu (es/en). Nunca se hardcodea texto en
/// widgets ni en el PDF: todo pasa por aquí.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isEs => locale.languageCode == 'es';

  // ── Marca ────────────────────────────────────────────────────────────
  String get appTitle => 'XpressMenu';
  String get splashTagline =>
      isEs ? 'Tu carta, siempre lista' : 'Your menu, always ready';
  String get splashCta => isEs ? 'Ver la carta' : 'View menu';

  // ── Navegación común ─────────────────────────────────────────────────
  String get settings => isEs ? 'Ajustes' : 'Settings';
  String get back => isEs ? 'Atrás' : 'Back';
  String get cancel => isEs ? 'Cancelar' : 'Cancel';
  String get save => isEs ? 'Guardar' : 'Save';
  String get delete => isEs ? 'Eliminar' : 'Delete';
  String get ok => isEs ? 'Aceptar' : 'OK';
  String get search => isEs ? 'Buscar' : 'Search';

  // ── Ajustes ──────────────────────────────────────────────────────────
  String get language => isEs ? 'Idioma' : 'Language';
  String get theme => isEs ? 'Tema' : 'Theme';
  String get themeSystem => isEs ? 'Sistema' : 'System';
  String get themeLight => isEs ? 'Claro' : 'Light';
  String get themeDark => isEs ? 'Oscuro' : 'Dark';
  String get spanish => 'Español';
  String get english => 'English';

  String get businessName => isEs ? 'Nombre del negocio' : 'Business name';
  String get businessNameHint =>
      isEs ? 'Ej. El Buen Sabor' : 'e.g. The Good Taste';
  String get currency => isEs ? 'Moneda' : 'Currency';
  String get showDescriptions =>
      isEs ? 'Mostrar descripciones' : 'Show descriptions';
  String get showDescriptionsHint => isEs
      ? 'Muestra la descripción de cada plato en la carta'
      : 'Shows each dish description on the menu';
  String get footerField => isEs ? 'Pie de carta' : 'Menu footer';
  String get footerHint => isEs
      ? 'Horario, dirección, "precios con ITBIS"…'
      : 'Hours, address, "prices include tax"…';
  String get logoSection => isEs ? 'Logo' : 'Logo';
  String get logoAdd => isEs ? 'Elegir logo' : 'Choose logo';
  String get logoRemove => isEs ? 'Quitar logo' : 'Remove logo';
  String get exportPdf => isEs ? 'Exportar carta en PDF' : 'Export menu as PDF';
  String get sharePdf => isEs ? 'Compartir' : 'Share';
  String get categoriesSection => isEs ? 'Categorías' : 'Categories';
  String get about => isEs ? 'Acerca de' : 'About';
  String get aboutBody => isEs
      ? 'XpressMenu — tu carta de precios en el celular. Funciona sin '
            'internet: tus datos nunca salen del dispositivo.'
      : 'XpressMenu — your price menu on your phone. Works offline: '
            'your data never leaves the device.';
  String get versionLabel => isEs ? 'Versión' : 'Version';

  // ── Carta (inicio) ───────────────────────────────────────────────────
  String get menuScreenTitle => isEs ? 'La carta' : 'The menu';
  String get searchHint => isEs ? 'Buscar plato…' : 'Search dishes…';
  String get emptyTitle => isEs ? 'Tu carta está vacía' : 'Your menu is empty';
  String get emptyBody => isEs
      ? 'Agrega categorías y platos para que tus clientes los vean.'
      : 'Add categories and dishes for your customers to see.';
  String get emptySearchTitle => isEs ? 'Sin resultados' : 'No results';
  String get emptySearchBody =>
      isEs ? 'Prueba con otro nombre.' : 'Try another name.';
  String get addItem => isEs ? 'Agregar plato' : 'Add dish';
  String get soldOut => isEs ? 'Agotado' : 'Sold out';
  String get soldOutHint =>
      isEs ? 'No se muestra destacado en la carta' : 'Not featured on the menu';
  String get noPrice => isEs ? 'Sin precio' : 'No price';

  // ── Editor de plato ──────────────────────────────────────────────────
  String get newItemTitle => isEs ? 'Nuevo plato' : 'New dish';
  String get editItemTitle => isEs ? 'Editar plato' : 'Edit dish';
  String get fieldName => isEs ? 'Nombre' : 'Name';
  String get fieldNameHint =>
      isEs ? 'Ej. Sancocho de pollo' : 'e.g. Chicken stew';
  String get fieldPrice => isEs ? 'Precio' : 'Price';
  String get fieldCategory => isEs ? 'Categoría' : 'Category';
  String get fieldDescription => isEs ? 'Descripción' : 'Description';
  String get fieldDescriptionHint => isEs
      ? 'Ingredientes, porciones… (opcional)'
      : 'Ingredients, portions… (optional)';
  String get fieldNote => isEs ? 'Etiqueta' : 'Tag';
  String get fieldNoteHint => isEs
      ? 'Recomendado, Picante, Nuevo… (opcional)'
      : 'Recommended, Spicy, New… (optional)';
  String get availableLabel => isEs ? 'Disponible' : 'Available';
  String get allergensSection => isEs ? 'Alérgenos' : 'Allergens';
  String get photoSection => isEs ? 'Foto' : 'Photo';
  String get photoAdd => isEs ? 'Elegir foto' : 'Choose photo';
  String get photoRemove => isEs ? 'Quitar foto' : 'Remove photo';
  String get nameRequired =>
      isEs ? 'Ponle nombre al plato' : 'Give the dish a name';
  String get priceRequired =>
      isEs ? 'Ingresa un precio válido' : 'Enter a valid price';
  String get categoryRequired =>
      isEs ? 'Elige una categoría' : 'Pick a category';
  String get needCategoryFirst =>
      isEs ? 'Primero crea una categoría' : 'Create a category first';
  String get itemSaved => isEs ? 'Plato guardado' : 'Dish saved';
  String get itemDeleted => isEs ? 'Plato eliminado' : 'Dish deleted';
  String get deleteItemTitle =>
      isEs ? '¿Eliminar este plato?' : 'Delete this dish?';
  String get deleteItemBody => isEs
      ? 'Se quitará de la carta de forma permanente.'
      : 'It will be removed from the menu permanently.';

  // ── Categorías ───────────────────────────────────────────────────────
  String get categoriesTitle => isEs ? 'Categorías' : 'Categories';
  String get addCategory => isEs ? 'Nueva categoría' : 'New category';
  String get categoryNameHint =>
      isEs ? 'Ej. Platos fuertes' : 'e.g. Main dishes';
  String get categoryNameRequired =>
      isEs ? 'Ponle nombre a la categoría' : 'Give the category a name';
  String get renameCategory => isEs ? 'Renombrar' : 'Rename';
  String get deleteCategory => isEs ? 'Eliminar categoría' : 'Delete category';
  String deleteCategoryBody(Object count) => isEs
      ? 'Se eliminarán también sus $count plato(s).'
      : 'Its $count dish(es) will be removed too.';
  String get categorySaved => isEs ? 'Categoría guardada' : 'Category saved';
  String get categoryDeleted =>
      isEs ? 'Categoría eliminada' : 'Category deleted';
  String get reorderHint =>
      isEs ? 'Mantén presionado para reordenar' : 'Hold to reorder';
  String get categoriesEmpty =>
      isEs ? 'Aún no hay categorías.' : 'No categories yet.';

  // ── PDF ──────────────────────────────────────────────────────────────
  String get pdfMenuTitle => isEs ? 'Menú' : 'Menu';
  String get pdfExported => isEs ? 'Carta exportada' : 'Menu exported';
  String get pdfShareFailed =>
      isEs ? 'No se pudo compartir el PDF' : 'Could not share the PDF';
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => ['es', 'en'].contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
