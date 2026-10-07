import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/news/data/models/article.dart';

void main() {
  group('Article', () {
    test('fromJson reads all fields and the nested source name', () {
      final article = Article.fromJson({
        'title': 'Hello',
        'description': 'Desc',
        'url': 'https://example.com/a',
        'urlToImage': 'https://example.com/a.png',
        'publishedAt': '2026-10-07T10:00:00Z',
        'author': 'Sam',
        'content': 'Body',
        'source': {'id': null, 'name': 'BBC'},
      });

      expect(article.title, 'Hello');
      expect(article.description, 'Desc');
      expect(article.url, 'https://example.com/a');
      expect(article.urlToImage, 'https://example.com/a.png');
      expect(article.publishedAt, '2026-10-07T10:00:00Z');
      expect(article.author, 'Sam');
      expect(article.content, 'Body');
      expect(article.sourceName, 'BBC');
    });

    test('fromJson accepts missing optional fields', () {
      final article = Article.fromJson({'title': 'Only title'});

      expect(article.title, 'Only title');
      expect(article.description, isNull);
      expect(article.url, isNull);
      expect(article.urlToImage, isNull);
      expect(article.sourceName, isNull);
    });

    test('fromJson handles a source without a name', () {
      final article = Article.fromJson({
        'title': 'T',
        'source': {'id': null},
      });

      expect(article.sourceName, isNull);
    });

    test('toJson then fromJson keeps the source name', () {
      const original = Article(
        title: 'Hello',
        description: 'Desc',
        sourceName: 'BBC',
      );

      final copy = Article.fromJson(original.toJson());

      expect(copy, original);
      expect(copy.sourceName, 'BBC');
    });

    test('articles with the same values are equal', () {
      expect(const Article(title: 'A'), const Article(title: 'A'));
      expect(const Article(title: 'A') == const Article(title: 'B'), isFalse);
    });
  });
}