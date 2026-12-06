import 'package:material_ui/material_ui.dart';

/// Root widget. Placeholder until U0 adds the theme, localization and bottom navigation.
class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U-Fetch',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const Scaffold(body: Center(child: Text('U-Fetch'))),
    );
  }
}
