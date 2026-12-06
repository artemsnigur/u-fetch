import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/categories_repository.dart';
import '../models/news_category.dart';

/// The user's categories: visible ones for the Categories tab, all of them for editing.
class CategoriesController extends ChangeNotifier {
  CategoriesController(this._repository) {
    _subscription = _repository.watch().listen((items) {
      _all = items;
      notifyListeners();
    });
  }

  final CategoriesRepository _repository;
  late final StreamSubscription<List<NewsCategory>> _subscription;
  List<NewsCategory> _all = const [];

  List<NewsCategory> get all => _all;

  List<NewsCategory> get visible => _all.where((c) => c.visible).toList();

  Future<void> setVisible(NewsCategory category, bool visible) =>
      _repository.save(category.copyWith(visible: visible));

  /// Adds a keyword category (for themes without a GNews category).
  Future<void> addKeyword(String name) {
    final keyword = name.trim();
    return _repository.save(NewsCategory(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      nameEn: keyword,
      namePt: keyword,
      query: keyword,
      order: _all.isEmpty ? 0 : _all.last.order + 1,
    ));
  }

  Future<void> delete(NewsCategory category) => _repository.delete(category.id);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
