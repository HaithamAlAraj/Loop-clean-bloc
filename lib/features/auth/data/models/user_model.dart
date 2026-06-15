import '../../../../core/common/data/models/stamp_model.dart';
import '../../../../core/common/domain/entities/user.dart';

class UserModel {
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
  final List<StampModel> stamps;

  UserModel({
    required this.email,
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.gender,
    this.profileImageUrl = '',
    this.points = 0,
    this.evaluatedValue = 0,
    this.minRedemptionThreshold = 0,
    this.stamps = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNumber: json['phone'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
      points: (json['points'] as num?)?.toDouble() ?? 0,
      evaluatedValue: (json['evaluatedValue'] as num?)?.toDouble() ?? 0,
      minRedemptionThreshold: (json['minRedemptionThreshold'] as num?)?.toInt() ?? 0,
    );
  }

  User toEntity() => User(
    id: id,
    firstName: firstName,
    lastName: lastName,
    phoneNumber: phoneNumber,
    email: email,
    gender: gender,
    profileImageUrl: profileImageUrl,
    points: points,
    evaluatedValue: evaluatedValue,
    minRedemptionThreshold: minRedemptionThreshold,
    stamps: stamps.map((s) => s.toEntity()).toList(),
  );

  factory UserModel.fromEntity(User user) => UserModel(
    id: user.id,
    firstName: user.firstName,
    lastName: user.lastName,
    phoneNumber: user.phoneNumber,
    email: user.email,
    gender: user.gender,
    profileImageUrl: user.profileImageUrl,
    points: user.points,
    evaluatedValue: user.evaluatedValue,
    minRedemptionThreshold: user.minRedemptionThreshold,
  );

  UserModel copyWith({
    String? email,
    String? id,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? gender,
    String? profileImageUrl,
    double? points,
    double? evaluatedValue,
    int? minRedemptionThreshold,
    List<StampModel>? stamps,
  }) {
    return UserModel(
      email: email ?? this.email,
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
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
