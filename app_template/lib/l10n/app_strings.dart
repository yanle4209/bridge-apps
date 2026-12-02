import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isEs => locale.languageCode == 'es';

  String get appTitle => isEs ? 'Plantilla' : 'Template';
  String get homeTitle => isEs ? 'Inicio' : 'Home';
  String get settings => isEs ? 'Ajustes' : 'Settings';
  String get language => isEs ? 'Idioma' : 'Language';
  String get theme => isEs ? 'Tema' : 'Theme';
  String get themeSystem => isEs ? 'Sistema' : 'System';
  String get themeLight => isEs ? 'Claro' : 'Light';
  String get themeDark => isEs ? 'Oscuro' : 'Dark';
  String get spanish => 'Español';
  String get english => 'English';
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
