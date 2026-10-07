import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        leading: BackButton(onPressed: () => context.go('/news')),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_circle, size: 80),
            const SizedBox(height: 12),
            Text(auth.currentEmail ?? 'Signed in'),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
              onPressed: () async {
                await auth.logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}