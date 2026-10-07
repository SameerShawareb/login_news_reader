import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models/article.dart';

class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.article});

  final Article article;

  Future<void> _openInBrowser() async {
    final url = article.url;
    if (url == null) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(article.sourceName ?? 'Article')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (article.urlToImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                article.urlToImage!,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            [
              if (article.author != null) article.author!,
              if (article.publishedAt != null) article.publishedAt!,
            ].join(' • '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          if (article.description != null) Text(article.description!),
          if (article.content != null) ...[
            const SizedBox(height: 12),
            Text(article.content!),
          ],
          const SizedBox(height: 24),
          if (article.url != null)
            FilledButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text('Read full article'),
              onPressed: _openInBrowser,
            ),
        ],
      ),
    );
  }
}