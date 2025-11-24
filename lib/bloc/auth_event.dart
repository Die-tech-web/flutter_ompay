import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class PhoneChanged extends AuthEvent {
  final String phone;
  const PhoneChanged(this.phone);
  @override
  List<Object?> get props => [phone];
}

class PinChanged extends AuthEvent {
  final String pin;
  const PinChanged(this.pin);
  @override
  List<Object?> get props => [pin];
}

class LoginSubmitted extends AuthEvent {}

class RegisterPressed extends AuthEvent {}
