import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/remote/news_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;

  NewsApi buildApi(ResponseBody Function(RequestOptions) handler) {
    adapter = FakeHttpAdapter(handler);
    final dio = Dio()..httpClientAdapter = adapter;
    return NewsApi(dio: dio);
  }

  group('NewsApi.fetch', () {
    test('uses top-headlines with country when there is no query', () async {
      final api = buildApi((_) => jsonResponse({'articles': []}));

      await api.fetch();

      final request = adapter.lastRequest!;
      expect(request.path, '/top-headlines');
      expect(request.queryParameters, {
        'country': 'us',
        'page': 1,
        'pageSize': 20,
      });
    });

    test('uses everything with a trimmed query and language', () async {
      final api = buildApi((_) => jsonResponse({'articles': []}));

      await api.fetch(query: '  flutter  ');

      final request = adapter.lastRequest!;
      expect(request.path, '/everything');
      expect(request.queryParameters, {
        'q': 'flutter',
        'language': 'en',
        'page': 1,
        'pageSize': 20,
      });
    });

    test('treats a blank query as top headlines', () async {
      final api = buildApi((_) => jsonResponse({'articles': []}));

      await api.fetch(query: '   ');

      expect(adapter.lastRequest!.path, '/top-headlines');
    });

    test('passes page and pageSize', () async {
      final api = buildApi((_) => jsonResponse({'articles': []}));

      await api.fetch(page: 3, pageSize: 5);

      expect(adapter.lastRequest!.queryParameters['page'], 3);
      expect(adapter.lastRequest!.queryParameters['pageSize'], 5);
    });

    test('parses articles including the source name', () async {
      final api = buildApi(
            (_) => jsonResponse({
          'status': 'ok',
          'articles': [
            {
              'title': 'First',
              'description': 'D1',
              'source': {'name': 'BBC'},
            },
            {
              'title': 'Second',
              'source': {'name': 'CNN'},
            },
          ],
        }),
      );

      final articles = await api.fetch();

      expect(articles.map((a) => a.title), ['First', 'Second']);
      expect(articles.map((a) => a.sourceName), ['BBC', 'CNN']);
    });

    test('drops removed and untitled articles', () async {
      final api = buildApi(
            (_) => jsonResponse({
          'articles': [
            {'title': '[Removed]', 'source': {'name': 'X'}},
            {'title': null, 'source': {'name': 'Y'}},
            {'title': 'Kept', 'source': {'name': 'Z'}},
          ],
        }),
      );

      final articles = await api.fetch();

      expect(articles.length, 1);
      expect(articles.single.title, 'Kept');
    });

    test('returns an empty list when articles is missing', () async {
      final api = buildApi((_) => jsonResponse({'status': 'ok'}));

      expect(await api.fetch(), isEmpty);
    });

    test('throws a DioException on a 401 response', () async {
      final api = buildApi(
            (_) => jsonResponse({'status': 'error', 'code': 'apiKeyInvalid'}, status: 401),
      );

      expect(api.fetch(), throwsA(isA<DioException>()));
    });

    test('throws a DioException when the connection fails', () async {
      final api = buildApi(
            (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      expect(api.fetch(), throwsA(isA<DioException>()));
    });
  });
}