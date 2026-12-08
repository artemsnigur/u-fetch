import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../state/favourites_controller.dart';
import '../../widgets/article_card.dart';
import '../../widgets/status_views.dart';
import '../favourites/favourites_screen.dart';

/// Signature for opening an external article [Uri] (overridable in tests).
typedef UrlLauncherFn = Future<bool> Function(Uri url);

/// Article details screen showing full metadata, partial-content fallback, and actions.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({
    super.key,
    this.article,
    this.onLaunchUrl,
  });

  static const double _maxContentWidth = 760;

  final Article? article;
  final UrlLauncherFn? onLaunchUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = article;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.articleDetailsTitle)),
        body: EmptyView(
          icon: Icons.article_outlined,
          title: l10n.articleNotFound,
          message: l10n.articleNotFoundMessage,
        ),
      );
    }

    final favourites = context.watch<FavouritesController>();
    final isFavourite = favourites.isFavourite(item.id);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasUrl = item.url.trim().isNotEmpty;
    final isPartial = item.isTruncated || item.content.trim().isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(isFavourite ? Icons.star : Icons.star_border),
            color: isFavourite ? colorScheme.primary : null,
            tooltip: isFavourite
                ? l10n.removeFromFavourites
                : l10n.addToFavourites,
            onPressed: () =>
                toggleFavouriteWithFeedback(context, favourites, item),
          ),
          if (hasUrl)
            IconButton(
              icon: const Icon(Icons.open_in_new),
              tooltip: l10n.openOriginalArticle,
              onPressed: () => _openOriginal(context, item.url),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(item),
                if (item.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    item.description,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (item.readableContent.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    item.readableContent,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
                if (isPartial) ...[
                  const SizedBox(height: 16),
                  _PartialContentNotice(message: l10n.partialContentNotice),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (hasUrl)
                      FilledButton.icon(
                        onPressed: () => _openOriginal(context, item.url),
                        icon: const Icon(Icons.open_in_new),
                        label: Text(
                          isPartial
                              ? l10n.readFullArticle
                              : l10n.openOriginalArticle,
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          toggleFavouriteWithFeedback(context, favourites, item),
                      icon: Icon(isFavourite ? Icons.star : Icons.star_border),
                      label: Text(
                        isFavourite
                            ? l10n.removeFromFavourites
                            : l10n.addToFavourites,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(Article item) {
    final hasImage = item.imageUrl != null && item.imageUrl!.trim().isNotEmpty;
    if (!hasImage) return _ArticleHeader(article: item);

    return LayoutBuilder(
      builder: (context, constraints) {
        final image = ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ArticleImage(imageUrl: item.imageUrl, iconSize: 48),
          ),
        );
        if (constraints.maxWidth >= 560) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 240, child: image),
              const SizedBox(width: 16),
              Expanded(child: _ArticleHeader(article: item)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image,
            const SizedBox(height: 16),
            _ArticleHeader(article: item),
          ],
        );
      },
    );
  }

  Future<void> _openOriginal(BuildContext context, String rawUrl) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.openOriginalError)));
      return;
    }

    try {
      final launcher = onLaunchUrl ??
          (url) => launchUrl(url, mode: LaunchMode.externalApplication);
      final launched = await launcher(uri);
      if (!launched && context.mounted) {
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.openOriginalError)));
      }
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.openOriginalError)));
    }
  }
}

class _ArticleHeader extends StatelessWidget {
  const _ArticleHeader({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final author = article.author?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            article.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            if (article.sourceName.trim().isNotEmpty)
              _MetaItem(
                icon: Icons.newspaper_outlined,
                text: article.sourceName.trim(),
              ),
            if (author != null && author.isNotEmpty)
              _MetaItem(
                icon: Icons.person_outline,
                text: l10n.byAuthor(author),
              ),
            _MetaItem(
              icon: Icons.schedule,
              text: formatArticleDate(l10n, article.publishedAt),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 16, color: color)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _PartialContentNotice extends StatelessWidget {
  const _PartialContentNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                size: 20,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
