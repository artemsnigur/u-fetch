import 'dart:convert';

/// One news article, as shown in lists and details and as saved in favourites.
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    this.imageUrl,
    required this.sourceName,
    this.sourceUrl,
    this.author,
    required this.publishedAt,
    required this.url,
  });

  final String id;
  final String title;

  /// Short summary.
  final String description;

  /// Article text; the GNews free plan cuts it and appends "... [1234 chars]".
  final String content;
  final String? imageUrl;
  final String sourceName;
  final String? sourceUrl;

  /// GNews does not send an author; other sources may.
  final String? author;
  final DateTime publishedAt;

  /// Link to the original article.
  final String url;

  static final _truncatedMarker = RegExp(r'\s*\.{3}\s*\[\d+ chars\]$');

  /// True when only part of the text came from the API, so the UI should point to [url].
  bool get isTruncated => _truncatedMarker.hasMatch(content);

  /// [content] without the "[1234 chars]" marker, ending with an ellipsis when cut.
  String get readableContent => isTruncated ? '${content.replaceFirst(_truncatedMarker, '')}…' : content;

  /// Parses one item of the `articles` array of a GNews response.
  factory Article.fromGNews(Map<String, dynamic> json) {
    final url = json['url'] as String? ?? '';
    final source = json['source'] as Map<String, dynamic>? ?? const {};
    return Article(
      id: json['id'] as String? ?? idFromUrl(url),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      content: json['content'] as String? ?? '',
      imageUrl: json['image'] as String?,
      sourceName: source['name'] as String? ?? '',
      sourceUrl: source['url'] as String?,
      author: json['author'] as String?,
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ?? DateTime.now(),
      url: url,
    );
  }

  /// Reads an article saved in Firestore by [toMap].
  factory Article.fromMap(Map<String, dynamic> map) => Article(
        id: map['id'] as String,
        title: map['title'] as String? ?? '',
        description: map['description'] as String? ?? '',
        content: map['content'] as String? ?? '',
        imageUrl: map['imageUrl'] as String?,
        sourceName: map['sourceName'] as String? ?? '',
        sourceUrl: map['sourceUrl'] as String?,
        author: map['author'] as String?,
        publishedAt: DateTime.parse(map['publishedAt'] as String),
        url: map['url'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'imageUrl': imageUrl,
        'sourceName': sourceName,
        'sourceUrl': sourceUrl,
        'author': author,
        'publishedAt': publishedAt.toIso8601String(),
        'url': url,
      };

  /// A stable id without "/" (usable as a Firestore document id) for articles that have none.
  static String idFromUrl(String url) => base64Url.encode(utf8.encode(url)).replaceAll('=', '');
}
