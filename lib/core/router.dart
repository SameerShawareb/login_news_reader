import 'package:go_router/go_router.dart';

import '../features/auth/pages/home_page.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/register_page.dart';
import '../features/auth/services/auth_service.dart';
import '../features/news/data/models/article.dart';
import '../features/news/ui/article_page.dart';
import '../features/news/ui/news_page.dart';

final GoRouter router = GoRouter(
  initialLocation: '/news',
  redirect: (context, state) async {
    final loggedIn = await AuthService().isLoggedIn();
    final location = state.matchedLocation;
    final goingToAuth = location == '/login' || location == '/register';
    if (!loggedIn && !goingToAuth) return '/login';
    if (loggedIn && goingToAuth) return '/news';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    GoRoute(path: '/news', builder: (_, __) => const NewsPage()),
    GoRoute(
      path: '/article',
      builder: (_, state) => ArticlePage(article: state.extra as Article),
    ),
  ],
);