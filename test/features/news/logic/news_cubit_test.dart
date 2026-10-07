import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/models/article.dart';
import 'package:login_news_reader/features/news/data/news_repository.dart';
import 'package:login_news_reader/features/news/logic/news_cubit.dart';
import 'package:login_news_reader/features/news/logic/news_state.dart';
import 'package:mocktail/mocktail.dart';

class MockNewsRepository extends Mock implements NewsRepository {}

void main() {
  late MockNewsRepository repository;

  const first = [Article(title: 'One'), Article(title: 'Two')];
  const second = [Article(title: 'Three')];

  setUp(() {
    repository = MockNewsRepository();
  });

  test('initial state is the default NewsState', () {
    expect(NewsCubit(repository).state, const NewsState());
  });

  group('load', () {
    blocTest<NewsCubit, NewsState>(
      'emits loading then the loaded articles',
      setUp: () {
        when(() => repository.getNews(query: ''))
            .thenAnswer((_) async => const NewsPageResult(first, false));
      },
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        const NewsState(isLoading: true),
        const NewsState(articles: first),
      ],
      verify: (_) {
        verify(() => repository.getNews(query: '')).called(1);
      },
    );

    blocTest<NewsCubit, NewsState>(
      'stores the query and passes it to the repository',
      setUp: () {
        when(() => repository.getNews(query: 'flutter'))
            .thenAnswer((_) async => const NewsPageResult(first, false));
      },
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(query: 'flutter'),
      expect: () => [
        const NewsState(isLoading: true, query: 'flutter'),
        const NewsState(articles: first, query: 'flutter'),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'marks the state as fromCache when the repository used the cache',
      setUp: () {
        when(() => repository.getNews(query: ''))
            .thenAnswer((_) async => const NewsPageResult(first, true));
      },
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        const NewsState(isLoading: true),
        const NewsState(articles: first, fromCache: true),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'sets hasReachedEnd when there are no results',
      setUp: () {
        when(() => repository.getNews(query: ''))
            .thenAnswer((_) async => const NewsPageResult([], false));
      },
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        const NewsState(isLoading: true),
        const NewsState(hasReachedEnd: true),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'emits an error and no articles when loading fails',
      setUp: () {
        when(() => repository.getNews(query: ''))
            .thenAnswer((_) async => throw Exception('boom'));
      },
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<NewsState>().having((s) => s.isLoading, 'isLoading', true),
        isA<NewsState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.error, 'error', isNotNull)
            .having((s) => s.articles, 'articles', isEmpty),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'clears the previous error and articles when reloading',
      setUp: () {
        when(() => repository.getNews(query: ''))
            .thenAnswer((_) async => const NewsPageResult(first, false));
      },
      seed: () => const NewsState(error: 'old error'),
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        const NewsState(isLoading: true),
        const NewsState(articles: first),
      ],
    );
  });

  group('loadMore', () {
    blocTest<NewsCubit, NewsState>(
      'appends the next page and increments the page number',
      setUp: () {
        when(() => repository.getNews(query: '', page: 2))
            .thenAnswer((_) async => const NewsPageResult(second, false));
      },
      seed: () => const NewsState(articles: first),
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        const NewsState(articles: first, isLoadingMore: true),
        const NewsState(articles: [...first, ...second], page: 2),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'sets hasReachedEnd when the next page is empty',
      setUp: () {
        when(() => repository.getNews(query: '', page: 2))
            .thenAnswer((_) async => const NewsPageResult([], false));
      },
      seed: () => const NewsState(articles: first),
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        const NewsState(articles: first, isLoadingMore: true),
        const NewsState(articles: first, page: 2, hasReachedEnd: true),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'stops paging when the request fails',
      setUp: () {
        when(() => repository.getNews(query: '', page: 2))
            .thenAnswer((_) async => throw Exception('limit reached'));
      },
      seed: () => const NewsState(articles: first),
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        const NewsState(articles: first, isLoadingMore: true),
        const NewsState(articles: first, hasReachedEnd: true),
      ],
    );

    blocTest<NewsCubit, NewsState>(
      'uses the current query for the next page',
      setUp: () {
        when(() => repository.getNews(query: 'flutter', page: 2))
            .thenAnswer((_) async => const NewsPageResult(second, false));
      },
      seed: () => const NewsState(articles: first, query: 'flutter'),
      build: () => NewsCubit(repository),
      act: (cubit) => cubit.loadMore(),
      verify: (_) {
        verify(() => repository.getNews(query: 'flutter', page: 2)).called(1);
      },
    );

    final blockedSeeds = <String, NewsState>{
      'while loading': const NewsState(articles: first, isLoading: true),
      'while already loading more':
      const NewsState(articles: first, isLoadingMore: true),
      'after reaching the end':
      const NewsState(articles: first, hasReachedEnd: true),
      'when showing cached articles':
      const NewsState(articles: first, fromCache: true),
    };

    blockedSeeds.forEach((description, seedState) {
      blocTest<NewsCubit, NewsState>(
        'does nothing $description',
        seed: () => seedState,
        build: () => NewsCubit(repository),
        act: (cubit) => cubit.loadMore(),
        expect: () => <NewsState>[],
        verify: (_) {
          verifyNever(() => repository.getNews(query: '', page: 2));
        },
      );
    });
  });
}