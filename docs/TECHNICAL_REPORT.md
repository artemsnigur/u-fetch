# U-Fetch — Technical Report

**Mobile Architectures** · Bachelor in Informatics Engineering · Coimbra Institute of Engineering (ISEC) · 2026/27

**Authors:** Musa Baba Akanya · Artem Snigur

**Project:** Flutter application for Android (`pt.isec.amov.u_fetch`), Dart, `provider`, GNews REST API, Firebase
Authentication (anonymous), Cloud Firestore and SharedPreferences.

> This is the report as handed in on 13 December 2026. One thing has changed in the code since then: the Firebase
> project is no longer part of the source. It is set in `env.json`, and without it favourites and categories are kept
> in memory.

---

## 1. General description of the application

U-Fetch is a news reader organized by thematic categories. The home screen shows the featured story and the latest
headlines; the user opens a category (General, World, Politics, Economy, Technology, Culture, Sports, Science,
Health or a topic of their own), reads the details of an article, opens the original page, saves articles as
favourites and searches by keyword with a language filter. The whole interface exists in Portuguese and English:
the device language is used first and a manual choice is remembered.

News are fetched from the **GNews** REST API (free plan). Favourites and the user's category list are stored in
**Cloud Firestore** under an anonymous Firebase user, so they survive restarts and can be shown without internet.
The chosen language is stored with **SharedPreferences**.

The report follows the structure required by the assignment: architecture and project organization, technical
solutions, the API and how its data is processed, Firebase and SharedPreferences, multilingual support, the
implemented features (with screenshots), tests, challenges, and limitations with opportunities for improvement.

---

## 2. Architecture and project organization

The app follows a simple layered structure. Screens never call `http` or Firestore directly; they talk to
controllers and repositories, which are created once in `main.dart` and provided with `provider`.

```
Screens / widgets  ──>  Controllers (ChangeNotifier)  ──>  Repositories (interfaces)  ──>  GNews / Firestore / SharedPreferences
       │                                                          ▲
       └──────────────── NewsRepository (lists are screen state) ─┘
```

| Folder | Content |
|---|---|
| `lib/models/` | `Article`, `NewsCategory`: immutable classes with `fromGNews` / `fromMap` / `toMap` |
| `lib/data/` | Interfaces `NewsRepository`, `FavouritesRepository`, `CategoriesRepository`, `SettingsRepository` and their implementations; `AnonymousUser`; `fake/` with sample articles and in-memory stores |
| `lib/state/` | `FavouritesController`, `CategoriesController`, `SettingsController` |
| `lib/screens/` | One folder per screen; `news_feed_mixin.dart` holds the shared load / refresh / error logic of the news lists |
| `lib/widgets/` | `ArticleCard`, `ArticleImage`, loading / error / empty views |
| `lib/l10n/` | `app_en.arb` (source), `app_pt.arb`, generated `AppLocalizations` |

**Team and workflow.** GitHub repository with `develop` as the integration branch and `main` for the submitted
code; one issue and one feature branch per task, pull requests checked by GitHub Actions (`flutter analyze` and
`flutter test`). Artem Snigur did the data layer, API, Firebase, tests of the data layer and packaging; Musa Baba
Akanya did the screens, navigation, localization, layouts and accessibility with their widget tests.

---

## 3. Technical solutions adopted

**State management with `provider`.** App-wide state that several screens share (favourites, categories, language) lives in
`ChangeNotifier` controllers. A news list belongs to one screen only, so it is kept in that screen's `State`
(`NewsFeedMixin`). The mixin also ignores late responses from an older request and reloads the list when the
interface language changes.

**Repository interfaces with fake implementations.** The data contract (models and repository interfaces) was agreed and pushed on the first
day together with fake implementations. The interface could be built and tested on sample data while the GNews
client and Firestore were written in parallel; when the key is missing the app still starts with the fake news
repository. All widget tests use the fakes.

**API key outside the source code.** The key is passed at build time with `--dart-define-from-file=env.json` and read
with `String.fromEnvironment`; `env.json` is git-ignored (section 4).

**Cache and rate-limit handling.** GNews responses are kept in memory for 10 minutes and a rate-limited request is
retried once, so normal use stays within the free plan (section 4).

**One error type for the whole interface.** The repository turns every network, HTTP and JSON failure into a
`NewsException` with a kind; screens only map the kind to a localized message (with a retry button when nothing is
shown yet), so a failure never ends the app (section 4).

**Anonymous Firebase user and per-user documents.** No login is needed, but every installation has its own
`users/{uid}` data protected by security rules (section 5).

**Firestore offline cache with writes that are not awaited.** Favourites and categories change on screen at once,
also without internet, and are sent when the connection returns (section 5).

