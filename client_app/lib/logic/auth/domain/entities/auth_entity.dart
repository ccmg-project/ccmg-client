import '../../../user/domain/entities/user_entity.dart';

class AuthEntity {
  final UserEntity user;
  final AuthTokens tokens;

  AuthEntity({required this.user, required this.tokens});
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });
}
