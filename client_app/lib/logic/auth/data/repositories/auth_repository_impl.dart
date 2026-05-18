import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../../../../core/token_service.dart';
import '../../../user/domain/entities/user_entity.dart';

import '../datasources/social_auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SocialAuthService _socialAuthService;

  AuthRepositoryImpl(this._remoteDataSource, this._socialAuthService);

  @override
  Future<UserEntity> login(String email, String password) async {
    final authModel = await _remoteDataSource.login(email, password);
    await TokenService.saveTokens(
      accessToken: authModel.tokens.accessToken,
      refreshToken: authModel.tokens.refreshToken,
    );
    await TokenService.saveUserName(authModel.user.name);
    return authModel.user;
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
    String? gender,
    String? bod,
  }) async {
    final requestData = {
      'email': email,
      'password': password,
      'name': name,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (gender != null) 'gender': gender,
      if (bod != null) 'bod': bod,
    };
    final authModel = await _remoteDataSource.register(requestData);
    await TokenService.saveTokens(
      accessToken: authModel.tokens.accessToken,
      refreshToken: authModel.tokens.refreshToken,
    );
    await TokenService.saveUserName(authModel.user.name);
    return authModel.user;
  }

  @override
  Future<UserEntity> zaloLogin(String accessToken, {String? phoneToken, Map<String, dynamic>? userInfo}) async {
    final requestData = {
      'accessToken': accessToken,
      if (phoneToken != null) 'phoneToken': phoneToken,
      if (userInfo != null) 'userInfo': userInfo,
    };
    final authModel = await _remoteDataSource.zaloLogin(requestData);
    await TokenService.saveTokens(
      accessToken: authModel.tokens.accessToken,
      refreshToken: authModel.tokens.refreshToken,
    );
    await TokenService.saveUserName(authModel.user.name);
    return authModel.user;
  }

  @override
  Future<UserEntity> socialLogin(String provider, String token, {String? name}) async {
    final requestData = {
      'provider': provider,
      'token': token,
      if (name != null) 'name': name,
    };
    final authModel = await _remoteDataSource.socialLogin(requestData);
    await TokenService.saveTokens(
      accessToken: authModel.tokens.accessToken,
      refreshToken: authModel.tokens.refreshToken,
    );
    await TokenService.saveUserName(authModel.user.name);
    return authModel.user;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await TokenService.getRefreshToken();
    if (refreshToken != null) {
      try {
        await _remoteDataSource.logout(refreshToken);
      } catch (_) {
        // Vẫn xóa token ở local dù lỗi API
      }
    }
    await _socialAuthService.signOut();
    await TokenService.clearTokens();
  }

  @override
  Future<UserEntity> getMe() async {
    return await _remoteDataSource.getMe();
  }
}
