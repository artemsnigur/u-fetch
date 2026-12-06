import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/data/fake/fake_news_repository.dart';
import 'package:u_fetch/data/fake/fake_stores.dart';
import 'package:u_fetch/data/news_repository.dart';
import 'package:u_fetch/state/favourites_controller.dart';

void main() {
  final news = FakeNewsRepository(delay: Duration.zero);

  test('headlines are filtered by topic and language', () async {
    final sports = await news.headlines(topic: 'sports', lang: 'pt');
    expect(sports, hasLength(1));
    expect(await news.headlines(lang: 'en'), hasLength(8));
  });

  test('search finds matches, returns empty for none and can simulate an error', () async {
    expect(await news.search('derby'), isNotEmpty);
    expect(await news.search('zzz-nothing'), isEmpty);
    expect(news.search('error'), throwsA(isA<NewsException>()));
  });

  test('favourites controller toggles an article', () async {
    final controller = FavouritesController(FakeFavouritesRepository());
    final article = (await news.headlines(lang: 'en')).first;
    await controller.toggle(article);
    await pumpEventQueue();
    expect(controller.isFavourite(article.id), isTrue);
    await controller.toggle(article);
    await pumpEventQueue();
    expect(controller.items, isEmpty);
  });
}
