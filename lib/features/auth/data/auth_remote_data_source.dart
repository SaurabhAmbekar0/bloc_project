import 'package:dio/dio.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  /// Calls POST /auth/login. Returns the raw decoded JSON map containing
  /// accessToken / refreshToken.
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'username': username,
        'password': password,
        'expiresInMins': 30,
      },
    );
    return response.data as Map<String, dynamic>;
  }
}
