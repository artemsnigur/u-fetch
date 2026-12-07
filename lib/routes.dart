import 'package:material_ui/material_ui.dart';

import 'models/article.dart';
import 'models/news_category.dart';
import 'screens/article/article_screen.dart';
import 'screens/news_list/news_list_screen.dart';
import 'screens/search/search_screen.dart';

/// Named routes for screens pushed on top of the main navigation shell.
abstract final class AppRoutes {
  static const shell = '/';
  static const newsList = '/news-list';
  static const article = '/article';
  static const search = '/search';
}

/// Resolves named routes pushed from the shell and tab screens.
Route<dynamic>? onGenerateAppRoute(RouteSettings settings, WidgetBuilder shellBuilder) {
  switch (settings.name) {
    case AppRoutes.shell:
      return MaterialPageRoute<void>(settings: settings, builder: shellBuilder);
    case AppRoutes.newsList:
      final category = settings.arguments is NewsCategory ? settings.arguments as NewsCategory : null;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => NewsListScreen(category: category),
      );
    case AppRoutes.article:
      final article = settings.arguments is Article ? settings.arguments as Article : null;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => ArticleScreen(article: article),
      );
    case AppRoutes.search:
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const SearchScreen(),
      );
    default:
      return null;
  }
}
