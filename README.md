# U-Fetch

A news reader for Android, made with Flutter. Browse headlines by category, search, and
save articles to read later. The app is in English and Portuguese.

| | | | |
|---|---|---|---|
| ![Home screen with the featured story](docs/images/en-home.jpg) | ![List of categories](docs/images/en-categories.jpg) | ![An article with its source and a link to the original](docs/images/en-details.jpg) | ![Search in the Portuguese interface](docs/images/pt-search.jpg) |
| Home | Categories | Article | Search, in Portuguese |

Made by [Musa Baba Akanya](https://github.com/Musababa123-code) (screens, navigation, languages,
layouts) and [Artem Snigur](https://github.com/artemsnigur) (news API, storage, Firebase),
for the Mobile Architectures course at ISEC, Coimbra.

## What it does

- Shows the latest headlines and nine categories. You can add topics of your own and hide
  the ones you don't read.
- Searches by keyword, in English, Portuguese or both.
- Keeps favourites in the cloud, so they are there after a restart and without internet.
- Explains what went wrong: no connection, daily limit reached or nothing found each have
  their own message and a way to try again.
- Has its own layout for landscape, labels for screen readers, and room for large text.

![Home screen in landscape](docs/images/en-land-home.jpg)

## Try it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer and an Android
phone or emulator.

```bash
flutter pub get
flutter run
```

This starts the app with **sample articles**. Favourites are then kept until you close it.

For real news, copy `env.example.json` to `env.json`, put in a free key from
[gnews.io](https://gnews.io/) and run:

```bash
flutter run --dart-define-from-file=env.json
```

To keep favourites in the cloud, add the values of your own Firebase project to the same
file. It needs anonymous sign-in, Cloud Firestore and the rules from
[firestore.rules](firestore.rules).

## How it is built

```mermaid
flowchart LR
    S["Screens"] --> C["Controllers"] --> R["Repository interfaces"]
    S --> R
    R --> G["GNews API"]
    R --> F[("Firestore")]
    R --> P["Phone storage"]
    R --> M["Sample data"]
```

Screens never talk to the network directly. Every source of data sits behind an interface and
has a second version with sample data. That is how two people could work at the same time, and
it is why the tests need no internet.

More detail: [technical report](docs/TECHNICAL_REPORT.md).

## Tests

```bash
flutter analyze
flutter test
```

They cover the news client and its errors, the controllers, and every screen in both
orientations. A separate test in `integration_test/` checks a real Firebase project.

## Known limits

- GNews's free plan allows 100 requests a day and cuts articles short, so the app links to the
  original page.
- News lists need a connection. Only favourites can be read offline.
- Reinstalling the app creates a new anonymous user, without the old favourites.

## Licence

MIT, see [LICENSE](LICENSE).
