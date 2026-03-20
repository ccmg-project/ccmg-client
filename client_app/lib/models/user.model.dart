class UserModel {
  final String uid;
  final String userName;
  final String email;
  final String? phoneNumber;
  final String? gender;
  final DateTime? bod;

  UserModel({
    required this.uid,
    required this.userName,
    required this.email,
    this.phoneNumber,
    this.gender,
    this.bod,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      userName: data['userName'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'],
      gender: data['gender'],
      bod: data['bod'] != null ? DateTime.parse(data['bod']) : null,
    );
  }
}