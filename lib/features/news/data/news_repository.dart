import 'package:dio/dio.dart';

import 'local/news_cache.dart';
import 'models/article.dart';
import 'remote/news_api.dart';

class NewsPageResult {
  const NewsPageResult(this.articles, this.fromCache);

  final List<Article> articles;
  final bool fromCache;
}

class NewsRepository {
  NewsRepository({required this.api, required this.cache});

  final NewsApi api;
  final NewsCache cache;

  Future<NewsPageResult> getNews({String? query, int page = 1}) async {
    final key = (query == null || query.trim().isEmpty)
        ? 'headlines'
        : 'q_${query.trim().toLowerCase()}';
    try {
      final articles = await api.fetch(query: query, page: page);
      if (page == 1) await cache.save(key, articles);
      return NewsPageResult(articles, false);
    } on DioException {
      if (page == 1) {
        final cached = await cache.read(key);
        if (cached != null) return NewsPageResult(cached, true);
      }
      rethrow;
    }
  }
}