import 'package:loop_clean/core/common/domain/entities/stamp.dart';

class User {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String gender;
  final String profileImageUrl;
  final double points;
  final double evaluatedValue;
  final int minRedemptionThreshold;
  final List<Stamp> stamps;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.gender,
    this.profileImageUrl = '',
    this.points = 0,
    this.evaluatedValue = 0,
    this.minRedemptionThreshold = 0,
    this.stamps = const [],
  });

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? gender,
    String? profileImageUrl,
    double? points,
    double? evaluatedValue,
    int? minRedemptionThreshold,
    List<Stamp>? stamps,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      points: points ?? this.points,
      evaluatedValue: evaluatedValue ?? this.evaluatedValue,
      minRedemptionThreshold:
          minRedemptionThreshold ?? this.minRedemptionThreshold,
      stamps: stamps ?? this.stamps,
    );
  }
}
