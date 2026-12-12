import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:u_fetch/app.dart';
import 'package:u_fetch/data/categories_repository.dart';
import 'package:u_fetch/data/fake/fake_news_repository.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/news_repository.dart';
import 'package:u_fetch/l10n/app_localizations.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/article/article_screen.dart';
import 'package:u_fetch/screens/categories/categories_screen.dart';
import 'package:u_fetch/screens/news_list/news_list_screen.dart';
import 'package:u_fetch/screens/search/search_screen.dart';
import 'package:u_fetch/state/categories_controller.dart';
import 'package:u_fetch/state/favourites_controller.dart';
import 'package:u_fetch/state/settings_controller.dart';
import 'package:u_fetch/theme.dart';

Article _sampleArticle() => Article(
      id: 'u4-1',
      title: 'Accessible News Story Across Portrait and Landscape',
      description: 'Concise summary that remains readable under large text scaling.',
      content: 'Partial content preview ... [900 chars]',
      sourceName: 'Example Times',
      author: 'Alex Rivera',
      publishedAt: DateTime.utc(2026, 12, 8, 12),
      url: 'https://example.com/u4-1',
    );

Widget _wrapApp({
  required Widget home,
  required SettingsController settings,
  required FavouritesController favourites,
  required CategoriesController categories,
  NewsRepository? newsRepo,
  double textScale = 1.0,
}) {
  return MultiProvider(
    providers: [
      Provider<NewsRepository>.value(
        value: newsRepo ?? FakeNewsRepository(delay: Duration.zero),
      ),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: favourites),
      ChangeNotifierProvider.value(value: categories),
    ],
    child: Consumer<SettingsController>(
      builder: (context, currentSettings, _) => MaterialApp(
        theme: buildAppTheme(Brightness.light),
        locale: currentSettings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
}

Future<void> _checkAccessibilityGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

void main() {
  testWidgets('all shell tabs and secondary screens meet Android tap target and label guidelines',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settings = SettingsController(FakeSettingsRepository());
      await settings.setLanguage('en');
      final favRepo = FakeFavouritesRepository();
      await favRepo.add(_sampleArticle());
      final favourites = FavouritesController(favRepo);
      addTearDown(favourites.dispose);
      final categories = CategoriesController(FakeCategoriesRepository());
      addTearDown(categories.dispose);

      await tester.pumpWidget(_wrapApp(
        home: const AppShell(),
        settings: settings,
        favourites: favourites,
        categories: categories,
      ));
      await tester.pumpAndSettle();
      await _checkAccessibilityGuidelines(tester);

      for (final tab in ['Categories', 'Favourites', 'Settings']) {
        await tester.tap(
          find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
        );
        await tester.pumpAndSettle();
        await _checkAccessibilityGuidelines(tester);
      }

      await tester.pumpWidget(_wrapApp(
        home: NewsListScreen(category: defaultCategories.first),
        settings: settings,
        favourites: favourites,
        categories: categories,
      ));
      await tester.pumpAndSettle();
      await _checkAccessibilityGuidelines(tester);

      await tester.pumpWidget(_wrapApp(
        home: ArticleScreen(article: _sampleArticle()),
        settings: settings,
        favourites: favourites,
        categories: categories,
      ));
      await tester.pumpAndSettle();
      await _checkAccessibilityGuidelines(tester);

      await tester.pumpWidget(_wrapApp(
        home: const SearchScreen(),
        settings: settings,
        favourites: favourites,
        categories: categories,
      ));
      await tester.pumpAndSettle();
      await _checkAccessibilityGuidelines(tester);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('every screen renders without overflow under 2.0x text scaling in portrait and landscape',
      (tester) async {
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('pt');
    final favRepo = FakeFavouritesRepository();
    await favRepo.add(_sampleArticle());
    final favourites = FavouritesController(favRepo);
    addTearDown(favourites.dispose);
    final categories = CategoriesController(FakeCategoriesRepository());
    addTearDown(categories.dispose);

    final sizes = [const Size(360, 640), const Size(640, 320)];
    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapApp(
        home: const AppShell(),
        settings: settings,
        favourites: favourites,
        categories: categories,
        textScale: 2.0,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final navFinder = size.width >= 600 ? find.byType(NavigationRail) : find.byType(NavigationBar);
      for (final tab in ['Categorias', 'Favoritos', 'Definições']) {
        final target = find.descendant(of: navFinder, matching: find.text(tab));
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(_wrapApp(
        home: NewsListScreen(category: defaultCategories.first),
        settings: settings,
        favourites: favourites,
        categories: categories,
        textScale: 2.0,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_wrapApp(
        home: ArticleScreen(article: _sampleArticle()),
        settings: settings,
        favourites: favourites,
        categories: categories,
        textScale: 2.0,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_wrapApp(
        home: const SearchScreen(),
        settings: settings,
        favourites: favourites,
        categories: categories,
        textScale: 2.0,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets('SearchScreen and CategoriesScreen dialog do not overflow with landscape keyboard inset',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 160);
    addTearDown(tester.view.reset);

    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');
    final favourites = FavouritesController(FakeFavouritesRepository());
    addTearDown(favourites.dispose);
    final categories = CategoriesController(FakeCategoriesRepository());
    addTearDown(categories.dispose);

    await tester.pumpWidget(_wrapApp(
      home: const SearchScreen(),
      settings: settings,
      favourites: favourites,
      categories: categories,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrapApp(
      home: const Scaffold(body: CategoriesScreen()),
      settings: settings,
      favourites: favourites,
      categories: categories,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add topic'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
