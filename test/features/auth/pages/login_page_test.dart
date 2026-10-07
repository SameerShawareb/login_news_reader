import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/auth/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();
  }

  final loginButton = find.widgetWithText(FilledButton, 'Login');

  TextField fieldOf(WidgetTester tester, String label) {
    return tester.widget<TextField>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(TextField),
      ),
    );
  }

  group('LoginPage', () {
    testWidgets('shows the email, password, remember box and buttons',
            (tester) async {
          await pumpLogin(tester);

          expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
          expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
          expect(find.text('Remember my email'), findsOneWidget);
          expect(loginButton, findsOneWidget);
          expect(find.text('Create a new account'), findsOneWidget);
        });

    testWidgets('shows validation errors when submitting empty fields',
            (tester) async {
          await pumpLogin(tester);

          await tester.tap(loginButton);
          await tester.pump();

          expect(find.text('Enter a valid email'), findsOneWidget);
          expect(find.text('Enter your password'), findsOneWidget);
        });

    testWidgets('rejects an email without @', (tester) async {
      await pumpLogin(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'not-an-email',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret',
      );
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(find.text('Enter your password'), findsNothing);
    });

    testWidgets('the password is hidden until the eye icon is tapped',
            (tester) async {
          await pumpLogin(tester);

          expect(fieldOf(tester, 'Password').obscureText, isTrue);

          await tester.tap(find.byIcon(Icons.visibility));
          await tester.pump();

          expect(fieldOf(tester, 'Password').obscureText, isFalse);
          expect(find.byIcon(Icons.visibility_off), findsOneWidget);
        });

    testWidgets('the remember checkbox starts unchecked and toggles',
            (tester) async {
          await pumpLogin(tester);

          CheckboxListTile tile() =>
              tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));

          expect(tile().value, isFalse);

          await tester.tap(find.byType(CheckboxListTile));
          await tester.pump();

          expect(tile().value, isTrue);
        });

    testWidgets('prefills the saved email and checks the remember box',
            (tester) async {
          SharedPreferences.setMockInitialValues({
            'remembered_email': 'sam@test.com',
          });

          await pumpLogin(tester);

          expect(find.text('sam@test.com'), findsOneWidget);
          final tile = tester.widget<CheckboxListTile>(
            find.byType(CheckboxListTile),
          );
          expect(tile.value, isTrue);
        });
  });
}