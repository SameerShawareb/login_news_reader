import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/models/article.dart';
import 'package:login_news_reader/features/news/logic/news_cubit.dart';
import 'package:login_news_reader/features/news/logic/news_state.dart';
import 'package:login_news_reader/features/news/ui/news_page.dart';
import 'package:mocktail/mocktail.dart';

class MockNewsCubit extends MockCubit<NewsState> implements NewsCubit {}

void main() {
  late MockNewsCubit cubit;

  setUp(() {
    cubit = MockNewsCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.load(query: any(named: 'query')))
        .thenAnswer((_) async {});
    when(() => cubit.loadMore()).thenAnswer((_) async {});
  });

  Future<void> pumpPage(WidgetTester tester, NewsState state) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<NewsCubit>.value(
          value: cubit,
          child: const NewsPage(),
        ),
      ),
    );
    await tester.pump();
  }

  const articles = [
    Article(title: 'Alpha headline', sourceName: 'BBC'),
    Article(title: 'Beta headline', sourceName: 'CNN'),
    Article(title: 'Gamma headline', sourceName: 'Reuters'),
  ];

  group('NewsPage', () {
    testWidgets('shows a spinner while the first load is running',
            (tester) async {
          await pumpPage(tester, const NewsState(isLoading: true));

          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(find.byType(ListView), findsNothing);
        });

    testWidgets('shows the error message and a retry button', (tester) async {
      await pumpPage(tester, const NewsState(error: 'Something broke'));

      expect(find.text('Something broke'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    });

    testWidgets('retry asks the cubit to load again', (tester) async {
      await pumpPage(tester, const NewsState(error: 'Something broke'));

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();

      verify(() => cubit.load()).called(1);
    });

    testWidgets('shows a message when there are no articles', (tester) async {
      await pumpPage(tester, const NewsState());

      expect(find.text('No articles found'), findsOneWidget);
    });

    testWidgets('lists article titles and sources', (tester) async {
      await pumpPage(tester, const NewsState(articles: articles));

      expect(find.text('Alpha headline'), findsOneWidget);
      expect(find.text('Beta headline'), findsOneWidget);
      expect(find.text('Gamma headline'), findsOneWidget);
      expect(find.text('BBC'), findsOneWidget);
      expect(find.text('CNN'), findsOneWidget);
    });

    testWidgets('does not show the offline banner for fresh data',
            (tester) async {
          await pumpPage(tester, const NewsState(articles: articles));

          expect(find.text('Offline: showing saved articles'), findsNothing);
        });

    testWidgets('shows the offline banner for cached data', (tester) async {
      await pumpPage(
        tester,
        const NewsState(articles: articles, fromCache: true),
      );

      expect(find.text('Offline: showing saved articles'), findsOneWidget);
    });

    testWidgets('shows a bottom spinner while loading more', (tester) async {
      await pumpPage(
        tester,
        const NewsState(
          articles: [Article(title: 'Alpha headline')],
          isLoadingMore: true,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Alpha headline'), findsOneWidget);
    });

    testWidgets('submitting the search field loads that query',
            (tester) async {
          await pumpPage(tester, const NewsState(articles: articles));

          await tester.enterText(find.byType(TextField), 'flutter');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pump();

          verify(() => cubit.load(query: 'flutter')).called(1);
        });

    testWidgets('the clear button empties the field and reloads headlines',
            (tester) async {
          await pumpPage(tester, const NewsState(articles: articles));

          await tester.enterText(find.byType(TextField), 'flutter');
          await tester.tap(find.byIcon(Icons.clear));
          await tester.pump();

          final field = tester.widget<TextField>(find.byType(TextField));
          expect(field.controller!.text, isEmpty);
          verify(() => cubit.load(query: '')).called(1);
        });
  });
}