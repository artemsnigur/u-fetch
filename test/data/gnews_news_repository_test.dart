import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:u_fetch/data/categories_repository.dart';
import 'package:u_fetch/data/news_repository.dart';

void main() {
  final okBody = jsonEncode({
    'totalArticles': 1,
    'articles': [
      {
        'id': 'a1',
        'title': 'Título',
        'description': 'Resumo',
        'content': 'Texto... [871 chars]',
        'url': 'https://example.com/1',
        'image': null,
        'publishedAt': '2026-12-06T10:00:00Z',
        'source': {'id': 's1', 'name': 'Jornal', 'url': 'https://example.com'},
      },
    ],
  });

  GNewsNewsRepository repo(MockClient client) =>
      GNewsNewsRepository(client: client, apiKey: 'test', retryAfter: Duration.zero);

  Matcher throwsKind(NewsErrorKind kind) =>
      throwsA(isA<NewsException>().having((e) => e.kind, 'kind', kind));

  test('parses articles and sends the expected query', () async {
    late Uri sent;
    final articles = await repo(MockClient((request) async {
      sent = request.url;
      return http.Response.bytes(utf8.encode(okBody), 200);
    })).headlines(topic: 'sports', lang: 'pt');

    expect(articles.single.title, 'Título');
    expect(articles.single.imageUrl, isNull);
    expect(sent.path, '/api/v4/top-headlines');
    expect(sent.queryParameters, containsPair('category', 'sports'));
    expect(sent.queryParameters, containsPair('country', 'pt'));
    expect(sent.queryParameters, containsPair('max', '10'));
  });

  test('an empty result is a list, not an error', () async {
    final articles = await repo(MockClient((_) async => http.Response('{"totalArticles":0,"articles":[]}', 200)))
        .search('nothing');
    expect(articles, isEmpty);
  });

  test('maps HTTP failures to error kinds', () async {
    for (final (status, kind) in [
      (401, NewsErrorKind.unauthorized),
      (403, NewsErrorKind.quotaExceeded),
      (429, NewsErrorKind.quotaExceeded),
      (500, NewsErrorKind.server),
      (400, NewsErrorKind.invalidResponse),
    ]) {
      await expectLater(
        repo(MockClient((_) async => http.Response('{}', status))).search('x'),
        throwsKind(kind),
        reason: 'HTTP $status',
      );
    }
  });

  test('maps broken JSON and network errors', () async {
    await expectLater(repo(MockClient((_) async => http.Response('<html>', 200))).search('x'),
        throwsKind(NewsErrorKind.invalidResponse));
    await expectLater(repo(MockClient((_) async => throw const SocketException('offline'))).search('x'),
        throwsKind(NewsErrorKind.noInternet));
  });

  test('retries once after the per-second limit', () async {
    var calls = 0;
    final articles = await repo(MockClient((_) async {
      calls++;
      return calls == 1 ? http.Response('{}', 429) : http.Response.bytes(utf8.encode(okBody), 200);
    })).search('x');
    expect(calls, 2);
    expect(articles, hasLength(1));
  });

  test('reuses cached responses unless refresh is asked', () async {
    var calls = 0;
    final news = repo(MockClient((_) async {
      calls++;
      return http.Response.bytes(utf8.encode(okBody), 200);
    }));
    await news.headlines(lang: 'en');
    await news.headlines(lang: 'en');
    expect(calls, 1);
    await news.headlines(lang: 'en', refresh: true);
    expect(calls, 2);
  });

  test('a keyword category uses search', () async {
    late Uri sent;
    final politics = defaultCategories.firstWhere((c) => c.id == 'politics');
    await repo(MockClient((request) async {
      sent = request.url;
      return http.Response.bytes(utf8.encode(okBody), 200);
    })).forCategory(politics, lang: 'en');
    expect(sent.path, '/api/v4/search');
    expect(sent.queryParameters, containsPair('q', 'politics OR política'));
  });
}
