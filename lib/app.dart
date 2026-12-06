import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'state/settings_controller.dart';

/// Root widget. Placeholder screen until U0 adds the theme, the app strings and bottom navigation.
class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U-Fetch',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      locale: context.watch<SettingsController>().locale,
      supportedLocales: SettingsController.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(child: Text('U-Fetch (${Localizations.localeOf(context).languageCode})')),
        ),
      ),
    );
  }
}
