import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

const String kBaseUrl = 'https://dummyjson.com';

/// Builds the single shared [Dio] instance used across the whole app.
/// Every feature (auth, orders) reuses this instance so the interceptor
/// is the only place handling tokens — never per-call.
Dio buildDioClient(TokenStorage tokenStorage) {
  final dio = Dio(
    BaseOptions(
      baseUrl: kBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(tokenStorage: tokenStorage, baseUrl: kBaseUrl),
  );

  if (const bool.fromEnvironment('dart.vm.product') == false) {
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  }

  return dio;
}
