import 'package:dio/dio.dart';

import '../../../core/config.dart';
import '../model/login_model.dart';

class ApiService {
  ApiService({HttpClientAdapter? adapter})
      : _dio = Dio(
    BaseOptions(
      baseUrl: Config.authBaseUrl,
      headers: {
        'Content-Type': 'application/json',
        if (Config.reqresApiKey.isNotEmpty)
          'x-api-key': Config.reqresApiKey,
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;

  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final response = await _dio.post('/login', data: request.toJson());
    return LoginResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}