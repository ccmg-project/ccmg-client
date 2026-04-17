import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class UpdateProfileUseCase {
  final UserRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<UserEntity> execute({
    String? name,
    String? phoneNumber,
    String? gender,
    String? bod,
    String? avatar,
  }) {
    return _repository.updateProfile(
      name: name,
      phoneNumber: phoneNumber,
      gender: gender,
      bod: bod,
      avatar: avatar,
    );
  }
}
