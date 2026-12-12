# U-Fetch

Flutter app (Android) for browsing news by thematic category, with search, favourites and a Portuguese/English
interface. News come from the [GNews](https://gnews.io/) REST API; favourites and the category list are stored in
Cloud Firestore, the chosen language in SharedPreferences.

Practical work for **Mobile Architectures** (ISEC, 2026/27) by Musa Baba Akanya (a2026109854) and Artem Snigur
(a2026122037). The technical report is in `docs/TECHNICAL_REPORT.pdf`.

## Features

- Home with the featured story and the latest headlines, pull to refresh.
- Categories (General, World, Politics, Economy, Technology, Culture, Sports, Science, Health), custom keyword
  topics, show and hide categories.
- Article details with image, summary, content, source, date and a link to the original article; a notice when
  the API only returns part of the text.
- Favourites saved in Firestore, available after restarting the app and without internet.
- Search by keyword with a language filter (all, English, Portuguese).
- Portuguese and English: the device language is used first, a manual choice is saved.
- Portrait and landscape layouts, screen reader labels, large text.

## Build and run

1. Install Flutter (stable, 3.50 or newer) and the Android SDK; check with `flutter doctor`.
2. API key: copy `env.example.json` to `env.json` and put a GNews API key in it. `env.json` is ignored by git, so
   the key never reaches the public repository. The submitted ZIP already contains `env.json`.
3. Run on an Android device or emulator:

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```

Without a key (`env.json` missing or with the placeholder value) the app uses built-in sample articles, so the
screens can still be tried.

### Firebase

The app uses the Firebase project `u-fetch-amov-g2l6i`; its Android configuration is committed
(`android/app/google-services.json`, `lib/firebase_options.dart`), so no setup is needed to build. Each install
signs in anonymously and keeps its data under `users/{uid}`. The security rules are in `firestore.rules`
(deploy with `firebase deploy --only firestore:rules`).

## Tests

```sh
flutter analyze
flutter test                                   # models, GNews client, controllers, all screens
flutter test integration_test -d <device-id>   # real Firestore: favourites, offline, categories, rules
```

GitHub Actions runs `flutter analyze` and `flutter test` on every pull request.

## Project structure

```
lib/
  main.dart        Firebase init, providers
  app.dart         MaterialApp, theme, localization, navigation shell (bottom bar / rail)
  config.dart      GNews key (from env.json) and base URL
  models/          Article, NewsCategory
  data/            repositories: GNews (http), Firestore, SharedPreferences, fakes
  state/           ChangeNotifier controllers: favourites, categories, settings
  screens/         home, categories, news list, article, favourites, search, settings
  widgets/         article card, loading / error / empty views
  l10n/            app_en.arb (source), app_pt.arb
test/              unit and widget tests
integration_test/  Firestore tests on a device
```
