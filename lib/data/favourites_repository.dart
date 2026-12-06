import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/article.dart';
import 'anonymous_user.dart';

/// The user's saved articles, kept across sessions with all fields needed to show them later.
abstract class FavouritesRepository {
  /// Saved articles, newest saved first; emits again after every change.
  Stream<List<Article>> watch();

  Future<void> add(Article article);

  Future<void> remove(String articleId);
}

/// Favourites in `users/{uid}/favourites/{articleId}`. Firestore's offline cache keeps them
/// available without internet, so a saved article opens even if the API no longer has it.
class FirestoreFavouritesRepository implements FavouritesRepository {
  FirestoreFavouritesRepository({FirebaseFirestore? db, AnonymousUser? user})
      : _db = db ?? FirebaseFirestore.instance,
        _user = user ?? AnonymousUser();

  final FirebaseFirestore _db;
  final AnonymousUser _user;

  CollectionReference<Map<String, dynamic>> _favourites(String uid) =>
      _db.collection('users').doc(uid).collection('favourites');

  @override
  Stream<List<Article>> watch() => _user.uidChanges.asyncExpand((uid) => uid == null
      ? Stream.value(const <Article>[])
      : _favourites(uid)
          .orderBy('savedAt', descending: true)
          .snapshots()
          .map((snapshot) => [for (final doc in snapshot.docs) Article.fromMap(doc.data())]));

  // Writes are not awaited: offline they complete only when the server confirms them,
  // but the local cache, and so watch(), changes at once.
  @override
  Future<void> add(Article article) async {
    final uid = await _user.uid();
    unawaited(_favourites(uid).doc(article.id).set({...article.toMap(), 'savedAt': Timestamp.now()}));
  }

  @override
  Future<void> remove(String articleId) async {
    final uid = await _user.uid();
    unawaited(_favourites(uid).doc(articleId).delete());
  }
}
