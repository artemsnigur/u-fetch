import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../routes.dart';
import '../../state/favourites_controller.dart';
import '../../widgets/article_card.dart';
import '../../widgets/status_views.dart';

/// Toggles [article] in [favourites] and shows a localized SnackBar result or error.
Future<void> toggleFavouriteWithFeedback(
  BuildContext context,
  FavouritesController favourites,
  Article article,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final wasFavourite = favourites.isFavourite(article.id);
  try {
    await favourites.toggle(article);
    if (!context.mounted) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasFavourite ? l10n.removedFromFavourites : l10n.addedToFavourites,
          ),
        ),
      );
  } catch (_) {
    if (!context.mounted) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.favouriteSaveError)));
  }
}

/// Favourites tab listing saved articles from Firestore offline cache.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  static const double _maxContentWidth = 760;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favourites = context.watch<FavouritesController>();
    final items = favourites.items;

    if (items.isEmpty) {
      return EmptyView(
        icon: Icons.star_outline,
        title: l10n.emptyFavouritesTitle,
        message: l10n.emptyFavouritesMessage,
      );
    }

    final starColor = Theme.of(context).colorScheme.primary;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final article = items[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ArticleCard(
                article: article,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.article,
                  arguments: article,
                ),
                trailing: IconButton(
                  icon: Icon(Icons.star, color: starColor),
                  tooltip: l10n.removeFromFavourites,
                  onPressed: () =>
                      toggleFavouriteWithFeedback(context, favourites, article),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
