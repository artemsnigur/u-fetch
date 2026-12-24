import 'dart:async';

import '../../models/article.dart';
import '../../models/news_category.dart';
import '../categories_repository.dart';
import '../favourites_repository.dart';
import '../settings_repository.dart';

/// In-memory favourites (lost on restart): for tests, and for builds without a Firebase project.
class FakeFavouritesRepository implements FavouritesRepository {
  final _items = <Article>[];
  final _changes = StreamController<List<Article>>.broadcast();

  @override
  Stream<List<Article>> watch() async* {
    yield List.of(_items);
    yield* _changes.stream;
  }

  @override
  Future<void> add(Article article) async {
    _items
      ..removeWhere((a) => a.id == article.id)
      ..insert(0, article);
    _changes.add(List.of(_items));
  }

  @override
  Future<void> remove(String articleId) async {
    _items.removeWhere((a) => a.id == articleId);
    _changes.add(List.of(_items));
  }
}

/// In-memory categories starting from [defaultCategories].
class FakeCategoriesRepository implements CategoriesRepository {
  final _items = List.of(defaultCategories);
  final _changes = StreamController<List<NewsCategory>>.broadcast();

  List<NewsCategory> get _sorted => List.of(_items)..sort((a, b) => a.order.compareTo(b.order));

  @override
  Stream<List<NewsCategory>> watch() async* {
    yield _sorted;
    yield* _changes.stream;
  }

  @override
  Future<void> save(NewsCategory category) async {
    _items
      ..removeWhere((c) => c.id == category.id)
      ..add(category);
    _changes.add(_sorted);
  }

  @override
  Future<void> delete(String categoryId) async {
    _items.removeWhere((c) => c.id == categoryId);
    _changes.add(_sorted);
  }
}

/// In-memory settings.
class FakeSettingsRepository implements SettingsRepository {
  String? _languageCode;

  @override
  Future<String?> languageCode() async => _languageCode;

  @override
  Future<void> setLanguageCode(String? code) async => _languageCode = code;
}
