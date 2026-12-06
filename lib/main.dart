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

/// Wires the data layer. News come from GNews when a key is set in env.json, otherwise from sample
/// articles. Favourites and categories live in Firestore; settings are still a fake until D3.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Create the anonymous user now; without internet on the very first launch this fails
  // quietly and is retried when the user saves something.
  AnonymousUser().uid().ignore();

  runApp(
    MultiProvider(
      providers: [
        Provider<NewsRepository>(create: (_) => hasGnewsApiKey ? GNewsNewsRepository() : FakeNewsRepository()),
        Provider<SettingsRepository>(create: (_) => FakeSettingsRepository()),
        ChangeNotifierProvider(create: (_) => FavouritesController(FirestoreFavouritesRepository())),
        ChangeNotifierProvider(create: (_) => CategoriesController(FirestoreCategoriesRepository())),
      ],
      child: const UFetchApp(),
    ),
  );
}
