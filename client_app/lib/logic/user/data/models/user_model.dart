import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.id,
    super.email,
    required super.name,
    super.phoneNumber,
    super.gender,
    super.bod,
    super.avatar,
    required super.provider,
    required super.roles,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'],
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'],
      gender: json['gender'],
      bod: json['bod'] != null ? DateTime.tryParse(json['bod']) : null,
      avatar: json['avatar'],
      provider: json['provider'] ?? 'email',
      roles: json['roles'] != null ? List<String>.from(json['roles']) : [],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'bod': bod?.toIso8601String(),
      'avatar': avatar,
      'provider': provider,
      'roles': roles,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
