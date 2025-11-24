import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<bool> execute(String phone, String pin) async {
    // Basic validation
    if (phone.isEmpty || pin.isEmpty) return false;
    return repository.login(phone, pin);
  }
}
