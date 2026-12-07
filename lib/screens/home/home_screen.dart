import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/shell_placeholder.dart';

/// Home tab showing featured and latest headlines (implemented in U1).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellPlaceholder(
      icon: Icons.home_outlined,
      section: AppLocalizations.of(context).navHome,
    );
  }
}
