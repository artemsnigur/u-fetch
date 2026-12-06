import '../models/article.dart';

/// Why loading news failed; the UI shows a localized message for each kind.
enum NewsErrorKind { noInternet, timeout, quotaExceeded, unauthorized, server, invalidResponse }

class NewsException implements Exception {
  const NewsException(this.kind);

  final NewsErrorKind kind;

  @override
  String toString() => 'NewsException(${kind.name})';
}

/// Source of news articles. An empty list means "no results" and is not an error;
/// failures throw [NewsException].
abstract class NewsRepository {
  /// Top headlines, optionally of one GNews category ([topic]), in [lang] ('en', 'pt').
  /// [refresh] skips the cache.
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false});

  /// Articles matching [query]; [lang] null means any language.
  Future<List<Article>> search(String query, {String? lang, bool refresh = false});
}
