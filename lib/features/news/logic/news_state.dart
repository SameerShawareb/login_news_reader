import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/models/article.dart';

part 'news_state.freezed.dart';

@freezed
abstract class NewsState with _$NewsState {
  const factory NewsState({
    @Default([]) List<Article> articles,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasReachedEnd,
    @Default(false) bool fromCache,
    @Default('') String query,
    @Default(1) int page,
    String? error,
  }) = _NewsState;
}