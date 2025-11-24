abstract class AuthRepository {
  /// Returns true if login successful
  Future<bool> login(String phone, String pin);

  /// Register - accepts optional personal fields
  Future<bool> register(String phone, String pin, {String? nom, String? prenom, String? email});
}
