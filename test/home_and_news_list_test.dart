import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:u_fetch/app.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/news_repository.dart';
import 'package:u_fetch/l10n/app_localizations.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/routes.dart';
import 'package:u_fetch/screens/article/article_screen.dart';
import 'package:u_fetch/screens/home/home_screen.dart';
import 'package:u_fetch/screens/news_list/news_list_screen.dart';
import 'package:u_fetch/state/categories_controller.dart';
import 'package:u_fetch/state/favourites_controller.dart';
import 'package:u_fetch/state/settings_controller.dart';
import 'package:u_fetch/widgets/article_card.dart';
import 'package:u_fetch/widgets/status_views.dart';

class _StubNewsRepository implements NewsRepository {
  Future<List<Article>> Function({String? topic, required String lang, bool refresh})? onHeadlines;
  Future<List<Article>> Function(String query, {String? lang, bool refresh})? onSearch;

  final List<({String? topic, String lang, bool refresh})> headlineCalls = [];
  final List<({String query, String? lang, bool refresh})> searchCalls = [];

  @override
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false}) {
    headlineCalls.add((topic: topic, lang: lang, refresh: refresh));
    return onHeadlines!(topic: topic, lang: lang, refresh: refresh);
  }

  @override
  Future<List<Article>> search(String query, {String? lang, bool refresh = false}) {
    searchCalls.add((query: query, lang: lang, refresh: refresh));
    return onSearch!(query, lang: lang, refresh: refresh);
  }
}

Article _article(int index, {String lang = 'en'}) => Article(
      id: '$lang-$index',
      title: '[$lang] Headline $index',
      description: 'Summary for story $index',
      content: 'Body text for story $index',
      sourceName: 'Test Times',
      publishedAt: DateTime.utc(2026, 12, 7, 12).subtract(Duration(hours: index)),
      url: 'https://example.com/$lang/$index',
    );

