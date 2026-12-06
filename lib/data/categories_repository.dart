import '../models/news_category.dart';

/// The user's list of categories: seeded with [defaultCategories], then editable.
abstract class CategoriesRepository {
  /// All categories (visible and hidden) sorted by [NewsCategory.order]; emits again after every change.
  Stream<List<NewsCategory>> watch();

  /// Adds or replaces a category.
  Future<void> save(NewsCategory category);

  Future<void> delete(String categoryId);
}

/// Categories every user starts with. Topics are GNews categories; Politics has no GNews
/// category, so it is a keyword search.
const defaultCategories = [
  NewsCategory(id: 'general', nameEn: 'General', namePt: 'Geral', topic: 'general', order: 0),
  NewsCategory(id: 'world', nameEn: 'World', namePt: 'Mundo', topic: 'world', order: 1),
  NewsCategory(id: 'politics', nameEn: 'Politics', namePt: 'Política', query: 'politics', order: 2),
  NewsCategory(id: 'business', nameEn: 'Economy', namePt: 'Economia', topic: 'business', order: 3),
  NewsCategory(id: 'technology', nameEn: 'Technology', namePt: 'Tecnologia', topic: 'technology', order: 4),
  NewsCategory(id: 'entertainment', nameEn: 'Culture', namePt: 'Cultura', topic: 'entertainment', order: 5),
  NewsCategory(id: 'sports', nameEn: 'Sports', namePt: 'Desporto', topic: 'sports', order: 6),
  NewsCategory(id: 'science', nameEn: 'Science', namePt: 'Ciência', topic: 'science', order: 7),
  NewsCategory(id: 'health', nameEn: 'Health', namePt: 'Saúde', topic: 'health', order: 8),
];
