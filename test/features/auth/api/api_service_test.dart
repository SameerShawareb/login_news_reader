import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_news_reader/features/auth/api/api_service.dart';
import 'package:login_news_reader/features/auth/model/login_model.dart';

import '../../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;

  ApiService buildService(ResponseBody Function(RequestOptions) handler) {
    adapter = FakeHttpAdapter(handler);
    return ApiService(adapter: adapter);
  }

  final request = LoginRequestModel(email: 'eve.holt@reqres.in', password: 'x');

  group('ApiService.login', () {
    test('posts the credentials to /login', () async {
      final service = buildService((_) => jsonResponse({'token': 'abc'}));

      await service.login(request);

      final sent = adapter.lastRequest!;
      expect(sent.method, 'POST');
      expect(sent.path, '/login');
      expect(sent.data, {'email': 'eve.holt@reqres.in', 'password': 'x'});
    });

    test('returns the token on success', () async {
      final service = buildService(
            (_) => jsonResponse({'token': 'QpwL5tke4Pnpja7X4'}),
      );

      final response = await service.login(request);

      expect(response.token, 'QpwL5tke4Pnpja7X4');
      expect(response.error, isEmpty);
    });

    test('returns the error message on a 400 without throwing', () async {
      final service = buildService(
            (_) => jsonResponse({'error': 'user not found'}, status: 400),
      );

      final response = await service.login(request);

      expect(response.token, isEmpty);
      expect(response.error, 'user not found');
    });

    test('throws a DioException on a server error', () async {
      final service = buildService(
            (_) => jsonResponse({'error': 'server down'}, status: 500),
      );

      expect(service.login(request), throwsA(isA<DioException>()));
    });

    test('throws a DioException when the connection fails', () async {
      final service = buildService(
            (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      expect(service.login(request), throwsA(isA<DioException>()));
    });
  });
}