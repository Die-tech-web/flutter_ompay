import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../domain/usecases/login_usecase.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;

  AuthBloc({required this.loginUseCase}) : super(const AuthState(phone: '770000000', pin: '1234')) {
    on<PhoneChanged>((event, emit) {
      emit(state.copyWith(phone: event.phone, error: null));
    });

    on<PinChanged>((event, emit) {
      emit(state.copyWith(pin: event.pin, error: null));
    });

    on<LoginSubmitted>((event, emit) async {
      emit(state.copyWith(isSubmitting: true, error: null));
      try {
        final ok = await loginUseCase.execute(state.phone, state.pin);
        if (ok) {
          emit(state.copyWith(isSubmitting: false, success: true));
        } else {
          emit(state.copyWith(isSubmitting: false, success: false, error: 'Identifiants invalides'));
        }
      } catch (e) {
        emit(state.copyWith(isSubmitting: false, success: false, error: e.toString()));
      }
    });

    on<RegisterPressed>((event, emit) {
      // This event can be used to navigate to register screen from UI
    });
  }
}
