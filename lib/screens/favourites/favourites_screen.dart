import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/shell_placeholder.dart';

/// Favourites tab listing saved articles from Firestore cache (implemented in U2).
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellPlaceholder(
      icon: Icons.star_outline,
      section: AppLocalizations.of(context).navFavourites,
    );
  }
}
