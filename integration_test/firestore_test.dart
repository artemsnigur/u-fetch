import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:u_fetch/data/anonymous_user.dart';
import 'package:u_fetch/data/categories_repository.dart';
import 'package:u_fetch/data/fake/fake_news_repository.dart';
import 'package:u_fetch/data/favourites_repository.dart';
import 'package:u_fetch/firebase_options.dart';
import 'package:u_fetch/models/news_category.dart';

/// Runs against your Firebase project on a device or emulator:
/// `flutter test integration_test --dart-define-from-file=env.json`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(options: firebaseOptions);
    await AnonymousUser().uid();
  });

  test('a favourite is saved with all fields and removed', () async {
    final repo = FirestoreFavouritesRepository();
    final article = (await FakeNewsRepository(delay: Duration.zero).headlines(lang: 'pt')).first;

    await repo.add(article);
    final saved = await repo.watch().firstWhere((items) => items.any((a) => a.id == article.id));
    expect(saved.firstWhere((a) => a.id == article.id).toMap(), article.toMap());

    await repo.remove(article.id);
    await repo.watch().firstWhere((items) => items.every((a) => a.id != article.id));
  });

  test('favourites work offline from the local cache', () async {
    final repo = FirestoreFavouritesRepository();
    final article = (await FakeNewsRepository(delay: Duration.zero).headlines(lang: 'en')).last;

    await FirebaseFirestore.instance.disableNetwork();
    try {
      await repo.add(article);
      await repo.watch().firstWhere((items) => items.any((a) => a.id == article.id));
      await repo.remove(article.id);
      await repo.watch().firstWhere((items) => items.every((a) => a.id != article.id));
    } finally {
      await FirebaseFirestore.instance.enableNetwork();
    }
  });

  test('categories start from the defaults and can be hidden and shown', () async {
    final repo = FirestoreCategoriesRepository();
    Future<List<NewsCategory>> next(bool Function(List<NewsCategory>) test) => repo.watch().firstWhere(test);

    final start = await next((items) => items.length >= defaultCategories.length);
    final sports = start.firstWhere((c) => c.id == 'sports');

    await repo.save(sports.copyWith(visible: false));
    await next((items) => items.any((c) => c.id == 'sports' && !c.visible));

    await repo.save(sports.copyWith(visible: true));
    await next((items) => items.any((c) => c.id == 'sports' && c.visible));
  });

  test('rules: another user\'s data is not readable', () async {
    final other = FirestoreFavouritesRepository(user: _FixedUser('someone-else'));
    await expectLater(other.watch().first, throwsA(isA<FirebaseException>()));
  });
}

class _FixedUser extends AnonymousUser {
  _FixedUser(this.id);

  final String id;

  @override
  Stream<String?> get uidChanges => Stream.value(id);

  @override
  Future<String> uid() async => id;
}

