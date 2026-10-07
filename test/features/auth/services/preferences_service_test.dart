import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/auth/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PreferencesService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = PreferencesService();
  });

  group('PreferencesService', () {
    test('readEmail returns null when nothing is saved', () async {
      expect(await service.readEmail(), isNull);
    });

    test('saveEmail then readEmail returns the email', () async {
      await service.saveEmail('sam@test.com');

      expect(await service.readEmail(), 'sam@test.com');
    });

    test('saveEmail overwrites the previous email', () async {
      await service.saveEmail('old@test.com');
      await service.saveEmail('new@test.com');

      expect(await service.readEmail(), 'new@test.com');
    });

    test('clearEmail removes the saved email', () async {
      await service.saveEmail('sam@test.com');

      await service.clearEmail();

      expect(await service.readEmail(), isNull);
    });
  });
}