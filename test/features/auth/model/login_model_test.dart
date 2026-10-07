import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/auth/model/login_model.dart';

void main() {
  group('LoginRequestModel', () {
    test('toJson contains email and password', () {
      final model = LoginRequestModel(email: 'a@b.com', password: 'secret');

      expect(model.toJson(), {'email': 'a@b.com', 'password': 'secret'});
    });
  });

  group('LoginResponseModel', () {
    test('fromJson reads the token', () {
      final model = LoginResponseModel.fromJson({'token': 'abc123'});

      expect(model.token, 'abc123');
      expect(model.error, isEmpty);
    });

    test('fromJson reads the error', () {
      final model = LoginResponseModel.fromJson({'error': 'user not found'});

      expect(model.token, isEmpty);
      expect(model.error, 'user not found');
    });

    test('fromJson falls back to empty strings for an empty body', () {
      final model = LoginResponseModel.fromJson({});

      expect(model.token, isEmpty);
      expect(model.error, isEmpty);
    });
  });
}