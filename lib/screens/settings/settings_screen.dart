import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/shell_placeholder.dart';

/// Settings tab for app language and preferences (implemented in U3).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellPlaceholder(
      icon: Icons.settings_outlined,
      section: AppLocalizations.of(context).navSettings,
    );
  }
}
