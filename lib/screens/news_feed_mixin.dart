import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/news_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/article.dart';
import '../routes.dart';
import '../state/settings_controller.dart';
import '../widgets/status_views.dart';

/// Shared state management for screens that load and refresh a list of [Article]s.
mixin NewsFeedMixin<T extends StatefulWidget> on State<T> {
  List<Article> articles = const [];
  bool isLoading = false;
  Object? error;
  String? _loadedLang;
  int _requestId = 0;

  /// Fetches articles from [repo] in [lang], optionally bypassing cache when [refresh] is true.
  Future<List<Article>> fetchArticles(
    NewsRepository repo,
    String lang, {
    required bool refresh,
  });

  /// Returns a status widget when the feed has no loaded articles to display, or null otherwise.
  Widget? buildStatusView({required VoidCallback onRetry}) {
    if (isLoading && articles.isEmpty) return const LoadingView();
    if (error != null && articles.isEmpty) {
      return ErrorView(error: error!, onRetry: onRetry);
    }
    if (articles.isEmpty) return EmptyView(onRefresh: onRetry);
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = SettingsController.newsLanguageFor(Localizations.localeOf(context));
    if (_loadedLang != lang) {
      _loadedLang = lang;
      loadNews();
    }
  }

  /// Loads or reloads articles for the current interface language.
  Future<void> loadNews({bool refresh = false}) async {
    final lang = _loadedLang ??
        SettingsController.newsLanguageFor(Localizations.localeOf(context));
    final repo = context.read<NewsRepository>();
    final requestId = ++_requestId;

    setState(() {
      isLoading = true;
      if (articles.isEmpty) error = null;
    });

    try {
      final result = await fetchArticles(repo, lang, refresh: refresh);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        articles = result;
        error = null;
        isLoading = false;
      });
    } catch (caught) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        isLoading = false;
        if (articles.isEmpty) error = caught;
      });
      if (articles.isNotEmpty) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        final message = newsErrorMessage(AppLocalizations.of(context), caught);
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// Opens [article] on the article details route.
  void openArticle(Article article) {
    Navigator.pushNamed(context, AppRoutes.article, arguments: article);
  }
}
