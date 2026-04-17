import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity> updateProfile({
    String? name,
    String? phoneNumber,
    String? gender,
    String? bod,
    String? avatar,
  });
}