**Generated localizations.** All text comes from ARB files through `gen-l10n`, and the locale follows the device
unless the user picks one (section 6).

**Layouts driven by the available width.** `LayoutBuilder` and `MediaQuery` breakpoints change the navigation, the
number of columns and the image position, instead of separate portrait and landscape screens (section 7.2).

---

## 4. API used and data retrieval/processing

**Endpoints.** GNews v4, at most 10 articles per request:

- headlines of a category: `/top-headlines?category=<topic>&lang=<en|pt>`; for Portuguese we add `country=pt`,
  because without it almost all Portuguese headlines come from Brazil;
- keyword search: `/search?q=<words>&lang=<en|pt>` (no `lang` for "All").

GNews has no politics category, so a category can be either a GNews topic or a keyword query. Politics is the
query `politics OR política`, and topics added by the user are queries too. `forCategory()` picks the right
endpoint.

**JSON to objects.** `Article.fromGNews` maps `title`, `description`, `content`, `image`, `url`, `publishedAt`
and `source.name/url`. The article id is GNews' `id` or, if missing, a URL-safe Base64 of the article URL; the same
id is the Firestore document id of a favourite, so saving twice does not duplicate it.

**Partial content.** On the free plan `content` ends with `... [1234 chars]`. `isTruncated` detects the suffix and
`readableContent` removes it; the details screen then shows a notice and the "Read full article" button.

**Errors.** Every failure becomes a `NewsException` with one of six kinds, and the interface shows a localized
message for each:

| Situation | Kind |
|---|---|
| `SocketException`, `ClientException` | `noInternet` |
| no answer in 15 s | `timeout` |
| HTTP 403 (daily quota) or 429 (rate limit, after one retry) | `quotaExceeded` |
| HTTP 401, or no key | `unauthorized` |
| HTTP 5xx | `server` |
| other status, invalid JSON or unexpected types | `invalidResponse` |

An empty list is not an error: the screen shows "No articles found". If a list is already on screen and a refresh
fails, the list stays and the error appears in a snackbar.

**Free-plan limits.** The plan allows 100 requests a day and one per second. Responses are cached in memory for
10 minutes per URL (an explicit refresh skips the cache), a 429 is retried once after one second, and each screen
makes a single request.

**API key.** `config.dart` reads `String.fromEnvironment('GNEWS_API_KEY')`. The value comes from `env.json`
through `flutter run --dart-define-from-file=env.json`. The file is git-ignored (`env.example.json` shows the
format), so the public repository never contains the key.

---

## 5. Firebase integration and data persistence

**Anonymous user.** On start the app signs in anonymously (`AnonymousUser`); there is no login screen. The user id
separates the data of each installation. The repositories listen to `authStateChanges()`, so they start reading as
soon as the user exists.

**Firestore schema.**

```
users/{uid}/favourites/{articleId}   all Article fields + savedAt
users/{uid}/categories/{categoryId}  nameEn, namePt, topic | query, order, visible
```

- **Favourites** keep the whole article, so the list and the details open without calling the API. The list is
  ordered by `savedAt`, newest first.
- **Categories** are created from the nine defaults the first time a user has none. The user can hide and show
  them and add keyword topics (ids `custom-…`, which can also be deleted).
- **Rules** (`firestore.rules`): a signed-in user reads and writes only `users/{own uid}/**`; everything else is
  denied.

**Offline.** Firestore's offline cache is on by default on Android. Favourites saved earlier are read from the
cache without internet, and new changes are kept locally and sent when the connection returns. Writes are not
awaited: offline, a Firestore write only completes when the server confirms it, while the local cache, and with it
the screen, changes at once.

**SharedPreferences** stores only the language: key `languageCode` with `en` or `pt`. The key is removed when the
user picks "Follow device language". The value is loaded before `runApp`, so the first frame already uses the right
language.

---

## 6. Multilingual support

- **gen-l10n**: all user-facing text is in `lib/l10n/app_en.arb` (the source, with descriptions) and
  `app_pt.arb`. There are 66 keys and all of them are translated. Strings with values use placeholders (for
  example `byAuthor`). Material widgets are translated through `GlobalMaterialLocalizations`.
- **Locale resolution**: `MaterialApp.locale` is `null` when the user follows the device, so Flutter picks
  Portuguese or English from the system languages and falls back to English. A manual choice sets the locale
  directly and is saved.
- **News language**: headlines and category lists use the interface language (`pt` with `country=pt`, otherwise
  `en`). When the language changes, the open lists reload. The search screen has its own filter (All / English /
  Portuguese).
