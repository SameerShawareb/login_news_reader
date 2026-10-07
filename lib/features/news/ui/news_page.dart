import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../data/models/article.dart';
import '../logic/news_cubit.dart';
import '../logic/news_state.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - 300) {
        context.read<NewsCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search news',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<NewsCubit>().load(query: '');
                  },
                ),
              ),
              onSubmitted: (value) =>
                  context.read<NewsCubit>().load(query: value),
            ),
          ),
          Expanded(
            child: BlocBuilder<NewsCubit, NewsState>(
              builder: (context, state) {
                if (state.isLoading && state.articles.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.error != null && state.articles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.error!),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.read<NewsCubit>().load(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                if (state.articles.isEmpty) {
                  return const Center(child: Text('No articles found'));
                }
                return Column(
                  children: [
                    if (state.fromCache)
                      Container(
                        width: double.infinity,
                        color: Colors.amber.shade200,
                        padding: const EdgeInsets.all(8),
                        child: const Text(
                          'Offline: showing saved articles',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => context.read<NewsCubit>().load(),
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount:
                          state.articles.length + (state.isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= state.articles.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            return _ArticleTile(article: state.articles[index]);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: article.urlToImage == null
          ? const SizedBox(width: 72, height: 72, child: Icon(Icons.image))
          : ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          article.urlToImage!,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(
            width: 72,
            height: 72,
            child: Icon(Icons.broken_image),
          ),
        ),
      ),
      title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(article.sourceName ?? ''),
      onTap: () => context.push('/article', extra: article),
    );
  }
}