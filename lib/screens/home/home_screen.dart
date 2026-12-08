import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/news_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../widgets/article_card.dart';
import '../news_feed_mixin.dart';

/// Home tab displaying app branding, quick shortcuts, featured story, and latest headlines.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onOpenCategories,
    this.onOpenFavourites,
  });

  final VoidCallback? onOpenCategories;
  final VoidCallback? onOpenFavourites;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with NewsFeedMixin<HomeScreen> {
  static const double _maxContentWidth = 760;

  @override
  Future<List<Article>> fetchArticles(
    NewsRepository repo,
    String lang, {
    required bool refresh,
  }) =>
      repo.headlines(lang: lang, refresh: refresh);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () => loadNews(refresh: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _constrainedSliver(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: _HomeHeader(
              onOpenCategories:
                  widget.onOpenCategories ?? () => AppShell.selectTab(context, 1),
              onOpenFavourites:
                  widget.onOpenFavourites ?? () => AppShell.selectTab(context, 2),
            ),
          ),
          ..._buildBodySlivers(context, l10n),
        ],
      ),
    );
  }

  List<Widget> _buildBodySlivers(BuildContext context, AppLocalizations l10n) {
    final status = buildStatusView(onRetry: () => loadNews(refresh: true));
    if (status != null) {
      return [SliverFillRemaining(hasScrollBody: false, child: status)];
    }

    final featured = articles.first;
    final latest = articles.skip(1).toList();
    return [
      _constrainedSliver(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: _SectionHeader(
          title: l10n.featuredNews,
          trailing: IconButton(
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: isLoading ? null : () => loadNews(refresh: true),
          ),
        ),
      ),
      _constrainedSliver(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ArticleCard.featured(
          article: featured,
          onTap: () => openArticle(featured),
        ),
      ),
      if (latest.isNotEmpty) ...[
        _constrainedSliver(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: _SectionHeader(title: l10n.latestNews),
        ),
        SliverList.builder(
          itemCount: latest.length,
          itemBuilder: (context, index) => _constrainedBox(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              index == latest.length - 1 ? 24 : 10,
            ),
            child: ArticleCard(
              article: latest[index],
              onTap: () => openArticle(latest[index]),
            ),
          ),
        ),
      ] else
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }

  Widget _constrainedSliver({
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) =>
      SliverToBoxAdapter(child: _constrainedBox(padding: padding, child: child));

  Widget _constrainedBox({
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) =>
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Padding(padding: padding, child: child),
        ),
      );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.onOpenCategories,
    required this.onOpenFavourites,
  });

  final VoidCallback onOpenCategories;
  final VoidCallback onOpenFavourites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final brand = Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.newspaper_rounded,
              color: colorScheme.onPrimary,
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.homeSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final shortcuts = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonalIcon(
          onPressed: onOpenCategories,
          icon: const Icon(Icons.category_outlined),
          label: Text(l10n.navCategories),
        ),
        FilledButton.tonalIcon(
          onPressed: onOpenFavourites,
          icon: const Icon(Icons.star_outline),
          label: Text(l10n.navFavourites),
        ),
      ],
    );

    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.45),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 560) {
              return Row(
                children: [
                  Expanded(child: brand),
                  const SizedBox(width: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
                    child: shortcuts,
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                brand,
                const SizedBox(height: 12),
                shortcuts,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
