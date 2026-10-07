import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

class NewsCache {
  static const _prefix = 'news_cache_';

  Future<void> save(String key, List<Article> articles) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(articles.map((a) => a.toJson()).toList());
    await prefs.setString('$_prefix$key', encoded);
  }

  Future<List<Article>?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$key');
    if (raw == null) return null;
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(Article.fromJson).toList();
  }
}