- **Dates** are formatted with `intl` in the current locale (`12 de dez. de 2026 00:47` / `Dec 12, 2026 00:47`).
- **Categories** store both names (`nameEn`, `namePt`), so the list changes language with the interface.

---

## 7. Implemented features

The main features of the application:

- home with the featured story and the latest headlines, pull to refresh;
- nine categories plus keyword topics added by the user; categories can be hidden and shown;
- news list of each category with refresh and access to search;
- article details with image, summary, content, source, date, link to the original and a notice when the API only
  returns part of the text;
- favourites stored in Firestore, kept across sessions and readable without internet;
- keyword search with a language filter (All / English / Portuguese), category shortcuts and a "No results found"
  message;
- settings with the language: follow the device, English or Portuguese;
- portrait and landscape layouts, screen reader labels and large text support.

### 7.1 Requirements coverage

| Requirement | Implementation | Status |
|---|---|---|
| Home: app name, image, featured and latest news (image, title, summary, date), access to categories and favourites | `HomeScreen`: brand card with the app name, logo icon and shortcuts, `ArticleCard.featured` for the first headline, compact cards for the rest, pull to refresh | Done |
| Categories list, each opens its news list | `CategoriesScreen` reads `CategoriesController` (Firestore); a tap opens `NewsListScreen(category)` | Done |
| News list from a REST API, refresh, keyword search | `GNewsNewsRepository` (`http`); refresh button and pull to refresh bypass the cache; search icon on every list | Done |
| Details: title, image, summary, content, source, author, date/time, open original, add/remove favourite | `ArticleScreen`; author shown when the source provides it; `url_launcher` opens the original in the browser; star in the app bar and a button at the bottom | Done |
| Fallback when the content is partial | `Article.isTruncated` detects the "… [N chars]" suffix of the free plan; the screen shows the readable part, a notice and "Read full article" | Done |
| Favourites saved and restored across sessions, shown without the API | `FirestoreFavouritesRepository` stores the whole article; the Firestore offline cache serves them without internet | Done |
| Search by keyword, browse by category, language filter, "no results" message | `SearchScreen` with All / English / Portuguese chips, category shortcuts and an empty state | Done |
| Settings: Portuguese and English, device language first, manual change saved | `SettingsScreen` (follow device, English, Portuguese); `SettingsController` + SharedPreferences | Done |
| Navigation between screens, main navigation | Named routes (`routes.dart`); bottom `NavigationBar` in portrait, `NavigationRail` in landscape | Done |
| Code split into components, separation of concerns | Models, repositories, controllers, screens and widgets in separate folders (section 2) | Done |
| HTTP + JSON into Dart objects, errors (no internet, service down, invalid response, empty result) | `Article.fromGNews`; `NewsException` with six kinds, each with a localized message; empty and error views with retry | Done |
| API key not in public source code | `--dart-define-from-file=env.json`; `env.json` is git-ignored and only included in the submitted ZIP | Done |
| Persistence of favourites, categories and language | Firestore (favourites, categories) and SharedPreferences (language) | Done |
| Portrait and landscape without losing information | Breakpoints with `LayoutBuilder`: two-column categories, side-by-side image and text, navigation rail | Done |
| Error handling without crashes, accessibility | Every API call goes through `NewsException`; semantics labels, tooltips, 48 dp targets, tested at 2× text size | Done |

### 7.2 User interface, orientation and accessibility

**Screens.** Home, Categories, Favourites and Settings are the four main destinations, kept alive in an
`IndexedStack` so each keeps its scroll position. News list, Article and Search are pushed with named routes.
Material 3 theme from an indigo seed colour, light and dark.

**States.** Every list has a loading indicator, an error view with an icon, message and "Try again", and an empty
view. Images use `cached_network_image` with a placeholder when there is no image or it fails to load.

**Landscape.** The layouts change at width breakpoints instead of fixed orientations:

- the bottom navigation bar becomes a `NavigationRail` on the left;
- categories are shown in two columns;
- the featured card and the article header put the image beside the text;
- content is limited to a readable width (760 dp) and centred;
- the search field and dialogs stay usable with the keyboard open in landscape.

**Accessibility.**

- Icon buttons have tooltips, which screen readers also read.
- Cards are announced as one element (title, summary, source and date), headers are marked as headers, and
  decorative icons are excluded from the semantics tree.
- Touch targets are at least 48 dp.
- A widget test renders every screen at 2× text size in portrait and landscape and fails on any overflow.

### 7.3 Screenshots

