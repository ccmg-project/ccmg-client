import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<UserEntity> updateProfile({
    String? name,
    String? phoneNumber,
    String? gender,
    String? bod,
    String? avatar,
  }) async {
    final requestData = <String, dynamic>{};
    if (name != null) requestData['name'] = name;
    if (phoneNumber != null) requestData['phoneNumber'] = phoneNumber;
    if (gender != null) requestData['gender'] = gender;
    if (bod != null) requestData['bod'] = bod;
    if (avatar != null) requestData['avatar'] = avatar;

    return await _remoteDataSource.updateMe(requestData);
  }
}
