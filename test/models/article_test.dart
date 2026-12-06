import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';

void main() {
  final gnewsItem = {
    'id': 'abc123',
    'title': 'Title',
    'description': 'Summary',
    'content': 'First part of the text ... [1234 chars]',
    'url': 'https://example.com/a/1',
    'image': 'https://example.com/a/1.jpg',
    'publishedAt': '2026-12-06T10:00:00Z',
    'source': {'name': 'Example', 'url': 'https://example.com'},
  };

  test('parses a GNews article', () {
    final article = Article.fromGNews(gnewsItem);
    expect(article.id, 'abc123');
    expect(article.sourceName, 'Example');
    expect(article.author, isNull);
    expect(article.publishedAt, DateTime.utc(2026, 12, 6, 10));
  });

  test('detects truncated content and strips the marker', () {
    final article = Article.fromGNews(gnewsItem);
    expect(article.isTruncated, isTrue);
    expect(article.readableContent, 'First part of the text…');
  });

  test('derives an id without slashes when GNews sends none', () {
    final article = Article.fromGNews({...gnewsItem}..remove('id'));
    expect(article.id, isNot(contains('/')));
    expect(article.id, Article.idFromUrl('https://example.com/a/1'));
  });

  test('survives a round trip through toMap and fromMap', () {
    final article = Article.fromGNews(gnewsItem);
    final copy = Article.fromMap(article.toMap());
    expect(copy.toMap(), article.toMap());
  });
}