<div class="shots">
<figure><img src="images/en-home.jpg"><figcaption>Home (EN)</figcaption></figure>
<figure><img src="images/en-categories.jpg"><figcaption>Categories</figcaption></figure>
<figure><img src="images/en-list.jpg"><figcaption>News list: Technology</figcaption></figure>
<figure><img src="images/en-details.jpg"><figcaption>Details with partial-content notice</figcaption></figure>
<figure><img src="images/en-favourites.jpg"><figcaption>Favourites</figcaption></figure>
<figure><img src="images/en-settings.jpg"><figcaption>Settings: follow device language</figcaption></figure>
<figure><img src="images/pt-home.jpg"><figcaption>Início (PT, Portuguese sources)</figcaption></figure>
<figure><img src="images/pt-categories.jpg"><figcaption>Categorias with a custom topic</figcaption></figure>
<figure><img src="images/pt-list-coimbra.jpg"><figcaption>Custom topic "Coimbra"</figcaption></figure>
<figure><img src="images/pt-details.jpg"><figcaption>Detalhes</figcaption></figure>
<figure><img src="images/pt-search.jpg"><figcaption>Pesquisa with the Portuguese filter</figcaption></figure>
<figure><img src="images/pt-settings.jpg"><figcaption>Definições</figcaption></figure>
</div>

<div class="shots land">
<figure><img src="images/en-land-home.jpg"><figcaption>Landscape: home with navigation rail</figcaption></figure>
<figure><img src="images/en-land-categories.jpg"><figcaption>Landscape: categories in two columns</figcaption></figure>
<figure><img src="images/pt-land-details.jpg"><figcaption>Landscape: details, image beside the title</figcaption></figure>
<figure><img src="images/pt-land-search.jpg"><figcaption>Landscape: search</figcaption></figure>
</div>

---

## 8. Testing

| Level | What | Count |
|---|---|---|
| Unit | `Article` parsing, truncation and Firestore round trip; fakes; GNews client with a mock HTTP client (query parameters, empty result, cache and refresh, 429 retry, HTTP and JSON error mapping, keyword categories); language controller | 17 |
| Widget | App shell and navigation, home and lists (loading, error, empty, refresh, language change), details and favourites, categories, search and settings, landscape and 2× text without overflow | 25 |
| Integration (`integration_test/`, real Firestore on an emulator) | Favourite saved with all fields and removed; favourites offline (`disableNetwork`); categories seeded, hidden and shown; rules deny another user's data | 4 |

The unit and widget tests run in GitHub Actions on every pull request. In addition the release build from the
submitted ZIP was tested by hand on an Android emulator with the real API, in both languages and orientations:

- home, category lists, details, custom topic, search with the language filter;
- a nonsense keyword shows "No results found";
- without network (Wi-Fi and mobile data off, app restarted) the home screen shows the no-internet message with
  "Try again", while favourites, their details and the categories open from the Firestore cache;
- favourites, the custom topic and a manually chosen language are still there after the app is closed and opened.

---

## 9. Challenges encountered

- **Limits of the GNews free plan.** Content is cut to a few hundred characters, there are 100 requests a day and
  no author field. We show the readable part with a clear link to the original article, cache responses, and show
  the author only when present. During interface work the fake repository saved the quota.
- **Portuguese news.** `lang=pt` alone returned mostly Brazilian sources; adding `country=pt` to headlines gives
  Portuguese sources (for example Correio da Manhã, Jornal de Notícias, O Jogo). Search does not add the country,
  so a keyword finds articles from all Portuguese-language sources.
- **Missing categories.** GNews has no politics topic, so categories can also be keyword queries; the same mechanism
  gives the user custom topics.
- **Offline writes.** Awaiting a Firestore write without internet blocks until the connection returns. Writes are
  therefore not awaited, and the screen follows the local cache through the snapshot streams.
- **Parallel work.** The contract and fakes on day one let both of us work at the same time without waiting.
- **Landscape bug found in the final test.** The wide featured card used `IntrinsicHeight` around a network image
  with unbounded height. Once the image loaded, the layout failed and the card disappeared on the landscape home
  screen. Widget tests did not catch it, because images are not loaded there. It was replaced by a fixed image
  size.

---

## 10. Limitations and opportunities for improvement

- The API key is inside the APK (as with any key compiled into a client). A small backend or proxy would keep it
  on a server and could also share the cache between users.
- The cache is in memory only; after a restart the lists need the network (favourites do not). A disk cache of the
  last lists would make the whole app readable offline.
- 10 articles per request and no paging, because of the free plan.
- Anonymous users: reinstalling the app creates a new user and the favourites of the old one are lost. Linking the
  anonymous account to email or Google would keep them.
- Only Portuguese and English. New languages need one ARB file and the API language code.
- Possible extras: sharing an article, notifications for a topic, reordering categories by drag and drop, a
  tablet layout with list and details side by side.
