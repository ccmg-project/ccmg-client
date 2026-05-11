class UserEntity {
  final String id;
  final String? email;
  final String name;
  final String? phoneNumber;
  final String? gender;
  final DateTime? bod;
  final String? avatar;
  final String provider;
  final List<String> roles;
  final DateTime? createdAt;

  UserEntity({
    required this.id,
    this.email,
    required this.name,
    this.phoneNumber,
    this.gender,
    this.bod,
    this.avatar,
    required this.provider,
    required this.roles,
    this.createdAt,
  });
}
