import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/article.dart';

/// Card displaying an [Article]'s image, title, summary, source, and date.
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    this.onTap,
    this.featured = false,
    this.trailing,
  });

  const ArticleCard.featured({
    super.key,
    required this.article,
    this.onTap,
    this.trailing,
  }) : featured = true;

  final Article article;
  final VoidCallback? onTap;
  final bool featured;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: featured ? _buildFeatured(context) : _buildCompact(context),
      ),
    );
  }

  Widget _buildFeatured(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 520;
        final textContent = Padding(
          padding: const EdgeInsets.all(16),
          child: _ArticleTextBlock(
            article: article,
            featured: true,
            trailing: trailing,
          ),
        );

        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 160),
                    child: ArticleImage(imageUrl: article.imageUrl),
                  ),
                ),
                Expanded(child: textContent),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ArticleImage(imageUrl: article.imageUrl),
            ),
            textContent,
          ],
        );
      },
    );
  }

  Widget _buildCompact(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 108,
              height: 92,
              child: ArticleImage(imageUrl: article.imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ArticleTextBlock(
              article: article,
              featured: false,
              trailing: trailing,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleTextBlock extends StatelessWidget {
  const _ArticleTextBlock({
    required this.article,
    required this.featured,
    this.trailing,
  });

  final Article article;
  final bool featured;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final formattedDate = formatArticleDate(l10n, article.publishedAt);
    final metaStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                article.title,
                style: featured ? theme.textTheme.titleLarge : theme.textTheme.titleSmall,
                maxLines: featured ? 3 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ?trailing,
          ],
        ),
        if (article.description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            article.description,
            style: (featured ? theme.textTheme.bodyMedium : theme.textTheme.bodySmall)?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: featured ? 3 : 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            if (article.sourceName.isNotEmpty)
              Text(
                article.sourceName,
                style: metaStyle?.copyWith(fontWeight: FontWeight.w600),
              ),
            if (article.sourceName.isNotEmpty)
              ExcludeSemantics(child: Text('•', style: metaStyle)),
            Text(formattedDate, style: metaStyle),
          ],
        ),
      ],
    );
  }
}

/// Formats [publishedAt] in the current locale as a medium date with 24h time.
String formatArticleDate(AppLocalizations l10n, DateTime publishedAt) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(publishedAt.toLocal());

/// Cached article image with a clean placeholder fallback when missing or offline.
class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.imageUrl, this.iconSize = 32});

  final String? imageUrl;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return _ImagePlaceholder(iconSize: iconSize);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => _ImagePlaceholder(iconSize: iconSize),
      errorWidget: (_, _, _) => _ImagePlaceholder(iconSize: iconSize),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: ExcludeSemantics(
          child: Icon(
            Icons.newspaper_outlined,
            size: iconSize,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
