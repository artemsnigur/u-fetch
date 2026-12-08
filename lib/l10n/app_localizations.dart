import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'U-Fetch'**
  String get appTitle;

  /// Bottom navigation label for the Home tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for the Categories tab
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// Bottom navigation label for the Favourites tab
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get navFavourites;

  /// Bottom navigation label for the Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Title and tooltip for the Search screen
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// Fallback title for the category news list screen
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsListTitle;

  /// Title for the article details screen
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get articleDetailsTitle;

  /// Placeholder text shown inside screens until implemented
  ///
  /// In en, this message translates to:
  /// **'{section} screen'**
  String shellPlaceholder(String section);

  /// Tagline shown in the Home screen header
  ///
  /// In en, this message translates to:
  /// **'Top stories and news by category'**
  String get homeSubtitle;

  /// Section title for the featured article on Home
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featuredNews;

  /// Section title for latest articles on Home
  ///
  /// In en, this message translates to:
  /// **'Latest news'**
  String get latestNews;

  /// Action label and tooltip for refreshing news
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Button label on error views to retry loading
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Message shown while news articles are loading
  ///
  /// In en, this message translates to:
  /// **'Loading news…'**
  String get loadingNews;

  /// Heading shown when a news request returns an empty list
  ///
  /// In en, this message translates to:
  /// **'No articles found'**
  String get emptyNewsTitle;

  /// Subtitle shown when a news list is empty
  ///
  /// In en, this message translates to:
  /// **'Pull down or refresh to check for new headlines.'**
  String get emptyNewsMessage;

  /// Error message for NewsErrorKind.noInternet
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNoInternet;

  /// Error message for NewsErrorKind.timeout
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorTimeout;

  /// Error message for NewsErrorKind.quotaExceeded
  ///
  /// In en, this message translates to:
  /// **'Daily news limit reached. Try again later.'**
  String get errorQuotaExceeded;

  /// Error message for NewsErrorKind.unauthorized
  ///
  /// In en, this message translates to:
  /// **'News API key is missing or invalid.'**
  String get errorUnauthorized;

  /// Error message for NewsErrorKind.server
  ///
  /// In en, this message translates to:
  /// **'The news service is temporarily unavailable.'**
  String get errorServer;

  /// Error message for NewsErrorKind.invalidResponse
  ///
  /// In en, this message translates to:
  /// **'Received an unexpected response from the news service.'**
  String get errorInvalidResponse;

  /// Fallback error message when an unknown error occurs
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading news.'**
  String get errorUnexpected;

  /// Action to add an article to favourites
  ///
  /// In en, this message translates to:
  /// **'Save to favourites'**
  String get addToFavourites;

  /// Action to remove an article from favourites
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFromFavourites;

  /// Confirmation message when an article is saved
  ///
  /// In en, this message translates to:
  /// **'Added to favourites'**
  String get addedToFavourites;

  /// Confirmation message when an article is removed
  ///
  /// In en, this message translates to:
  /// **'Removed from favourites'**
  String get removedFromFavourites;

  /// Error message shown if saving or removing a favourite fails
  ///
  /// In en, this message translates to:
  /// **'Could not update favourites. Please try again.'**
  String get favouriteSaveError;

  /// Button label to open the full article in the browser
  ///
  /// In en, this message translates to:
  /// **'Open original article'**
  String get openOriginalArticle;

  /// Button label to read the full article when API content is truncated or missing
  ///
  /// In en, this message translates to:
  /// **'Read full article'**
  String get readFullArticle;

  /// Error message shown if launching the external article URL fails
  ///
  /// In en, this message translates to:
  /// **'Could not open the article link.'**
  String get openOriginalError;

  /// Notice shown when article content is truncated or unavailable
  ///
  /// In en, this message translates to:
  /// **'Only a preview is available from the news source. Open the original article to read the full text.'**
  String get partialContentNotice;

  /// Attribution text when an article includes an author name
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String byAuthor(String author);

  /// Heading shown when the user has no favourite articles
  ///
  /// In en, this message translates to:
  /// **'No saved articles'**
  String get emptyFavouritesTitle;

  /// Subtitle shown when the user has no favourite articles
  ///
  /// In en, this message translates to:
  /// **'Tap the star on any article to save it for offline reading.'**
  String get emptyFavouritesMessage;

  /// Heading shown if ArticleScreen opens without an article
  ///
  /// In en, this message translates to:
  /// **'Article unavailable'**
  String get articleNotFound;

  /// Message shown if ArticleScreen opens without an article
  ///
  /// In en, this message translates to:
  /// **'No article details were provided.'**
  String get articleNotFoundMessage;

  /// Button label to toggle category visibility editing
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageCategories;

  /// Button label to exit category editing mode
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Button label to create a custom keyword category
  ///
  /// In en, this message translates to:
  /// **'Add topic'**
  String get addTopic;

  /// Dialog title for adding a custom keyword category
  ///
  /// In en, this message translates to:
  /// **'Add custom topic'**
  String get addTopicTitle;

  /// Input hint when adding a custom keyword category
  ///
  /// In en, this message translates to:
  /// **'Topic keyword (e.g. robotics)'**
  String get addTopicHint;

  /// Validation message when topic keyword input is empty
  ///
  /// In en, this message translates to:
  /// **'Enter a topic keyword.'**
  String get topicRequiredError;

  /// Cancel button label in dialogs
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Confirm add button label in dialogs
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Tooltip for deleting a custom keyword category
  ///
  /// In en, this message translates to:
  /// **'Delete topic'**
  String get deleteTopic;

  /// Subtitle for categories backed by a keyword search
  ///
  /// In en, this message translates to:
  /// **'Keyword: {query}'**
  String keywordCategorySubtitle(String query);

  /// Heading shown when all categories are hidden
  ///
  /// In en, this message translates to:
  /// **'No visible categories'**
  String get emptyCategoriesTitle;

  /// Subtitle shown when no categories are visible
  ///
  /// In en, this message translates to:
  /// **'Enable categories in Manage or add a custom topic.'**
  String get emptyCategoriesMessage;

  /// Error message shown if saving or deleting a category fails
  ///
  /// In en, this message translates to:
  /// **'Could not update categories. Please try again.'**
  String get categoryUpdateError;

  /// Placeholder text in the search field
  ///
  /// In en, this message translates to:
  /// **'Search news by keyword…'**
  String get searchHint;

  /// Tooltip for clearing the search query
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Label above the search language filter chips
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get searchLanguageLabel;

  /// Search language filter option meaning any language
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchLangAll;

  /// Section label for quick category browsing on Search
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get browseCategories;

  /// Empty initial prompt title on the Search screen
  ///
  /// In en, this message translates to:
  /// **'Search the news'**
  String get searchPromptTitle;

  /// Empty initial prompt message on the Search screen
  ///
  /// In en, this message translates to:
  /// **'Type a keyword above or pick a category to explore.'**
  String get searchPromptMessage;

  /// Heading shown when keyword search returns no articles
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResultsTitle;

  /// Message shown when keyword search returns no articles
  ///
  /// In en, this message translates to:
  /// **'No articles matched \"{query}\". Try another keyword or language.'**
  String searchNoResultsMessage(String query);

  /// Section title for language preferences in Settings
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// Option to use the device locale automatically
  ///
  /// In en, this message translates to:
  /// **'Follow device language'**
  String get languageSystem;

  /// Subtitle showing the active resolved language when following device
  ///
  /// In en, this message translates to:
  /// **'Currently: {language}'**
  String languageSystemSubtitle(String language);

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Portuguese language option
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePortuguese;

  /// Explanation of how news language follows the interface language
  ///
  /// In en, this message translates to:
  /// **'Headlines and category feeds follow the selected language. Unsupported device languages default to English.'**
  String get settingsNewsLanguageNote;

  /// Error message shown if saving a setting fails
  ///
  /// In en, this message translates to:
  /// **'Could not save setting. Please try again.'**
  String get settingsSaveError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
