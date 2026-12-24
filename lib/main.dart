import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'config.dart';
import 'data/anonymous_user.dart';
import 'data/categories_repository.dart';
import 'data/fake/fake_news_repository.dart';
import 'data/fake/fake_stores.dart';
import 'data/favourites_repository.dart';
import 'data/news_repository.dart';
import 'data/settings_repository.dart';
import 'firebase_options.dart';
import 'state/categories_controller.dart';
import 'state/favourites_controller.dart';
import 'state/settings_controller.dart';

/// Wires the data layer. News come from GNews when a key is set in env.json, otherwise from sample
/// articles. Favourites and categories live in Firestore when a project is set there, otherwise in
/// memory. The language is in SharedPreferences.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (hasFirebase) {
    await Firebase.initializeApp(options: firebaseOptions);
    // Create the anonymous user now; without internet on the very first launch this fails
    // quietly and is retried when the user saves something.
    AnonymousUser().uid().ignore();
  }
  final settings = SettingsController(SharedPrefsSettingsRepository());
  await settings.load();

  runApp(
    MultiProvider(
      providers: [
        Provider<NewsRepository>(create: (_) => hasGnewsApiKey ? GNewsNewsRepository() : FakeNewsRepository()),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => FavouritesController(
            hasFirebase ? FirestoreFavouritesRepository() : FakeFavouritesRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoriesController(
            hasFirebase ? FirestoreCategoriesRepository() : FakeCategoriesRepository(),
          ),
        ),
      ],
      child: const UFetchApp(),
    ),
  );
}
