import '../../../user/domain/entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<UserEntity> execute(String email, String password) {
    return _repository.login(email, password);
  }
}

class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
    String? gender,
    String? bod,
  }) {
    return _repository.register(
      email: email,
      password: password,
      name: name,
      phoneNumber: phoneNumber,
      gender: gender,
      bod: bod,
    );
  }
}

class ZaloLoginUseCase {
  final AuthRepository _repository;

  ZaloLoginUseCase(this._repository);

  Future<UserEntity> execute(String accessToken, {String? phoneToken, Map<String, dynamic>? userInfo}) {
    return _repository.zaloLogin(accessToken, phoneToken: phoneToken, userInfo: userInfo);
  }
}

class SocialLoginUseCase {
  final AuthRepository _repository;

  SocialLoginUseCase(this._repository);

  Future<UserEntity> execute(String provider, String token, {String? name}) {
    return _repository.socialLogin(provider, token, name: name);
  }
}

class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  Future<void> execute() {
    return _repository.logout();
  }
}

class GetMeUseCase {
  final AuthRepository _repository;

  GetMeUseCase(this._repository);

  Future<UserEntity> execute() {
    return _repository.getMe();
  }
}
