import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/favourites_repository.dart';
import 'package:u_fetch/l10n/app_localizations.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/routes.dart';
import 'package:u_fetch/screens/article/article_screen.dart';
import 'package:u_fetch/screens/favourites/favourites_screen.dart';
import 'package:u_fetch/state/favourites_controller.dart';
import 'package:u_fetch/state/settings_controller.dart';
import 'package:u_fetch/widgets/article_card.dart';
import 'package:u_fetch/widgets/status_views.dart';

class _FailingFavouritesRepository implements FavouritesRepository {
  @override
  Stream<List<Article>> watch() => Stream.value(const []);

  @override
  Future<void> add(Article article) => Future.error(StateError('offline'));

  @override
  Future<void> remove(String articleId) => Future.error(StateError('offline'));
}

Article _makeArticle({
  String id = '1',
  String title = 'Headline',
  String description = 'Lead summary',
  String content = 'Complete article body text.',
  String? imageUrl,
  String sourceName = 'Daily News',
  String? author = 'Jane Doe',
  String url = 'https://example.com/story',
}) =>
    Article(
      id: id,
      title: title,
      description: description,
      content: content,
      imageUrl: imageUrl,
      sourceName: sourceName,
      author: author,
      publishedAt: DateTime.utc(2026, 12, 8, 10, 30),
      url: url,
    );

Widget _wrap({
  required FavouritesController favourites,
  required SettingsController settings,
  required Widget home,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: favourites),
      ChangeNotifierProvider.value(value: settings),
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
  testWidgets('ArticleScreen displays details, hides missing author, and handles null article', (tester) async {
    final favourites = FavouritesController(FakeFavouritesRepository());
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    final fullArticle = _makeArticle();
    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(article: fullArticle),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Headline'), findsNWidgets(2));
    expect(find.text('Lead summary'), findsOneWidget);
    expect(find.text('Complete article body text.'), findsOneWidget);
    expect(find.text('Daily News'), findsOneWidget);
    expect(find.text('By Jane Doe'), findsOneWidget);
    expect(find.text('Open original article'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);

    final noAuthorArticle = _makeArticle(author: null);
    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(article: noAuthorArticle),
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.person_outline), findsNothing);

    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: const ArticleScreen(article: null),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('Article unavailable'), findsOneWidget);
  });

  testWidgets('ArticleScreen shows partial-content fallback when content is truncated or empty', (tester) async {
    final favourites = FavouritesController(FakeFavouritesRepository());
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    final truncated = _makeArticle(
      content: 'Preview paragraph ... [1234 chars]',
    );
    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(article: truncated),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Preview paragraph…'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.text('Read full article'), findsOneWidget);

    final emptyContent = _makeArticle(content: '');
    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(article: emptyContent),
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.text('Read full article'), findsOneWidget);
  });

  testWidgets('ArticleScreen opens original link and shows error SnackBar when launch fails', (tester) async {
    final favourites = FavouritesController(FakeFavouritesRepository());
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    Uri? launchedUri;
    var shouldSucceed = true;

    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(
        article: _makeArticle(url: 'https://example.com/news/1'),
        onLaunchUrl: (uri) async {
          launchedUri = uri;
          return shouldSucceed;
        },
      ),
    ));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open original article'));
    await tester.tap(find.text('Open original article'));
    await tester.pumpAndSettle();

    expect(launchedUri, Uri.parse('https://example.com/news/1'));

    shouldSucceed = false;
    await tester.tap(find.text('Open original article'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open the article link.'), findsOneWidget);
  });

  testWidgets('ArticleScreen toggles favourites and handles persistence failure', (tester) async {
    final repo = FakeFavouritesRepository();
    final favourites = FavouritesController(repo);
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    final article = _makeArticle(id: 'fav-1');
    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: ArticleScreen(article: article),
    ));
    await tester.pumpAndSettle();

    expect(favourites.isFavourite('fav-1'), isFalse);
    expect(find.text('Save to favourites'), findsOneWidget);

    await tester.ensureVisible(find.text('Save to favourites'));
    await tester.tap(find.text('Save to favourites'));
    await tester.pumpAndSettle();

    expect(favourites.isFavourite('fav-1'), isTrue);
    expect(find.text('Remove from favourites'), findsOneWidget);
    expect(find.text('Added to favourites'), findsOneWidget);

    await tester.tap(find.text('Remove from favourites'));
    await tester.pumpAndSettle();

    expect(favourites.isFavourite('fav-1'), isFalse);
    expect(find.text('Removed from favourites'), findsOneWidget);

    final failing = FavouritesController(_FailingFavouritesRepository());
    addTearDown(failing.dispose);
    await tester.pumpWidget(_wrap(
      favourites: failing,
      settings: settings,
      home: ArticleScreen(article: article),
    ));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save to favourites'));
    await tester.tap(find.text('Save to favourites'));
    await tester.pumpAndSettle();

    expect(find.text('Could not update favourites. Please try again.'), findsOneWidget);
  });

  testWidgets('FavouritesScreen shows empty state, renders saved articles offline, opens details, and removes', (tester) async {
    final repo = FakeFavouritesRepository();
    final favourites = FavouritesController(repo);
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('en');

    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: const Scaffold(body: FavouritesScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No saved articles'), findsOneWidget);

    final saved = _makeArticle(id: 'saved-1', title: 'Saved Offline Story');
    await repo.add(saved);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsNothing);
    expect(find.byType(ArticleCard), findsOneWidget);
    expect(find.text('Saved Offline Story'), findsOneWidget);

    await tester.tap(find.text('Saved Offline Story'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyView), findsOneWidget);
    expect(favourites.items, isEmpty);
  });

  testWidgets('ArticleScreen and FavouritesScreen support landscape and Portuguese', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = FakeFavouritesRepository();
    final article = _makeArticle(
      id: 'pt-1',
      title: 'Notícia Guardada',
      imageUrl: 'https://example.com/photo.jpg',
      content: 'Texto parcial ... [500 chars]',
    );
    await repo.add(article);
    final favourites = FavouritesController(repo);
    addTearDown(favourites.dispose);
    final settings = SettingsController(FakeSettingsRepository());
    await settings.setLanguage('pt');

    await tester.pumpWidget(_wrap(
      favourites: favourites,
      settings: settings,
      home: const Scaffold(body: FavouritesScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Notícia Guardada'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Notícia Guardada'));
    await tester.pumpAndSettle();

    expect(find.text('Ler artigo completo'), findsOneWidget);
    expect(find.text('Remover dos favoritos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
