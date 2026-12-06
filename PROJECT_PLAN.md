# U-Fetch: project plan

Working plan for the Flutter practical work (AMOV 2026/27). Remove this file before packaging the submission ZIP.

- **Deadline:** Sun 2026-12-13, 23:59, ZIP on Nónio (`AMOV.Flutter.2627.a2026109854.a2026122037.zip`).
- **Defence:** practical classes, 2026-12-14 to 2026-12-18. Only Android is assessed.
- **Team:** Artem Snigur (data, Firebase, API, packaging), Musa Baba Akanya (screens, navigation, localization, layouts).

## 1. Requirements and where they are covered

| Requirement (assignment section) | Task |
| --- | --- |
| Home: app name, image, featured and latest news (image, title, summary, date), access to categories and favourites | U1 |
| Categories list (local or Firestore), each opens its news list | D2, U3 |
| News list from a REST API (GNews), refresh, keyword search | D1, U1 |
| Details: title, image, summary, content, source, author, date/time, open original, add/remove favourite, fallback when content is partial | U2 |
| Favourites saved and restored across sessions, displayable without the API | D2, U2 |
| Search by keyword, browse by category, language filter, "no results" message | D1, U3 |
| Settings, PT and EN, device language first, manual change saved | D3, U0, U3 |
| Navigator between screens, bottom navigation (Home, Categories, Favourites, Settings) | U0 |
| Code split into components, separation of concerns | D0, all |
| HTTP + JSON to Dart objects, errors (no internet, service down, invalid response, empty result) | D1 |
| API key not in public source code | D0 (`env.json`, git-ignored) |
| Persistence of favourites, categories and language | D2, D3 |
| Portrait and landscape without losing information | U4 |
| Error handling without crashes, messages, accessibility | D1, U4 |
| Technical report (PDF) and ZIP without `/ios /macos /windows /linux /web`, after `flutter clean` | D4 |

## 2. Architecture

- **State:** `provider` with `ChangeNotifier` controllers for app-wide state (favourites, categories, settings). Screens that only load a list keep their state in a `StatefulWidget`. No other state libraries.
- **Packages:** `http`, `provider`, `shared_preferences`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `url_launcher`, `cached_network_image`, `intl`, `flutter_localizations`.
- **API:** GNews v4 (`/top-headlines?category=…&lang=…` and `/search?q=…&lang=…`), free plan with 100 requests a day. Responses are cached in memory for 10 minutes; during development the UI uses the fake repository to save the quota.
- **API key:** `const String.fromEnvironment('GNEWS_API_KEY')`, passed with `flutter run --dart-define-from-file=env.json`. `env.json` is git-ignored; `env.example.json` is committed. The submission ZIP contains the real `env.json`.
- **Persistence:**
  - Firestore with anonymous sign-in: favourites and the user's category list. Offline cache is on by default, so favourites work without internet.
  - SharedPreferences: the chosen language (`null` = follow the device).
- **Localization:** `gen-l10n` with `lib/l10n/app_en.arb` (source) and `app_pt.arb`. No hard-coded user-facing strings.

### Folder layout

```
lib/
  main.dart                 Firebase init, providers, runApp
  app.dart                  MaterialApp: theme, locale, routes, bottom navigation shell
  config.dart               GNews key and base URL
  models/                   article.dart, news_category.dart
  data/                     repository interfaces and implementations
    news_repository.dart        interface + GNews implementation (http, errors, cache)
    favourites_repository.dart  interface + Firestore implementation
    categories_repository.dart  interface + Firestore implementation, default categories
    settings_repository.dart    SharedPreferences
    fake/                       in-memory fakes with sample articles (UI work, tests)
  state/                    ChangeNotifier controllers: favourites, categories, settings
  screens/                  home/, categories/, news_list/, article/, favourites/, search/, settings/
  widgets/                  article_card.dart, status_views.dart (loading, error, empty)
  l10n/                     app_en.arb, app_pt.arb
test/                       model parsing, repository with a fake http client, widget smoke tests
```

Rule: screens talk to controllers and repositories, never to `http` or Firestore directly.

### Firestore schema

```
users/{uid}/favourites/{articleId}   all Article fields + savedAt
users/{uid}/categories/{categoryId}  nameEn, namePt, topic | query, order, visible
```

Categories are seeded from the defaults in code the first time a user has none. Rules: a signed-in user reads and writes only `users/{own uid}/**`.

## 3. Shared contract

Agreed in D0 and pushed with fakes, so the UI can start before the API and Firebase are ready. Changes only by agreement of both of us.

```dart
class Article {
  final String id;            // GNews id, or derived from url
  final String title;
  final String description;   // summary
  final String content;       // may be truncated by the free plan
  final String? imageUrl;
  final String sourceName;
  final String? sourceUrl;
  final String? author;       // GNews has none: shown only when present
  final DateTime publishedAt;
  final String url;           // original article

  factory Article.fromGNews(Map<String, dynamic> json);
  factory Article.fromMap(Map<String, dynamic> map);  // Firestore
  Map<String, dynamic> toMap();
}

class NewsCategory {
  final String id;
  final String nameEn, namePt;
  final String? topic;        // GNews category (sports, business, …)
  final String? query;        // keyword search, for themes GNews lacks (e.g. politics)
  final int order;
  final bool visible;
}

/// Thrown by NewsRepository; the UI maps the kind to a localized message.
enum NewsErrorKind { noInternet, timeout, quotaExceeded, unauthorized, server, invalidResponse }
class NewsException implements Exception { final NewsErrorKind kind; }

abstract class NewsRepository {
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false});
  Future<List<Article>> search(String query, {String? lang, bool refresh = false});
}

abstract class FavouritesRepository {
  Stream<List<Article>> watch();
  Future<void> add(Article article);
  Future<void> remove(String articleId);
}

abstract class CategoriesRepository {
  Stream<List<NewsCategory>> watch();
  Future<void> save(NewsCategory category);
  Future<void> delete(String categoryId);
}

abstract class SettingsRepository {
  Future<String?> languageCode();           // null = device language
  Future<void> setLanguageCode(String? code);
}
```

