import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/shell_placeholder.dart';

/// Categories tab listing visible news topics and custom keyword feeds (implemented in U3).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellPlaceholder(
      icon: Icons.category_outlined,
      section: AppLocalizations.of(context).navCategories,
    );
  }
}
