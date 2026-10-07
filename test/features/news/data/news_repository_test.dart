import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/local/news_cache.dart';
import 'package:login_news_reader/features/news/data/models/article.dart';
import 'package:login_news_reader/features/news/data/news_repository.dart';
import 'package:login_news_reader/features/news/data/remote/news_api.dart';
import 'package:mocktail/mocktail.dart';

class MockNewsApi extends Mock implements NewsApi {}

class MockNewsCache extends Mock implements NewsCache {}

void main() {
  late MockNewsApi api;
  late MockNewsCache cache;
  late NewsRepository repository;

  const fresh = [Article(title: 'Fresh')];
  const saved = [Article(title: 'Saved')];

  final dioError = DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.connectionError,
  );

  setUp(() {
    api = MockNewsApi();
    cache = MockNewsCache();
    repository = NewsRepository(api: api, cache: cache);
  });

  group('NewsRepository.getNews', () {
    test('returns network articles and caches page 1 under headlines', () async {
      when(() => api.fetch(query: null, page: 1))
          .thenAnswer((_) async => fresh);
      when(() => cache.save('headlines', fresh)).thenAnswer((_) async {});

      final result = await repository.getNews();

      expect(result.articles, fresh);
      expect(result.fromCache, isFalse);
      verify(() => cache.save('headlines', fresh)).called(1);
    });

    test('caches search results under a lowercase query key', () async {
      when(() => api.fetch(query: 'Flutter', page: 1))
          .thenAnswer((_) async => fresh);
      when(() => cache.save('q_flutter', fresh)).thenAnswer((_) async {});

      await repository.getNews(query: 'Flutter');

      verify(() => cache.save('q_flutter', fresh)).called(1);
    });

    test('uses the headlines key for a blank query', () async {
      when(() => api.fetch(query: '  ', page: 1))
          .thenAnswer((_) async => fresh);
      when(() => cache.save('headlines', fresh)).thenAnswer((_) async {});

      await repository.getNews(query: '  ');

      verify(() => cache.save('headlines', fresh)).called(1);
    });

    test('does not cache pages after the first', () async {
      when(() => api.fetch(query: null, page: 2))
          .thenAnswer((_) async => fresh);

      final result = await repository.getNews(page: 2);

      expect(result.articles, fresh);
      verifyNever(() => cache.save('headlines', fresh));
    });

    test('falls back to the cache when page 1 fails', () async {
      when(() => api.fetch(query: null, page: 1))
          .thenAnswer((_) async => throw dioError);
      when(() => cache.read('headlines')).thenAnswer((_) async => saved);

      final result = await repository.getNews();

      expect(result.articles, saved);
      expect(result.fromCache, isTrue);
    });

    test('rethrows when page 1 fails and nothing is cached', () async {
      when(() => api.fetch(query: null, page: 1))
          .thenAnswer((_) async => throw dioError);
      when(() => cache.read('headlines')).thenAnswer((_) async => null);

      expect(repository.getNews(), throwsA(isA<DioException>()));
    });

    test('rethrows for page 2 without reading the cache', () async {
      when(() => api.fetch(query: null, page: 2))
          .thenAnswer((_) async => throw dioError);

      await expectLater(
        repository.getNews(page: 2),
        throwsA(isA<DioException>()),
      );
      verifyNever(() => cache.read('headlines'));
    });

    test('uses the search cache key for the offline fallback', () async {
      when(() => api.fetch(query: 'AI', page: 1))
          .thenAnswer((_) async => throw dioError);
      when(() => cache.read('q_ai')).thenAnswer((_) async => saved);

      final result = await repository.getNews(query: 'AI');

      expect(result.fromCache, isTrue);
      verify(() => cache.read('q_ai')).called(1);
    });
  });
}