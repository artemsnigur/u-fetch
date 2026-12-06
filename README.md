# U-Fetch

Flutter app (Android) for browsing news by thematic category, with search, favourites and Portuguese/English
interface. News come from the [GNews](https://gnews.io/) REST API.

Practical work for **Mobile Architectures** (ISEC, 2026/27) by Musa Baba Akanya and Artem Snigur.

## Build and run

1. Install Flutter (stable) and the Android SDK; check with `flutter doctor`.
2. Copy `env.example.json` to `env.json` and put a GNews API key in it. `env.json` is ignored by git, so the key
   never reaches the public repository.
3. Run on a device or emulator:

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```
