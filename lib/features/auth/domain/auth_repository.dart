abstract class AuthRepository {
  /// Logs in and persists the resulting tokens securely.
  /// Returns true on success.
  Future<bool> login({required String username, required String password});
}