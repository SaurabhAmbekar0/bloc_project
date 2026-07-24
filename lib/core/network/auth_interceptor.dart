import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// Paths that must NOT get an Authorization header attached (the login
/// call itself — attaching a stale/absent token to it would be pointless
/// and could even break the request).
const _unauthenticatedPaths = <String>['/auth/login'];

/// Attaches `Authorization: Bearer <token>` to every outgoing request
/// except login, and transparently refreshes + retries once on 401/403.
///
/// This is the ONLY place the access token is read/attached — the UI and
/// BLoC never see or pass tokens manually.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenStorage,
    required this.baseUrl,
  })  : _refreshDio = Dio(BaseOptions(baseUrl: baseUrl));

  final TokenStorage tokenStorage;
  final String baseUrl;

  // Separate Dio instance (no interceptors attached) used only for the
  // refresh call itself, so refreshing never recursively triggers this
  // same interceptor.
  final Dio _refreshDio;

  // Ensures concurrent 401s from parallel requests trigger only ONE
  // refresh call; everyone else awaits the same in-flight future.
  Completer<String?>? _refreshCompleter;

  bool _isUnauthenticatedPath(String path) =>
      _unauthenticatedPaths.any((p) => path.contains(p));

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isUnauthenticatedPath(options.path)) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestPath = err.requestOptions.path;

    final isAuthError = statusCode == 401 || statusCode == 403;
    final alreadyRetried = err.requestOptions.extra['retried'] == true;

    if (!isAuthError || _isUnauthenticatedPath(requestPath) || alreadyRetried) {
      handler.next(err);
      return;
    }

    try {
      final newAccessToken = await _refreshToken();
      if (newAccessToken == null) {
        handler.next(err);
        return;
      }

      // Retry the original request once, with the fresh token attached.
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      retryOptions.extra['retried'] = true;

      final retryDio = Dio(BaseOptions(baseUrl: baseUrl));
      final response = await retryDio.fetch(retryOptions);
      handler.resolve(response);
    } catch (_) {
      handler.next(err);
    }
  }

  /// Refreshes the access token, de-duped so concurrent 401s only cause
  /// a single network call.
  Future<String?> _refreshToken() {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    () async {
      try {
        final refreshToken = await tokenStorage.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          completer.complete(null);
          return;
        }

        final response = await _refreshDio.post(
          '/auth/refresh',
          data: {
            'refreshToken': refreshToken,
            'expiresInMins': 30,
          },
        );

        final data = response.data as Map<String, dynamic>;
        final newAccessToken = data['accessToken'] as String?;
        final newRefreshToken = data['refreshToken'] as String?;

        if (newAccessToken == null) {
          completer.complete(null);
          return;
        }

        await tokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken ?? refreshToken,
        );

        completer.complete(newAccessToken);
      } catch (_) {
        completer.complete(null);
      } finally {
        _refreshCompleter = null;
      }
    }();

    return completer.future;
  }
}
