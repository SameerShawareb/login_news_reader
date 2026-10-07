import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/auth/widgets/progress_hud.dart';

void main() {
  Widget wrap(bool isLoading) {
    return MaterialApp(
      home: ProgressHUD(
        isLoading: isLoading,
        child: const Scaffold(body: Text('content')),
      ),
    );
  }

  group('ProgressHUD', () {
    testWidgets('shows only the child when not loading', (tester) async {
      await tester.pumpWidget(wrap(false));

      expect(find.text('content'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows a spinner over the child while loading', (tester) async {
      await tester.pumpWidget(wrap(true));

      expect(find.text('content'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('removes the spinner when loading finishes', (tester) async {
      await tester.pumpWidget(wrap(true));
      await tester.pumpWidget(wrap(false));

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}