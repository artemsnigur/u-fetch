import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/article.dart';
import '../models/news_category.dart';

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

extension CategoryNews on NewsRepository {
  /// News of a category: its GNews topic, or a keyword search for categories without one.
  Future<List<Article>> forCategory(NewsCategory category, {required String lang, bool refresh = false}) =>
      category.query != null
          ? search(category.query!, lang: lang, refresh: refresh)
          : headlines(topic: category.topic, lang: lang, refresh: refresh);
}

/// [NewsRepository] backed by the GNews REST API (https://docs.gnews.io).
class GNewsNewsRepository implements NewsRepository {
  GNewsNewsRepository({
    http.Client? client,
    this.apiKey = gnewsApiKey,
    this.cacheFor = const Duration(minutes: 10),
    this.retryAfter = const Duration(seconds: 1),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String apiKey;

  /// How long a response is reused, to stay within the free plan's 100 requests a day.
  final Duration cacheFor;

  /// The free plan allows one request per second; a 429 is retried once after this pause.
  final Duration retryAfter;

  final _cache = <String, ({DateTime time, List<Article> articles})>{};

  @override
  Future<List<Article>> headlines({String? topic, required String lang, bool refresh = false}) => _get(
        'top-headlines',
        {
          'category': topic ?? 'general',
          'lang': lang,
          // Without a country, "pt" headlines are mostly Brazilian.
          if (lang == 'pt') 'country': 'pt',
        },
        refresh,
      );

  @override
  Future<List<Article>> search(String query, {String? lang, bool refresh = false}) =>
      // `?lang` adds the entry only when lang is not null (any language otherwise).
      _get('search', {'q': query.trim(), 'lang': ?lang}, refresh);

  Future<List<Article>> _get(String endpoint, Map<String, String> params, bool refresh) async {
    if (apiKey.isEmpty) throw const NewsException(NewsErrorKind.unauthorized);

    final cacheKey = Uri(path: endpoint, queryParameters: params).toString();
    final cached = _cache[cacheKey];
    if (!refresh && cached != null && DateTime.now().difference(cached.time) < cacheFor) {
      return cached.articles;
    }

    final uri = Uri.parse('$gnewsBaseUrl/$endpoint').replace(queryParameters: {...params, 'max': '10', 'apikey': apiKey});
    var response = await _send(uri);
    if (response.statusCode == 429) {
      await Future<void>.delayed(retryAfter);
      response = await _send(uri);
    }

    final articles = _parse(response);
    _cache[cacheKey] = (time: DateTime.now(), articles: articles);
    return articles;
  }

  Future<http.Response> _send(Uri uri) async {
    try {
      return await _client.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const NewsException(NewsErrorKind.timeout);
    } on SocketException {
      throw const NewsException(NewsErrorKind.noInternet);
    } on http.ClientException {
      throw const NewsException(NewsErrorKind.noInternet);
    }
  }

  List<Article> _parse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const NewsException(NewsErrorKind.unauthorized);
      case 403 || 429:
        throw const NewsException(NewsErrorKind.quotaExceeded);
      case >= 500:
        throw const NewsException(NewsErrorKind.server);
      default:
        throw const NewsException(NewsErrorKind.invalidResponse);
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final items = body['articles'] as List<dynamic>? ?? const [];
      return [for (final item in items) Article.fromGNews(item as Map<String, dynamic>)];
    } on FormatException {
      throw const NewsException(NewsErrorKind.invalidResponse);
    } on TypeError {
      throw const NewsException(NewsErrorKind.invalidResponse);
    }
  }
}
