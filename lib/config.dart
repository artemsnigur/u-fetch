/// GNews settings. The key is passed at build time with
/// `flutter run --dart-define-from-file=env.json`; `env.json` is not committed.
const gnewsApiKey = String.fromEnvironment('GNEWS_API_KEY');
const gnewsBaseUrl = 'https://gnews.io/api/v4';

/// False when the app was started without a real key (the placeholder from env.example.json counts as none).
bool get hasGnewsApiKey => gnewsApiKey.isNotEmpty && gnewsApiKey != 'your-gnews-api-key';
