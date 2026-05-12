import '../../../user/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);
  
  Future<UserEntity> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
    String? gender,
    String? bod,
  });

  Future<UserEntity> zaloLogin(String accessToken, {String? phoneToken, Map<String, dynamic>? userInfo});

  Future<UserEntity> socialLogin(String provider, String token, {String? name});

  Future<void> logout();

  Future<UserEntity> getMe();
}
