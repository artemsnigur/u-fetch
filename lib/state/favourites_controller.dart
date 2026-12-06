import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/favourites_repository.dart';
import '../models/article.dart';

/// Favourites for the whole app: the list for the Favourites tab and the star in details.
class FavouritesController extends ChangeNotifier {
  FavouritesController(this._repository) {
    _subscription = _repository.watch().listen((items) {
      _items = items;
      notifyListeners();
    });
  }

  final FavouritesRepository _repository;
  late final StreamSubscription<List<Article>> _subscription;
  List<Article> _items = const [];

  List<Article> get items => _items;

  bool isFavourite(String articleId) => _items.any((a) => a.id == articleId);

  Future<void> toggle(Article article) =>
      isFavourite(article.id) ? _repository.remove(article.id) : _repository.add(article);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
