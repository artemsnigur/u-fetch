import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/fake/fake_news_repository.dart';
import 'data/fake/fake_stores.dart';
import 'data/news_repository.dart';
import 'data/settings_repository.dart';
import 'firebase_options.dart';
import 'state/categories_controller.dart';
import 'state/favourites_controller.dart';

/// Wires the data layer. Fakes for now; the GNews, Firestore and SharedPreferences
/// implementations replace them here (D1–D3) without changes to the screens.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        Provider<NewsRepository>(create: (_) => FakeNewsRepository()),
        Provider<SettingsRepository>(create: (_) => FakeSettingsRepository()),
        ChangeNotifierProvider(create: (_) => FavouritesController(FakeFavouritesRepository())),
        ChangeNotifierProvider(create: (_) => CategoriesController(FakeCategoriesRepository())),
      ],
      child: const UFetchApp(),
    ),
  );
}
