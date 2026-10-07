import 'package:freezed_annotation/freezed_annotation.dart';

part 'article.freezed.dart';
part 'article.g.dart';

Object? _readSourceName(Map json, String key) =>
    json['sourceName'] ?? (json['source'] as Map?)?['name'];

@freezed
abstract class Article with _$Article {
  const factory Article({
    required String title,
    String? description,
    String? url,
    String? urlToImage,
    String? publishedAt,
    String? author,
    String? content,
    @JsonKey(readValue: _readSourceName) String? sourceName,
  }) = _Article;

  factory Article.fromJson(Map<String, dynamic> json) =>
      _$ArticleFromJson(json);
}