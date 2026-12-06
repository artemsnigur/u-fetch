import '../models/article.dart';

/// The user's saved articles, kept across sessions with all fields needed to show them later.
abstract class FavouritesRepository {
  /// Saved articles, newest saved first; emits again after every change.
  Stream<List<Article>> watch();

  Future<void> add(Article article);

  Future<void> remove(String articleId);
}
