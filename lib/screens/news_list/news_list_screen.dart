import 'package:material_ui/material_ui.dart';

import '../../data/news_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/article.dart';
import '../../models/news_category.dart';
import '../../routes.dart';
import '../../widgets/article_card.dart';
import '../news_feed_mixin.dart';

/// News list screen loading headlines or keyword search results for [category].
class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key, this.category});

  final NewsCategory? category;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen>
    with NewsFeedMixin<NewsListScreen> {
  static const double _maxContentWidth = 760;

  @override
  void didUpdateWidget(covariant NewsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category?.id != widget.category?.id ||
        oldWidget.category?.topic != widget.category?.topic ||
        oldWidget.category?.query != widget.category?.query) {
      articles = const [];
      error = null;
      loadNews();
    }
  }

  @override
  Future<List<Article>> fetchArticles(
    NewsRepository repo,
    String lang, {
    required bool refresh,
  }) {
    final category = widget.category;
    return category != null
        ? repo.forCategory(category, lang: lang, refresh: refresh)
        : repo.headlines(lang: lang, refresh: refresh);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final title = widget.category?.name(languageCode) ?? l10n.newsListTitle;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: isLoading ? null : () => loadNews(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.navSearch,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
          ),
        ],
        bottom: isLoading && articles.isNotEmpty
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () => loadNews(refresh: true),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final status = buildStatusView(onRetry: () => loadNews(refresh: true));
    if (status != null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(hasScrollBody: false, child: status)],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: articles.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final article = articles[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ArticleCard(
                article: article,
                onTap: () => openArticle(article),
              ),
            ),
          ),
        );
      },
    );
  }
}
