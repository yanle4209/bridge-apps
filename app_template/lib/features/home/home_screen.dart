import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.homeTitle)),
      body: Center(
        child: Text(s.appTitle),
      ),
    );
  }
}