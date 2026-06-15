part of 'profile_bloc.dart';

sealed class ProfileEvent {}

final class SetProfileUser extends ProfileEvent {
  final User? user;
  SetProfileUser(this.user);
}

final class ToggleNotifications extends ProfileEvent {
  final bool enabled;
  ToggleNotifications(this.enabled);
}

final class SaveProfile extends ProfileEvent {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? gender;
  final String? profileImageUrl;
  final double points;
  final double evaluatedValue;
  final int minRedemptionThreshold;
  SaveProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.gender,
    this.profileImageUrl,
    this.points = 0,
    this.evaluatedValue = 0,
    this.minRedemptionThreshold = 0,
  });
}