## 4. Tasks

GitHub issues, milestone **Submission**. Branch names: `feature/<ID>-<short-name>`.

| ID | Task | Owner | Days |
| --- | --- | --- | --- |
| D0 (#1) | Contract, models, fakes, dependencies, Firebase project | Artem | Sun 6 – Mon 7 |
| D1 (#2) | GNews client: parsing, errors, cache, language | Artem | Mon 7 |
| D2 (#3) | Firestore: anonymous sign-in, favourites, categories, rules | Artem | Tue 8 |
| D3 (#4) | Language preference and locale resolution | Artem | Tue 8 |
| D4 (#5) | Tests, report, demo data, ZIP | Artem | Thu 10 – Sat 12 |
| U0 (#6) | App shell: theme, bottom navigation, routes, localization setup | Musa | Mon 7 |
| U1 (#7) | Home and news list: cards, refresh, loading/error/empty states | Musa | Tue 8 |
| U2 (#8) | Article details and favourites screen | Musa | Wed 9 |
| U3 (#9) | Categories, search with filters, settings screen | Musa | Wed 9 |
| U4 (#10) | Landscape, accessibility, screenshots, report sections | Musa | Thu 10 – Fri 11 |

## 5. Git workflow

Everyone works through pull requests into `develop`; `main` gets the reviewed result.

| Branch | Purpose | How changes get in |
| --- | --- | --- |
| `main` | Submitted code | PR `develop` → `main`, 1 approval, **Create a merge commit** |
| `develop` | Integration, default branch; must always build | PRs from `feature/*` and `fix/*`, **Squash and merge**, CI must pass |
| `feature/<ID>-<name>` | One task, e.g. `feature/U2-article-details` | → `develop` |
| `fix/<name>` | A bug fix | → `develop` |

### Task flow

```bash
git switch develop && git pull
git switch -c feature/U1-home-and-list
# work, commit in small steps; English, imperative, task ID first
git commit -m "U1: Add article card with image, title, summary and date"
flutter analyze && flutter test
git push -u origin feature/U1-home-and-list
gh pr create --base develop --title "U1: Home and news list" --body "Closes #<issue>"
```

- CI (`analyze-test`) runs `flutter analyze` and `flutter test` on every PR; merge only when it is green.
- The other person reviews: Artem reviews `U*`, Musa reviews `D*` (requested automatically by `CODEOWNERS`). A quick look is enough; the author merges with **Squash and merge**, the branch is deleted and the issue closes.
- To pick up others' work: `git switch <your-branch> && git merge develop`.
- Conflicts: resolve in Android Studio or VS Code, run the app, commit. In files you do not own, ask first.

### Rules

- Never push to `main` or force-push to `main` or `develop`.
- Never commit `env.json`, `build/`, `.dart_tool/` or `android/local.properties`. Do commit `android/app/google-services.json` and `lib/firebase_options.dart` (needed to build the ZIP; they are not secrets).
- Feature freeze: Thu 2026-12-10 evening. After that only `fix/` branches.

### Repository settings (done)

- Default branch `develop`; squash and merge commits allowed, rebase disabled; head branches deleted after merge.
- `main`: PR with 1 approval and green CI; admins may bypass; no force pushes or deletion.
- `develop`: green CI required; no force pushes or deletion.
- `.github/CODEOWNERS` requests the reviewer, `.github/pull_request_template.md` holds the checklist, `.github/workflows/ci.yml` runs analyze and tests.

## 6. Schedule

| Date | Milestone |
| --- | --- |
| Sun 6 | Project, repository, plan (done); D0 contract and fakes pushed |
| Mon 7 | U0 shell on fakes; D1 GNews client |
| Tue 8 | U1 home and list; D2 Firestore, D3 language |
| Wed 9 | Integration: UI switches from fakes to GNews and Firestore; U2, U3 |
| Thu 10 (evening) | Feature freeze; U4 landscape and accessibility; D4 tests |
| Fri 11 | Report and screenshots |
| Sat 12 | Final `develop` → `main`, ZIP built and checked, submitted |
| Sun 13, 23:59 | Deadline (buffer day) |

## 7. Risks

| Risk | Fallback |
| --- | --- |
| GNews quota (100 requests/day) runs out during development or the defence | Fakes during UI work; 10-minute cache; favourites still open offline; a second key in reserve |
| Free plan truncates `content` | Required fallback anyway: show what is there plus "Read the full article" |
| No internet at the defence | Error screens with retry; favourites from the Firestore cache |
| Contract mismatch at integration on Wed 9 | Fakes and real classes implement the same interfaces; contract changes only by agreement |
| Running late | Cut order: categories editing, then the language filter in search, then visual polish; never cut list, details, favourites, PT/EN |

## 8. Submission checklist

- [ ] `develop` merged into `main`; the app runs from a fresh clone with `env.json` added.
- [ ] Portrait and landscape checked on every screen; PT and EN checked.
- [ ] Report PDF: description, architecture, technical solutions, API and data processing, Firebase and SharedPreferences, multilingual support, features, challenges, limitations and improvements.
- [ ] Remove `PROJECT_PLAN.md`; no `/ios /macos /windows /linux /web`; `flutter clean`.
- [ ] ZIP contains the source, `env.json` with the key, Firebase config, README with setup steps, report PDF.
- [ ] ZIP named `AMOV.Flutter.2627.a2026109854.a2026122037.zip`, unpacked and built once more before upload.