Widget _wrapWithProviders({
  required NewsRepository repo,
  required SettingsController settings,
  required Widget home,
}) {
  return MultiProvider(
    providers: [
      Provider<NewsRepository>.value(value: repo),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(
        create: (_) => FavouritesController(FakeFavouritesRepository()),
      ),
      ChangeNotifierProvider(
        create: (_) => CategoriesController(FakeCategoriesRepository()),
      ),
    ],
    child: Consumer<SettingsController>(
      builder: (context, currentSettings, _) => MaterialApp(
        locale: currentSettings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: home,
        onGenerateRoute: (routeSettings) => onGenerateAppRoute(
          routeSettings,
          (_) => home,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('HomeScreen shows loading, then featured and latest news, and shortcuts work', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final completer = Completer<List<Article>>();
    final repo = _StubNewsRepository()
      ..onHeadlines = ({topic, required lang, refresh = false}) => completer.future;
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const AppShell(),
    ));
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.descendant(of: find.byType(HomeScreen), matching: find.text('U-Fetch')), findsOneWidget);

    completer.complete([_article(1), _article(2), _article(3)]);
    await tester.pumpAndSettle();

    expect(find.byType(LoadingView), findsNothing);
    expect(find.text('Featured'), findsOneWidget);
    expect(find.byType(ArticleCard), findsWidgets);
    expect(find.text('[en] Headline 1'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(HomeScreen), matching: find.text('Categories')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Categories')), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: find.byType(HomeScreen), matching: find.text('Favourites')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Favourites')), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Latest news'), 200);
    expect(find.text('Latest news'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Summary for story 2'), 200);
    expect(find.text('Summary for story 2'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('[en] Headline 3'), 200);
    expect(find.text('[en] Headline 3'), findsOneWidget);
  });

  testWidgets('HomeScreen reloads when language changes and navigates to article details', (tester) async {
    final repo = _StubNewsRepository()
      ..onHeadlines = ({topic, required lang, refresh = false}) async => [
            _article(1, lang: lang),
            _article(2, lang: lang),
          ];
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const Scaffold(body: HomeScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('[en] Headline 1'), findsOneWidget);
    expect(repo.headlineCalls.last.lang, 'en');

    await settings.setLanguage('pt');
    await tester.pumpAndSettle();

    expect(find.text('Em destaque'), findsOneWidget);
    expect(find.text('Últimas notícias'), findsOneWidget);
    expect(find.text('[pt] Headline 1'), findsOneWidget);
    expect(repo.headlineCalls.last.lang, 'pt');

    await tester.tap(find.text('[pt] Headline 1'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleScreen), findsOneWidget);
  });

  testWidgets('HomeScreen renders cleanly in landscape without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _StubNewsRepository()
      ..onHeadlines = ({topic, required lang, refresh = false}) async => [
            _article(1),
            _article(2),
          ];
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const AppShell(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('[en] Headline 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NewsListScreen handles topic, keyword category, empty state, and refresh', (tester) async {
    var shouldReturnEmpty = true;
    final repo = _StubNewsRepository()
      ..onHeadlines = (({topic, required lang, refresh = false}) async =>
          shouldReturnEmpty ? const [] : [_article(10)])
      ..onSearch = (query, {lang, refresh = false}) async => [_article(20)];
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    const topicCategory = NewsCategory(
      id: 'science',
      nameEn: 'Science',
      namePt: 'Ciência',
      topic: 'science',
      order: 0,
    );

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const NewsListScreen(category: topicCategory),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(repo.headlineCalls.single.topic, 'science');
    expect(repo.headlineCalls.single.refresh, isFalse);

    shouldReturnEmpty = false;
    await tester.tap(find.byIcon(Icons.refresh).first);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsNothing);
    expect(find.text('[en] Headline 10'), findsOneWidget);
    expect(repo.headlineCalls.last.refresh, isTrue);

    const keywordCategory = NewsCategory(
      id: 'politics',
      nameEn: 'Politics',
      namePt: 'Política',
      query: 'politics OR política',
      order: 1,
    );
    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const NewsListScreen(category: keywordCategory),
    ));
    await tester.pumpAndSettle();

    expect(repo.searchCalls.single.query, 'politics OR política');
    expect(find.text('[en] Headline 20'), findsOneWidget);
  });

  testWidgets('NewsListScreen maps errors to localized messages and recovers on retry', (tester) async {
    var fail = true;
    final repo = _StubNewsRepository()
      ..onHeadlines = ({topic, required lang, refresh = false}) async {
        if (fail) throw const NewsException(NewsErrorKind.noInternet);
        return [_article(1)];
      };
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const NewsListScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(
      find.text('No internet connection. Check your network and try again.'),
      findsOneWidget,
    );

    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('[en] Headline 1'), findsOneWidget);
  });

  testWidgets('NewsListScreen keeps loaded articles and shows SnackBar if refresh fails', (tester) async {
    var fail = false;
    final repo = _StubNewsRepository()
      ..onHeadlines = ({topic, required lang, refresh = false}) async {
        if (fail) throw const NewsException(NewsErrorKind.quotaExceeded);
        return [_article(1)];
      };
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrapWithProviders(
      repo: repo,
      settings: settings,
      home: const NewsListScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('[en] Headline 1'), findsOneWidget);

    fail = true;
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(find.text('[en] Headline 1'), findsOneWidget);
    expect(find.text('Daily news limit reached. Try again later.'), findsOneWidget);
  });

  test('newsErrorMessage maps every NewsErrorKind in both languages', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));

    for (final kind in NewsErrorKind.values) {
      final err = NewsException(kind);
      expect(newsErrorMessage(en, err), isNotEmpty);
      expect(newsErrorMessage(pt, err), isNotEmpty);
      expect(newsErrorMessage(en, err), isNot(equals(newsErrorMessage(pt, err))));
    }
    expect(newsErrorMessage(en, StateError('boom')), en.errorUnexpected);
    expect(newsErrorMessage(pt, StateError('boom')), pt.errorUnexpected);
  });
}
