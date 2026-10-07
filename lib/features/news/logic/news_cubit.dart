import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/news_repository.dart';
import 'news_state.dart';

class NewsCubit extends Cubit<NewsState> {
  NewsCubit(this._repository) : super(const NewsState());

  final NewsRepository _repository;

  Future<void> load({String? query}) async {
    final q = query ?? state.query;
    emit(
      state.copyWith(
        isLoading: true,
        error: null,
        query: q,
        page: 1,
        hasReachedEnd: false,
        fromCache: false,
      ),
    );
    try {
      final result = await _repository.getNews(query: q);
      emit(
        state.copyWith(
          articles: result.articles,
          isLoading: false,
          fromCache: result.fromCache,
          hasReachedEnd: result.articles.isEmpty,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          articles: const [],
          isLoading: false,
          error: 'Could not load news. Check your connection and API key.',
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading ||
        state.isLoadingMore ||
        state.hasReachedEnd ||
        state.fromCache) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    final next = state.page + 1;
    try {
      final result = await _repository.getNews(query: state.query, page: next);
      emit(
        state.copyWith(
          articles: [...state.articles, ...result.articles],
          page: next,
          isLoadingMore: false,
          hasReachedEnd: result.articles.isEmpty,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false, hasReachedEnd: true));
    }
  }
}