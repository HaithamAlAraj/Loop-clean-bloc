part of 'auth_bloc.dart';

sealed class AuthEvent {}

final class CheckAuthEvent extends AuthEvent {}

final class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  LoginSubmitted({required this.email, required this.password});
}

final class SignupSubmitted extends AuthEvent {
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String gender;
  final String password;
  SignupSubmitted({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.gender,
    required this.password,
  });
}

final class LogoutRequested extends AuthEvent {}
