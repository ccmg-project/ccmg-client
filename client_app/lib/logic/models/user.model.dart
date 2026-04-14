class UserModel {
  final String id;
  final String name;
  final String email;
  final String? password; 
  final String? bod; 
  final String? gender;
  final String? nickname;
  final String? phoneNumber;
  final String? occupation;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.password,
    this.bod,
    this.gender,
    this.nickname,
    this.phoneNumber,
    this.occupation,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] as String? ?? json['userName'] as String? ?? '', // Fallback for old code compatibility
      email: json['email'] as String? ?? '',
      bod: json['bod'] as String?,
      gender: json['gender'] as String?,
      nickname: json['nickname'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      occupation: json['occupation'] as String?,
      password: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'bod': bod,
      'gender': gender,
      'nickname': nickname,
      'phoneNumber': phoneNumber,
      'occupation': occupation,
    };
  }

  // To gradually migrate codebase, preserving 'uid' & 'userName' getter
  String get uid => id;
  String get userName => name;

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, BOD: $bod, gender: $gender, nickname: $nickname, phone: $phoneNumber, occupation: $occupation)';
  }
}
