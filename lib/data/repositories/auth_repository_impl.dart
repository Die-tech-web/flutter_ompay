import '../../domain/repositories/auth_repository.dart';
import '../../service/AuthService.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService authService;

  AuthRepositoryImpl(this.authService);

  @override
  Future<bool> login(String phone, String pin) async {
    // backend expects 'code_pin' in JSON (LoginRequest.toJson uses 'code_pin')
    final data = {'telephone': phone, 'code_pin': pin};
    final resp = await authService.login(data);
    if (resp.success) return true;
    // throw with message so caller can show it
    throw Exception(resp.message.isNotEmpty ? resp.message : 'Échec de la connexion');
  }

  @override
  Future<bool> register(String phone, String pin, {String? nom, String? prenom, String? email}) async {
    // For registration we send provided fields (use empty strings if null)
    final data = {'nom': nom ?? '', 'prenom': prenom ?? '', 'telephone': phone, 'email': email ?? '', 'code_pin': pin};
    final resp = await authService.register(data);
    if (resp.success) return true;
    throw Exception(resp.message.isNotEmpty ? resp.message : 'Échec de l\'inscription');
  }
}
