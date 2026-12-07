// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'U-Fetch';

  @override
  String get navHome => 'Home';

  @override
  String get navCategories => 'Categories';

  @override
  String get navFavourites => 'Favourites';

  @override
  String get navSettings => 'Settings';

  @override
  String get navSearch => 'Search';

  @override
  String get newsListTitle => 'News';

  @override
  String get articleDetailsTitle => 'Article';

  @override
  String shellPlaceholder(String section) {
    return '$section screen';
  }

  @override
  String get homeSubtitle => 'Top stories and news by category';

  @override
  String get featuredNews => 'Featured';

  @override
  String get latestNews => 'Latest news';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Try again';

  @override
  String get loadingNews => 'Loading news…';

  @override
  String get emptyNewsTitle => 'No articles found';

  @override
  String get emptyNewsMessage =>
      'Pull down or refresh to check for new headlines.';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout => 'The request timed out. Please try again.';

  @override
  String get errorQuotaExceeded => 'Daily news limit reached. Try again later.';

  @override
  String get errorUnauthorized => 'News API key is missing or invalid.';

  @override
  String get errorServer => 'The news service is temporarily unavailable.';

  @override
  String get errorInvalidResponse =>
      'Received an unexpected response from the news service.';

  @override
  String get errorUnexpected => 'Something went wrong while loading news.';
}
