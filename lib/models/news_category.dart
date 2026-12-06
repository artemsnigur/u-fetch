/// A news theme. It loads either a GNews category ([topic]) or a keyword search ([query]),
/// for themes GNews has no category for (for example politics).
class NewsCategory {
  const NewsCategory({
    required this.id,
    required this.nameEn,
    required this.namePt,
    this.topic,
    this.query,
    required this.order,
    this.visible = true,
  });

  final String id;
  final String nameEn;
  final String namePt;
  final String? topic;
  final String? query;
  final int order;
  final bool visible;

  /// Display name in the app language ('pt' or anything else for English).
  String name(String languageCode) => languageCode == 'pt' ? namePt : nameEn;

  NewsCategory copyWith({String? nameEn, String? namePt, int? order, bool? visible}) => NewsCategory(
        id: id,
        nameEn: nameEn ?? this.nameEn,
        namePt: namePt ?? this.namePt,
        topic: topic,
        query: query,
        order: order ?? this.order,
        visible: visible ?? this.visible,
      );

  factory NewsCategory.fromMap(String id, Map<String, dynamic> map) => NewsCategory(
        id: id,
        nameEn: map['nameEn'] as String? ?? id,
        namePt: map['namePt'] as String? ?? id,
        topic: map['topic'] as String?,
        query: map['query'] as String?,
        order: (map['order'] as num?)?.toInt() ?? 0,
        visible: map['visible'] as bool? ?? true,
      );

  Map<String, dynamic> toMap() => {
        'nameEn': nameEn,
        'namePt': namePt,
        'topic': topic,
        'query': query,
        'order': order,
        'visible': visible,
      };
}
