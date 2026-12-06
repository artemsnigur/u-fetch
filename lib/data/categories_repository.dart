import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/news_category.dart';
import 'anonymous_user.dart';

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
  NewsCategory(id: 'politics', nameEn: 'Politics', namePt: 'Política', query: 'politics OR política', order: 2),
  NewsCategory(id: 'business', nameEn: 'Economy', namePt: 'Economia', topic: 'business', order: 3),
  NewsCategory(id: 'technology', nameEn: 'Technology', namePt: 'Tecnologia', topic: 'technology', order: 4),
  NewsCategory(id: 'entertainment', nameEn: 'Culture', namePt: 'Cultura', topic: 'entertainment', order: 5),
  NewsCategory(id: 'sports', nameEn: 'Sports', namePt: 'Desporto', topic: 'sports', order: 6),
  NewsCategory(id: 'science', nameEn: 'Science', namePt: 'Ciência', topic: 'science', order: 7),
  NewsCategory(id: 'health', nameEn: 'Health', namePt: 'Saúde', topic: 'health', order: 8),
];

/// Categories in `users/{uid}/categories/{categoryId}`.
class FirestoreCategoriesRepository implements CategoriesRepository {
  FirestoreCategoriesRepository({FirebaseFirestore? db, AnonymousUser? user})
      : _db = db ?? FirebaseFirestore.instance,
        _user = user ?? AnonymousUser();

  final FirebaseFirestore _db;
  final AnonymousUser _user;

  CollectionReference<Map<String, dynamic>> _categories(String uid) =>
      _db.collection('users').doc(uid).collection('categories');

  /// An empty list means a new user (or one who deleted everything): the defaults are written
  /// and shown meanwhile.
  @override
  Stream<List<NewsCategory>> watch() => _user.uidChanges.asyncExpand((uid) {
        if (uid == null) return Stream.value(defaultCategories);
        return _categories(uid).orderBy('order').snapshots().map((snapshot) {
          if (snapshot.docs.isEmpty) {
            _writeDefaults(uid);
            return defaultCategories;
          }
          return [for (final doc in snapshot.docs) NewsCategory.fromMap(doc.id, doc.data())];
        });
      });

  void _writeDefaults(String uid) {
    final batch = _db.batch();
    for (final category in defaultCategories) {
      batch.set(_categories(uid).doc(category.id), category.toMap());
    }
    unawaited(batch.commit());
  }

  // Writes are not awaited, as in FirestoreFavouritesRepository.
  @override
  Future<void> save(NewsCategory category) async {
    final uid = await _user.uid();
    unawaited(_categories(uid).doc(category.id).set(category.toMap()));
  }

  @override
  Future<void> delete(String categoryId) async {
    final uid = await _user.uid();
    unawaited(_categories(uid).doc(categoryId).delete());
  }
}
