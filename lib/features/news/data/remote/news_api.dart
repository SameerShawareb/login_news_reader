import 'package:dio/dio.dart';

import '../../../../core/config.dart';
import '../models/article.dart';

class NewsApi {
  NewsApi({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: Config.newsBaseUrl,
          headers: {'X-Api-Key': Config.newsApiKey},
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  Future<List<Article>> fetch({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    final hasQuery = query != null && query.trim().isNotEmpty;
    final response = await _dio.get(
      hasQuery ? '/everything' : '/top-headlines',
      queryParameters: {
        if (hasQuery) 'q': query.trim() else 'country': 'us',
        if (hasQuery) 'language': 'en',
        'page': page,
        'pageSize': pageSize,
      },
    );
    final raw = (response.data['articles'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((a) => a['title'] != null && a['title'] != '[Removed]');
    return raw.map(Article.fromJson).toList();
  }
}