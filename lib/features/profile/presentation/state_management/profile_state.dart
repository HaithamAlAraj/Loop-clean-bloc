part of 'profile_bloc.dart';

sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

final class ProfileLoading extends ProfileState {}

final class ProfileSuccess extends ProfileState {
  final User? user;
  final bool notificationsEnabled;
  ProfileSuccess({this.user, this.notificationsEnabled = true});
}

final class ProfileFailure extends ProfileState {
  final String message;
  ProfileFailure(this.message);
}
