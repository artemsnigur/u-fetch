import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:u_fetch/app.dart';
import 'package:u_fetch/data/fake/fake_news_repository.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/news_repository.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/routes.dart';
import 'package:u_fetch/screens/article/article_screen.dart';
import 'package:u_fetch/screens/news_list/news_list_screen.dart';
import 'package:u_fetch/screens/search/search_screen.dart';
import 'package:u_fetch/state/categories_controller.dart';
import 'package:u_fetch/state/favourites_controller.dart';
import 'package:u_fetch/state/settings_controller.dart';

Widget _buildTestApp(
  SettingsController settings, {
  NewsRepository? newsRepository,
  FavouritesController? favourites,
}) {
  return MultiProvider(
    providers: [
      Provider<NewsRepository>.value(
        value: newsRepository ?? FakeNewsRepository(delay: Duration.zero),
      ),
      ChangeNotifierProvider.value(value: settings),
      if (favourites != null)
        ChangeNotifierProvider.value(value: favourites)
      else
        ChangeNotifierProvider(
          create: (_) => FavouritesController(FakeFavouritesRepository()),
        ),
      ChangeNotifierProvider(
        create: (_) => CategoriesController(FakeCategoriesRepository()),
      ),
    ],
    child: const UFetchApp(),
  );
}

void main() {
  testWidgets('portrait shell shows bottom navigation and switches tabs', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_buildTestApp(settings));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('U-Fetch')), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Categories')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Categories')), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Favourites')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Favourites')), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Settings')), findsOneWidget);
  });

  testWidgets('landscape shell uses navigation rail without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_buildTestApp(settings));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text('Favourites')),
    );
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Favourites')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigates to search, news list, and article routes', (tester) async {
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_buildTestApp(settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    const category = NewsCategory(
      id: 'sports',
      nameEn: 'Sports',
      namePt: 'Desporto',
      topic: 'sports',
      order: 0,
    );
    navigator.pushNamed(AppRoutes.newsList, arguments: category);
    await tester.pumpAndSettle();
    expect(find.byType(NewsListScreen), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Sports')), findsOneWidget);

    final article = Article(
      id: '1',
      title: 'Sample Headline',
      description: 'Summary',
      content: 'Body',
      sourceName: 'Example Times',
      publishedAt: DateTime.utc(2026, 12, 7),
      url: 'https://example.com/1',
    );
    navigator.pushNamed(AppRoutes.article, arguments: article);
    await tester.pumpAndSettle();
    expect(find.byType(ArticleScreen), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Sample Headline')), findsOneWidget);
  });

  testWidgets('updates labels when switching between English and Portuguese', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_buildTestApp(settings));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);

    await settings.setLanguage('pt');
    await tester.pumpAndSettle();
    expect(find.text('Início'), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Categorias')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Favoritos')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Definições')), findsOneWidget);
  });
}
