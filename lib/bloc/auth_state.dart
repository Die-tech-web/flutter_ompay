import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final String phone;
  final String pin;
  final bool isSubmitting;
  final bool success;
  final String? error;

  const AuthState({
    this.phone = '',
    this.pin = '',
    this.isSubmitting = false,
    this.success = false,
    this.error,
  });

  AuthState copyWith({
    String? phone,
    String? pin,
    bool? isSubmitting,
    bool? success,
    String? error,
  }) {
    return AuthState(
      phone: phone ?? this.phone,
      pin: pin ?? this.pin,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      success: success ?? this.success,
      error: error,
    );
  }

  @override
  List<Object?> get props => [phone, pin, isSubmitting, success, error];
}
