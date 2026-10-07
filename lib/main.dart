import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/firebase_options.dart';
import 'core/router.dart';
import 'features/news/data/local/news_cache.dart';
import 'features/news/data/news_repository.dart';
import 'features/news/data/remote/news_api.dart';
import 'features/news/logic/news_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => NewsRepository(api: NewsApi(), cache: NewsCache()),
      child: Builder(
        builder: (context) => BlocProvider(
          create: (_) => NewsCubit(context.read<NewsRepository>())..load(),
          child: MaterialApp.router(
            title: 'News Reader',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              useMaterial3: true,
            ),
            routerConfig: router,
          ),
        ),
      ),
    );
  }
}