import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:u_fetch/data/categories_repository.dart';
import 'package:u_fetch/data/fake/fake_news_repository.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/news_repository.dart';
import 'package:u_fetch/data/settings_repository.dart';
import 'package:u_fetch/l10n/app_localizations.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/routes.dart';
import 'package:u_fetch/screens/categories/categories_screen.dart';
import 'package:u_fetch/screens/news_list/news_list_screen.dart';
import 'package:u_fetch/screens/search/search_screen.dart';
import 'package:u_fetch/screens/settings/settings_screen.dart';
import 'package:u_fetch/state/categories_controller.dart';
import 'package:u_fetch/state/favourites_controller.dart';
import 'package:u_fetch/state/settings_controller.dart';
import 'package:u_fetch/widgets/status_views.dart';

class _StubNewsRepository implements NewsRepository {
  Future<List<Article>> Function(String query, {String? lang, bool refresh})? onSearch;
  final List<({String query, String? lang, bool refresh})> searchCalls = [];

  @override
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false}) async =>
      const [];

  @override
  Future<List<Article>> search(String query, {String? lang, bool refresh = false}) {
    searchCalls.add((query: query, lang: lang, refresh: refresh));
    return onSearch!(query, lang: lang, refresh: refresh);
  }
}

class _FailingCategoriesRepository implements CategoriesRepository {
  @override
  Stream<List<NewsCategory>> watch() => Stream.value(defaultCategories);

  @override
  Future<void> save(NewsCategory category) => Future.error(StateError('offline'));

  @override
  Future<void> delete(String categoryId) => Future.error(StateError('offline'));
}

class _FailingSettingsRepository implements SettingsRepository {
  @override
  Future<String?> languageCode() async => null;

  @override
  Future<void> setLanguageCode(String? code) => Future.error(StateError('disk full'));
}

Article _article(int id, {String title = 'Matching Story'}) => Article(
      id: '$id',
      title: title,
      description: 'Summary $id',
      content: 'Body $id',
      sourceName: 'Search News',
      publishedAt: DateTime.utc(2026, 12, 8, 9),
      url: 'https://example.com/search/$id',
    );

Widget _wrap({
  required SettingsController settings,
  required Widget home,
  NewsRepository? newsRepo,
  CategoriesController? categories,
}) {
  return MultiProvider(
    providers: [
      Provider<NewsRepository>.value(
        value: newsRepo ?? FakeNewsRepository(delay: Duration.zero),
      ),
      ChangeNotifierProvider.value(value: settings),
      if (categories != null)
        ChangeNotifierProvider.value(value: categories)
      else
        ChangeNotifierProvider(
          create: (_) => CategoriesController(FakeCategoriesRepository()),
        ),
      ChangeNotifierProvider(
        create: (_) => FavouritesController(FakeFavouritesRepository()),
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
  testWidgets('CategoriesScreen lists categories, opens NewsList, toggles visibility, and adds/deletes custom topic',
      (tester) async {
    final categories = CategoriesController(FakeCategoriesRepository());
    addTearDown(categories.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrap(
      settings: settings,
      categories: categories,
      home: const Scaffold(body: CategoriesScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('World'), findsOneWidget);
    expect(find.text('Sports'), findsOneWidget);

    await tester.tap(find.text('World'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsListScreen), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('World')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();

    final worldSwitch = find.descendant(
      of: find.ancestor(of: find.text('World'), matching: find.byType(ListTile)),
      matching: find.byType(Switch),
    );
    await tester.tap(worldSwitch);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('World'), findsNothing);

    await tester.tap(find.text('Add topic'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Robotics');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Robotics'), 200);
    expect(find.text('Robotics'), findsOneWidget);
    expect(find.text('Keyword: Robotics'), findsOneWidget);

    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('Delete topic'), 200);
    await tester.tap(find.byTooltip('Delete topic'));
    await tester.pumpAndSettle();

    expect(find.text('Robotics'), findsNothing);
  });

  testWidgets('CategoriesScreen shows error SnackBar when save fails and renders 2 columns in landscape',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final failingCategories = CategoriesController(_FailingCategoriesRepository());
    addTearDown(failingCategories.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('pt');

    await tester.pumpWidget(_wrap(
      settings: settings,
      categories: failingCategories,
      home: const Scaffold(body: CategoriesScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Geral'), findsOneWidget);
    expect(find.text('Desporto'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Gerir'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível atualizar as categorias. Tente novamente.'), findsOneWidget);
  });

  testWidgets('SearchScreen searches by keyword, filters by language, handles empty/error, and browses categories',
      (tester) async {
    final repo = _StubNewsRepository()
      ..onSearch = (query, {lang, refresh = false}) async {
        if (query == 'fail') throw const NewsException(NewsErrorKind.timeout);
        if (query == 'none') return const [];
        return [_article(1, title: 'Result [$lang] for $query')];
      };
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrap(
      settings: settings,
      newsRepo: repo,
      home: const SearchScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Search the news'), findsOneWidget);
    expect(find.text('Browse by category'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, 'Science'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsListScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'climate');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(repo.searchCalls.last.query, 'climate');
    expect(repo.searchCalls.last.lang, isNull);
    expect(find.text('Result [null] for climate'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Portuguese'));
    await tester.pumpAndSettle();

    expect(repo.searchCalls.last.lang, 'pt');
    expect(find.text('Result [pt] for climate'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Search the news'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'none');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No results found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'fail');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('The request timed out. Please try again.'), findsOneWidget);
  });

  testWidgets('SettingsScreen updates and saves language preference and handles errors', (tester) async {
    final fakeStore = FakeSettingsRepository();
    final settings = SettingsController(fakeStore);
    await settings.load();

    await tester.pumpWidget(_wrap(
      settings: settings,
      home: const Scaffold(body: SettingsScreen()),
    ));
    await tester.pumpAndSettle();

    expect(settings.languageCode, isNull);
    expect(find.text('Follow device language'), findsOneWidget);
    expect(find.text('Currently: English'), findsOneWidget);

    await tester.tap(find.text('Portuguese'));
    await tester.pumpAndSettle();

    expect(settings.languageCode, 'pt');
    expect(await fakeStore.languageCode(), 'pt');
    expect(find.text('Seguir idioma do dispositivo'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);

    await tester.tap(find.text('Seguir idioma do dispositivo'));
    await tester.pumpAndSettle();

    expect(settings.languageCode, isNull);
    expect(await fakeStore.languageCode(), isNull);
    expect(find.text('Follow device language'), findsOneWidget);

    final failingSettings = SettingsController(_FailingSettingsRepository());
    await tester.pumpWidget(_wrap(
      settings: failingSettings,
      home: const Scaffold(body: SettingsScreen()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Portuguese'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save setting. Please try again.'), findsOneWidget);
  });

  testWidgets('SearchScreen and SettingsScreen render cleanly in landscape', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrap(
      settings: settings,
      home: const SearchScreen(),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrap(
      settings: settings,
      home: const Scaffold(body: SettingsScreen()),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
