import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/shell_placeholder.dart';

/// Keyword search screen with language filtering (implemented in U3).
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSearch)),
      body: ShellPlaceholder(icon: Icons.search, section: l10n.navSearch),
    );
  }
}
