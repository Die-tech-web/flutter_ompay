import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/repositories/auth_repository.dart';

class RegisterState {
  final bool loading;
  final bool success;
  final String? error;

  RegisterState({this.loading = false, this.success = false, this.error});
}

class RegisterCubit extends Cubit<RegisterState> {
  final AuthRepository repository;
  RegisterCubit(this.repository) : super(RegisterState());

  Future<void> register({required String phone, required String pin, String? nom, String? prenom, String? email}) async {
    emit(RegisterState(loading: true));
    try {
      final ok = await repository.register(phone, pin, nom: nom, prenom: prenom, email: email);
      if (ok) {
        emit(RegisterState(loading: false, success: true));
      } else {
        emit(RegisterState(loading: false, success: false, error: 'Erreur inconnue'));
      }
    } catch (e) {
      emit(RegisterState(loading: false, success: false, error: e.toString()));
    }
  }
}
