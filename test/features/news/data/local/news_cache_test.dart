import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/local/news_cache.dart';
import 'package:login_news_reader/features/news/data/models/article.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late NewsCache cache;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cache = NewsCache();
  });

  const articles = [
    Article(title: 'One', sourceName: 'BBC', description: 'D1'),
    Article(title: 'Two', sourceName: 'CNN'),
  ];

  group('NewsCache', () {
    test('read returns null when nothing was saved', () async {
      expect(await cache.read('headlines'), isNull);
    });

    test('save then read returns the same articles', () async {
      await cache.save('headlines', articles);

      final result = await cache.read('headlines');

      expect(result, articles);
    });

    test('keeps the source name after a round trip', () async {
      await cache.save('headlines', articles);

      final result = await cache.read('headlines');

      expect(result!.first.sourceName, 'BBC');
    });

    test('stores different keys separately', () async {
      await cache.save('headlines', articles);
      await cache.save('q_flutter', [const Article(title: 'Flutter news')]);

      expect((await cache.read('headlines'))!.length, 2);
      expect((await cache.read('q_flutter'))!.single.title, 'Flutter news');
      expect(await cache.read('q_other'), isNull);
    });

    test('saving again overwrites the previous value', () async {
      await cache.save('headlines', articles);
      await cache.save('headlines', [const Article(title: 'New')]);

      final result = await cache.read('headlines');

      expect(result!.single.title, 'New');
    });

    test('can store an empty list', () async {
      await cache.save('headlines', []);

      expect(await cache.read('headlines'), isEmpty);
    });
  });
}